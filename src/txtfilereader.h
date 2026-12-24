#ifndef TXTFILEREADER_H
#define TXTFILEREADER_H

#include <QObject>

class TxtFileReader : public QObject {
    Q_OBJECT
public:
    explicit TxtFileReader(QObject* parent = nullptr);

    // The text view shows at most this many characters: a longer text (a vCard with photos) takes seconds to lay out
    static const int MaxLength = 256 * 1024;

signals:
    void resultReady(QString result, bool complete);

public slots:
    void load(QString path);
};

#endif // TXTFILEREADER_H
