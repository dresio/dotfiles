#!/usr/bin/env fish

# KDE Plasma 6 — Tiling + 4 Virtual Desktops Setup
# CachyOS / Arch — Wayland
# Run: fish ~/setup-kde-tiling.fish

set -l timestamp (date +%Y%m%d-%H%M%S)
set -l backup_dir "$HOME/.config/kde-tiling-backup-$timestamp"

echo "=== KDE Plasma 6: Tiling & Virtual Desktops Setup ==="
echo ""

# ──────────────────────────────────────────────
# 1. Backup existing configs
# ──────────────────────────────────────────────
echo "[1/5] Backing up configs to $backup_dir ..."
mkdir -p $backup_dir
for f in kwinrc kglobalshortcutsrc
    if test -f "$HOME/.config/$f"
        cp "$HOME/.config/$f" "$backup_dir/$f"
    end
end
echo "      Done."
echo ""

# ──────────────────────────────────────────────
# 2. Configure 4 virtual desktops
# ──────────────────────────────────────────────
echo "[2/5] Setting up 4 virtual desktops ..."

# Fixed UUIDs for repeatability
set -l desk1 "a1b2c3d4-0001-4000-8000-000000000001"
set -l desk2 "a1b2c3d4-0002-4000-8000-000000000002"
set -l desk3 "a1b2c3d4-0003-4000-8000-000000000003"
set -l desk4 "a1b2c3d4-0004-4000-8000-000000000004"

kwriteconfig6 --file kwinrc --group Desktops --key Number 4
kwriteconfig6 --file kwinrc --group Desktops --key Rows  1

kwriteconfig6 --file kwinrc --group Desktops --key Id_1 $desk1
kwriteconfig6 --file kwinrc --group Desktops --key Id_2 $desk2
kwriteconfig6 --file kwinrc --group Desktops --key Id_3 $desk3
kwriteconfig6 --file kwinrc --group Desktops --key Id_4 $desk4

kwriteconfig6 --file kwinrc --group Desktops --key Name_1 "Main"
kwriteconfig6 --file kwinrc --group Desktops --key Name_2 "Work"
kwriteconfig6 --file kwinrc --group Desktops --key Name_3 "Comms"
kwriteconfig6 --file kwinrc --group Desktops --key Name_4 "Media"

echo "      Desktops: Main | Work | Comms | Media"
echo ""

# ──────────────────────────────────────────────
# 3. Tiling settings
# ──────────────────────────────────────────────
echo "[3/6] Configuring tiling defaults ..."

# Gap between tiled windows (pixels)
kwriteconfig6 --file kwinrc --group Tiling --key padding 4

# Enable edge-tiling (electric borders) — this is the default,
# but we ensure it explicitly.
kwriteconfig6 --file kwinrc --group EdgeBarrier --key EdgeBarrier 0

# Enable Polonium auto-tiling (requires: paru -S kwin-polonium)
kwriteconfig6 --file kwinrc --group Plugins --key poloniumEnabled true
kwriteconfig6 --file kwinrc --group Script-polonium --key Borders 1
kwriteconfig6 --file kwinrc --group Script-polonium --key InsertionPoint 1
kwriteconfig6 --file kwinrc --group Script-polonium --key FilterProcess "krunner,yakuake,kded,polkit,plasmashell"

echo "      Tile gap: 4 px"
echo "      Polonium auto-tiling: enabled"
echo ""

# ──────────────────────────────────────────────
# 4. Keyboard shortcuts
# ──────────────────────────────────────────────
echo "[4/6] Setting keyboard shortcuts ..."

# Helper: set a KWin global shortcut
# Usage: set_shortcut "Action Name" "Shortcut,Default,Description"
function set_shortcut
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key $argv[1] $argv[2]
end

# --- Disable conflicting Plasma shortcuts ---
for i in (seq 1 9)
    kwriteconfig6 --file kglobalshortcutsrc --group plasmashell \
        --key "activate task manager entry $i" \
        "none,Meta+$i,Activate Task Manager Entry $i"
end
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell \
    --key "manage activities" "none,Meta+Q,Show Activity Switcher"
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell \
    --key "next activity" "none,none,Walk through activities"
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell \
    --key "previous activity" "none,none,Walk through activities (Reverse)"

# --- Switch desktops: Meta+1 / 2 / 3 / 4 ---
set_shortcut "Switch to Desktop 1"  "Meta+1,Ctrl+F1,Switch to Desktop 1"
set_shortcut "Switch to Desktop 2"  "Meta+2,Ctrl+F2,Switch to Desktop 2"
set_shortcut "Switch to Desktop 3"  "Meta+3,Ctrl+F3,Switch to Desktop 3"
set_shortcut "Switch to Desktop 4"  "Meta+4,Ctrl+F4,Switch to Desktop 4"

# --- Move window to desktop: Meta+Shift+1 / 2 / 3 / 4 ---
set_shortcut "Window to Desktop 1"  "Meta+Shift+1,,Window to Desktop 1"
set_shortcut "Window to Desktop 2"  "Meta+Shift+2,,Window to Desktop 2"
set_shortcut "Window to Desktop 3"  "Meta+Shift+3,,Window to Desktop 3"
set_shortcut "Window to Desktop 4"  "Meta+Shift+4,,Window to Desktop 4"

# --- Desktop navigation (arrows) ---
set_shortcut "Switch One Desktop to the Left"   "Meta+Ctrl+Left,Meta+Ctrl+Left,Switch One Desktop to the Left"
set_shortcut "Switch One Desktop to the Right"  "Meta+Ctrl+Right,Meta+Ctrl+Right,Switch One Desktop to the Right"

# --- Move window between desktops (arrows) ---
set_shortcut "Window One Desktop to the Left"   "Meta+Ctrl+Shift+Left,Meta+Ctrl+Shift+Left,Window One Desktop to the Left"
set_shortcut "Window One Desktop to the Right"  "Meta+Ctrl+Shift+Right,Meta+Ctrl+Shift+Right,Window One Desktop to the Right"

# --- Tiling shortcuts ---
set_shortcut "Edit Tiles"                "Meta+T,Meta+T,Toggle Tiles Editor"
set_shortcut "Window Quick Tile Left"    "Meta+Left,Meta+Left,Quick Tile Window to the Left"
set_shortcut "Window Quick Tile Right"   "Meta+Right,Meta+Right,Quick Tile Window to the Right"
set_shortcut "Window Quick Tile Top"     "Meta+Up,Meta+Up,Quick Tile Window to the Top"
set_shortcut "Window Quick Tile Bottom"  "Meta+Down,Meta+Down,Quick Tile Window to the Bottom"
set_shortcut "Window Quick Tile Top Left"      "Meta+U,,Quick Tile Window to the Top Left"
set_shortcut "Window Quick Tile Top Right"     "Meta+I,,Quick Tile Window to the Top Right"
set_shortcut "Window Quick Tile Bottom Left"   "Meta+J,,Quick Tile Window to the Bottom Left"
set_shortcut "Window Quick Tile Bottom Right"  "Meta+K,,Quick Tile Window to the Bottom Right"

# --- Window management ---
set_shortcut "Window Fullscreen"         "Meta+F,,Make Window Fullscreen"
set_shortcut "Window Close"              "Meta+Q,Alt+F4,Close Window"
set_shortcut "Window On All Desktops"    "Meta+A,,Keep Window on All Desktops"
set_shortcut "Window Maximize"           "Meta+M,Meta+PgUp,Maximize Window"
set_shortcut "Window Minimize"           "Meta+H,Meta+PgDown,Minimize Window"
set_shortcut "Grid View"                 "Meta+G,Meta+G,Toggle Grid View"

# --- App launcher (KRunner): Meta+Space ---
kwriteconfig6 --file kglobalshortcutsrc --group org.kde.krunner.desktop \
    --key _launch "Meta+Space\tAlt+Space\tAlt+F2\tSearch,Alt+Space\tAlt+F2\tSearch,KRunner"

functions -e set_shortcut

echo "      Desktop switching:   Meta + 1/2/3/4"
echo "      Move to desktop:     Meta + Shift + 1/2/3/4"
echo "      Tile left/right:     Meta + Left/Right"
echo "      Tile top/bottom:     Meta + Up/Down"
echo "      Tile corners:        Meta + U/I/J/K"
echo "      Tile editor:         Meta + T"
echo "      Fullscreen:          Meta + F"
echo "      Close window:        Meta + Q"
echo "      Maximize:            Meta + M"
echo "      Minimize:            Meta + H"
echo "      Pin to all desktops: Meta + A"
echo "      Overview grid:       Meta + G"
echo "      App search:          Meta + Space"
echo ""

# ──────────────────────────────────────────────
# 5. Install Polonium if missing
# ──────────────────────────────────────────────
echo "[5/6] Checking Polonium ..."
if pacman -Q kwin-polonium &>/dev/null
    echo "      kwin-polonium: installed"
else
    echo "      kwin-polonium: NOT installed"
    echo "      Run: paru -S kwin-polonium"
end
echo ""

# ──────────────────────────────────────────────
# 6. Reload KWin to apply changes
# ──────────────────────────────────────────────
echo "[6/6] Reloading KWin ..."

if command -q qdbus6
    qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null
else if command -q qdbus
    qdbus org.kde.KWin /KWin reconfigure 2>/dev/null
else
    dbus-send --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null
end

echo "      KWin reconfigured."
echo ""

echo "=== Setup complete ==="
echo ""
echo "Next steps:"
echo "  1. Press Meta+G to see your 4-desktop overview grid"
echo "  2. Press Meta+T on any desktop to customize its tile layout"
echo "     (e.g. drag dividers, add/remove tile zones)"
echo "  3. Drag a window to a screen edge or use Meta+Arrow to snap it"
echo "  4. Use Meta+1-4 to jump between desktops"
echo ""
echo "Backup saved to: $backup_dir"
echo "To restore:  cp $backup_dir/* ~/.config/ && qdbus6 org.kde.KWin /KWin reconfigure"
