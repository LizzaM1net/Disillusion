enable_language(Swift)

find_library(NetworkExtension NetworkExtension)

set(MihomoKit ${CMAKE_CURRENT_SOURCE_DIR}/MihomoKit/MihomoKit.xcframework)

add_executable(PacketTunnel
    PacketTunnelProvider.swift
)

set_target_properties(PacketTunnel PROPERTIES
    XCODE_PRODUCT_TYPE com.apple.product-type.app-extension
    BUNDLE_EXTENSION appex

    MACOSX_BUNDLE_GUI_IDENTIFIER com.paris17.disillusion.PacketTunnel
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE_BUNDLE_NAME PacketTunnel
    MACOSX_BUNDLE TRUE
    MACOSX_BUNDLE_INFO_PLIST ${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER com.paris17.disillusion.PacketTunnel
    XCODE_ATTRIBUTE_CODE_SIGN_ENTITLEMENTS ${CMAKE_CURRENT_SOURCE_DIR}/PacketTunnel.entitlements
)

target_link_libraries(PacketTunnel PRIVATE ${MihomoKit} ${NetworkExtension})
