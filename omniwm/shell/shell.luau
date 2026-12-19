return {
    profiles = {
        default = {
            theme = "dracula",
            workspaceBar = {
                fullWidth = true,
                windowLevel = "popup",
                height = 36,
                backgroundOpacity = 0.05,
                transparentBackground = false,
                showItemBackgrounds = true,
                solidBlackBackground = false,
                showAccentHighlights = true,
                notificationBadges = "dot",
                showFloatingWindows = false,
                deduplicateAppIcons = true,
                hideEmptyWorkspaces = false,
                systemStatsButton = true,
                position = "overlappingMenuBar",
            },
            hiddenBar = {
                enabled = false,
            },
            island = {
                displays = "notch",
                fullscreen = "hide",
                height = 260,
                width = 260,
            },
        },
        matrix = {
            island = {
                fullscreen = "hide",
            },
        },
    },
    profile = "default",
}
