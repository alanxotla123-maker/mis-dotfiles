#include <QGuiApplication>
#include <QQmlEngine>
#include <QMetaObject>
#include <QMetaProperty>
#include <QTimer>
#include <QDebug>
#include <KPluginMetaData>
#include <KQuickConfigModule>
#include <KQuickConfigModuleLoader>
#include <KConfigPropertyMap>

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    auto engine = std::make_shared<QQmlEngine>();
    KPluginMetaData meta(QStringLiteral("plasma/kcms/systemsettings/kcm_plasmalogin"));
    auto res = KQuickConfigModuleLoader::loadModule(meta, nullptr, {}, engine);
    if (!res.plugin) {
        qCritical() << "Failed to load KCM:" << res.errorString;
        return 1;
    }
    KQuickConfigModule *kcm = res.plugin;
    kcm->load();

    QVariant wcVar = kcm->property("wallpaperConfiguration");
    auto *wc = wcVar.value<KConfigPropertyMap *>();
    if (!wc) {
        qCritical() << "Failed to get wallpaperConfiguration";
        return 1;
    }

    qInfo() << "Before Image:" << wc->value("Image") << "needsSave:" << kcm->needsSave();
    wc->setProperty("Image", QStringLiteral("file:///home/alanxotla/.local/share/wallpapers/PerroAzul/"));
    wc->setProperty("PreviewImage", QStringLiteral("file:///home/alanxotla/.local/share/wallpapers/PerroAzul/contents/images/3840x2400.png"));
    QMetaObject::invokeMethod(kcm, "updateState");
    qInfo() << "After setProperty Image:" << wc->value("Image") << "needsSave:" << kcm->needsSave();

    bool saveStarted = false;
    QObject::connect(kcm, &KQuickConfigModule::needsSaveChanged, &app, [&]() {
        if (!saveStarted) return;
        if (!kcm->needsSave()) {
            qInfo() << "Successfully saved login wallpaper!";
            app.exit(0);
        } else {
            qCritical() << "Save failed or cancelled.";
            app.exit(1);
        }
    });

    saveStarted = true;
    qInfo() << "Calling kcm->save()...";
    kcm->save();

    return app.exec();
}
