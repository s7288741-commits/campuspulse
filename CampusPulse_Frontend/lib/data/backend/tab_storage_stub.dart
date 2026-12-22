final _memory = <String, String>{};

String? read(String key) => _memory[key];

void write(String key, String? value) =>
    value == null ? _memory.remove(key) : _memory[key] = value;
