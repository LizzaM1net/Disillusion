cmake_minimum_required(VERSION 3.16)

project(Disillusion VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickPrivate ShaderTools)

set(MihomoKit ${CMAKE_CURRENT_SOURCE_DIR}/src/ios/PacketTunnel/MihomoKit/MihomoKit.xcframework)

if (IOS)
    find_library(UIKIT UIKit)
endif()
if (APPLE)
    find_library(NetworkExtension NetworkExtension)
endif()

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appDisillusion
    MACOSX_BUNDLE
    main.cpp
)

qt_add_qml_module(appDisillusion
    URI Disillusion
    VERSION 1.0
    QML_FILES
        Main.qml
        NavbarButton.qml
        WheelSelector.qml
        MainPage.qml
    SOURCES
        clockshadereffect.h clockshadereffect.cpp
        listviewsnap.h listviewsnap.cpp

    RESOURCES
        fonts/OPTIRadiant-Bold.otf
        icons/meteor/gear.svg
        icons/meteor/home.svg
        icons/meteor/share.svg
        icons/mynaui/clipboard.svg
        icons/mynaui/scan.svg
)

if (IOS)
    target_sources(appDisillusion PRIVATE
        hapticfeedback.h hapticfeedback+ios.mm
    )
else()
    target_sources(appDisillusion PRIVATE
        hapticfeedback.h hapticfeedback.cpp
    )
endif()

if (APPLE)
    target_sources(appDisillusion PRIVATE
        vpnmanager.h vpnmanager+ios.mm
    )
else()
    target_sources(appDisillusion PRIVATE
        vpnmanager.h vpnmanager.cpp
    )
endif()

qt_add_shaders(appDisillusion "shaders"
    PREFIX
        "/"
    FILES
        shaders/tunnel.frag
)

set_target_properties(appDisillusion PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER com.paris17.disillusion
    MACOSX_BUNDLE_BUNDLE_NAME Disillusion
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
    MACOSX_BUNDLE_INFO_PLIST ${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in
    XCODE_ATTRIBUTE_CODE_SIGN_ENTITLEMENTS appDisillusion.entitlements

    XCODE_EMBED_APP_EXTENSIONS "PacketTunnel"
    XCODE_EMBED_APP_EXTENSIONS_CODE_SIGN_ON_COPY YES
)

# Set icon
if (APPLE)
    target_sources(appDisillusion PRIVATE
        Assets.xcassets
    )
    if (IOS)
        set_target_properties(appDisillusion PROPERTIES
            MACOSX_BUNDLE_ICON_FILE "AppIcon"
            XCODE_ATTRIBUTE_ASSETCATALOG_COMPILER_APPICON_NAME "AppIcon"
        )
    elseif (CMAKE_SYSTEM_NAME STREQUAL "Darwin")
        set_target_properties(appDisillusion PROPERTIES
            MACOSX_BUNDLE_ICON_FILE "AppIconMac"
            XCODE_ATTRIBUTE_ASSETCATALOG_COMPILER_APPICON_NAME "AppIconMac"
        )
    endif()
    set_source_files_properties(Assets.xcassets PROPERTIES
        MACOSX_PACKAGE_LOCATION Resources
    )
endif()

target_link_libraries(appDisillusion
    PRIVATE Qt6::Quick Qt6::QuickPrivate
)

if (IOS)
    target_link_libraries(appDisillusion
        PRIVATE ${UIKIT}
    )
endif()

if (APPLE)
    target_compile_options(appDisillusion PRIVATE -fmodules -fcxx-modules)
    target_link_libraries(appDisillusion
        PRIVATE ${NetworkExtension} ${MihomoKit}
    )
endif()

if (APPLE)
   add_subdirectory(src/ios/PacketTunnel)
   add_dependencies(appDisillusion PacketTunnel)
endif()

include(GNUInstallDirs)
install(TARGETS appDisillusion
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
