var _type = async_load[? "type"];
if (_type != network_type_data) {
    exit;
}

var _ip = async_load[? "ip"];
var _port = async_load[? "port"];

if (_ip != server_address || _port != server_port) {
    exit;
}

var _buffer = async_load[? "buffer"];
var _size = async_load[? "size"];

var _packet = decode_packet(_buffer, _size);
if (is_undefined(_packet)) {
    show_debug_message("[CLIENT] Packet decoding failed");
    exit;
}

client_handle_packet(_packet);