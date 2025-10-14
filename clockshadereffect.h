#ifndef CLOCKSHADEREFFECT_H
#define CLOCKSHADEREFFECT_H

#include <QQmlEngine>
#include <private/qquickshadereffect_p.h>

class ClockData: public QObject {
    Q_OBJECT

    Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged FINAL)

public:
    ClockData();

    bool running() const;
    void setRunning(bool newRunning);

    Q_INVOKABLE void reset();

signals:
    void runningChanged();

private:
    bool m_running = false;
    qreal m_clock = 0;
};

class ClockShaderEffect : public QQuickShaderEffect {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(ClockData *clock READ clockData CONSTANT FINAL)

public:
    ClockShaderEffect();

    ClockData *clockData();

protected:
    QSGNode *updatePaintNode(QSGNode *oldNode, UpdatePaintNodeData *updatePaintNodeData) override;

private:
    ClockData m_clockData;
};

#endif // CLOCKSHADEREFFECT_H
