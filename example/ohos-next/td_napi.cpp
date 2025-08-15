#include <napi/native_api.h>
#include <td/telegram/td_json_client.h>
#include <string>
#include <thread>
#include <mutex>

// --- TDLib JSON Client Wrapper ---

static napi_value TdJsonClientCreate(napi_env env, napi_callback_info info) {
    void* client = td_json_client_create();
    napi_value result;
    napi_create_int64(env, (int64_t)client, &result);
    return result;
}

static napi_value TdJsonClientSend(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    int64_t client_id;
    napi_get_value_int64(env, args[0], &client_id);
    void* client = (void*)client_id;

    size_t str_size;
    napi_get_value_string_utf8(env, args[1], nullptr, 0, &str_size);
    std::string request_str(str_size, '\0');
    napi_get_value_string_utf8(env, args[1], &request_str[0], str_size + 1, &str_size);

    td_json_client_send(client, request_str.c_str());

    return nullptr;
}

static napi_value TdJsonClientReceive(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    int64_t client_id;
    napi_get_value_int64(env, args[0], &client_id);
    void* client = (void*)client_id;

    double timeout;
    napi_get_value_double(env, args[1], &timeout);

    const char* response = td_json_client_receive(client, timeout);

    if (response) {
        napi_value result;
        napi_create_string_utf8(env, response, NAPI_AUTO_LENGTH, &result);
        return result;
    }

    return nullptr;
}

static napi_value TdJsonClientExecute(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    size_t str_size;
    napi_get_value_string_utf8(env, args[0], nullptr, 0, &str_size);
    std::string request_str(str_size, '\0');
    napi_get_value_string_utf8(env, args[0], &request_str[0], str_size + 1, &str_size);

    const char* response = td_json_client_execute(nullptr, request_str.c_str());

    if (response) {
        napi_value result;
        napi_create_string_utf8(env, response, NAPI_AUTO_LENGTH, &result);
        return result;
    }

    return nullptr;
}


// --- Module Registration ---

EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        {"create", nullptr, TdJsonClientCreate, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"send", nullptr, TdJsonClientSend, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"receive", nullptr, TdJsonClientReceive, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"execute", nullptr, TdJsonClientExecute, nullptr, nullptr, nullptr, napi_default, nullptr},
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END

static napi_module demo_module = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "td_napi",
    .nm_priv = ((void*)0),
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterModule(void) {
    napi_module_register(&demo_module);
}
