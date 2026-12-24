#include "filetools.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QTest>

#include <unistd.h>

class TestFileTools : public QObject {
    Q_OBJECT

private slots:
    void loadFileContent();
    void rename_data();
    void rename();
    void renameToExistingName();
    void renameWithoutPermission();
};

void TestFileTools::loadFileContent()
{
    QTemporaryDir dir;
    QString path = dir.filePath("notes.txt");
    QFile file(path);
    QVERIFY(file.open(QFile::WriteOnly));
    file.write("milk\nbread\n");
    file.close();

    // Several opens, as when the user opens text files one after another
    for (int i = 0; i < 3; i++) {
        FileTools fileTools;
        QSignalSpy spy(&fileTools, &FileTools::fileContentChanged);
        fileTools.setPath(path);
        fileTools.loadFileContent();
        QCOMPARE(spy.count(), 1);
        QCOMPARE(spy.at(0).at(0).toString(), QString("milk\nbread\n"));
    }
}

static void writeFile(const QString& path)
{
    QFile file(path);
    QVERIFY(file.open(QFile::WriteOnly));
    file.write("milk\n");
}

void TestFileTools::rename_data()
{
    QTest::addColumn<QString>("newName");
    QTest::addColumn<bool>("renames");
    QTest::newRow("file") << "list.txt" << true;
    QTest::newRow("space and accent") << "žluť a.txt" << true;
    QTest::newRow("empty") << "" << false;
    QTest::newRow("dot") << "." << false;
    QTest::newRow("dot dot") << ".." << false;
    QTest::newRow("slash") << "Documents/list.txt" << false;
}

void TestFileTools::rename()
{
    QFETCH(QString, newName);
    QFETCH(bool, renames);
    QTemporaryDir dir;
    QVERIFY(QDir(dir.path()).mkdir("Documents"));
    QString path = dir.filePath("notes.txt");
    writeFile(path);

    FileTools fileTools;
    QString error = fileTools.rename(path, newName);
    QCOMPARE(error.isEmpty(), renames);
    QCOMPARE(QFile::exists(path), !renames);
    if (renames) {
        QVERIFY(QFile::exists(dir.filePath(newName)));
    }
}

void TestFileTools::renameToExistingName()
{
    QTemporaryDir dir;
    writeFile(dir.filePath("notes.txt"));
    QVERIFY(QDir(dir.path()).mkdir("Documents"));

    FileTools fileTools;
    QCOMPARE(fileTools.rename(dir.filePath("Documents"), "notes.txt"), QString("\"notes.txt\" already exists."));
    QVERIFY(QFileInfo(dir.filePath("Documents")).isDir());
    QVERIFY(QFileInfo(dir.filePath("notes.txt")).isFile());
}

void TestFileTools::renameWithoutPermission()
{
    if (geteuid() == 0) {
        QSKIP("root may rename in a read-only folder");
    }
    QTemporaryDir dir;
    QString path = dir.filePath("notes.txt");
    writeFile(path);
    QVERIFY(QFile::setPermissions(dir.path(), QFile::ReadOwner | QFile::ExeOwner));

    FileTools fileTools;
    QString error = fileTools.rename(path, "list.txt");
    QFile::setPermissions(dir.path(), QFile::ReadOwner | QFile::WriteOwner | QFile::ExeOwner);
    QCOMPARE(error, QString("Permission denied"));
    QVERIFY(QFile::exists(path));
}

QTEST_GUILESS_MAIN(TestFileTools)
#include "tst_filetools.moc"
