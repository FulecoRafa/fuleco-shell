#!/usr/bin/env nu
# fuleco-shell dotfile + app config installer
# Symlinks dotfiles/ and themes/apps/ entries to ~/.config, with dry-run support.

def main [
    --dry-run (-n)  # Print actions without executing
    --force   (-f)  # Overwrite existing symlinks/files
] {
    let root        = $env.FILE_PWD
    let config_dir  = ($env.HOME | path join ".config")

    let sources = [
        ($root | path join "dotfiles")
        ($root | path join "themes" "apps")
    ]

    for dir in $sources {
        if not ($dir | path exists) { continue }

        let entries = (ls $dir | where type == "dir" | get name)

        for src in $entries {
            let name = ($src | path basename)
            let dst  = ($config_dir | path join $name)

            if $dry_run {
                print $"[dry-run] link ($src) -> ($dst)"
                continue
            }

            if ($dst | path exists) or (($dst | path type) == "symlink") {
                if $force {
                    print $"[overwrite] removing ($dst)"
                    rm -rf $dst
                } else {
                    print $"[skip] ($dst) already exists (use --force to overwrite)"
                    continue
                }
            }

            ln -s $src $dst
            print $"[linked] ($src) -> ($dst)"
        }
    }

    # GTK CSS
    let gtk3_dir = ($env.HOME | path join ".config" "gtk-3.0")
    let gtk_src  = ($root | path join "themes" "gtk" "gtk.css")
    let gtk_dst  = ($gtk3_dir | path join "gtk.css")

    if not ($gtk3_dir | path exists) { mkdir $gtk3_dir }

    if $dry_run {
        print $"[dry-run] link ($gtk_src) -> ($gtk_dst)"
    } else if ($gtk_dst | path exists) and not $force {
        print $"[skip] ($gtk_dst) already exists"
    } else {
        if $force and ($gtk_dst | path exists) { rm $gtk_dst }
        ln -s $gtk_src $gtk_dst
        print $"[linked] ($gtk_src) -> ($gtk_dst)"
    }

    print "Done."
}
