function parse_startup_arguments(){
    var config = {
        server: false,
        address: "127.0.0.1",
        port: 27001,
        match_id: "test"
    };
    
    for (var i = 1; i <= parameter_count(); i++) {
        var arg = parameter_string(i);
        
        switch (arg) {
        	case "--server":
                config.server = true;
                break;
            
            case "--address":
                if (i <parameter_count()) {
                    config.address = parameter_string(++i);
                }
                break;
            
            case "--port":
                if (i < parameter_count()) {
                    config.port = real(parameter_string(++i));
                }
                break;
            
            case "--match-id":
                if (i < parameter_count()) {
                    config.match_id = parameter_string(++i);
                }
                break;
        }
    }
    
    return config;
}