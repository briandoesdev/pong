if (client_socket >= 0) {
    if (joined) {
        client_send_disconnect();
    }
    network_destroy(client_socket);
    client_socket = -1;
}

if (buffer_exists(tx_buffer)) {
    buffer_delete(tx_buffer);
}