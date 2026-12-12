// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

#include <KIO/DesktopExecParser>
#include <KProcess>
#include <KService>

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusVirtualObject>
#include <QString>
#include <QStringList>
#include <QTimer>
#include <QUrl>
#include <QVariant>

namespace {
constexpr auto serviceName = "org.hnjae.KwinRunOrRaise.Launcher";
constexpr auto objectPath = "/Launcher";
constexpr auto interfaceName = "org.hnjae.KwinRunOrRaise.Launcher";
constexpr auto launchMethodName = "launchDesktopEntry";
constexpr int idleExitMilliseconds = 2000;
constexpr int lifetimeMilliseconds = 30000;

const auto introspectionXml = QStringLiteral(R"(
<node>
  <interface name="org.hnjae.KwinRunOrRaise.Launcher">
    <method name="launchDesktopEntry">
      <arg name="desktopEntryId" type="s" direction="in"/>
      <arg name="launched" type="b" direction="out"/>
    </method>
  </interface>
</node>
)");

class Launcher final : public QDBusVirtualObject {
public:
  explicit Launcher(QObject *parent = nullptr) : QDBusVirtualObject(parent) {
    m_idleExit.setSingleShot(true);
    m_idleExit.setInterval(lifetimeMilliseconds);
    connect(&m_idleExit, &QTimer::timeout, qApp, &QCoreApplication::quit);
    m_idleExit.start();
  }

  [[nodiscard]] QString introspect(const QString &path) const override {
    return path == QLatin1String(objectPath) ? introspectionXml : QString();
  }

  bool handleMessage(const QDBusMessage &message,
                     const QDBusConnection &connection) override {
    if (message.type() != QDBusMessage::MethodCallMessage ||
        message.interface() != QLatin1String(interfaceName) ||
        message.member() != QLatin1String(launchMethodName)) {
      return false;
    }

    const QVariantList arguments = message.arguments();
    const bool launched = arguments.size() == 1 &&
                          launchDesktopEntry(arguments.first().toString());
    connection.send(message.createReply(launched));
    m_idleExit.start(idleExitMilliseconds);
    return true;
  }

private:
  static bool launchDesktopEntry(const QString &desktopEntryId) {
    if (desktopEntryId.isEmpty()) {
      return false;
    }

    KService::Ptr service = KService::serviceByStorageId(desktopEntryId);
    if (!service && !desktopEntryId.endsWith(QLatin1String(".desktop"))) {
      service = KService::serviceByStorageId(desktopEntryId +
                                             QStringLiteral(".desktop"));
    }
    if (!service) {
      return false;
    }

    const KIO::DesktopExecParser parser(*service, {});
    const QStringList arguments = parser.resultingArguments();
    if (arguments.isEmpty()) {
      return false;
    }

    KProcess process;
    process.setProgram(arguments.first());
    process.setArguments(arguments.mid(1));
    const QString workingDirectory = service->workingDirectory();
    if (!workingDirectory.isEmpty()) {
      process.setWorkingDirectory(workingDirectory);
    }
    return process.startDetached() != 0;
  }

  QTimer m_idleExit;
};
} // namespace

int main(int argc, char **argv) {
  QCoreApplication application(argc, argv);
  application.setApplicationName(QStringLiteral("kwin-run-or-raise-launcher"));

  QDBusConnection connection = QDBusConnection::sessionBus();
  if (!connection.isConnected() ||
      !connection.registerService(QLatin1String(serviceName))) {
    return 1;
  }

  Launcher launcher;
  if (!connection.registerVirtualObject(QLatin1String(objectPath), &launcher,
                                        QDBusConnection::SingleNode)) {
    return 1;
  }

  return application.exec();
}
