# Aussehen des DMG-Fensters (gelesen von dmgbuild, Aufruf in build.sh)
app = defines["app"]  # noqa: F821
files = [app]
symlinks = {"Applications": "/Applications"}
format = "UDZO"
background = "dmg/background.png"  # background@2x.png wird automatisch mitgenommen
window_rect = ((200, 160), (660, 400))
default_view = "icon-view"
show_status_bar = show_tab_view = show_toolbar = show_pathbar = show_sidebar = False
icon_size = 128
text_size = 13
icon_locations = {"StayFocused.app": (170, 195), "Applications": (490, 195)}
