#include "hapticfeedback.h"

HapticFeedback::HapticFeedback(QObject *parent)
    : QObject{parent} {}

HapticFeedback::~HapticFeedback() {}


HapticFeedback::HapticType HapticFeedback::type() const {
    return m_type;
}

void HapticFeedback::setType(HapticType newType) {
    if (m_type == newType)
        return;
    m_type = newType;
    emit typeChanged();
}

void HapticFeedback::trigger() {
    // Implemented in platform-specific source files
}

void HapticFeedback::prepare() {
    // Implemented in platform-specific source files
}
