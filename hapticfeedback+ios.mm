#include "hapticfeedback.h"

#import <UIKit/UIKit.h>

HapticFeedback::HapticFeedback(QObject *parent)
    : QObject{parent}
    , m_generator([[UISelectionFeedbackGenerator alloc] init]) {}

HapticFeedback::~HapticFeedback() {
    [m_generator dealloc];
}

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
    [m_generator selectionChanged];
}

void HapticFeedback::prepare() {
    [m_generator prepare];
}
