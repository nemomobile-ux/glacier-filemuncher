#include "filetools.h"

#include <QFile>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QTest>

class TestFileTools : public QObject {
    Q_OBJECT

private slots:
    void loadFileContent();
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

QTEST_GUILESS_MAIN(TestFileTools)
#include "tst_filetools.moc"
