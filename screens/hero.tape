Source common.tape
Output hero.gif
Hide
Type "printf 3 >/Users/Shared/demo/phase; tmux -L revamped-screens attach -t demo"
Enter
Sleep 1.5s
Show
Sleep 7s
Screenshot status.png
Sleep 1s
Hide
Ctrl+B
Type ":"
Sleep 300ms
Type "run-shell 'rm -f /Users/Shared/demo/phase'"
Enter
Show
Sleep 5s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "prefix M-g, C-c"
Enter
Show
Ctrl+B
Escape
Type@1ms "g"
Sleep 4s
Screenshot popup.png
Sleep 1s
Ctrl+C
Sleep 1500ms
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_icons nerd"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_icons nerd"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3500ms
Screenshot icons.png
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_icons ascii"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_icons ascii"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1500ms
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_graph} #{gpu_percentage} #{gpu_top_process} ' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_graph} #{gpu_percentage} #{gpu_top_process} ' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 7s
Screenshot graph.png
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_render options"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_render options"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Sleep 6s
Screenshot options.png
Sleep 1s
