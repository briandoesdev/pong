var _type = async_load[? "type"];
if (_type != network_type_data) {
    exit;
}

var _buffer = async_load[? "buffer"];
var _size = async_load[? "size"];
var _ip = async_load[? "ip"];
var _port = async_load[? "port"];

var _packet = decode_packet(_buffer, _size);
if (is_undefined(_packet)) {
    exit;
}

server_handle_packet(_packet, _ip, _port);