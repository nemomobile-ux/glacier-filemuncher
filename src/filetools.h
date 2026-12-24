#ifndef FILETOOLS_H
#define FILETOOLS_H

#include <QObject>
#include <QThread>

class FileTools : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString path READ path WRITE setPath NOTIFY pathChanged)
    Q_PROPERTY(bool truncated READ truncated NOTIFY truncatedChanged)

public:
    explicit FileTools(QObject* parent = 0);
    ~FileTools();

    QString path() const;
    bool truncated() const;
    Q_INVOKABLE void loadFileContent();

public slots:
    void setPath(QString path);

private slots:
    void loadFileContentFinished(QString content, bool complete);

signals:
    void pathChanged(QString path);
    void fileNotFound();

    void fileLoading();
    void fileLoad();

    void fileContentChanged(QString content);
    void truncatedChanged();

private:
    QThread m_workerThread;

    QString m_path;
    QString m_fileContent;
    bool m_truncated = false;
    bool m_fLoad;
};

#endif // FILETOOLS_H
