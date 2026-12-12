namespace storage_block;
import std;
import os;
import .internal.block_sha;
struct Slot { id: i64 = -1, used: i64 = 0, bytes: u8[..4096] = "", }
root struct Cache { path: u8[..3800] = "", capacity: i64 = 0, hits: i64 = 0, misses: i64 = 0, hashes: u8[32][>..] = [], slots: Slot[>..] = [], }
fn block_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid input"; } if rc == 2 { return "truncated or unreadable snapshot"; } if rc == 3 { return "checksum mismatch"; } return "block out of range"; }
fn exact(fd: u64, n: i64, out: u8[>..]&) -> bool {
    out.clear(); while out.len < n { if os_reader::read(fd, out, n - out.len) <= 0 { return false; } } return true;
}
fn save(path: const u8[:], data: const u8[:]) -> i64 {
    if data.len == 0 || data.len % 4096 != 0 || data.len > 67108864 || path.len == 0 || path.len > 3800 || contains(path, 0) { return 1; }
    var image = str(data); image.append(block_sha::sha256(data)); return if write_file_atomic(path, image) { 0 } else { 2 };
}
fn open_snapshot(path: const u8[:], capacity: i64, c: Cache&) -> i64 {
    if path.len == 0 || path.len > 3800 || contains(path, 0) || capacity < 1 || capacity > 256 { return 1; }
    if stat_kind(path, false) != 1 { return 2; } let size = stat_size(path, false);
    if size < 4128 || size > 67108896 || size % 4096 != 32 { return 2; }
    let fd = os_reader::open(path); if fd == 0 { return 2; } defer os_reader::close(fd);
    var next = Cache { path: path, capacity: capacity, .. }; var buf = str(""); var hash = block_sha::sha256_init();
    for i in size / 4096 { if !exact(fd, 4096, buf) { return 2; } block_sha::sha256_update(hash, buf); next.hashes.push(block_sha::sha256(buf)); }
    if !exact(fd, 32, buf) || os_reader::read(fd, buf, 1) != 0 { return 2; }
    let digest = block_sha::sha256_final(hash); if digest[..] != buf[..] { return 3; }
    c.path = next.path; c.capacity = capacity; c.hits = 0; c.misses = 0; c.slots.clear(); c.hashes.clear(); for h in next.hashes { c.hashes.push(h); } return 0;
}
fn load_block(c: Cache&, id: i64, out: u8[>..]&) -> i64 {
    if id < 0 || id >= c.hashes.len { return 4; }
    var victim = 0;
    for i in c.slots.len {
        if c.slots[i].id == id { c.hits += 1; c.slots[i].used = c.hits + c.misses; out.append(c.slots[i].bytes); return 0; }
        if c.slots[i].used < c.slots[victim].used { victim = i; }
    }
    if stat_kind(c.path, false) != 1 || stat_size(c.path, false) != c.hashes.len * 4096 + 32 { return 2; }
    let fd = os_reader::open(c.path); if fd == 0 { return 2; } defer os_reader::close(fd); var data = str("");
    for i in id + 1 { if !exact(fd, 4096, data) { return 2; } }
    let digest = block_sha::sha256(data); if digest[..] != c.hashes[id][..] { return 3; }
    c.misses += 1; let entry = Slot { id, c.hits + c.misses, data };
    if c.slots.len < c.capacity { c.slots.push(entry); } else { c.slots[victim] = entry; }
    out.append(data); return 0;
}
fn read_range(c: Cache&, at: i64, len: i64, out: u8[>..]&) -> i64 {
    let size = c.hashes.len * 4096; if at < 0 || at > size || len < 0 || len > size - at { return 4; }
    var data = str(""); var pos = at;
    while pos < at + len { var page = str(""); let rc = load_block(c, pos / 4096, page); if rc != 0 { return rc; }
        let start = pos % 4096; let take = min(4096 - start, at + len - pos); data.append(page[start..start + take]); pos += take; }
    out.append(data); return 0;
}
