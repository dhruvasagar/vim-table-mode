source t/config/options.vim

function! s:TestTablemodeEnable()
  silent call tablemode#Enable()
  call testify#assert#assert(b:table_mode_active)
endfunction
call testify#it('tablemode#Enable should work', function('s:TestTablemodeEnable'))

function! s:TestTablemodeDisable()
  silent call tablemode#Disable()
  call testify#assert#assert(!b:table_mode_active)
endfunction
call testify#it('tablemode#Disable should work', function('s:TestTablemodeDisable'))

function! s:TestTablemodeToggle()
  if exists('b:table_mode_active')
    call testify#assert#assert(!b:table_mode_active)
  endif
  silent call tablemode#Toggle()
  call testify#assert#assert(b:table_mode_active)
  silent call tablemode#Toggle()
  call testify#assert#assert(!b:table_mode_active)
endfunction
call testify#it('tablemode#Toggle should work', function('s:TestTablemodeToggle'))

function! s:TestTablemodeMappingsAreBufferLocal()
  new
  try
    silent call tablemode#Disable()
    silent call tablemode#Enable()
    call testify#assert#assert(get(maparg(g:table_mode_delete_row_map, 'n', 0, 1), 'buffer', 0))
    call testify#assert#assert(get(maparg(g:table_mode_cell_text_object_i_map, 'o', 0, 1), 'buffer', 0))
    call testify#assert#assert(get(maparg(g:table_mode_cell_text_object_i_map, 'x', 0, 1), 'buffer', 0))
    silent call tablemode#Disable()
    call testify#assert#assert(empty(maparg(g:table_mode_delete_row_map, 'n')))
    call testify#assert#assert(empty(maparg(g:table_mode_cell_text_object_i_map, 'o')))
    call testify#assert#assert(empty(maparg(g:table_mode_cell_text_object_i_map, 'x')))
  finally
    bwipeout!
  endtry
endfunction
call testify#it('Table Mode mappings should be added and removed per buffer', function('s:TestTablemodeMappingsAreBufferLocal'))

function! s:TestTablemodeDisableKeepsUserMapping()
  " A user mapping to a table mode <Plug> mapping replaces the default one, so
  " disabling table mode must not try to unmap it (E31) and must still remove
  " the other table mode mappings.
  new
  execute 'nmap' g:table_mode_realign_map '<Plug>(table-mode-realign)'
  try
    silent call tablemode#Disable()
    silent call tablemode#Enable()
    silent call tablemode#Disable()
    call testify#assert#equals(maparg(g:table_mode_realign_map, 'n'), '<Plug>(table-mode-realign)')
    call testify#assert#assert(empty(maparg(g:table_mode_delete_row_map, 'n')))
  finally
    execute 'nunmap' g:table_mode_realign_map
    bwipeout!
  endtry
endfunction
call testify#it('tablemode#Disable should keep a user defined mapping', function('s:TestTablemodeDisableKeepsUserMapping'))
