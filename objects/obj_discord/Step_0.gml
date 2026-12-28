discord_social_run_callbacks();

// Atualiza somente quando a quantidade de bolachas mudar
if (global.bolachas != ultimo_bolachas) {

    _activity.state = "Vitor tem "
        + string(global.bolachas)
        + " bolachas!";

    discord_social_client_update_rich_presence(
        _activity,
        function(_result) {
            show_debug_message("Rich Presence atualizada!");
        }
    );

    ultimo_bolachas = global.bolachas;
}