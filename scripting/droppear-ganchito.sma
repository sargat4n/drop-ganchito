#include <amxmodx>
#include <cstrike>
#include <engine>
#include <fakemeta>

#define PLUGIN_NAME "Droppear Ganchito"
#define PLUGIN_VERSION "0.1.1"
#define PLUGIN_AUTHOR "Sargatan (https://steamcommunity.com/id/sargatan)"

#define KNIFE_MODEL "models/p_knife_1.mdl"
#define KNIFE_VIEW_MODEL "models/v_knife_1.mdl"
#define KNIFE_CLASSNAME "droppear_ganchito"
#define KNIFE_LIFETIME 15.0
#define TASK_REMOVE_BASE 45100
#define PICKUP_SOUND "items/gunpickup2.wav"

new bool:g_hasSpecialKnife[33];
new g_cvarDebug;
new g_cvarDropPitch;
new g_cvarDropRoll;

public plugin_precache()
{
    precache_model(KNIFE_MODEL);
    if (file_exists(KNIFE_VIEW_MODEL))
    {
        precache_model(KNIFE_VIEW_MODEL);
    }
    precache_sound(PICKUP_SOUND);
}

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);

    g_cvarDebug = register_cvar("ganchito_debug", "0");
    g_cvarDropPitch = register_cvar("ganchito_drop_pitch", "0.0");
    g_cvarDropRoll = register_cvar("ganchito_drop_roll", "80.0");

    register_event("CurWeapon", "on_curweapon", "be", "1=1");
    register_event("DeathMsg", "on_death", "a");
    register_event("ResetHUD", "on_resethud", "be");

    register_touch(KNIFE_CLASSNAME, "player", "on_knife_touch");

    register_clcmd("say /ganchito", "cmd_ganchito");
    register_clcmd("ganchito", "cmd_ganchito");

    register_logevent("on_round_start", 2, "1=Round_Start");
}

public on_round_start()
{
    remove_all_ganchitos();
}

public cmd_ganchito(id)
{
    if (!is_user_connected(id))
    {
        return PLUGIN_HANDLED;
    }

    if (get_pcvar_num(g_cvarDebug) == 0)
    {
        client_print(id, print_chat, "[Ganchito] El comando /ganchito solo está habilitado en modo debug.");
        return PLUGIN_HANDLED;
    }

    if (cs_get_user_team(id) != CS_TEAM_T)
    {
        client_print(id, print_chat, "[Ganchito] Solo los terroristas pueden usar este comando.");
        return PLUGIN_HANDLED;
    }

    g_hasSpecialKnife[id] = true;

    if (is_user_alive(id))
    {
        new weapon = get_user_weapon(id);
        if (weapon == CSW_KNIFE)
        {
            set_pev(id, pev_weaponmodel2, KNIFE_MODEL);
            if (file_exists(KNIFE_VIEW_MODEL))
            {
                set_pev(id, pev_viewmodel2, KNIFE_VIEW_MODEL);
            }
        }
    }

    client_print(id, print_chat, "[Ganchito] Ganchito otorgado.");

    return PLUGIN_HANDLED;
}

public on_resethud(id)
{
    g_hasSpecialKnife[id] = false;
}

public client_disconnect(id)
{
    g_hasSpecialKnife[id] = false;
}

public on_curweapon(id)
{
    if (!is_user_alive(id))
    {
        return;
    }

    if (cs_get_user_team(id) != CS_TEAM_T)
    {
        return;
    }

    new weapon = read_data(2);
    if (weapon != CSW_KNIFE)
    {
        return;
    }

    if (g_hasSpecialKnife[id])
    {
        set_pev(id, pev_weaponmodel2, KNIFE_MODEL);
        if (file_exists(KNIFE_VIEW_MODEL))
        {
            set_pev(id, pev_viewmodel2, KNIFE_VIEW_MODEL);
        }
        return;
    }

    new model[64];
    pev(id, pev_weaponmodel2, model, charsmax(model));
    if (equal(model, KNIFE_MODEL))
    {
        g_hasSpecialKnife[id] = true;
    }
}

public on_death()
{
    new victim = read_data(2);

    if (!is_user_connected(victim))
    {
        return;
    }

    if (cs_get_user_team(victim) != CS_TEAM_T)
    {
        return;
    }

    if (!g_hasSpecialKnife[victim])
    {
        return;
    }

    g_hasSpecialKnife[victim] = false;
    drop_special_knife(victim);
}

stock drop_special_knife(id)
{
    new ent = create_entity("info_target");
    if (!ent)
    {
        return;
    }

    entity_set_string(ent, EV_SZ_classname, KNIFE_CLASSNAME);
    entity_set_model(ent, KNIFE_MODEL);
    entity_set_int(ent, EV_INT_solid, SOLID_TRIGGER);
    entity_set_int(ent, EV_INT_movetype, MOVETYPE_NONE);
    entity_set_float(ent, EV_FL_framerate, 1.0);
    entity_set_float(ent, EV_FL_gravity, 0.0);
    entity_set_int(ent, EV_INT_effects, 0);

    new Float:origin[3];
    entity_get_vector(id, EV_VEC_origin, origin);
    origin[2] += 16.0;

    new Float:end[3];
    end[0] = origin[0];
    end[1] = origin[1];
    end[2] = origin[2] - 8192.0;

    new trace = 0;
    engfunc(EngFunc_TraceLine, origin, end, IGNORE_MONSTERS, id, trace);

    new Float:ground[3];
    get_tr2(trace, TR_vecEndPos, ground);
    ground[2] += 1.5;

    entity_set_origin(ent, ground);

    entity_set_size(ent, Float:{-4.0, -4.0, -4.0}, Float:{4.0, 4.0, 4.0});

    new Float:angles[3];
    angles[0] = get_pcvar_float(g_cvarDropPitch);
    angles[1] = random_float(0.0, 360.0);
    angles[2] = get_pcvar_float(g_cvarDropRoll);
    entity_set_vector(ent, EV_VEC_angles, angles);
    entity_set_vector(ent, EV_VEC_v_angle, angles);

    if (get_pcvar_num(g_cvarDebug))
    {
        client_print(id, print_chat, "[Ganchito] Drop ent=%d at %.1f %.1f %.1f", ent, ground[0], ground[1], ground[2]);
    }

    set_task(KNIFE_LIFETIME, "remove_dropped_knife", TASK_REMOVE_BASE + ent);
}

public on_knife_touch(ent, id)
{
    if (!is_valid_ent(ent))
    {
        return;
    }

    new classname[32];
    entity_get_string(ent, EV_SZ_classname, classname, charsmax(classname));
    if (!equal(classname, KNIFE_CLASSNAME))
    {
        return;
    }

    if (!is_user_alive(id))
    {
        return;
    }

    if (cs_get_user_team(id) != CS_TEAM_T)
    {
        return;
    }

    g_hasSpecialKnife[id] = true;

    if (get_pcvar_num(g_cvarDebug))
    {
        new name[32];
        get_user_name(id, name, charsmax(name));
        client_print(id, print_chat, "[Ganchito] Touch ent=%d by %s", ent, name);
    }

    emit_sound(id, CHAN_ITEM, PICKUP_SOUND, 1.0, ATTN_NORM, 0, PITCH_NORM);

    new weapon = get_user_weapon(id);
    if (weapon == CSW_KNIFE)
    {
        set_pev(id, pev_weaponmodel2, KNIFE_MODEL);
        if (file_exists(KNIFE_VIEW_MODEL))
        {
            set_pev(id, pev_viewmodel2, KNIFE_VIEW_MODEL);
        }
    }

    remove_task(TASK_REMOVE_BASE + ent);
    remove_entity(ent);
}

public remove_dropped_knife(taskid)
{
    new ent = taskid - TASK_REMOVE_BASE;
    if (!is_valid_ent(ent))
    {
        return;
    }

    new classname[32];
    entity_get_string(ent, EV_SZ_classname, classname, charsmax(classname));
    if (!equal(classname, KNIFE_CLASSNAME))
    {
        return;
    }

    remove_entity(ent);
}

stock remove_all_ganchitos()
{
    new ent = -1;
    while ((ent = find_ent_by_class(ent, KNIFE_CLASSNAME)) != 0)
    {
        remove_task(TASK_REMOVE_BASE + ent);
        if (is_valid_ent(ent))
        {
            remove_entity(ent);
        }
    }
}
