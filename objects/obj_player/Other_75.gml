var _type = async_load[? "event_type"];
var _pad  = async_load[? "pad_index"];

if (_type == "gamepad lost" && gamepad_slot == _pad) {
    gamepad_slot = undefined;
}