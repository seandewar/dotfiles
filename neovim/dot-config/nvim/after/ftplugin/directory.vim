setlocal cursorline

let b:undo_ftplugin = get(b:, 'undo_ftplugin', '')
            \ .. "\nsetlocal cursorline<"
