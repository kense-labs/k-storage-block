import std;
import storage_block from "..";
import os;
fn main() {
    var dir = str(""); assert(temp_dir(dir)); let file = str(dir, "/snap-", random_seed()); var c = storage_block::Cache { .. }; var data = str("");
    for i in 12288 { data.push((i / 4096 + 65) as u8); }
    assert(storage_block::save(file, data) == 0); defer delete_file(file);
    assert(storage_block::open_snapshot(file, 2, c) == 0); var buf = str("");
    assert(storage_block::read_range(c, 4094, 4, buf) == 0 && buf == "AABB");
    assert(storage_block::load_block(c, 0, buf) == 0 && storage_block::load_block(c, 2, buf) == 0 && c.hits == 1 && c.misses == 3 && c.slots.len == 2);
    var raw = str(""); assert(read_file(file, raw)); raw[4097] ^= 1; assert(write_file_atomic(file, raw));
    buf.clear(); assert(storage_block::read_range(c, 4095, 2, buf) == 3 && buf.len == 0 && storage_block::open_snapshot(file, 1, c) == 3 && c.capacity == 2);
    raw[4097] ^= 1; for i in 12 { let n = (random_seed() % 12320) as i64; assert(write_file_atomic(file, raw[..n]) && storage_block::open_snapshot(file, 1, c) != 0); }
    assert(write_file_atomic(file, raw) && storage_block::open_snapshot(file, 1, c) == 0 && storage_block::load_block(c, 1, buf) == 0 && buf.len == 4096 && buf[1] == 66);
    assert(storage_block::block_diagnostic(3) == "checksum mismatch"); print("E2E OK");
}
