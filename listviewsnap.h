#ifndef TUMBLERFEEDBACK_H
#define TUMBLERFEEDBACK_H

#include <QObject>
#include <QQmlEngine>
#include <private/qquicklistview_p.h>

class ListViewSnapAttachedType : public QObject {
    Q_OBJECT
    QML_ANONYMOUS

public:
    ListViewSnapAttachedType(QQuickListView *listView);

signals:
    void snapped();

private slots:
    void indexChanged();

private:
    QQuickListView *m_listView = nullptr;
    int m_index;
};

class ListViewSnap : public QObject
{
    Q_OBJECT
    QML_ATTACHED(ListViewSnapAttachedType)
    QML_ELEMENT
public:
    explicit ListViewSnap(QObject *parent = nullptr);

    static ListViewSnapAttachedType *qmlAttachedProperties(QObject *object)
    {
        if (QQuickListView *listView = qobject_cast<QQuickListView*>(object))
            return new ListViewSnapAttachedType(listView);

        return nullptr;
    }

signals:
};

#endif // TUMBLERFEEDBACK_H
