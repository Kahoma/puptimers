--[[
* PupTimers - effects on the automaton (buffs and debuffs).
*
* The game gives no list of a pet's status effects, so they are followed the way the game announces
* them: an action packet (0x028) or battle message (0x029) that says "the automaton gains / is hit by
* <effect>" or "<effect> wears off". The effect id travels in the packet. Nothing is sent or changed.
*
* Like pt_core.lua this module knows nothing about Ashita: it takes packet bytes and times and
* returns plain tables, so the test suite can drive it directly.
*
* Limits, by the nature of the data: an effect that was already on the automaton before PupTimers
* started (or before a zone) is unknown until it is applied again, and a "wears off" message that
* never arrives leaves its icon up until the automaton leaves (an effect with a known usual duration
* also ends after three times that duration, as a backstop).
--]]

local data = require('pt_data');
local core = require('pt_core');

local petfx = {};

----------------------------------------------------------------------------------------------------
-- Status effect names (from the server's status effect list; ids as the game sends them)
----------------------------------------------------------------------------------------------------

local NAMES = {
    [2]="Sleep", [3]="Poison", [4]="Paralysis", [5]="Blind", [6]="Silence", [7]="Petrification",
    [8]="Disease", [9]="Curse", [10]="Stun", [11]="Bind", [12]="Weight", [13]="Slow",
    [15]="Doom", [16]="Amnesia", [18]="Gradual Petrification", [19]="Sleep II", [20]="Curse II",
    [21]="Addle", [22]="Intimidate", [23]="Kaustra", [28]="Terror", [29]="Mute", [30]="Bane",
    [31]="Plague", [32]="Flee", [33]="Haste", [34]="Blaze Spikes", [35]="Ice Spikes",
    [36]="Blink", [37]="Stoneskin", [38]="Shock Spikes", [39]="Aquaveil", [40]="Protect",
    [41]="Shell", [42]="Regen", [43]="Refresh", [44]="Mighty Strikes", [45]="Boost",
    [46]="Hundred Fists", [47]="Manafont", [48]="Chainspell", [49]="Perfect Dodge",
    [50]="Invincible", [51]="Blood Weapon", [52]="Soul Voice", [53]="Eagle Eye Shot",
    [54]="Meikyo Shisui", [55]="Astral Flow", [56]="Berserk", [57]="Defender", [58]="Aggressor",
    [59]="Focus", [60]="Dodge", [61]="Counterstance", [62]="Sentinel", [63]="Souleater",
    [64]="Last Resort", [65]="Sneak Attack", [66]="Copy Image", [67]="Third Eye", [68]="Warcry",
    [69]="Invisible", [70]="Deodorize", [71]="Sneak", [72]="Sharpshot", [73]="Barrage",
    [74]="Holy Circle", [75]="Arcane Circle", [76]="Hide", [77]="Camouflage", [78]="Divine Seal",
    [79]="Elemental Seal", [80]="STR Boost", [81]="DEX Boost", [82]="VIT Boost",
    [83]="AGI Boost", [84]="INT Boost", [85]="MND Boost", [86]="CHR Boost", [87]="Trick Attack",
    [88]="Max HP Boost", [89]="Max MP Boost", [90]="Accuracy Boost", [91]="Attack Boost",
    [92]="Evasion Boost", [93]="Defense Boost", [94]="Enfire", [95]="Enblizzard", [96]="Enaero",
    [97]="Enstone", [98]="Enthunder", [99]="Enwater", [100]="Barfire", [101]="Barblizzard",
    [102]="Baraero", [103]="Barstone", [104]="Barthunder", [105]="Barwater", [106]="Barsleep",
    [107]="Barpoison", [108]="Barparalyze", [109]="Barblind", [110]="Barsilence",
    [111]="Barpetrify", [112]="Barvirus", [113]="Reraise", [114]="Cover", [115]="Unlimited Shot",
    [116]="Phalanx", [117]="Warding Circle", [118]="Ancient Circle", [119]="STR Boost",
    [120]="DEX Boost", [121]="VIT Boost", [122]="AGI Boost", [123]="INT Boost",
    [124]="MND Boost", [125]="CHR Boost", [126]="Spirit Surge", [127]="Costume", [128]="Burn",
    [129]="Frost", [130]="Choke", [131]="Rasp", [132]="Shock", [133]="Drown", [134]="Dia",
    [135]="Bio", [136]="STR Down", [137]="DEX Down", [138]="VIT Down", [139]="AGI Down",
    [140]="INT Down", [141]="MND Down", [142]="CHR Down", [144]="Max HP Down",
    [145]="Max MP Down", [146]="Accuracy Down", [147]="Attack Down", [148]="Evasion Down",
    [149]="Defense Down", [150]="Physical Shield", [151]="Arrow Shield", [152]="Magic Shield",
    [153]="Damage Spikes", [154]="Shining Ruby", [155]="Medicine", [156]="Flash",
    [158]="Provoke", [161]="Sprint", [163]="Azure Lore", [164]="Chain Affinity",
    [165]="Burst Affinity", [166]="Overdrive", [167]="Magic Def Down", [168]="Inhibit TP",
    [169]="Potency", [170]="Regain", [171]="Pax", [172]="Intension", [173]="Dread Spikes",
    [174]="Magic Acc Down", [175]="Magic Atk Down", [176]="Quickening", [178]="Firestorm",
    [179]="Hailstorm", [180]="Windstorm", [181]="Sandstorm", [182]="Thunderstorm",
    [183]="Rainstorm", [184]="Aurorastorm", [185]="Voidstorm", [186]="Helix",
    [188]="Sublimation Complete", [189]="Max TP Down", [190]="Magic Atk Boost",
    [191]="Magic Def Boost", [192]="Requiem", [193]="Lullaby", [194]="Elegy", [195]="Paeon",
    [196]="Ballad", [197]="Minne", [198]="Minuet", [199]="Madrigal", [200]="Prelude",
    [201]="Mambo", [202]="Aubade", [203]="Pastoral", [204]="Hum", [205]="Fantasia",
    [206]="Operetta", [207]="Capriccio", [208]="Serenade", [209]="Round", [210]="Gavotte",
    [211]="Fugue", [212]="Rhapsody", [213]="Aria", [214]="March", [215]="Etude", [216]="Carol",
    [217]="Threnody", [218]="Hymnus", [219]="Mazurka", [220]="Sirvente", [221]="Dirge",
    [222]="Scherzo", [223]="Nocturne", [233]="Auto-regen", [234]="Auto-refresh",
    [270]="Aftermath Lv1", [271]="Aftermath Lv2", [272]="Aftermath Lv3", [273]="Aftermath",
    [274]="Enlight", [275]="Auspice", [277]="Enfire II", [278]="Enblizzard II",
    [279]="Enaero II", [280]="Enstone II", [281]="Enthunder II", [282]="Enwater II",
    [283]="Perfect Defense", [286]="Baramnesia", [288]="Endark", [289]="Enmity Boost",
    [290]="Subtle Blow Plus", [291]="Enmity Down", [293]="Negate Petrify", [294]="Negate Terror",
    [295]="Negate Amnesia", [296]="Negate Doom", [297]="Negate Poison",
    [298]="Critical Hit Evasion Down",
};
local BAD = {
    [2]=true, [3]=true, [4]=true, [5]=true, [6]=true, [7]=true, [8]=true, [9]=true, [10]=true,
    [11]=true, [12]=true, [13]=true, [15]=true, [16]=true, [18]=true, [19]=true, [20]=true,
    [21]=true, [22]=true, [23]=true, [28]=true, [29]=true, [30]=true, [31]=true, [128]=true,
    [129]=true, [130]=true, [131]=true, [132]=true, [133]=true, [134]=true, [135]=true,
    [136]=true, [137]=true, [138]=true, [139]=true, [140]=true, [141]=true, [142]=true,
    [144]=true, [145]=true, [146]=true, [147]=true, [148]=true, [149]=true, [156]=true,
    [167]=true, [168]=true, [174]=true, [175]=true, [189]=true, [192]=true,
    [193]=true, [194]=true, [217]=true, [223]=true, [291]=true, [298]=true,
};

local MAX_EFFECTS = 16;

----------------------------------------------------------------------------------------------------
-- Looks: colour and glyph per effect. Anything not listed is steel (buff) or red (debuff) with its
-- initials.  Glyphs: shield, shield2 (shield with a gem), chev (up), down, plus, drop.
----------------------------------------------------------------------------------------------------

local C = {
    gold   = { 0.85, 0.68, 0.27, 1.0 },
    violet = { 0.58, 0.43, 0.86, 1.0 },
    amber  = { 0.94, 0.78, 0.24, 1.0 },
    green  = { 0.35, 0.78, 0.43, 1.0 },
    blue   = { 0.31, 0.67, 0.90, 1.0 },
    brown  = { 0.74, 0.55, 0.25, 1.0 },
    red    = { 0.86, 0.31, 0.27, 1.0 },
    steel  = { 0.52, 0.60, 0.72, 1.0 },
};

local function el(key)
    return data.elements[data.element_index[key]].color;
end

local LOOK = {
    [33] = { C.amber, 'chev' },   [40] = { C.gold, 'shield' },    [41] = { C.violet, 'shield2' },
    [42] = { C.green, 'plus' },   [43] = { C.blue, 'drop' },      [37] = { C.brown, 'shield' },
    [36] = { el('ice'), 'shield2' }, [39] = { el('water'), 'shield' }, [116] = { C.gold, 'shield2' },
    [150] = { C.steel, 'shield' }, [151] = { C.steel, 'shield' }, [152] = { C.violet, 'shield' },
    [56] = { C.red, 'chev' },     [57] = { C.steel, 'shield' },   [58] = { C.amber, 'chev' },
    [90] = { C.amber, 'chev' },   [91] = { C.amber, 'chev' },     [92] = { C.green, 'chev' },
    [93] = { C.gold, 'chev' },    [190] = { el('thunder'), 'chev' }, [191] = { C.violet, 'chev' },
    [13] = { C.red, 'down' },     [12] = { C.red, 'down' },       [3] = { C.green, 'drop' },
    [94] = { el('fire') },  [95] = { el('ice') },  [96] = { el('wind') },  [97] = { el('earth') },
    [98] = { el('thunder') }, [99] = { el('water') }, [274] = { el('light') }, [288] = { el('dark') },
    [277] = { el('fire') }, [278] = { el('ice') }, [279] = { el('wind') }, [280] = { el('earth') },
    [281] = { el('thunder') }, [282] = { el('water') },
    [100] = { el('fire'), 'shield' }, [101] = { el('ice'), 'shield' }, [102] = { el('wind'), 'shield' },
    [103] = { el('earth'), 'shield' }, [104] = { el('thunder'), 'shield' }, [105] = { el('water'), 'shield' },
    [34] = { el('fire') }, [35] = { el('ice') }, [38] = { el('thunder') },
    [128] = { el('fire') }, [129] = { el('ice') }, [130] = { el('wind') }, [131] = { el('earth') },
    [132] = { el('thunder') }, [133] = { el('water') }, [134] = { el('light') }, [135] = { el('dark') },
};
for id = 136, 142 do LOOK[id] = { C.red, 'down' }; end
for id = 144, 149 do LOOK[id] = { C.red, 'down' }; end
for id = 80, 86 do LOOK[id] = { C.steel, 'chev' }; end
for id = 119, 125 do LOOK[id] = { C.steel, 'chev' }; end
LOOK[88], LOOK[89] = { C.green, 'chev' }, { C.blue, 'chev' };

-- Estimated duration in seconds of the usual spells (the base time: gear and the caster's skill change
-- it, so it is only shown when the player asks for estimates).
local EST = {
    [33] = 180, [40] = 1800, [41] = 1800, [42] = 75, [43] = 150, [37] = 300, [36] = 300, [116] = 180, [39] = 600,
    [94] = 180, [95] = 180, [96] = 180, [97] = 180, [98] = 180, [99] = 180, [274] = 180, [288] = 180,
    [277] = 180, [278] = 180, [279] = 180, [280] = 180, [281] = 180, [282] = 180,
    [100] = 480, [101] = 480, [102] = 480, [103] = 480, [104] = 480, [105] = 480,
    [34] = 180, [35] = 180, [38] = 180,
};

----------------------------------------------------------------------------------------------------
-- Names and looks
----------------------------------------------------------------------------------------------------

function petfx.known(id)
    return NAMES[id] ~= nil;
end

function petfx.name(id)
    return NAMES[id] or ('Effect ' .. tostring(id));
end

function petfx.is_bad(id)
    return BAD[id] == true;
end

-- Colour and glyph (nil = draw the initials) of an effect.
function petfx.look(id)
    local l = LOOK[id];
    if (l ~= nil) then
        return l[1], l[2];
    end
    return BAD[id] and C.red or C.steel, nil;
end

-- Two letters to put on an icon with no glyph: Enfire -> EN, Max HP Boost -> MH, Poison -> PO.
function petfx.initials(id)
    local n = NAMES[id] or '?';
    local a, b = n:match('^(%S+)%s+(%S+)');
    if (a ~= nil) then
        return (a:sub(1, 1) .. b:sub(1, 1)):upper();
    end
    return n:sub(1, 2):upper();
end

function petfx.estimate(id)
    return EST[id];
end

----------------------------------------------------------------------------------------------------
-- Packets
----------------------------------------------------------------------------------------------------

-- Battle message ids that say an effect was gained / lost (param = effect id) or that the pet died.
-- (The ids XIUI uses on HorizonXI plus the others the server's message list gives a status id as the
-- parameter; 206 is the usual "wears off", 204 the one a number of debuffs use.)
local ON = {
    [127] = true, [186] = true, [203] = true, [205] = true, [230] = true, [236] = true, [237] = true,
    [242] = true, [243] = true, [266] = true, [267] = true, [268] = true, [271] = true, [277] = true,
    [278] = true, [319] = true, [320] = true, [374] = true, [375] = true,
};
local OFF = {
    [83] = true, [159] = true, [204] = true, [206] = true, [321] = true, [341] = true, [343] = true, [378] = true,
};
local DEAD = { [6] = true, [20] = true, [113] = true, [406] = true, [605] = true, [646] = true };
-- The additional effect of a hit ("additional effect: Poison") has its own message ids.
local ON_ADD, OFF_ADD = { [160] = true, [164] = true }, { [168] = true };
for k in pairs(ON) do ON_ADD[k] = true; end
for k in pairs(OFF) do OFF_ADD[k] = true; end
petfx.ON, petfx.OFF, petfx.DEAD = ON, OFF, DEAD;

local read_bits = core.read_bits;
local MAX_TARGETS = 24;

--[[
* Reads an action packet (incoming 0x028) for what it did to the automaton.
* Fills out with { on = {effect ids}, n_on, off = {effect ids}, n_off, dead = bool } and returns it,
* or returns nil when the automaton is not among the targets (the usual case: most packets are for
* somebody else, and that is decided after a handful of reads).
--]]
function petfx.parse_action(bytes, pet_id, out)
    if (type(bytes) ~= 'string' or pet_id == nil or pet_id == 0) then
        return nil;
    end
    local total = #bytes * 8;
    local targets = read_bits(bytes, 72, 6);
    if (targets == nil or targets == 0) then
        return nil;
    end
    if (targets > MAX_TARGETS) then
        targets = MAX_TARGETS;
    end
    local pos = 150;                        -- first target id
    local found = false;
    for _ = 1, targets do
        if (pos + 36 > total) then
            break;
        end
        local id = read_bits(bytes, pos, 32);
        local count = read_bits(bytes, pos + 32, 4);
        pos = pos + 36;
        if (id == nil or count == nil) then
            break;
        end
        local mine = (id == pet_id);
        for _ = 1, count do   -- (a target with no results simply has nothing to skip)
            if (pos + 86 > total) then
                return found and out or nil;
            end
            if (mine) then
                local param = read_bits(bytes, pos + 27, 17);
                local message = read_bits(bytes, pos + 44, 10);
                if (not found) then
                    found = true;
                    out.n_on, out.n_off, out.dead = 0, 0, false;
                end
                if (ON[message] and param ~= nil and param > 0 and param < 1000) then
                    out.n_on = out.n_on + 1;
                    out.on[out.n_on] = param;
                elseif (OFF[message] and param ~= nil and param > 0 and param < 1000) then
                    out.n_off = out.n_off + 1;
                    out.off[out.n_off] = param;
                elseif (DEAD[message]) then
                    out.dead = true;
                end
            end
            -- 85 bits, then a flag for an additional effect (37 more bits) and one for spikes (34 more)
            pos = pos + 85;
            if (read_bits(bytes, pos, 1) == 1) then
                if (mine) then
                    local param = read_bits(bytes, pos + 11, 17);
                    local message = read_bits(bytes, pos + 28, 10);
                    if (ON_ADD[message] and param ~= nil and param > 0 and param < 1000) then
                        out.n_on = out.n_on + 1;
                        out.on[out.n_on] = param;
                    elseif (OFF_ADD[message] and param ~= nil and param > 0 and param < 1000) then
                        out.n_off = out.n_off + 1;
                        out.off[out.n_off] = param;
                    end
                end
                pos = pos + 38;
            else
                pos = pos + 1;
            end
            if (read_bits(bytes, pos, 1) == 1) then
                pos = pos + 35;
            else
                pos = pos + 1;
            end
        end
    end
    return found and out or nil;
end

function petfx.new_events()
    return { on = {}, n_on = 0, off = {}, n_off = 0, dead = false };
end

local function u32(b, off)
    local x, y, z, w = b:byte(off + 1, off + 4);
    if (w == nil) then
        return nil;
    end
    return x + y * 256 + z * 65536 + w * 16777216;
end

--[[
* Reads a battle message packet (incoming 0x029): "<target> gains / loses <effect>".
* Fills out like parse_action and returns it, or returns nil when it does not concern the automaton.
--]]
function petfx.parse_message(bytes, pet_id, out)
    if (type(bytes) ~= 'string' or #bytes < 0x1A or pet_id == nil or pet_id == 0) then
        return nil;
    end
    local sender, target, param = u32(bytes, 4), u32(bytes, 8), u32(bytes, 12);
    local lo, hi = bytes:byte(0x19, 0x1A);
    if (lo == nil or hi == nil or target == nil) then
        return nil;
    end
    local message = lo + (hi % 128) * 256;
    if (target ~= pet_id and not (message == 206 and sender == pet_id)) then
        return nil;
    end
    out.n_on, out.n_off, out.dead = 0, 0, false;
    if (DEAD[message] and target == pet_id) then
        out.dead = true;
    elseif (param ~= nil and param > 0 and param < 1000) then
        if (ON[message] and target == pet_id) then
            out.n_on = 1;
            out.on[1] = param;
        elseif (OFF[message]) then
            out.n_off = 1;
            out.off[1] = param;
        end
    end
    return out;
end

----------------------------------------------------------------------------------------------------
-- What is up
----------------------------------------------------------------------------------------------------

-- { by_id = { [effect id] = { id =, since = } }, n = count, seq = counter that grows with every change }
function petfx.new()
    return { by_id = {}, n = 0, seq = 0 };
end

function petfx.clear(fx)
    if (fx.n > 0) then
        fx.by_id = {};
        fx.n = 0;
        fx.seq = fx.seq + 1;
    end
end

function petfx.add(fx, id, now)
    if (NAMES[id] == nil) then
        return;   -- not an effect worth showing (or not one the list knows)
    end
    local e = fx.by_id[id];
    if (e == nil) then
        if (fx.n >= MAX_EFFECTS) then
            return;
        end
        fx.by_id[id] = { id = id, since = now };
        fx.n = fx.n + 1;
    else
        e.since = now;
    end
    fx.seq = fx.seq + 1;
end

function petfx.remove(fx, id)
    if (fx.by_id[id] ~= nil) then
        fx.by_id[id] = nil;
        fx.n = fx.n - 1;
        fx.seq = fx.seq + 1;
    end
end

-- Applies what a packet said (events from parse_action / parse_message).
function petfx.apply(fx, ev, now)
    if (ev.dead) then
        petfx.clear(fx);
        return;
    end
    for i = 1, ev.n_on do
        petfx.add(fx, ev.on[i], now);
    end
    for i = 1, ev.n_off do
        petfx.remove(fx, ev.off[i]);
    end
end

-- buffs first, then debuffs; each oldest first
local function by_order(a, b)
    local ba, bb = BAD[a.id] == true, BAD[b.id] == true;
    if (ba ~= bb) then
        return bb;
    end
    if (a.since ~= b.since) then
        return a.since < b.since;
    end
    return a.id < b.id;
end

--[[
* The effects to show, oldest first, buffs before debuffs.
*   opts: { debuffs = bool, estimates = bool, max = n, format = 'mss' | 'sec' }
* Each item: { id, name, bad, color, glyph, init, right, rshort, since }. 'right' (a time text) is only
* set for an estimate that has not run out yet.
--]]
function petfx.items(fx, opts, now)
    local list = {};
    local by_id = fx.by_id;
    for id, e in pairs(by_id) do
        local est = EST[id];
        if (est ~= nil and (now - e.since) > est * 3) then
            petfx.remove(fx, id);   -- long past any plausible end: the wear-off message was missed
        else
            local bad = BAD[id] == true;
            if (opts.debuffs or not bad) then
                list[#list + 1] = e;
            end
        end
    end
    table.sort(list, by_order);
    local items = {};
    local max = opts.max or MAX_EFFECTS;
    for i = 1, math.min(#list, max) do
        local e = list[i];
        local color, glyph = petfx.look(e.id);
        local it = {
            id = e.id, name = NAMES[e.id], bad = BAD[e.id] == true, color = color, glyph = glyph,
            init = petfx.initials(e.id), since = e.since,
        };
        local est = EST[e.id];
        if (opts.estimates and est ~= nil) then
            it.est = true;   -- has an estimate (the row keeps room for its time even after it has run out)
            local left = e.since + est - now;
            if (left > 0) then
                it.right = '~' .. core.format_time(left, opts.format);
                it.rshort = '~' .. core.format_short(left);
            end
        end
        items[i] = it;
    end
    return items;
end

-- A few effects for the preview (Protect, Shell, Haste, Regen and a Slow), oldest first.
function petfx.sample(opts, now)
    local fx = petfx.new();
    for i, id in ipairs({ 40, 41, 33, 42, 13 }) do
        petfx.add(fx, id, now - 20 + i);
    end
    return petfx.items(fx, opts, now);
end

return petfx;
