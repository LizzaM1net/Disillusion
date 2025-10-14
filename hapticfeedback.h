#ifndef HAPTICFEEDBACK_H
#define HAPTICFEEDBACK_H

#include <QObject>
#include <qqmlintegration.h>

#ifdef __OBJC__
@class UISelectionFeedbackGenerator;
#else
class UISelectionFeedbackGenerator;
#endif

class HapticFeedback : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(HapticType type READ type WRITE setType NOTIFY typeChanged FINAL)

public:
    explicit HapticFeedback(QObject *parent = nullptr);
    ~HapticFeedback();

    enum HapticType {
        Selection
    };
    Q_ENUM(HapticType)

    HapticType type() const;
    void setType(HapticType newType);

    Q_INVOKABLE void trigger();
    Q_INVOKABLE void prepare();

signals:
    void typeChanged();

private:
    HapticType m_type;
    UISelectionFeedbackGenerator* m_generator;
};

#endif // HAPTICFEEDBACK_H
