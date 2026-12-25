pragma Singleton

import Quickshell

Singleton {
    property var substitutions: ({
            "code-url-handler": "visual-studio-code",
            "Code": "visual-studio-code",
            "gnome-tweaks": "org.gnome.tweaks",
            "pavucontrol-qt": "pavucontrol",
            "wps": "wps-office2019-kprometheus",
            "wpsoffice": "wps-office2019-kprometheus",
            "footclient": "foot",
            "PrismLauncher": "org.prismlauncher.PrismLauncher",
            "prismlauncher": "org.prismlauncher.PrismLauncher"
        })
    property var regexSubstitutions: [
        {
            "regex": /^steam_app_(\d+)$/,
            "replace": "steam_icon_$1"
        },
        {
            "regex": /Minecraft.*/,
            "replace": "minecraft"
        },
        {
            "regex": /.*polkit.*/,
            "replace": "system-lock-screen"
        },
        {
            "regex": /gcr.prompter/,
            "replace": "system-lock-screen"
        }
    ]
    readonly property var searchableEntries: {
        const apps = Array.from(DesktopEntries.applications.values)
            .filter((app, index, entries) => index === entries.findIndex(entry => entry.id === app.id));
        return apps.map(entry => ({
                    name: Fuzzy.prepare(`${entry.icon} `),
                    entry
                })).concat(apps.map(entry => ({
                    name: Fuzzy.prepare(`${entry.name} `),
                    entry
                })));
    }

    function iconPathForName(iconName: string): string {
        if (!iconName || iconName === "image-missing" || iconName === "application-x-executable")
            return "";

        return Quickshell.iconPath(iconName, true);
    }

    function iconPathForApp(appId: string): string {
        if (!appId || !appId.trim())
            return "";

        const original = appId.trim();
        let iconName = substitutions[original] ?? substitutions[original.toLowerCase()] ?? original;
        const regexSubstitution = regexSubstitutions.find(rule => rule.regex.test(iconName));
        if (regexSubstitution)
            iconName = iconName.replace(regexSubstitution.regex, regexSubstitution.replace);

        const entry = DesktopEntries.byId(original) ?? DesktopEntries.byId(iconName);
        const heuristicEntry = DesktopEntries.heuristicLookup(original);
        const domainName = iconName.split(".").pop();
        const candidates = [
            entry?.icon,
            iconName,
            iconName.toLowerCase(),
            domainName,
            domainName.toLowerCase(),
            iconName.toLowerCase().replace(/\s+/g, "-"),
            iconName.toLowerCase().replace(/_/g, "-"),
            heuristicEntry?.icon
        ];

        for (const candidate of candidates) {
            const iconPath = iconPathForName(candidate);
            if (iconPath)
                return iconPath;
        }

        const matches = Fuzzy.go(original, searchableEntries, {
            all: true,
            key: "name"
        });
        for (const match of matches) {
            const iconPath = iconPathForName(match.obj.entry.icon);
            if (iconPath)
                return iconPath;
        }

        return "";
    }
}
