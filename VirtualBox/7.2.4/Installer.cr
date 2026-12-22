class Target < ISM::Software
    
    def configure
        super

        runConfigureCommand(arguments:  "#{option(name: "Sdl2") ? "" : "--disable-sdl"}   \
                                    #{option(name: "Qt") ? "" : "--disable-qt"}       \
                                    --disable-java                              \
                                    --disable-docs                              \
                                    --disable-vmmraw",
                        path:       buildPath)
    end

    def build
        super

        localConfigKmkData = <<-CODE
        VBOX_PATH_APP_PRIVATE_ARCH := /usr/lib64/virtualbox
        VBOX_PATH_SHARED_LIBS := $(VBOX_PATH_APP_PRIVATE_ARCH)
        VBOX_WITH_ORIGIN :=
        VBOX_WITH_RUNPATH := $(VBOX_PATH_APP_PRIVATE_ARCH)
        VBOX_PATH_APP_PRIVATE := /usr/share/virtualbox
        VBOX_PATH_APP_DOCS := /usr/share/doc/virtualbox
        VBOX_WITH_TESTCASES :=
        VBOX_WITH_TESTSUITE :=
        CODE
        writeFile(path: "#{sourcePath}/LocalConfig.kmk",data: localConfigKmkData)

        runLocalTool(name: "Kmk", arguments: "all",
                path:                   sourcePath,
                environmentTool:        "Environment")

        runMakeCommand( path:                   "#{sourcePath}/out/linux.amd64/release/bin/src",
                    environmentTool:        "Environment")
    end
    
    def prepareInstallation
        super

        virtualboxLibFiles =    [   "components",
                                    "DbgPlugInDiggers.so",
                                    "ExtensionPacks",
                                    "sdk",
                                    "UICommon.so",
                                    "VBox.sh",
                                    "VBoxAuth.so",
                                    "VBoxAuthSimple.so",
                                    "VBoxAutostart",
                                    "VBoxBalloonCtrl",
                                    "VBoxBugReport",
                                    "VBoxCpuReport",
                                    "VBoxDD.so",
                                    "VBoxDD2.so",
                                    "VBoxDDR0.r0",
                                    "VBoxDDU.so",
                                    "VBoxDbg.so",
                                    "VBoxDragAndDropSvc.so",
                                    "VBoxDxVk.so",
                                    "VBoxEFI32.fd",
                                    "VBoxEFI64.fd",
                                    "VBoxExtPackHelperApp",
                                    "VBoxGuestControlSvc.so",
                                    "VBoxGuestPropSvc.so",
                                    "VBoxHeadless",
                                    "VBoxHeadless.so",
                                    "VBoxHostChannel.so",
                                    "VBoxKeyboard.so",
                                    "VBoxManage",
                                    "VBoxNetAdpCtl",
                                    "VBoxNetDHCP",
                                    "VBoxNetDHCP.so",
                                    "VBoxNetNAT",
                                    "VBoxNetNAT.so",
                                    "VBoxRT.so",
                                    "VBoxSVC",
                                    "VBoxSVGA3D.so",
                                    "VBoxSharedClipboard.so",
                                    "VBoxSharedFolders.so",
                                    "VBoxVMM.so",
                                    "VBoxVMMPreload",
                                    "VBoxVMMPreload.so",
                                    "VBoxVolInfo",
                                    "VBoxXPCOM.so",
                                    "VBoxXPCOMC.so",
                                    "VBoxXPCOMIPCD.so",
                                    "VMMR0.r0",
                                    "VirtualBox",
                                    "VirtualBoxVM",
                                    "VirtualBoxVM.so",
                                    "vboximg-mount",
                                    "vboxshell.py",
                                    "vboxdrv.sh",
                                    "vboxweb-service.sh"]

        virtualboxSymlinks = [  "VBoxAutostart",
                                "VBoxBalloonCtrl",
                                "VBoxBugReport",
                                "VBoxHeadless",
                                "VBoxManage",
                                "VBoxVRDP",
                                "VirtualBox",
                                "VirtualBoxVM",
                                "vboxautostart",
                                "vboxballoonctrl",
                                "vboxbugreport",
                                "vboxheadless",
                                "vboxmanage",
                                "vboxsdl",
                                "vboxwebsrv",
                                "virtualbox",
                                "virtualboxvm"]
        if option(name: "Sdl2")
            virtualboxSymlinks.push("VBoxSDL")
        end

        moduleDirectory = "#{stagedPath}/lib/modules/#{mainKernelVersion}"

        createDirectory(path: moduleDirectory)
        createDirectory(path: "#{stagedPath}/usr/bin")
        createDirectory(path: "#{stagedPath}/usr/lib/udev/rules.d/")
        createDirectory(path: "#{stagedPath}/usr/lib/virtualbox")
        createDirectory(path: "#{stagedPath}/usr/share/icons")
        createDirectory(path: "#{stagedPath}/usr/share/pixmaps")
        createDirectory(path: "#{stagedPath}/usr/share/virtualbox")
        createDirectory(path: "#{stagedPath}/usr/share/applications")


        createSymlink(   target: "/lib/modules/#{mainKernelVersion}/modules.order",
                    path:   "#{moduleDirectory}/modules.order",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "/lib/modules/#{mainKernelVersion}/modules.builtin",
                    path:   "#{moduleDirectory}/modules.builtin",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "/lib/modules/#{mainKernelVersion}/modules.builtin.modinfo",
                    path:   "#{moduleDirectory}/modules.builtin.modinfo",
                    type:   :symbolicLinkByOverwrite)


        runMakeCommand( arguments:              "install",
                    path:                   "#{sourcePath}/out/linux.amd64/release/bin/src",
                    environment:            {"INSTALL_MOD_PATH" => "#{stagedPath}"},
                    environmentTool:        "Environment")


        moveFile(   path:       "#{sourcePath}/out/linux.amd64/release/bin/VBoxCreateUSBNode.sh",
                    newPath:    "#{stagedPath}/usr/lib/udev/VBoxCreateUSBNode.sh")

        moveFile(   path:       "#{sourcePath}/out/linux.amd64/release/bin/icons",
                    newPath:    "#{stagedPath}/usr/share/icons/hicolor")

        moveFile(   path:       "#{sourcePath}/out/linux.amd64/release/bin/VBox.png",
                    newPath:    "#{stagedPath}/usr/share/pixmaps/virtualbox.png")

        moveFile(   path:       "#{sourcePath}/out/linux.amd64/release/bin/nls",
                    newPath:    "#{stagedPath}/usr/share/virtualbox/nls")

        moveFile(   path:       "#{sourcePath}/out/linux.amd64/release/bin/UnattendedTemplates",
                    newPath:    "#{stagedPath}/usr/share/virtualbox/UnattendedTemplates")

        moveFile(   path:       "#{sourcePath}/out/linux.amd64/release/bin/virtualbox.desktop",
                    newPath:    "#{stagedPath}/usr/share/applications/virtualbox.desktop")



        virtualboxLibFiles.each do |filename|

            moveFile(   path:       "#{sourcePath}/out/linux.amd64/release/bin/#{filename}",
                        newPath:    "#{stagedPath}/usr/lib/virtualbox/#{filename}")

        end

        createSymlink(   target: "VBoxAuth.so",
                    path:   "#{stagedPath}/usr/lib/virtualbox/VRDPAuth.so",
                    type:   :symbolicLinkByOverwrite)


        virtualboxSymlinks.each do |filename|

            createSymlink(   target: "/usr/lib/virtualbox/#{filename}",
                        path:   "#{stagedPath}/usr/bin/#{filename}",
                        type:   :symbolicLinkByOverwrite)

        end

        createSymlink(   target: "/usr/lib/virtualbox/VBoxVolInfo",
                    path:   "#{stagedPath}/usr/bin/VBoxVolInfo",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "/usr/lib/virtualbox/vbox-img",
                    path:   "#{stagedPath}/usr/bin/vbox-img",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "/usr/lib/virtualbox/vboximg-mount",
                    path:   "#{stagedPath}/usr/bin/vboximg-mount",
                    type:   :symbolicLinkByOverwrite)


        udevData = <<-CODE
        SUBSYSTEM=="usb_device", ACTION!="remove", RUN="/usr/lib/udev/VBoxCreateUSBNode.sh $major $minor $attr{bDeviceClass}"
        SUBSYSTEM=="usb", ACTION!="remove", ENV{DEVTYPE}=="usb_device", RUN="/usr/lib/udev/VBoxCreateUSBNode.sh $major $minor $attr{bDeviceClass}"
        SUBSYSTEM=="usb_device", ACTION=="remove", RUN="/usr/lib/udev/VBoxCreateUSBNode.sh --remove $major $minor"
        SUBSYSTEM=="usb", ACTION=="remove", ENV{DEVTYPE}=="usb_device", RUN="/usr/lib/udev/VBoxCreateUSBNode.sh --remove $major $minor"
        CODE
        writeFile(path: "#{stagedPath}/usr/lib/udev/rules.d/10-virtualbox.rules",data: udevData)


        deleteFile(path: "#{moduleDirectory}/modules.order")
        deleteFile(path: "#{moduleDirectory}/modules.builtin")
        deleteFile(path: "#{moduleDirectory}/modules.builtin.modinfo")
    end

    def install
        super

        runDepmodCommand
    end


    def showInformations
        super

        showInfo(message: "After the installation, if you wish a user able to use Virtualbox, add it in the vboxusers system group")
        showInfo(message: "Please notice as well the module vboxdrv will need to be load")
    end

end
