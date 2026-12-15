## Sinyal asinkron dari pengguna: sudah melewati synchronizer di dalam desain
set_false_path -from [get_ports rst_async]
set_false_path -from [get_ports btn_load]
set_false_path -from [get_ports {sw[*]}]