if keyboard_check(vk_up) str +=.1;
if keyboard_check(vk_down) str -=.1;
if keyboard_check(vk_left) size -=10
if keyboard_check(vk_right) size +=10

show_debug_message("STRENGTH: " + string(str));
show_debug_message("SIZE: " + string(size));