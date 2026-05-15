#include "plugin.hpp"
#include <QtQml>

void FulecoPlugin::registerTypes(const char* uri) {
    Q_ASSERT(QLatin1String(uri) == "FulecoPlugin");

    // Register C++ types exposed to QML here.
    // Example:
    //   qmlRegisterType<MyType>(uri, 1, 0, "MyType");
    //
    // When the launcher or other shell components need native helpers
    // (e.g. fuzzy search, D-Bus queries, file indexing), add them here
    // so QML can call them directly without subprocess round-trips.
}
