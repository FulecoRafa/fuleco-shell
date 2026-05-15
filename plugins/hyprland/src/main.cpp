#include <hyprland/src/plugins/PluginAPI.hpp>

// Plugin metadata — required by Hyprland
APICREATE_PLUGIN_API_FUNCTIONS;

inline HANDLE pHandle = nullptr;

// Called when Hyprland loads the plugin
PLUGIN_API HANDLE PLUGIN_INIT(HANDLE handle) {
    pHandle = handle;

    HyprlandAPI::addNotification(pHandle,
        "[fuleco] plugin loaded",
        CHyprColor{0.44f, 0.65f, 0.97f, 1.0f},
        5000
    );

    // TODO: register callbacks, config variables, and dispatchers here.
    // Example:
    //   HyprlandAPI::registerCallbackDynamic(pHandle, "openWindow",
    //       [](void*, SCallbackInfo&, std::any data) { /* ... */ });

    return pHandle;
}

// Called when Hyprland unloads the plugin
PLUGIN_API void PLUGIN_EXIT() {
    // TODO: clean up resources
}
