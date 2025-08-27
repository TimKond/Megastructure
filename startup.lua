local repo = "TimKond/Megastructure"
local branch = "main"
local main_file = "main.lua"


local function download_folder(owner, repo, path)
    local api_url = string.format(
        "https://api.github.com/repos/%s/%s/contents/%s?ref=%s",
        owner, repo, path, branch
    )

    local response = http.get(api_url)
    if not response then
        print("Failed to fetch " .. api_url)
        return
    end

    local json = textutils.unserializeJSON(response.readAll())
    response.close()

    for _, item in ipairs(json) do
        if item.type == "file" then
            local raw_url = item.download_url
            local f_response = http.get(raw_url)
            if f_response then
                -- create directories if needed
                local dir = fs.getDir(item.path)
                if dir ~= "" and not fs.exists(dir) then
                    fs.makeDir(dir)
                end

                fs.delete(item.path)
                local f = fs.open(item.path, "w")
                f.write(f_response.readAll())
                f.close()
                f_response.close()
                print("Downloaded: " .. item.path)
            else
                print("Failed to download file: " .. item.path)
            end
        elseif item.type == "dir" then
            -- recursively download subfolders
            download_folder(owner, repo, item.path)
        end
    end
end

-- split repo into owner/repo
local owner, repo_name = repo:match("([^/]+)/([^/]+)")
if not owner or not repo_name then
    error("Invalid repo format. Use 'owner/repo'")
end

print("Downloading repository " .. repo .. "...")
download_folder(owner, repo_name, "")

print("All files downloaded. Running " .. main_file .. "...")
shell.run(main_file)
