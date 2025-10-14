#include "clockshadereffect.h"

ClockData::ClockData() {}

bool ClockData::running() const {
    return m_running;
}

void ClockData::setRunning(bool newRunning) {
    if (m_running == newRunning)
        return;
    m_running = newRunning;
    emit runningChanged();
}

void ClockData::reset() {
    m_clock = 0;
}


ClockShaderEffect::ClockShaderEffect() {}

ClockData *ClockShaderEffect::clockData() {
    return &m_clockData;
}

QSGNode *ClockShaderEffect::updatePaintNode(QSGNode *oldNode, UpdatePaintNodeData *updatePaintNodeData) {
    qDebug() << "update paint node";
    if (m_clockData.running())
        update();
    return QQuickShaderEffect::updatePaintNode(oldNode, updatePaintNodeData);
}
