-- Prefer an Indonesian subtitle track.
--
-- ani-cli-rs hands every provider subtitle track to mpv as an external
-- `--sub-file` and then pins `--slang` to the track the provider marks as
-- default (usually English). The provider filenames still carry the language
-- (`ind-27.vtt` for Indonesian), so re-select on `file-loaded` and fall back
-- to whatever mpv already picked when no Indonesian track exists.

local function basename(path)
    return (path:gsub("\\", "/"):match("([^/]+)$") or path)
end

local function track_name(track)
    if track.title and track.title ~= "" then
        return track.title
    end
    local filename = track["external-filename"]
    return filename and basename(filename) or ""
end

local function is_indonesian(name)
    local normalized = name:lower()
    if normalized:find("indonesian", 1, true) or normalized:find("bahasa", 1, true) then
        return true
    end
    return normalized:match("^ind[%-%._]") ~= nil
        or normalized:match("[%-%._]ind[%-%._]") ~= nil
        or normalized:match("[%-%._]ind$") ~= nil
end

local function is_dubtitle(name)
    return name:lower():find("dubtitle", 1, true) ~= nil
end

local function prefer_indonesian()
    local primary, dubtitle
    for _, track in ipairs(mp.get_property_native("track-list") or {}) do
        if track.type == "sub" then
            local name = track_name(track)
            if is_indonesian(name) then
                if is_dubtitle(name) then
                    dubtitle = dubtitle or track.id
                else
                    primary = primary or track.id
                end
            end
        end
    end

    local selected = primary or dubtitle
    if selected then
        mp.set_property("sid", tostring(selected))
        mp.msg.info("selected Indonesian subtitle track " .. tostring(selected))
    end
end


mp.register_event("file-loaded", prefer_indonesian)
