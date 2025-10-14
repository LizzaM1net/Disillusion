#include "listviewsnap.h"

ListViewSnapAttachedType::ListViewSnapAttachedType(QQuickListView *listView)
    : QObject(listView)
    , m_listView(listView)
    , m_index(m_listView->currentIndex()) {
    connect(listView, &QQuickListView::currentIndexChanged,
            this, &ListViewSnapAttachedType::indexChanged);
}

void ListViewSnapAttachedType::indexChanged() {
    if (m_index == m_listView->currentIndex())
        return;

    int delta = m_listView->isDragging() ? qAbs(m_index - m_listView->currentIndex()) : 1;
    // qDebug() << "snapped" << delta << "times";
    for (int i = 0; i < delta; i++)
        emit snapped();

    m_index = m_listView->currentIndex();
}

ListViewSnap::ListViewSnap(QObject *parent)
    : QObject{parent}
{}
