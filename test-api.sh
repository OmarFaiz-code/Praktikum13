#!/bin/bash
# Pengujian otomatis (setara 15 pengujian Postman pada modul). Server harus berjalan.
B=${BASE:-http://localhost:3000/api}
t(){ echo "--- $1"; }
c(){ curl -s -o /tmp/out.txt -w "%{http_code}" "$@"; }
show(){ echo "HTTP $1 -> $(head -c 300 /tmp/out.txt)"; }
echo "hello" > /tmp/a.txt; echo "x" > /tmp/bad.exe; head -c 6000000 /dev/zero > /tmp/big.txt
t "1 register Budi"; s=$(c -X POST $B/auth/register -H 'Content-Type: application/json' -d '{"name":"Budi Santoso","email":"budi@example.com","password":"password123"}'); show $s
c -X POST $B/auth/register -H 'Content-Type: application/json' -d '{"name":"Andi","email":"andi@example.com","password":"password123"}' >/dev/null
t "2 register duplikat"; s=$(c -X POST $B/auth/register -H 'Content-Type: application/json' -d '{"name":"Budi","email":"budi@example.com","password":"password123"}'); show $s
t "3a login salah"; s=$(c -X POST $B/auth/login -H 'Content-Type: application/json' -d '{"email":"budi@example.com","password":"salahsalah"}'); show $s
t "3b login benar"; s=$(c -X POST $B/auth/login -H 'Content-Type: application/json' -d '{"email":"budi@example.com","password":"password123"}'); show $s
TB=$(sed 's/.*"access_token":"\([^"]*\)".*/\1/' /tmp/out.txt)
c -X POST $B/auth/login -H 'Content-Type: application/json' -d '{"email":"andi@example.com","password":"password123"}' >/dev/null
TA=$(sed 's/.*"access_token":"\([^"]*\)".*/\1/' /tmp/out.txt)
t "4 me"; s=$(c $B/auth/me -H "Authorization: Bearer $TB"); show $s
t "5 post tanpa token"; s=$(c -X POST $B/posts -F title=x -F content=y); show $s
t "6 post + file"; s=$(c -X POST $B/posts -H "Authorization: Bearer $TB" -F "title=Belajar NestJS" -F "content=Isi artikel" -F "file=@/tmp/a.txt"); show $s
t "7 list & detail"; s=$(c $B/posts); show $s; s=$(c $B/posts/1); show $s
t "8 file"; s=$(c $B/posts/1/file); show $s
t "9 404"; s=$(c $B/posts/9999); show $s
t "10 ubah + file (POST _method=PATCH)"; s=$(c -X POST $B/posts/1 -H "Authorization: Bearer $TB" -F _method=PATCH -F "title=Judul Baru" -F "file=@/tmp/a.txt"); show $s
t "11 remove_file=1"; s=$(c -X POST $B/posts/1 -H "Authorization: Bearer $TB" -F _method=PATCH -F remove_file=1); show $s
t "12a Andi ubah"; s=$(c -X POST $B/posts/1 -H "Authorization: Bearer $TA" -F _method=PATCH -F title=hack); show $s
t "12b Andi hapus"; s=$(c -X DELETE $B/posts/1 -H "Authorization: Bearer $TA"); show $s
t "13a judul kosong"; s=$(c -X POST $B/posts -H "Authorization: Bearer $TB" -F "title=" -F "content=y"); show $s
t "13b tipe file salah"; s=$(c -X POST $B/posts -H "Authorization: Bearer $TB" -F "title=a" -F "content=y" -F "file=@/tmp/bad.exe"); show $s
t "13c file >5MB"; s=$(c -X POST $B/posts -H "Authorization: Bearer $TB" -F "title=a" -F "content=y" -F "file=@/tmp/big.txt"); show $s
t "14 Budi hapus"; s=$(c -X DELETE $B/posts/1 -H "Authorization: Bearer $TB"); show $s
t "15 logout lalu me"; s=$(c -X POST $B/auth/logout -H "Authorization: Bearer $TB"); show $s; s=$(c $B/auth/me -H "Authorization: Bearer $TB"); show $s
t "CORS"; curl -s -D - -o /dev/null -X OPTIONS $B/posts -H "Origin: http://localhost:5173" -H "Access-Control-Request-Method: POST" | grep -i access-control
