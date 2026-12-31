source t/config/options.vim
source t/utils.vim

let s:test_file = 't/fixtures/sort.txt'
function! s:setup()
  call utils#TestSetup(s:test_file)
endfunction
call testify#setup(function('s:setup'))

function! s:teardown()
  " Sort moves the cursor with a count, reset v:count for the next tests
  normal! 0
  call utils#TestTeardown()
endfunction
call testify#teardown(function('s:teardown'))

function! s:TestSortFromInsideACell()
  call cursor(5, 12)
  TableSort
  call testify#assert#equals(tablemode#spreadsheet#cell#GetColumn(2, 4), ['Bern', 'Lima', 'Oslo', 'Rome'])

  call cursor(4, 13)
  TableSort!
  call testify#assert#equals(tablemode#spreadsheet#cell#GetColumn(2, 4), ['Rome', 'Oslo', 'Lima', 'Bern'])
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Sort should use the whole cell wherever the cursor is in it', function('s:TestSortFromInsideACell'))

function! s:TestSortNumbersFromTheLastDigit()
  call cursor(6, 18)
  call tablemode#spreadsheet#Sort('', 'n')
  call testify#assert#equals(tablemode#spreadsheet#cell#GetColumn(3, 4), ['4', '19', '27', '31'])
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Sort should use the whole number wherever the cursor is in it', function('s:TestSortNumbersFromTheLastDigit'))

function! s:TestSortRange()
  call cursor(7, 12)
  4,6TableSort
  call testify#assert#equals(tablemode#spreadsheet#cell#GetColumn(2, 4), ['Bern', 'Oslo', 'Rome', 'Lima'])
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Sort should sort only the given range by the column under the cursor', function('s:TestSortRange'))

function! s:TestSortUnalignedTable()
  call setline(4, '|Ann|Rome|31|')
  call cursor(5, 12)
  TableSort
  call testify#assert#equals(tablemode#spreadsheet#cell#GetColumn(1, 4), ['Cid', 'Dan', 'Bob', 'Ann'])
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Sort should find the column in a table that is not aligned', function('s:TestSortUnalignedTable'))

function! s:TestSortFromTheHeader()
  let header = getline(2, 3)
  call cursor(2, 12)
  TableSort
  call testify#assert#equals(getline(2, 3), header)
  call testify#assert#equals(tablemode#spreadsheet#cell#GetColumn(2, 4), ['Bern', 'Lima', 'Oslo', 'Rome'])

  call cursor(2, 18)
  call tablemode#spreadsheet#Sort(1, 'n')
  call testify#assert#equals(getline(2, 3), header)
  call testify#assert#equals(tablemode#spreadsheet#cell#GetColumn(3, 4), ['31', '27', '19', '4'])
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Sort should keep the header in place when the cursor is on it', function('s:TestSortFromTheHeader'))

function! s:TestSortHeaderWithoutRows()
  4,7delete _
  let lines = getline(1, '$')
  call cursor(2, 12)
  TableSort
  call testify#assert#equals(getline(1, '$'), lines)
  call utils#TestUndo(s:test_file)
endfunction
call testify#it('Sort should not change a table that has only a header', function('s:TestSortHeaderWithoutRows'))
