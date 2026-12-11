#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <clientprefs>

#define SPECMODE_FIRSTPERSON    4
#define SPECMODE_3RDPERSON      5

#define UPDATE_INTERVAL 1.0
#define PLUGIN_VERSION  "1.0.0"

ConVar g_cvEnabled;
ConVar g_cvAllowed;
ConVar g_cvAdminOnly;
ConVar g_cvHideAdmins;

Cookie g_hCookie;

int g_iPref[MAXPLAYERS + 1];        // saved choice: -1 none (use default), 0 off, 1 on
bool g_bHintShown[MAXPLAYERS + 1];  // a non-empty hint was sent last tick
bool g_bKeyHint;                    // the game has the KeyHintText message (right-side box)

public Plugin myinfo =
{
	name = "Spectator List",
	author = "GoD-Tony, Ayrton09",
	description = "View who is spectating you in CS:S",
	version = PLUGIN_VERSION,
	url = "https://github.com/Ayrton09/spectator-list"
};

public void OnPluginStart()
{
	CreateConVar("sm_speclist_version", PLUGIN_VERSION, "Spectator List Version", FCVAR_SPONLY|FCVAR_REPLICATED|FCVAR_NOTIFY|FCVAR_DONTRECORD);
	g_cvEnabled = CreateConVar("sm_speclist_enabled", "1", "Enables the spectator list for all players by default.", _, true, 0.0, true, 1.0);
	g_cvAllowed = CreateConVar("sm_speclist_allowed", "1", "Allows players to enable spectator list manually when disabled by default.", _, true, 0.0, true, 1.0);
	g_cvAdminOnly = CreateConVar("sm_speclist_adminonly", "0", "Only admins can use the features of this plugin.", _, true, 0.0, true, 1.0);
	g_cvHideAdmins = CreateConVar("sm_speclist_hideadmins", "0", "Hide admins from the spectator list of non-admin players (admins still see each other).", _, true, 0.0, true, 1.0);

	LoadTranslations("speclist.phrases");

	// Games without KeyHintText fall back to the bottom-center hint box.
	g_bKeyHint = GetUserMessageId("KeyHintText") != INVALID_MESSAGE_ID;

	RegConsoleCmd("sm_speclist", Command_SpecList, "Toggles the spectator list.");

	g_hCookie = new Cookie("speclist_show", "Spectator list on (1) or off (0)", CookieAccess_Private);
	SetCookieMenuItem(CookieMenu_SpecList, 0, "Spectator List");

	AutoExecConfig(true, "plugin.speclist");

	// One timer for the whole plugin, alive across map changes.
	CreateTimer(UPDATE_INTERVAL, Timer_UpdateHudHint, _, TIMER_REPEAT);

	// Late load: pick up players already on the server.
	for (int i = 1; i <= MaxClients; i++)
	{
		OnClientConnected(i);

		if (!IsClientInGame(i))
			continue;

		OnClientPutInServer(i);
		if (AreClientCookiesCached(i))
			OnClientCookiesCached(i);
	}
}

public void OnClientPutInServer(int client)
{
	g_bHintShown[client] = false;
}

public void OnClientConnected(int client)
{
	g_iPref[client] = -1;
}

public void OnClientCookiesCached(int client)
{
	if (IsFakeClient(client))
		return;

	char value[4];
	g_hCookie.Get(client, value, sizeof(value));

	if (value[0] == '0')
		g_iPref[client] = 0;
	else if (value[0] == '1')
		g_iPref[client] = 1;
	else if (g_iPref[client] != -1)
		g_hCookie.Set(client, g_iPref[client] == 1 ? "1" : "0"); // toggled before cookies loaded
}

public void OnClientDisconnect(int client)
{
	g_iPref[client] = -1;
	g_bHintShown[client] = false;
}

// Whether the list is on for this player: their saved choice, or the
// server default (sm_speclist_enabled) if they never toggled it.
bool IsShowing(int client)
{
	if (!g_cvEnabled.BoolValue && !g_cvAllowed.BoolValue)
		return false;

	if (g_iPref[client] == -1)
		return g_cvEnabled.BoolValue;

	return g_iPref[client] == 1;
}

// Flips the player's choice and saves it. Returns false if they may not turn it on.
bool TogglePref(int client)
{
	if (IsShowing(client))
	{
		SetPref(client, false);
		ClearHint(client);
		return true;
	}

	if (!g_cvEnabled.BoolValue && !g_cvAllowed.BoolValue)
		return false;

	SetPref(client, true);
	return true;
}

void SetPref(int client, bool show)
{
	g_iPref[client] = show ? 1 : 0;

	if (AreClientCookiesCached(client))
		g_hCookie.Set(client, show ? "1" : "0");
}

bool CanUse(int client)
{
	if (!g_cvAdminOnly.BoolValue)
		return true;

	return CheckCommandAccess(client, "sm_speclist_admin", ADMFLAG_GENERIC, true);
}

bool IsHiddenAdmin(int client)
{
	return CheckCommandAccess(client, "sm_speclist_hidden", ADMFLAG_GENERIC, true);
}

public Action Command_SpecList(int client, int args)
{
	if (client <= 0 || !IsClientInGame(client))
	{
		ReplyToCommand(client, "[SM] %t", "In-game only");
		return Plugin_Handled;
	}

	if (!CanUse(client))
	{
		ReplyToCommand(client, "[SM] %t", "No access");
		return Plugin_Handled;
	}

	if (!TogglePref(client))
		ReplyToCommand(client, "[SM] %t", "Disabled on server");
	else
		ReplyToCommand(client, "[SM] %t", IsShowing(client) ? "List enabled" : "List disabled");

	return Plugin_Handled;
}

// Entry in the !settings menu.
public void CookieMenu_SpecList(int client, CookieMenuAction action, any info, char[] buffer, int maxlen)
{
	if (action == CookieMenuAction_DisplayOption)
	{
		Format(buffer, maxlen, "%T: %T", "Menu item", client, IsShowing(client) ? "On" : "Off", client);
		return;
	}

	if (action != CookieMenuAction_SelectOption)
		return;

	if (!CanUse(client))
		PrintToChat(client, "[SM] %t", "No access");
	else if (!TogglePref(client))
		PrintToChat(client, "[SM] %t", "Disabled on server");

	ShowCookieMenu(client);
}

public Action Timer_UpdateHudHint(Handle timer)
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientInGame(client) || IsFakeClient(client))
			continue;

		if (!IsShowing(client) || !CanUse(client))
		{
			ClearHint(client);
			continue;
		}

		UpdateClientHint(client);
	}

	return Plugin_Continue;
}

void UpdateClientHint(int client)
{
	char text[254];
	char name[MAX_NAME_LENGTH];
	int target;

	if (IsPlayerAlive(client))
	{
		// Who is watching this player?
		target = client;
	}
	else
	{
		// Dead or spectator: who else is watching the same player?
		int mode = GetEntProp(client, Prop_Send, "m_iObserverMode");
		if (mode != SPECMODE_FIRSTPERSON && mode != SPECMODE_3RDPERSON)
		{
			ClearHint(client);
			return;
		}

		target = GetEntPropEnt(client, Prop_Send, "m_hObserverTarget");
		if (!IsValidPlayer(target))
		{
			ClearHint(client);
			return;
		}
	}

	// Admins are hidden only from viewers who are not admins themselves.
	bool hideAdmins = g_cvHideAdmins.BoolValue && !IsHiddenAdmin(client);

	int count = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (i == target || !IsClientInGame(i) || !IsClientObserver(i))
			continue;

		// SourceTV / Replay are always observing someone: don't list them.
		if (IsClientSourceTV(i) || IsClientReplay(i))
			continue;

		if (hideAdmins && IsHiddenAdmin(i))
			continue;

		int mode = GetEntProp(i, Prop_Send, "m_iObserverMode");
		if (mode != SPECMODE_FIRSTPERSON && mode != SPECMODE_3RDPERSON)
			continue;

		if (GetEntPropEnt(i, Prop_Send, "m_hObserverTarget") != target)
			continue;

		if (count == 0)
		{
			GetClientName(target, name, sizeof(name));
			FormatEx(text, sizeof(text), "%T\n", "Spectating", client, name);
		}

		// Stop when the next name no longer fits whole (the user message caps
		// at 255 bytes), instead of cutting a name mid UTF-8 character.
		GetClientName(i, name, sizeof(name));
		if (strlen(text) + strlen(name) + 1 >= sizeof(text))
			break;

		StrCat(text, sizeof(text), name);
		StrCat(text, sizeof(text), "\n");
		count++;
	}

	if (count == 0)
	{
		ClearHint(client);
		return;
	}

	SendKeyHint(client, text);
	g_bHintShown[client] = true;
}

// Sends one empty hint to wipe our text, then stays quiet so other
// plugins' key hints are not erased every second.
void ClearHint(int client)
{
	if (!g_bHintShown[client])
		return;

	g_bHintShown[client] = false;

	// The bottom-center hint fades out on its own; an empty one could
	// show a blank box in some games, so only clear the right-side box.
	if (g_bKeyHint)
		SendKeyHint(client, "");
}

void SendKeyHint(int client, const char[] text)
{
	if (!g_bKeyHint)
	{
		PrintHintText(client, "%s", text);
		return;
	}

	Handle msg = StartMessageOne("KeyHintText", client);
	if (msg == null)
		return;

	if (GetUserMessageType() == UM_Protobuf)
	{
		PbAddString(msg, "hints", text);
	}
	else
	{
		BfWriteByte(msg, 1);
		BfWriteString(msg, text);
	}

	EndMessage();
}

bool IsValidPlayer(int client)
{
	return client > 0 && client <= MaxClients && IsClientInGame(client);
}
