discord_social_init();

discord_social_client_set_application_id(
    1585485081886334999
);

// Cria a atividade
_activity = new DiscordActivity();

_activity.type = DiscordActivityTypes.Playing;
_activity.name = "Super Vitor World";
_activity.details = "Coletando bolachas..";
_activity.state = "Vitor tem " + string(global.bolachas) + " bolachas!";

// Configura o timer
var _timestamps = new DiscordActivityTimestamps();

// GameMaker datetime -> Unix timestamp (segundos)
_timestamps.start = floor(date_current_datetime() * 86400) - 2209161600;

_activity.timestamps = _timestamps;

// Configura as imagens
var _assets = new DiscordActivityAssets();

_assets.large_image = "logo";
_assets.large_text = "Super Vitor World";

_activity.assets = _assets;

// Guarda a quantidade inicial
ultimo_bolachas = global.bolachas;

// Primeira atualização
discord_social_client_update_rich_presence(
    _activity,
    function(_result) {
        show_debug_message("Rich Presence inicializada!");
    }
);