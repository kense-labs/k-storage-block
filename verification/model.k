import std;
import storage_block from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    var dir = str(""); assert(temp_dir(dir)); let file = str(dir, "/model-", random_seed()); var data = str("");
    for i in 8192 { data.push((i % 251) as u8); }
    assert(storage_block::save(file, data) == 0); defer delete_file(file); var k = 0;
    let starts = [-1, 0, 4095, 4096, 8191, 8192, 8193]; let sizes = [-1, 0, 1, 2, 4096, 4097, 8192];
    for cap in 1..4 { var c = storage_block::Cache { .. }; assert(storage_block::open_snapshot(file, cap, c) == 0);
        for a in starts { for b in sizes {
            let want = a >= 0 && b >= 0 && a + b <= 8192; var out = str("!"); let rc = storage_block::read_range(c, a, b, out);
            law(k, want, rc == 0, c.slots.len <= cap && out[0] == 33 && (if want { out[1..] == data[a..a + b] } else { out.len == 1 })); k += 1;
        } } }
}
