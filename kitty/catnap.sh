#!/bin/sh
# Stack the logo in narrow terminals. Use real spaces for the logo column
# so Kitty can reflow it when the window shrinks and grows again.
config="$HOME/.config/kitty/catnap.jsonc"
cols=$(tput cols)
if [ "$cols" -lt 64 ]; then
    exec fastfetch --config "$config" --logo-position top
fi
fastfetch --config "$config" | perl -pe 's/\e\[(\d+)C/" " x $1/ge'
