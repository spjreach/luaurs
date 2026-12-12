//! `fs` library: files and directories (not part of standard Luau).
//!
//! Opened by the CLI and, when `Options::fs_library` is set, by the Rust
//! embedding crate: it is not in `luaL_openextlibs`, so a host never gives
//! scripts disk access without asking for it. Names follow Lune's `fs`.
//!
//! Errors are raised as `fs.<function>: <path>: <reason>`.

use crate::lapi::*;
use crate::laux::*;
use crate::lobject::*;
use std::fs;
use std::io::Write;
use std::path::PathBuf;
use std::time::SystemTime;

unsafe fn path_arg(L: *mut lua_State, narg: i32) -> PathBuf {
    let s = luaL_checklstring(L, narg);
    PathBuf::from(String::from_utf8_lossy(s).into_owned())
}

unsafe fn fail(L: *mut lua_State, what: &str, path: &PathBuf, e: std::io::Error) -> ! {
    luaL_error_owned(L, format!("fs.{what}: {}: {}", path.display(), describe(&e)))
}

/// The error without the OS error code suffix (`(os error 2)`).
fn describe(e: &std::io::Error) -> String {
    use std::io::ErrorKind::*;
    match e.kind() {
        NotFound => "no such file or directory".into(),
        PermissionDenied => "permission denied".into(),
        AlreadyExists => "already exists".into(),
        _ => {
            let s = e.to_string();
            match s.find(" (os error") {
                Some(i) => s[..i].to_string(),
                None => s,
            }
        }
    }
}

/// The bytes of a string or buffer argument.
unsafe fn bytes_arg<'a>(L: *mut lua_State, narg: i32) -> &'a [u8] {
    if lua_type(L, narg) == LUA_TBUFFER {
        let mut len = 0usize;
        let p = lua_tobuffer(L, narg, Some(&mut len));
        return if len == 0 { &[] } else { std::slice::from_raw_parts(p, len) };
    }
    luaL_checklstring(L, narg)
}

/// `fs.readFile(path)`: the file's contents as a string.
unsafe fn fs_read_file(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    match fs::read(&path) {
        Ok(data) => lua_pushlstring(L, &data),
        Err(e) => fail(L, "readFile", &path, e),
    }
    1
}

/// `fs.readFileBuffer(path)`: the file's contents as a buffer.
unsafe fn fs_read_file_buffer(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    match fs::read(&path) {
        Ok(data) => {
            let p = lua_newbuffer(L, data.len());
            if !data.is_empty() {
                std::ptr::copy_nonoverlapping(data.as_ptr(), p, data.len());
            }
        }
        Err(e) => fail(L, "readFileBuffer", &path, e),
    }
    1
}

/// `fs.writeFile(path, contents)`: creates or replaces the file (contents:
/// a string or a buffer).
unsafe fn fs_write_file(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    let data = bytes_arg(L, 2);
    if let Err(e) = fs::write(&path, data) {
        fail(L, "writeFile", &path, e);
    }
    0
}

/// `fs.appendFile(path, contents)`: appends, creating the file if needed.
unsafe fn fs_append_file(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    let data = bytes_arg(L, 2);
    let r = fs::OpenOptions::new().create(true).append(true).open(&path).and_then(|mut f| f.write_all(data));
    if let Err(e) = r {
        fail(L, "appendFile", &path, e);
    }
    0
}

/// `fs.readDir(path)`: the names of a directory's entries, sorted.
unsafe fn fs_read_dir(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    let entries = match fs::read_dir(&path) {
        Ok(it) => it,
        Err(e) => fail(L, "readDir", &path, e),
    };
    let mut names: Vec<Vec<u8>> = Vec::new();
    for entry in entries {
        match entry {
            Ok(entry) => names.push(entry.file_name().to_string_lossy().into_owned().into_bytes()),
            Err(e) => fail(L, "readDir", &path, e),
        }
    }
    // (directory order depends on the file system: sorted, runs are the same everywhere)
    names.sort();
    lua_createtable(L, names.len() as i32, 0);
    for (i, name) in names.iter().enumerate() {
        lua_pushlstring(L, name);
        lua_rawseti(L, -2, i as i32 + 1);
    }
    1
}

/// `fs.writeDir(path)`: creates the directory and any missing parents
/// (nothing to do if it exists).
unsafe fn fs_write_dir(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    if let Err(e) = fs::create_dir_all(&path) {
        fail(L, "writeDir", &path, e);
    }
    0
}

/// `fs.removeFile(path)`.
unsafe fn fs_remove_file(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    if let Err(e) = fs::remove_file(&path) {
        fail(L, "removeFile", &path, e);
    }
    0
}

/// `fs.removeDir(path)`: removes the directory and everything in it.
unsafe fn fs_remove_dir(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    if let Err(e) = fs::remove_dir_all(&path) {
        fail(L, "removeDir", &path, e);
    }
    0
}

/// `fs.isFile(path)`: true if it exists and is a file (symlinks followed).
unsafe fn fs_is_file(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    lua_pushboolean(L, fs::metadata(&path).map(|m| m.is_file()).unwrap_or(false) as i32);
    1
}

/// `fs.isDir(path)`: true if it exists and is a directory.
unsafe fn fs_is_dir(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    lua_pushboolean(L, fs::metadata(&path).map(|m| m.is_dir()).unwrap_or(false) as i32);
    1
}

/// `fs.exists(path)`.
unsafe fn fs_exists(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    lua_pushboolean(L, fs::symlink_metadata(&path).is_ok() as i32);
    1
}

fn secs(t: std::io::Result<SystemTime>) -> Option<f64> {
    let t = t.ok()?;
    Some(match t.duration_since(SystemTime::UNIX_EPOCH) {
        Ok(d) => d.as_secs_f64(),
        Err(e) => -e.duration().as_secs_f64(),
    })
}

/// `fs.metadata(path)`: `{ exists, kind = "file" | "dir" | "symlink",
/// size, createdAt, modifiedAt, accessedAt (seconds since 1970, or nil
/// where the system doesn't record them), readOnly }`; just `{ exists =
/// false }` if there's nothing there.
unsafe fn fs_metadata(L: *mut lua_State) -> i32 {
    let path = path_arg(L, 1);
    let meta = match fs::symlink_metadata(&path) {
        Ok(m) => m,
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
            lua_createtable(L, 0, 1);
            lua_pushboolean(L, 0);
            lua_setfield(L, -2, "exists");
            return 1;
        }
        Err(e) => fail(L, "metadata", &path, e),
    };
    let kind = if meta.file_type().is_symlink() {
        "symlink"
    } else if meta.is_dir() {
        "dir"
    } else {
        "file"
    };
    lua_createtable(L, 0, 7);
    lua_pushboolean(L, 1);
    lua_setfield(L, -2, "exists");
    lua_pushstring(L, kind);
    lua_setfield(L, -2, "kind");
    lua_pushnumber(L, meta.len() as f64);
    lua_setfield(L, -2, "size");
    for (name, t) in [("createdAt", meta.created()), ("modifiedAt", meta.modified()), ("accessedAt", meta.accessed())] {
        if let Some(s) = secs(t) {
            lua_pushnumber(L, s);
            lua_setfield(L, -2, name);
        }
    }
    lua_pushboolean(L, meta.permissions().readonly() as i32);
    lua_setfield(L, -2, "readOnly");
    1
}

/// `fs.move(from, to, overwrite = false)`: renames a file or directory.
unsafe fn fs_move(L: *mut lua_State) -> i32 {
    let from = path_arg(L, 1);
    let to = path_arg(L, 2);
    let overwrite = luaL_optboolean(L, 3, 0) != 0;
    if !overwrite && fs::symlink_metadata(&to).is_ok() {
        luaL_error_owned(L, format!("fs.move: {}: already exists", to.display()));
    }
    if let Err(e) = fs::rename(&from, &to) {
        fail(L, "move", &from, e);
    }
    0
}

fn copy_tree(from: &PathBuf, to: &PathBuf) -> std::io::Result<()> {
    if fs::metadata(from)?.is_dir() {
        fs::create_dir_all(to)?;
        for entry in fs::read_dir(from)? {
            let entry = entry?;
            copy_tree(&entry.path(), &to.join(entry.file_name()))?;
        }
        Ok(())
    } else {
        fs::copy(from, to).map(|_| ())
    }
}

/// `fs.copy(from, to, overwrite = false)`: copies a file, or a directory
/// with everything in it.
unsafe fn fs_copy(L: *mut lua_State) -> i32 {
    let from = path_arg(L, 1);
    let to = path_arg(L, 2);
    let overwrite = luaL_optboolean(L, 3, 0) != 0;
    if !overwrite && fs::symlink_metadata(&to).is_ok() {
        luaL_error_owned(L, format!("fs.copy: {}: already exists", to.display()));
    }
    if let Err(e) = copy_tree(&from, &to) {
        fail(L, "copy", &from, e);
    }
    0
}

/// `fs.cwd()`: the current directory.
unsafe fn fs_cwd(L: *mut lua_State) -> i32 {
    match std::env::current_dir() {
        Ok(p) => lua_pushstring(L, &p.to_string_lossy()),
        Err(e) => luaL_error_owned(L, format!("fs.cwd: {}", describe(&e))),
    }
    1
}

/// Opens the `fs` library (a global table, read-only).
pub unsafe fn luaopen_fs(L: *mut lua_State) -> i32 {
    const FNS: &[(&str, lua_CFunction)] = &[
        ("readFile", fs_read_file),
        ("readFileBuffer", fs_read_file_buffer),
        ("writeFile", fs_write_file),
        ("appendFile", fs_append_file),
        ("readDir", fs_read_dir),
        ("writeDir", fs_write_dir),
        ("removeFile", fs_remove_file),
        ("removeDir", fs_remove_dir),
        ("isFile", fs_is_file),
        ("isDir", fs_is_dir),
        ("exists", fs_exists),
        ("metadata", fs_metadata),
        ("move", fs_move),
        ("copy", fs_copy),
        ("cwd", fs_cwd),
    ];
    lua_createtable(L, 0, FNS.len() as i32);
    for &(name, f) in FNS {
        lua_pushcclosurek(L, f, Some(name), 0, None);
        lua_setfield(L, -2, name);
    }
    lua_setreadonly(L, -1, 1);
    lua_setglobal(L, "fs");
    0
}
