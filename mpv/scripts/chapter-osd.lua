local function show_chapter()
    local index = mp.get_property_number('chapter')
    if not index or index < 0 then return end

    local title = mp.get_property('chapter-list/' .. index .. '/title')
    mp.osd_message(title or ('Chapter ' .. (index + 1)), 3)
end

mp.observe_property('chapter', 'number', show_chapter)
mp.add_key_binding('F9', 'show-chapter', show_chapter)
