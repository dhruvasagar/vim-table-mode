source t/config/options.vim
source t/utils.vim

let s:test_file = 't/fixtures/tableize.txt'
function! s:setup()
  call utils#TestSetup(s:test_file)
endfunction
call testify#setup(function('s:setup'))
call testify#teardown(function('utils#TestTeardown'))

function! s:TestTabelize()
  :3,4call tablemode#TableizeRange('')
  call testify#assert#assert(tablemode#table#IsRow(3))
  call testify#assert#equals(tablemode#spreadsheet#RowCount(3), 2)
  call testify#assert#equals(tablemode#spreadsheet#ColumnCount(3), 3)
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Tableize should tableize with default delimiter correctly', function('s:TestTabelize'))

function! s:TestTableizeQuotes()
  let rows = [
        \ ["123'456.7, 9'876'543.21", ["123'456.7", "9'876'543.21"]],
        \ ['12"34, 56"78', ['12"34', '56"78']],
        \ ['"one,two,three", four', ['"one,two,three"', 'four']],
        \ ['one, """two"",three"', ['one', '"""two"",three"']],
        \ ["'one,two', 'three,four'", ["'one,two'", "'three,four'"]],
        \ ['"__COMMA__", two', ['"__COMMA__"', 'two']],
        \ ]
  try
    for [input, cells] in rows
      call setline(3, input)
      :3Tableize
      let actual = map(split(getline(3), '|'), 'trim(v:val)')
      call testify#assert#equals(string(actual), string(cells))
    endfor
  finally
    call utils#TestUndo(s:test_file)
  endtry
endfunction
call testify#it('Tableize protects commas only within quoted fields', function('s:TestTableizeQuotes'))

function! s:TestTabelizeCustomDelimiter()
  :3,4call tablemode#TableizeRange('/;')
  call testify#assert#assert(tablemode#table#IsRow(3))
  call testify#assert#equals(tablemode#spreadsheet#RowCount(3), 2)
  call testify#assert#equals(tablemode#spreadsheet#ColumnCount(3), 2)
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Tableize should tableize with custom delimiter correctly', function('s:TestTabelizeCustomDelimiter'))
