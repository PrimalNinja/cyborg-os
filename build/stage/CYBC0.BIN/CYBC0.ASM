; the window data (; @window ... ; @endwindow in #asm): in the file at its place in the window, by highLayout
			MACRO ntc_windata
; (the hypervisor's page from #5300 - #4000 the disc buffers, #5000 the font: Install copies
; these into each bank from there, FileCall 99 put them there at the start)
            ds #5300 - $		; Hyp.cls 1837
; page zero (#0000-#0080)
fn_hyp_info_hi_p0:		; Hyp.cls 1839
            db #C3		; Hyp.cls 1840
            dw fn_hyp_info_sb_bwb                           ; #0000: warm boot - the BIOS's WBOOT (the task [1841]
            db 0, 0                             ; ends); (#0001) - 3: the BIOS jump table [1842]
            db #C3		; Hyp.cls 1843
            dw fn_hyp_info_sb_start                         ; #0005: BDOS (#0006: the top of the TPA) [1844]
            ds #38 - 8		; Hyp.cls 1845
            db #C3		; Hyp.cls 1846
            dw fn_hyp_info_sb_int                           ; #0038: the interrupt [1847]
            ds #44 - #3B		; Hyp.cls 1848
            db #ED, #49                         ; #0044: out (c), c [1849]
            db #C3		; Hyp.cls 1850
            dw fn_hyp_info_sb_land                          ; #0046: this bank switched in [1851]
            ds #51 - #49                                                                                               ; <--- NEW [1852]
            dw 13680                   ; #0051: CyborgOS's version - the build's date, (year - 2000) * 512 + <--- NEW [1853]
            db 7                    ; #0053: month * 32 + day, and its number that day (VER reads them: <--- NEW [1854]
            ds #5C - #54                        ; CybSys.VersionDate / VersionNum; src/bas/Version.cls, the builder's) <--- CHANGED [1855]
            db 0, "           "                 ; #005C: the default FCB [1856]
            ds #80 - #68		; Hyp.cls 1857
            db 0                                ; #0080: no command tail [1858]
fn_hyp_info_hi_p0e:		; Hyp.cls 1859
; the stubs: assembled here, run at STUB in the bank (DISP: their labels are the bank's
; addresses). The BDOS: what needs nothing of the hypervisor is answered here, with no
; switch - the console out (2, 9: collected at OBUF; the hypervisor gets them, IX = how many, at
; the next far call or interrupt, or when 128 wait), the keys (1, 6, 10, 11: from KEY, where
; the hypervisor leaves the slot's next key), the IOBYTE (7, 8), the disc's parameters (27, 31)
; and the calls with nothing to do (3, 4, 5, 28, 29, 30, 37 - 30 with #C0 on at DE is CyborgOS's
; UniDOS call), CP/M 3's 49 for the console's size (MODE); the rest is a far call. Then the
; BIOS (its jump table: (#0001) - 3) and the start-up (the default FCBs)
fn_hyp_info_sb_img:		; Hyp.cls 1868
            DISP 61184		; Hyp.cls 1869
fn_hyp_info_sb_start:		; Hyp.cls 1870
            di                                  ; BDOS: C = function, DE = argument [1871]
            ld a, c		; Hyp.cls 1872
            cp 2		; Hyp.cls 1873
            jp z, fn_hyp_info_sb_put		; Hyp.cls 1874
            cp 6		; Hyp.cls 1875
            jr z, fn_hyp_info_sb_f6		; Hyp.cls 1876
            cp 11		; Hyp.cls 1877
            jr z, fn_hyp_info_sb_stat		; Hyp.cls 1878
            cp 1		; Hyp.cls 1879
            jr z, fn_hyp_info_sb_f1		; Hyp.cls 1880
            cp 9		; Hyp.cls 1881
            jp z, fn_hyp_info_sb_str		; Hyp.cls 1882
            cp 10		; Hyp.cls 1883
            jp z, fn_hyp_info_sb_line		; Hyp.cls 1884
            cp 3		; Hyp.cls 1885
            jr z, fn_hyp_info_sb_rdr		; Hyp.cls 1886
            cp 7		; Hyp.cls 1887
            jr z, fn_hyp_info_sb_iob		; Hyp.cls 1888
            cp 8		; Hyp.cls 1889
            jr z, fn_hyp_info_sb_siob		; Hyp.cls 1890
            cp 27		; Hyp.cls 1891
            jr z, fn_hyp_info_sb_alv		; Hyp.cls 1892
            cp 31		; Hyp.cls 1893
            jr z, fn_hyp_info_sb_dpb		; Hyp.cls 1894
            cp 4		; Hyp.cls 1895
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 1896
            cp 5		; Hyp.cls 1897
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 1898
            cp 28		; Hyp.cls 1899
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 1900
            cp 29		; Hyp.cls 1901
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 1902
            cp 30		; Hyp.cls 1903
            jr z, fn_hyp_info_sb_f30		; Hyp.cls 1904
            cp 37		; Hyp.cls 1905
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 1906
            cp 49		; Hyp.cls 1907
            jp z, fn_hyp_info_sb_scb		; Hyp.cls 1908
            jp fn_hyp_info_sb_call		; Hyp.cls 1909
fn_hyp_info_sb_f30:                                         ; 30: nothing - unless #C0 on at DE: CyborgOS's [1910]
            ld a, (de)                          ; UniDOS call (CD, DIR: the hypervisor's) [1911]
            cp #C0		; Hyp.cls 1912
            jp nc, fn_hyp_info_sb_call		; Hyp.cls 1913
fn_hyp_info_sb_zero:		; Hyp.cls 1914
            xor a                               ; 4, 5 (the printer: not yet), 28, 29, 30, 37 [1915]
fn_hyp_info_sb_ret:		; Hyp.cls 1916
            ld l, a		; Hyp.cls 1917
            ld h, 0		; Hyp.cls 1918
            ei		; Hyp.cls 1919
            ret		; Hyp.cls 1920
fn_hyp_info_sb_rdr:		; Hyp.cls 1921
            ld a, #1A                           ; 3: the reader - the end of a file [1922]
            jr fn_hyp_info_sb_ret		; Hyp.cls 1923
fn_hyp_info_sb_iob:		; Hyp.cls 1924
            ld a, (#0003)                       ; 7: the IOBYTE [1925]
            jr fn_hyp_info_sb_ret		; Hyp.cls 1926
fn_hyp_info_sb_siob:		; Hyp.cls 1927
            ld a, e                             ; 8 [1928]
            ld (#0003), a		; Hyp.cls 1929
            jr fn_hyp_info_sb_zero		; Hyp.cls 1930
fn_hyp_info_sb_alv:		; Hyp.cls 1931
            ld hl, fn_hyp_info_sb_alvec                     ; 27: the allocation vector (a CPC data disc's) [1932]
            ei		; Hyp.cls 1933
            ret		; Hyp.cls 1934
fn_hyp_info_sb_dpb:		; Hyp.cls 1935
            ld hl, fn_hyp_info_sb_dpbv                      ; 31: the disc parameter block [1936]
            ei		; Hyp.cls 1937
            ret		; Hyp.cls 1938
fn_hyp_info_sb_f6:		; Hyp.cls 1939
            ld a, e		; Hyp.cls 1940
            cp #FF		; Hyp.cls 1941
            jr z, fn_hyp_info_sb_get		; Hyp.cls 1942
            cp #FE		; Hyp.cls 1943
            jr c, fn_hyp_info_sb_put		; Hyp.cls 1944
fn_hyp_info_sb_stat:		; Hyp.cls 1945
            ld a, (63105)                       ; 6 / #FE, 11: is a key waiting (#FF / 0) [1946]
            or a		; Hyp.cls 1947
            jr z, fn_hyp_info_sb_ret		; Hyp.cls 1948
            ld a, #FF		; Hyp.cls 1949
            jr fn_hyp_info_sb_ret		; Hyp.cls 1950
fn_hyp_info_sb_get:		; Hyp.cls 1951
            ld hl, 63105                        ; 6 / #FF: the key or 0 (no wait) [1952]
            ld a, (hl)		; Hyp.cls 1953
            ld (hl), 0		; Hyp.cls 1954
            jr fn_hyp_info_sb_ret		; Hyp.cls 1955
fn_hyp_info_sb_f1:		; Hyp.cls 1956
            call fn_hyp_info_sb_key                         ; 1: a key (waited for), echoed [1957]
            push af		; Hyp.cls 1958
            ld e, a		; Hyp.cls 1959
            call fn_hyp_info_sb_putc		; Hyp.cls 1960
            pop af		; Hyp.cls 1961
            jr fn_hyp_info_sb_ret		; Hyp.cls 1962
fn_hyp_info_sb_put:		; Hyp.cls 1963
            call fn_hyp_info_sb_putc                        ; 2: E out [1964]
            ei		; Hyp.cls 1965
            ret		; Hyp.cls 1966
fn_hyp_info_sb_str:		; Hyp.cls 1967
            ld h, d                             ; 9: the string at DE, to "$" [1968]
            ld l, e		; Hyp.cls 1969
fn_hyp_info_sb_st_lp:		; Hyp.cls 1970
            ld a, (hl)		; Hyp.cls 1971
            cp '$'		; Hyp.cls 1972
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 1973
            push hl		; Hyp.cls 1974
            ld e, a		; Hyp.cls 1975
            call fn_hyp_info_sb_putc		; Hyp.cls 1976
            pop hl		; Hyp.cls 1977
            inc hl		; Hyp.cls 1978
            jr fn_hyp_info_sb_st_lp		; Hyp.cls 1979
; sb_putc - E collected at OBUF (the hypervisor shown them when 128 wait). Interrupts off
fn_hyp_info_sb_putc:		; Hyp.cls 1981
            ld hl, 62976 + 128                 ; the count [1982]
            ld a, (hl)		; Hyp.cls 1983
            inc (hl)		; Hyp.cls 1984
            ld l, a		; Hyp.cls 1985
            ld h, 62976 / 256		; Hyp.cls 1986
            ld (hl), e		; Hyp.cls 1987
            cp 127		; Hyp.cls 1988
            ret c		; Hyp.cls 1989
            push bc		; Hyp.cls 1990
            push de		; Hyp.cls 1991
            ld c, #80                           ; full: function #80, only the characters [1992]
            call fn_hyp_info_sb_call		; Hyp.cls 1993
            di		; Hyp.cls 1994
            pop de		; Hyp.cls 1995
            pop bc		; Hyp.cls 1996
            ret		; Hyp.cls 1997
; sb_key - A = the next key, waited for: none at KEY - a far call (#81) that has the hypervisor
; run the others until a key comes (or the clock moves on), then look again
fn_hyp_info_sb_key:		; Hyp.cls 2000
            ld hl, 63105		; Hyp.cls 2001
            ld a, (hl)		; Hyp.cls 2002
            or a		; Hyp.cls 2003
            jr z, fn_hyp_info_sb_k_wait		; Hyp.cls 2004
            ld (hl), 0		; Hyp.cls 2005
            ret		; Hyp.cls 2006
fn_hyp_info_sb_k_wait:		; Hyp.cls 2007
            push bc		; Hyp.cls 2008
            push de		; Hyp.cls 2009
            ld c, #81		; Hyp.cls 2010
            call fn_hyp_info_sb_call		; Hyp.cls 2011
            di		; Hyp.cls 2012
            pop de		; Hyp.cls 2013
            pop bc		; Hyp.cls 2014
            jr fn_hyp_info_sb_key		; Hyp.cls 2015
; 10: a line typed into the buffer at DE (its size, then how many came, then them): BS / DEL
; rub out, Control + U / X the whole line, Control + C at its start ends the program, CR / LF
; end it (CR echoed)
fn_hyp_info_sb_line:		; Hyp.cls 2019
            ld (fn_hyp_info_sb_lbuf), de		; Hyp.cls 2020
            xor a		; Hyp.cls 2021
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 2022
fn_hyp_info_sb_l_lp:		; Hyp.cls 2023
            call fn_hyp_info_sb_key		; Hyp.cls 2024
            cp 13		; Hyp.cls 2025
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 2026
            cp 10		; Hyp.cls 2027
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 2028
            cp 8		; Hyp.cls 2029
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 2030
            cp 127		; Hyp.cls 2031
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 2032
            cp 21		; Hyp.cls 2033
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 2034
            cp 24		; Hyp.cls 2035
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 2036
            cp 3		; Hyp.cls 2037
            jr nz, fn_hyp_info_sb_l_ch		; Hyp.cls 2038
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2039
            or a		; Hyp.cls 2040
            jr nz, fn_hyp_info_sb_l_lp		; Hyp.cls 2041
            ld c, 0                             ; Control + C: the program ends [2042]
            jp fn_hyp_info_sb_call		; Hyp.cls 2043
fn_hyp_info_sb_l_ch:		; Hyp.cls 2044
            cp 32		; Hyp.cls 2045
            jr c, fn_hyp_info_sb_l_lp		; Hyp.cls 2046
            ld b, a		; Hyp.cls 2047
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 2048
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2049
            cp (hl)		; Hyp.cls 2050
            jr nc, fn_hyp_info_sb_l_lp                      ; full [2051]
            inc a		; Hyp.cls 2052
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 2053
            ld e, a		; Hyp.cls 2054
            ld d, 0		; Hyp.cls 2055
            inc hl		; Hyp.cls 2056
            add hl, de		; Hyp.cls 2057
            ld (hl), b		; Hyp.cls 2058
            ld e, b		; Hyp.cls 2059
            call fn_hyp_info_sb_putc		; Hyp.cls 2060
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 2061
fn_hyp_info_sb_l_kill:		; Hyp.cls 2062
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2063
            or a		; Hyp.cls 2064
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 2065
            call fn_hyp_info_sb_l_rub		; Hyp.cls 2066
            jr fn_hyp_info_sb_l_kill		; Hyp.cls 2067
fn_hyp_info_sb_l_bs:		; Hyp.cls 2068
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2069
            or a		; Hyp.cls 2070
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 2071
            call fn_hyp_info_sb_l_rub		; Hyp.cls 2072
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 2073
fn_hyp_info_sb_l_rub:		; Hyp.cls 2074
            dec a		; Hyp.cls 2075
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 2076
            ld e, 8		; Hyp.cls 2077
            call fn_hyp_info_sb_putc		; Hyp.cls 2078
            ld e, ' '		; Hyp.cls 2079
            call fn_hyp_info_sb_putc		; Hyp.cls 2080
            ld e, 8		; Hyp.cls 2081
            jp fn_hyp_info_sb_putc		; Hyp.cls 2082
fn_hyp_info_sb_l_end:		; Hyp.cls 2083
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 2084
            inc hl		; Hyp.cls 2085
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2086
            ld (hl), a		; Hyp.cls 2087
            ld e, 13		; Hyp.cls 2088
            call fn_hyp_info_sb_putc		; Hyp.cls 2089
            jp fn_hyp_info_sb_zero		; Hyp.cls 2090
fn_hyp_info_sb_lbuf:    dw 0		; Hyp.cls 2091
fn_hyp_info_sb_lcnt:    db 0		; Hyp.cls 2092
fn_hyp_info_sb_call:		; Hyp.cls 2093
            push ix                             ; a far call: IX, IY and the alternate [2094]
            push iy                             ; registers kept over it (ex af, af') [2095]
            db #08		; Hyp.cls 2096
            exx		; Hyp.cls 2097
            push af		; Hyp.cls 2098
            push bc		; Hyp.cls 2099
            push de		; Hyp.cls 2100
            push hl		; Hyp.cls 2101
            exx		; Hyp.cls 2102
            db #08		; Hyp.cls 2103
            ld a, (62976 + 128)		; Hyp.cls 2104
            ld ixl, a		; Hyp.cls 2105
            ld ixh, 0		; Hyp.cls 2106
            ld a, c		; Hyp.cls 2107
            ld hl, fn_hyp_info_sb_far		; Hyp.cls 2108
            push hl		; Hyp.cls 2109
            ld (#FFFE), sp		; Hyp.cls 2110
            ld bc, #7FC0		; Hyp.cls 2111
            scf                                 ; carry: a far call [2112]
            jp #0044		; Hyp.cls 2113
fn_hyp_info_sb_far:		; Hyp.cls 2114
            db #08                              ; the answer in A and HL; the program's [2115]
            exx                                 ; other registers back [2116]
            pop hl		; Hyp.cls 2117
            pop de		; Hyp.cls 2118
            pop bc		; Hyp.cls 2119
            pop af		; Hyp.cls 2120
            exx		; Hyp.cls 2121
            db #08		; Hyp.cls 2122
            pop iy		; Hyp.cls 2123
            pop ix		; Hyp.cls 2124
            ei		; Hyp.cls 2125
            ret		; Hyp.cls 2126
fn_hyp_info_sb_int:		; Hyp.cls 2127
            push af                             ; an interrupt: everything kept [2128]
            push bc		; Hyp.cls 2129
            push de		; Hyp.cls 2130
            push hl		; Hyp.cls 2131
            db #08                              ; ex af, af' [2132]
            exx		; Hyp.cls 2133
            push af		; Hyp.cls 2134
            push bc		; Hyp.cls 2135
            push de		; Hyp.cls 2136
            push hl		; Hyp.cls 2137
            push ix		; Hyp.cls 2138
            push iy		; Hyp.cls 2139
            ld a, (62976 + 128)		; Hyp.cls 2140
            ld ixl, a		; Hyp.cls 2141
            ld ixh, 0		; Hyp.cls 2142
            ld hl, fn_hyp_info_sb_rest		; Hyp.cls 2143
            push hl		; Hyp.cls 2144
            ld (#FFFE), sp		; Hyp.cls 2145
            ld bc, #7FC0		; Hyp.cls 2146
            or a                                ; no carry: an interrupt [2147]
            jp #0044		; Hyp.cls 2148
fn_hyp_info_sb_rest:		; Hyp.cls 2149
            pop iy		; Hyp.cls 2150
            pop ix		; Hyp.cls 2151
            pop hl		; Hyp.cls 2152
            pop de		; Hyp.cls 2153
            pop bc		; Hyp.cls 2154
            pop af		; Hyp.cls 2155
            exx		; Hyp.cls 2156
            db #08                              ; ex af, af' [2157]
            pop hl		; Hyp.cls 2158
            pop de		; Hyp.cls 2159
            pop bc		; Hyp.cls 2160
            pop af		; Hyp.cls 2161
            ei		; Hyp.cls 2162
            ret		; Hyp.cls 2163
fn_hyp_info_sb_land:		; Hyp.cls 2164
            ld sp, (#FFFE)                      ; this bank's SP [2165]
            push af		; Hyp.cls 2166
            ld a, e                             ; E = 1: the hypervisor has the characters [2167]
            or a		; Hyp.cls 2168
            jr z, fn_hyp_info_sb_lkeep		; Hyp.cls 2169
            xor a		; Hyp.cls 2170
            ld (62976 + 128), a		; Hyp.cls 2171
fn_hyp_info_sb_lkeep:		; Hyp.cls 2172
            pop af		; Hyp.cls 2173
            ret		; Hyp.cls 2174
fn_hyp_info_sb_scb:		; Hyp.cls 2175
            ld h, d                             ; 49 (CP/M 3's system control block): the [2176]
            ld l, e                             ; console's width - 1 (#1A), its page length [2177]
            inc hl                              ; (#1C) - MODE's; other bytes 0, sets kept [2178]
            ld a, (hl)                          ; nowhere [2179]
            or a		; Hyp.cls 2180
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 2181
            ld a, (de)		; Hyp.cls 2182
            cp #1C		; Hyp.cls 2183
            ld hl, 63112		; Hyp.cls 2184
            jr z, fn_hyp_info_sb_scb_a		; Hyp.cls 2185
            cp #1A		; Hyp.cls 2186
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 2187
            ld a, (63111)		; Hyp.cls 2188
            dec a		; Hyp.cls 2189
            jp fn_hyp_info_sb_ret		; Hyp.cls 2190
fn_hyp_info_sb_scb_a:		; Hyp.cls 2191
            ld a, (hl)		; Hyp.cls 2192
            jp fn_hyp_info_sb_ret		; Hyp.cls 2193
; the BIOS: CP/M 2.2's 17 entries. The console ones as the BDOS's; the printer and punch take
; nothing yet; the disc ones (sectors) can't be had here: SELDSK gives 0 (no such drive),
; READ / WRITE 1 (an error)
fn_hyp_info_sb_bios:		; Hyp.cls 2197
            jp fn_hyp_info_sb_bboot                         ; BOOT [2198]
fn_hyp_info_sb_bwb:		; Hyp.cls 2199
            jp fn_hyp_info_sb_bboot                         ; WBOOT: (#0001) [2200]
            jp fn_hyp_info_sb_bconst                        ; CONST [2201]
            jp fn_hyp_info_sb_bconin                        ; CONIN [2202]
            jp fn_hyp_info_sb_bconout                       ; CONOUT [2203]
            jp fn_hyp_info_sb_bnone                         ; LIST [2204]
            jp fn_hyp_info_sb_bnone                         ; PUNCH [2205]
            jp fn_hyp_info_sb_brdr                          ; READER [2206]
            jp fn_hyp_info_sb_bnone                         ; HOME [2207]
            jp fn_hyp_info_sb_bseld                         ; SELDSK [2208]
            jp fn_hyp_info_sb_bnone                         ; SETTRK [2209]
            jp fn_hyp_info_sb_bnone                         ; SETSEC [2210]
            jp fn_hyp_info_sb_bdma                          ; SETDMA [2211]
            jp fn_hyp_info_sb_bfail                         ; READ [2212]
            jp fn_hyp_info_sb_bfail                         ; WRITE [2213]
            jp fn_hyp_info_sb_blstst                        ; LISTST [2214]
            jp fn_hyp_info_sb_bsectr                        ; SECTRAN [2215]
fn_hyp_info_sb_bboot:		; Hyp.cls 2216
            ld c, 0                             ; the task ends [2217]
            jp fn_hyp_info_sb_start		; Hyp.cls 2218
fn_hyp_info_sb_bconst:		; Hyp.cls 2219
            di		; Hyp.cls 2220
            ld a, (63105)		; Hyp.cls 2221
            or a		; Hyp.cls 2222
            jr z, fn_hyp_info_sb_bc_n		; Hyp.cls 2223
            ld a, #FF		; Hyp.cls 2224
fn_hyp_info_sb_bc_n:		; Hyp.cls 2225
            ei		; Hyp.cls 2226
            ret		; Hyp.cls 2227
fn_hyp_info_sb_bconin:		; Hyp.cls 2228
            di		; Hyp.cls 2229
            call fn_hyp_info_sb_key		; Hyp.cls 2230
            ei		; Hyp.cls 2231
            ret		; Hyp.cls 2232
fn_hyp_info_sb_bconout:		; Hyp.cls 2233
            di		; Hyp.cls 2234
            ld e, c		; Hyp.cls 2235
            call fn_hyp_info_sb_putc		; Hyp.cls 2236
            ei		; Hyp.cls 2237
fn_hyp_info_sb_bnone:		; Hyp.cls 2238
            ret		; Hyp.cls 2239
fn_hyp_info_sb_brdr:		; Hyp.cls 2240
            ld a, #1A		; Hyp.cls 2241
            ret		; Hyp.cls 2242
fn_hyp_info_sb_bseld:		; Hyp.cls 2243
            ld hl, 0		; Hyp.cls 2244
            ret		; Hyp.cls 2245
fn_hyp_info_sb_bdma:		; Hyp.cls 2246
            ld d, b		; Hyp.cls 2247
            ld e, c		; Hyp.cls 2248
            ld c, 26		; Hyp.cls 2249
            jp fn_hyp_info_sb_start		; Hyp.cls 2250
fn_hyp_info_sb_bfail:		; Hyp.cls 2251
            ld a, 1		; Hyp.cls 2252
            ret		; Hyp.cls 2253
fn_hyp_info_sb_blstst:		; Hyp.cls 2254
            ld a, #FF		; Hyp.cls 2255
            ret		; Hyp.cls 2256
fn_hyp_info_sb_bsectr:		; Hyp.cls 2257
            ld h, b		; Hyp.cls 2258
            ld l, c		; Hyp.cls 2259
            ret		; Hyp.cls 2260
; a CPC data format disc's parameters (31) and allocation vector (27): 180 1K blocks, 64
; directory entries in the first two
fn_hyp_info_sb_dpbv:		; Hyp.cls 2263
            dw 36                               ; SPT: 128 byte records a track [2264]
            db 3, 7, 0                          ; BSH, BLM, EXM [2265]
            dw 179, 63                          ; DSM, DRM [2266]
            db #C0, 0                           ; AL0, AL1 [2267]
            dw 16, 0                            ; CKS, OFF [2268]
fn_hyp_info_sb_alvec:		; Hyp.cls 2269
            db #C0		; Hyp.cls 2270
            ds 22		; Hyp.cls 2271
; the start-up: the default FCBs (#005C, #006C) from the command tail (#0080), as the CCP
; makes them - "B:NAME.EXT", * as ?s - then the program at #0100
fn_hyp_info_sb_init:		; Hyp.cls 2274
            ld hl, #005C		; Hyp.cls 2275
            call fn_hyp_info_sb_iclr		; Hyp.cls 2276
            ld hl, #006C		; Hyp.cls 2277
            call fn_hyp_info_sb_iclr		; Hyp.cls 2278
            ld hl, #0081		; Hyp.cls 2279
            ld a, (#0080)		; Hyp.cls 2280
            ld b, a		; Hyp.cls 2281
            ld de, #005C		; Hyp.cls 2282
            call fn_hyp_info_sb_parse		; Hyp.cls 2283
            ld de, #006C		; Hyp.cls 2284
            call fn_hyp_info_sb_parse		; Hyp.cls 2285
            jp #0100		; Hyp.cls 2286
fn_hyp_info_sb_iclr:		; Hyp.cls 2287
            ld (hl), 0		; Hyp.cls 2288
            inc hl		; Hyp.cls 2289
            ld c, 11		; Hyp.cls 2290
fn_hyp_info_sb_ic_sp:		; Hyp.cls 2291
            ld (hl), ' '		; Hyp.cls 2292
            inc hl		; Hyp.cls 2293
            dec c		; Hyp.cls 2294
            jr nz, fn_hyp_info_sb_ic_sp		; Hyp.cls 2295
            ld c, 4		; Hyp.cls 2296
fn_hyp_info_sb_ic_z:		; Hyp.cls 2297
            ld (hl), 0		; Hyp.cls 2298
            inc hl		; Hyp.cls 2299
            dec c		; Hyp.cls 2300
            jr nz, fn_hyp_info_sb_ic_z		; Hyp.cls 2301
            ret		; Hyp.cls 2302
; sb_parse - HL = the tail, B = characters left; DE = an FCB: the next word into it
fn_hyp_info_sb_parse:		; Hyp.cls 2304
            ld a, b		; Hyp.cls 2305
            or a		; Hyp.cls 2306
            ret z		; Hyp.cls 2307
            ld a, (hl)		; Hyp.cls 2308
            cp ' '		; Hyp.cls 2309
            jr nz, fn_hyp_info_sb_p_word		; Hyp.cls 2310
            inc hl		; Hyp.cls 2311
            dec b		; Hyp.cls 2312
            jr fn_hyp_info_sb_parse		; Hyp.cls 2313
fn_hyp_info_sb_p_word:		; Hyp.cls 2314
            ld (fn_hyp_info_sb_pfcb), de		; Hyp.cls 2315
            ld a, b		; Hyp.cls 2316
            cp 2		; Hyp.cls 2317
            jr c, fn_hyp_info_sb_p_name		; Hyp.cls 2318
            inc hl		; Hyp.cls 2319
            ld a, (hl)		; Hyp.cls 2320
            dec hl		; Hyp.cls 2321
            cp ':'		; Hyp.cls 2322
            jr nz, fn_hyp_info_sb_p_name		; Hyp.cls 2323
            ld a, (hl)		; Hyp.cls 2324
            sub '@'		; Hyp.cls 2325
            ld (de), a                          ; its drive [2326]
            inc hl		; Hyp.cls 2327
            inc hl		; Hyp.cls 2328
            dec b		; Hyp.cls 2329
            dec b		; Hyp.cls 2330
fn_hyp_info_sb_p_name:		; Hyp.cls 2331
            inc de		; Hyp.cls 2332
            ld c, 8		; Hyp.cls 2333
            call fn_hyp_info_sb_pfield		; Hyp.cls 2334
            ld a, b		; Hyp.cls 2335
            or a		; Hyp.cls 2336
            ret z		; Hyp.cls 2337
            ld a, (hl)		; Hyp.cls 2338
            cp '.'		; Hyp.cls 2339
            jr nz, fn_hyp_info_sb_p_skip		; Hyp.cls 2340
            inc hl		; Hyp.cls 2341
            dec b		; Hyp.cls 2342
            ld de, (fn_hyp_info_sb_pfcb)		; Hyp.cls 2343
            ld a, e		; Hyp.cls 2344
            add a, 9		; Hyp.cls 2345
            ld e, a		; Hyp.cls 2346
            ld c, 3		; Hyp.cls 2347
            call fn_hyp_info_sb_pfield		; Hyp.cls 2348
fn_hyp_info_sb_p_skip:		; Hyp.cls 2349
            ld a, b                             ; the rest of the word [2350]
            or a		; Hyp.cls 2351
            ret z		; Hyp.cls 2352
            ld a, (hl)		; Hyp.cls 2353
            cp ' '		; Hyp.cls 2354
            ret z		; Hyp.cls 2355
            inc hl		; Hyp.cls 2356
            dec b		; Hyp.cls 2357
            jr fn_hyp_info_sb_p_skip		; Hyp.cls 2358
; sb_pfield - up to C characters into the field at DE, to a "." or a space; * fills it with ?
fn_hyp_info_sb_pfield:		; Hyp.cls 2360
            ld a, b		; Hyp.cls 2361
            or a		; Hyp.cls 2362
            ret z		; Hyp.cls 2363
            ld a, (hl)		; Hyp.cls 2364
            cp ' '		; Hyp.cls 2365
            ret z		; Hyp.cls 2366
            cp '.'		; Hyp.cls 2367
            ret z		; Hyp.cls 2368
            cp '*'		; Hyp.cls 2369
            jr z, fn_hyp_info_sb_pf_star		; Hyp.cls 2370
            inc c		; Hyp.cls 2371
            dec c		; Hyp.cls 2372
            jr z, fn_hyp_info_sb_pf_on                      ; (the field full: the extra left out) [2373]
            ld (de), a		; Hyp.cls 2374
            inc de		; Hyp.cls 2375
            dec c		; Hyp.cls 2376
fn_hyp_info_sb_pf_on:		; Hyp.cls 2377
            inc hl		; Hyp.cls 2378
            dec b		; Hyp.cls 2379
            jr fn_hyp_info_sb_pfield		; Hyp.cls 2380
fn_hyp_info_sb_pf_star:		; Hyp.cls 2381
            inc c		; Hyp.cls 2382
            dec c		; Hyp.cls 2383
            jr z, fn_hyp_info_sb_pf_on		; Hyp.cls 2384
            ld a, '?'		; Hyp.cls 2385
            ld (de), a		; Hyp.cls 2386
            inc de		; Hyp.cls 2387
            dec c		; Hyp.cls 2388
            jr fn_hyp_info_sb_pf_star		; Hyp.cls 2389
fn_hyp_info_sb_pfcb:    dw 0		; Hyp.cls 2390
fn_hyp_info_sb_end:		; Hyp.cls 2391
            ENT		; Hyp.cls 2392
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= 62208 - 61184, "the bank stubs must fit below FONT"		; Hyp.cls 2393
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= #340, "the stubs must leave a program's first stack (#F240-#F2FF) free"		; Hyp.cls 2394
; ---- the page code: in the hypervisor's page (window data), called with it in the window
asm_1_2437_n_fp_start:		; Hyp.cls 2694
            ASSERT asm_1_2437_n_fp_start >= #5300, "FileCall's page code: after the disc buffers and the font"		; Hyp.cls 2695
asm_1_2437_n_fp_go:		; Hyp.cls 2696
            ld (asm_1_2437_n_fp_sp), sp		; Hyp.cls 2697
            ld a, (var_hyp_filecall_f)		; Hyp.cls 2698
            cp 15		; Hyp.cls 2699
            jp z, asm_1_2437_n_fl_open		; Hyp.cls 2700
            cp 16		; Hyp.cls 2701
            jp z, asm_1_2437_n_fl_close		; Hyp.cls 2702
            cp 19		; Hyp.cls 2703
            jp z, asm_1_2437_n_fl_del		; Hyp.cls 2704
            cp 23		; Hyp.cls 2705
            jp z, asm_1_2437_n_fl_ren		; Hyp.cls 2706
            cp 20		; Hyp.cls 2707
            jp z, asm_1_2437_n_fl_rdseq		; Hyp.cls 2708
            cp 33		; Hyp.cls 2709
            jp z, asm_1_2437_n_fl_rdran		; Hyp.cls 2710
            cp 21		; Hyp.cls 2711
            jp z, asm_1_2437_n_fl_write		; Hyp.cls 2712
            cp 34		; Hyp.cls 2713
            jp z, asm_1_2437_n_fl_write		; Hyp.cls 2714
            cp 22		; Hyp.cls 2715
            jp z, asm_1_2437_n_fl_make		; Hyp.cls 2716
            cp 17		; Hyp.cls 2717
            jp z, asm_1_2437_n_fl_srch1		; Hyp.cls 2718
            cp 18		; Hyp.cls 2719
            jp z, asm_1_2437_n_fl_srch		; Hyp.cls 2720
            cp 35		; Hyp.cls 2721
            jp z, asm_1_2437_n_fl_size		; Hyp.cls 2722
            cp 36		; Hyp.cls 2723
            jp z, asm_1_2437_n_fl_setran		; Hyp.cls 2724
            cp 100		; Hyp.cls 2725
            jp z, asm_1_2437_n_fl_hopen		; Hyp.cls 2726
            cp 101		; Hyp.cls 2727
            jp z, asm_1_2437_n_fl_hread		; Hyp.cls 2728
            cp 102		; Hyp.cls 2729
            jp z, asm_1_2437_n_fl_hclose		; Hyp.cls 2730
            cp 103		; Hyp.cls 2731
            jp z, asm_1_2437_n_fl_hload		; Hyp.cls 2732
            cp 30		; Hyp.cls 2733
            jp z, asm_1_2437_n_fl_unicall		; Hyp.cls 2734
            jp asm_1_2437_n_fp_done		; Hyp.cls 2735
; ---- the hypervisor's own reading (RUN, DIR, CD): 100 open the file named at fcb (dma
; characters, main RAM); 101 read dma bytes (128 at most) to buf: how many; 102 close; 103 the
; rest of it into the slot (setting) from address dma, fcb bytes at most: how many. Not while
; a slot reads a file (255)
asm_1_2437_n_fl_hopen:		; Hyp.cls 2740
            ld a, (var_hyp_fin)		; Hyp.cls 2741
            or a		; Hyp.cls 2742
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 2743
            ld de, asm_1_2437_n_fl_name_s + 1		; Hyp.cls 2744
            ld hl, (var_hyp_filecall_fcb)          ; a name with no drive: the hypervisor's drive's path first [2745]
            ld bc, (var_hyp_filecall_dma)          ; when it has one (UniDOS: CD IDE: ...) [2746]
            ld a, ':'		; Hyp.cls 2747
            cpir		; Hyp.cls 2748
            jr z, asm_1_2437_n_fl_ho_nm		; Hyp.cls 2749
            ld a, (var_hyp_hdr)		; Hyp.cls 2750
            call asm_1_2437_n_fl_pfxm		; Hyp.cls 2751
asm_1_2437_n_fl_ho_nm:		; Hyp.cls 2752
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 2753
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 2754
            ldir		; Hyp.cls 2755
            call asm_1_2437_n_fl_nlen		; Hyp.cls 2756
            call asm_1_2437_n_fl_inopen		; Hyp.cls 2757
            jr c, asm_1_2437_n_fl_ho_ok		; Hyp.cls 2758
            ld hl, asm_1_2437_n_fl_name_s        ; NAME.CYB not there: with UniDOS NAME.COM instead (RUN - a [2759]
            ld e, (hl)              ; .COM with no entry: UniDOS reads a file with no header to [2760]
            ld d, 0                 ; its real end) [2761]
            add hl, de		; Hyp.cls 2762
            ld a, (hl)		; Hyp.cls 2763
            cp 'B'		; Hyp.cls 2764
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 2765
            ld (hl), 'M'		; Hyp.cls 2766
            dec hl		; Hyp.cls 2767
            ld a, (hl)		; Hyp.cls 2768
            cp 'Y'		; Hyp.cls 2769
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 2770
            ld (hl), 'O'		; Hyp.cls 2771
            call asm_1_2437_n_fl_uni		; Hyp.cls 2772
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 2773
            call asm_1_2437_n_fl_inopen		; Hyp.cls 2774
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 2775
            ld hl, (var_hyp_filecall_fcb)          ; (the caller's name too: NAME.COM) [2776]
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 2777
            add hl, bc		; Hyp.cls 2778
            dec hl		; Hyp.cls 2779
            ld (hl), 'M'		; Hyp.cls 2780
            dec hl		; Hyp.cls 2781
            ld (hl), 'O'		; Hyp.cls 2782
asm_1_2437_n_fl_ho_ok:		; Hyp.cls 2783
            ld a, 99                ; (99: the hypervisor's) [2784]
            ld (var_hyp_fin), a		; Hyp.cls 2785
            jp asm_1_2437_n_fl_ok		; Hyp.cls 2786
asm_1_2437_n_fl_hread:		; Hyp.cls 2787
            ld a, (var_hyp_filecall_dma)		; Hyp.cls 2788
            ld (asm_1_2437_n_fl_n), a		; Hyp.cls 2789
            call asm_1_2437_n_fl_rdrec		; Hyp.cls 2790
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 2791
            jp asm_1_2437_n_fp_done		; Hyp.cls 2792
asm_1_2437_n_fl_hclose:		; Hyp.cls 2793
            ld a, (var_hyp_fin)		; Hyp.cls 2794
            cp 99		; Hyp.cls 2795
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 2796
            call asm_1_2437_n_fl_inclose		; Hyp.cls 2797
            jp asm_1_2437_n_fl_ok		; Hyp.cls 2798
asm_1_2437_n_fl_hload:		; Hyp.cls 2799
            ld hl, 0		; Hyp.cls 2800
            ld (asm_1_2437_n_fl_cnt), hl		; Hyp.cls 2801
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 2802
            ld (asm_1_2437_n_fl_at), hl		; Hyp.cls 2803
asm_1_2437_n_fl_hl_lp:		; Hyp.cls 2804
            ld hl, (var_hyp_filecall_fcb)          ; what is left to load (fcb bytes at most) [2805]
            ld de, (asm_1_2437_n_fl_cnt)		; Hyp.cls 2806
            or a		; Hyp.cls 2807
            sbc hl, de		; Hyp.cls 2808
            jr z, asm_1_2437_n_fl_hl_end		; Hyp.cls 2809
            ld a, h		; Hyp.cls 2810
            or a		; Hyp.cls 2811
            ld a, 128		; Hyp.cls 2812
            jr nz, asm_1_2437_n_fl_hl_n		; Hyp.cls 2813
            ld a, l		; Hyp.cls 2814
            cp 128		; Hyp.cls 2815
            jr c, asm_1_2437_n_fl_hl_n		; Hyp.cls 2816
            ld a, 128		; Hyp.cls 2817
asm_1_2437_n_fl_hl_n:		; Hyp.cls 2818
            ld (asm_1_2437_n_fl_n), a		; Hyp.cls 2819
            ld (asm_1_2437_n_fl_want), a		; Hyp.cls 2820
            call asm_1_2437_n_fl_rdrec           ; a record's worth into buf [2821]
            jr z, asm_1_2437_n_fl_hl_end		; Hyp.cls 2822
            ld b, a		; Hyp.cls 2823
            ld (asm_1_2437_n_fl_want + 1), a		; Hyp.cls 2824
            ld hl, (asm_1_2437_n_fl_cnt)		; Hyp.cls 2825
            ld e, a		; Hyp.cls 2826
            ld d, 0		; Hyp.cls 2827
            add hl, de		; Hyp.cls 2828
            ld (asm_1_2437_n_fl_cnt), hl		; Hyp.cls 2829
            ld hl, (asm_1_2437_n_fl_at)		; Hyp.cls 2830
            ld c, b		; Hyp.cls 2831
            ld b, 0		; Hyp.cls 2832
            call asm_1_2437_n_fl_fits		; Hyp.cls 2833
            jr c, asm_1_2437_n_fl_hl_slow		; Hyp.cls 2834
            push bc		; Hyp.cls 2835
            ld de, (var_hyp_filecall_buf)          ; in one page: one ldir [2836]
            call asm_1_2437_n_fl_toslot		; Hyp.cls 2837
            pop bc		; Hyp.cls 2838
            ld hl, (asm_1_2437_n_fl_at)		; Hyp.cls 2839
            add hl, bc		; Hyp.cls 2840
            jr asm_1_2437_n_fl_hl_put		; Hyp.cls 2841
asm_1_2437_n_fl_hl_slow:		; Hyp.cls 2842
            ld b, c		; Hyp.cls 2843
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 2844
asm_1_2437_n_fl_hl_cp:		; Hyp.cls 2845
            ld a, (de)              ; into the slot [2846]
            call asm_1_2437_n_fl_poke		; Hyp.cls 2847
            inc hl		; Hyp.cls 2848
            inc de		; Hyp.cls 2849
            djnz asm_1_2437_n_fl_hl_cp		; Hyp.cls 2850
asm_1_2437_n_fl_hl_put:		; Hyp.cls 2851
            ld (asm_1_2437_n_fl_at), hl		; Hyp.cls 2852
            ld a, (asm_1_2437_n_fl_want)		; Hyp.cls 2853
            ld b, a		; Hyp.cls 2854
            ld a, (asm_1_2437_n_fl_want + 1)		; Hyp.cls 2855
            cp b		; Hyp.cls 2856
            jr z, asm_1_2437_n_fl_hl_lp          ; a whole one: on [2857]
asm_1_2437_n_fl_hl_end:		; Hyp.cls 2858
            ld hl, (asm_1_2437_n_fl_cnt)		; Hyp.cls 2859
            ld (asm_1_2437_n_fl_res16), hl		; Hyp.cls 2860
            ld a, 1		; Hyp.cls 2861
            ld (asm_1_2437_n_fl_r16), a		; Hyp.cls 2862
            jp asm_1_2437_n_fp_done		; Hyp.cls 2863
; ---- 15: open (to read)
asm_1_2437_n_fl_open:		; Hyp.cls 2865
            ld a, (var_hyp_fin)		; Hyp.cls 2866
            or a		; Hyp.cls 2867
            jr z, asm_1_2437_n_fl_op_new		; Hyp.cls 2868
            ld b, a		; Hyp.cls 2869
            ld a, (asm_1_2437_n_fl_slot)		; Hyp.cls 2870
            cp b		; Hyp.cls 2871
            jp nz, asm_1_2437_n_fp_done          ; another slot's being read [2872]
            call asm_1_2437_n_fl_inclose         ; this slot's: CP/M needs no close after reading - this open [2873]
asm_1_2437_n_fl_op_new:                          ; replaces it (Exists opens and leaves it) [2874]
            call asm_1_2437_n_fl_name		; Hyp.cls 2875
            call asm_1_2437_n_fl_inopen		; Hyp.cls 2876
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 2877
            ld hl, asm_1_2437_n_fl_name_s        ; kept, to open it again (33 going back) [2878]
            ld de, asm_1_2437_n_fl_inname		; Hyp.cls 2879
            ld bc, asm_1_2437_n_FL_NL		; Hyp.cls 2880
            ldir		; Hyp.cls 2881
            ld a, (asm_1_2437_n_fl_slot)		; Hyp.cls 2882
            ld (var_hyp_fin), a		; Hyp.cls 2883
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 2884
            ld (asm_1_2437_n_fl_infcb), hl		; Hyp.cls 2885
            ld a, 1		; Hyp.cls 2886
            ld (asm_1_2437_n_fl_infcb + 2), a		; Hyp.cls 2887
            ld hl, 0		; Hyp.cls 2888
            ld (asm_1_2437_n_fl_inrec), hl		; Hyp.cls 2889
            jp asm_1_2437_n_fl_ok		; Hyp.cls 2890
; ---- 22: make (a new file, to write)
asm_1_2437_n_fl_make:		; Hyp.cls 2892
            ld a, (var_hyp_fout)		; Hyp.cls 2893
            or a		; Hyp.cls 2894
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 2895
            call asm_1_2437_n_fl_name		; Hyp.cls 2896
            call asm_1_2437_n_fl_plain		; Hyp.cls 2897
            ld hl, asm_1_2437_n_fl_name_s + 1		; Hyp.cls 2898
            ld a, (asm_1_2437_n_fl_name_s)		; Hyp.cls 2899
            ld b, a		; Hyp.cls 2900
            ld de, #4800		; Hyp.cls 2901
            call #BC8C              ; CAS OUT OPEN [2902]
            di		; Hyp.cls 2903
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 2904
            ld a, (asm_1_2437_n_fl_slot)		; Hyp.cls 2905
            ld (var_hyp_fout), a		; Hyp.cls 2906
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 2907
            ld (asm_1_2437_n_fl_outfcb), hl		; Hyp.cls 2908
            ld a, 1		; Hyp.cls 2909
            ld (asm_1_2437_n_fl_outfcb + 2), a		; Hyp.cls 2910
            ld hl, 0		; Hyp.cls 2911
            ld (asm_1_2437_n_fl_outrec), hl		; Hyp.cls 2912
            jp asm_1_2437_n_fl_ok		; Hyp.cls 2913
; ---- 16: close
asm_1_2437_n_fl_close:		; Hyp.cls 2915
            call asm_1_2437_n_fl_isin		; Hyp.cls 2916
            jr nz, asm_1_2437_n_fl_cl_out		; Hyp.cls 2917
            call asm_1_2437_n_fl_inclose		; Hyp.cls 2918
            jp asm_1_2437_n_fl_ok		; Hyp.cls 2919
asm_1_2437_n_fl_cl_out:		; Hyp.cls 2920
            call asm_1_2437_n_fl_isout		; Hyp.cls 2921
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 2922
            xor a		; Hyp.cls 2923
            ld (var_hyp_fout), a		; Hyp.cls 2924
            call asm_1_2437_n_fl_plain		; Hyp.cls 2925
            call #BC8F              ; CAS OUT CLOSE [2926]
            di		; Hyp.cls 2927
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 2928
            jp asm_1_2437_n_fl_ok		; Hyp.cls 2929
; ---- 19: delete (|ERA, "name")
asm_1_2437_n_fl_del:		; Hyp.cls 2931
            call asm_1_2437_n_fl_name		; Hyp.cls 2932
            call asm_1_2437_n_fl_plain		; Hyp.cls 2933
            ld hl, asm_1_2437_n_fl_name_s + 1		; Hyp.cls 2934
            ld (asm_1_2437_n_fl_desc + 1), hl		; Hyp.cls 2935
            ld a, (asm_1_2437_n_fl_name_s)		; Hyp.cls 2936
            ld (asm_1_2437_n_fl_desc), a		; Hyp.cls 2937
            ld hl, asm_1_2437_n_fl_yes           ; (UniDOS asks before it deletes a folder - all it holds too -, [2938]
            ld a, (hl)              ; a read-only or a hidden file: KM WAIT CHAR, its text unseen, [2939]
            ld (hl), 0              ; the VDU off. KM CHAR RETURN: the answer waiting for it - N, [2940]
            or a                    ; so a CP/M program's delete never takes a folder; Y only after [2941]
            ld a, 'N'               ; BDOS 30 op 8, RMDIR's, for its empty folder) [2942]
            jr z, asm_1_2437_n_fl_del_n		; Hyp.cls 2943
            ld a, 'Y'		; Hyp.cls 2944
asm_1_2437_n_fl_del_n:		; Hyp.cls 2945
            call #BB0C		; Hyp.cls 2946
            ld hl, asm_1_2437_n_fl_era           ; KL FIND COMMAND; KM READ CHAR after [2947]
            call #BCD4              ; takes the answer back when nothing asked [2948]
            di		; Hyp.cls 2949
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 2950
            ld ix, asm_1_2437_n_fl_par		; Hyp.cls 2951
            ld a, 1                 ; one parameter: the string [2952]
            call #001B              ; KL FAR PCALL [2953]
            call #BB09              ; KM READ CHAR (interrupts: off again in fl_done) [2954]
            jp asm_1_2437_n_fl_ok		; Hyp.cls 2955
; ---- 23: rename (the disc ROM's |REN, "new", "old"): the old name at FCB 0-11, the new
; at 16-27 (its drive 0: the old one's)
asm_1_2437_n_fl_ren:		; Hyp.cls 2958
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 2959
            call asm_1_2437_n_fl_peek		; Hyp.cls 2960
            ld (asm_1_2437_n_fl_dfl), a		; Hyp.cls 2961
            ld de, 16		; Hyp.cls 2962
            add hl, de		; Hyp.cls 2963
            call asm_1_2437_n_fl_namehl          ; the new name [2964]
            xor a		; Hyp.cls 2965
            ld (asm_1_2437_n_fl_dfl), a		; Hyp.cls 2966
            ld hl, asm_1_2437_n_fl_name_s		; Hyp.cls 2967
            ld de, asm_1_2437_n_fl_new_s		; Hyp.cls 2968
            ld bc, asm_1_2437_n_FL_NL		; Hyp.cls 2969
            ldir		; Hyp.cls 2970
            call asm_1_2437_n_fl_name            ; the old one [2971]
            call asm_1_2437_n_fl_plain		; Hyp.cls 2972
            ld hl, asm_1_2437_n_fl_name_s + 1		; Hyp.cls 2973
            ld (asm_1_2437_n_fl_desc + 1), hl		; Hyp.cls 2974
            ld a, (asm_1_2437_n_fl_name_s)		; Hyp.cls 2975
            ld (asm_1_2437_n_fl_desc), a		; Hyp.cls 2976
            ld hl, asm_1_2437_n_fl_new_s + 1		; Hyp.cls 2977
            ld (asm_1_2437_n_fl_desc2 + 1), hl		; Hyp.cls 2978
            ld a, (asm_1_2437_n_fl_new_s)		; Hyp.cls 2979
            ld (asm_1_2437_n_fl_desc2), a		; Hyp.cls 2980
            ld hl, asm_1_2437_n_fl_rencmd		; Hyp.cls 2981
            call #BCD4              ; KL FIND COMMAND [2982]
            di		; Hyp.cls 2983
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 2984
            ld ix, asm_1_2437_n_fl_par2          ; IX+0: the last parameter (the old name), IX+2: the new [2985]
            ld a, 2		; Hyp.cls 2986
            call #001B              ; KL FAR PCALL [2987]
            jp asm_1_2437_n_fl_ok              ; (interrupts: off again in fl_done) [2988]
; ---- 33: read record r0-r1: on to it (from the start again if it is behind)
asm_1_2437_n_fl_rdran:		; Hyp.cls 2990
            call asm_1_2437_n_fl_isin		; Hyp.cls 2991
            jp nz, asm_1_2437_n_fl_rdout		; Hyp.cls 2992
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 2993
            ld de, 33		; Hyp.cls 2994
            add hl, de		; Hyp.cls 2995
            call asm_1_2437_n_fl_peek		; Hyp.cls 2996
            ld e, a		; Hyp.cls 2997
            inc hl		; Hyp.cls 2998
            call asm_1_2437_n_fl_peek		; Hyp.cls 2999
            ld d, a		; Hyp.cls 3000
            ld (asm_1_2437_n_fl_want), de		; Hyp.cls 3001
            ld hl, (asm_1_2437_n_fl_inrec)		; Hyp.cls 3002
            or a		; Hyp.cls 3003
            sbc hl, de		; Hyp.cls 3004
            jr c, asm_1_2437_n_fl_rr_on		; Hyp.cls 3005
            jr z, asm_1_2437_n_fl_rr_on		; Hyp.cls 3006
            call asm_1_2437_n_fl_inclose         ; behind: open it again [3007]
            ld hl, asm_1_2437_n_fl_inname		; Hyp.cls 3008
            ld de, asm_1_2437_n_fl_name_s		; Hyp.cls 3009
            ld bc, asm_1_2437_n_FL_NL		; Hyp.cls 3010
            ldir		; Hyp.cls 3011
            call asm_1_2437_n_fl_inopen		; Hyp.cls 3012
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3013
            ld a, (asm_1_2437_n_fl_slot)		; Hyp.cls 3014
            ld (var_hyp_fin), a		; Hyp.cls 3015
            ld hl, 0		; Hyp.cls 3016
            ld (asm_1_2437_n_fl_inrec), hl		; Hyp.cls 3017
asm_1_2437_n_fl_rr_on:		; Hyp.cls 3018
            ld hl, (asm_1_2437_n_fl_inrec)		; Hyp.cls 3019
            ld de, (asm_1_2437_n_fl_want)		; Hyp.cls 3020
            or a		; Hyp.cls 3021
            sbc hl, de		; Hyp.cls 3022
            jr nc, asm_1_2437_n_fl_rdseq		; Hyp.cls 3023
            call asm_1_2437_n_fl_rdrec		; Hyp.cls 3024
            jp z, asm_1_2437_n_fl_eof		; Hyp.cls 3025
            ld hl, (asm_1_2437_n_fl_inrec)		; Hyp.cls 3026
            inc hl		; Hyp.cls 3027
            ld (asm_1_2437_n_fl_inrec), hl		; Hyp.cls 3028
            jr asm_1_2437_n_fl_rr_on		; Hyp.cls 3029
; ---- 20: read the next record
asm_1_2437_n_fl_rdseq:		; Hyp.cls 3031
            call asm_1_2437_n_fl_isin		; Hyp.cls 3032
            jr nz, asm_1_2437_n_fl_rdout		; Hyp.cls 3033
            call asm_1_2437_n_fl_rdrec		; Hyp.cls 3034
            jr z, asm_1_2437_n_fl_eof		; Hyp.cls 3035
            ex de, hl		; Hyp.cls 3036
            ld hl, (asm_1_2437_n_fl_inrec)		; Hyp.cls 3037
            inc hl		; Hyp.cls 3038
            ld (asm_1_2437_n_fl_inrec), hl		; Hyp.cls 3039
            ex de, hl		; Hyp.cls 3040
            ld b, a                 ; the record padded with #1A [3041]
            ld a, 128		; Hyp.cls 3042
            sub b		; Hyp.cls 3043
            jr z, asm_1_2437_n_fl_rd_put		; Hyp.cls 3044
            ld b, a		; Hyp.cls 3045
            ld a, #1A		; Hyp.cls 3046
asm_1_2437_n_fl_rd_pad:		; Hyp.cls 3047
            ld (hl), a		; Hyp.cls 3048
            inc hl		; Hyp.cls 3049
            djnz asm_1_2437_n_fl_rd_pad		; Hyp.cls 3050
asm_1_2437_n_fl_rd_put:		; Hyp.cls 3051
            ld hl, (var_hyp_filecall_dma)          ; into the slot's DMA: in one page, one ldir [3052]
            ld bc, 128		; Hyp.cls 3053
            call asm_1_2437_n_fl_fits		; Hyp.cls 3054
            jr c, asm_1_2437_n_fl_rd_slow		; Hyp.cls 3055
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3056
            call asm_1_2437_n_fl_toslot		; Hyp.cls 3057
            jp asm_1_2437_n_fl_ok		; Hyp.cls 3058
asm_1_2437_n_fl_rd_slow:                         ; (across two pages: a byte at a time) [3059]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3060
            ld de, (var_hyp_filecall_dma)		; Hyp.cls 3061
            ld b, 128		; Hyp.cls 3062
asm_1_2437_n_fl_rd_cp:		; Hyp.cls 3063
            ld a, (hl)		; Hyp.cls 3064
            ex de, hl		; Hyp.cls 3065
            call asm_1_2437_n_fl_poke		; Hyp.cls 3066
            ex de, hl		; Hyp.cls 3067
            inc hl		; Hyp.cls 3068
            inc de		; Hyp.cls 3069
            djnz asm_1_2437_n_fl_rd_cp		; Hyp.cls 3070
            jp asm_1_2437_n_fl_ok		; Hyp.cls 3071
asm_1_2437_n_fl_rdout:		; Hyp.cls 3072
            call asm_1_2437_n_fl_isout           ; a file being written: nothing to read back [3073]
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 3074
asm_1_2437_n_fl_eof:		; Hyp.cls 3075
            ld a, 1		; Hyp.cls 3076
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 3077
            jp asm_1_2437_n_fp_done		; Hyp.cls 3078
; ---- 21 / 34: write the next record
asm_1_2437_n_fl_write:		; Hyp.cls 3080
            call asm_1_2437_n_fl_isout		; Hyp.cls 3081
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 3082
            ld hl, (var_hyp_filecall_dma)          ; the slot's DMA into buf [3083]
            ld bc, 128		; Hyp.cls 3084
            call asm_1_2437_n_fl_fits		; Hyp.cls 3085
            jr c, asm_1_2437_n_fl_wr_slow		; Hyp.cls 3086
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3087
            call asm_1_2437_n_fl_fromslot		; Hyp.cls 3088
            jr asm_1_2437_n_fl_wr_got		; Hyp.cls 3089
asm_1_2437_n_fl_wr_slow:		; Hyp.cls 3090
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3091
            ld b, 128		; Hyp.cls 3092
asm_1_2437_n_fl_wr_cp:		; Hyp.cls 3093
            call asm_1_2437_n_fl_peek		; Hyp.cls 3094
            ld (de), a		; Hyp.cls 3095
            inc hl		; Hyp.cls 3096
            inc de		; Hyp.cls 3097
            djnz asm_1_2437_n_fl_wr_cp		; Hyp.cls 3098
asm_1_2437_n_fl_wr_got:		; Hyp.cls 3099
            call asm_1_2437_n_fl_plain		; Hyp.cls 3100
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3101
            ld b, 128		; Hyp.cls 3102
asm_1_2437_n_fl_wr_lp:		; Hyp.cls 3103
            ld a, (hl)		; Hyp.cls 3104
            push bc		; Hyp.cls 3105
            push hl		; Hyp.cls 3106
            call #BC95              ; CAS OUT CHAR [3107]
            di		; Hyp.cls 3108
            pop hl		; Hyp.cls 3109
            pop bc		; Hyp.cls 3110
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3111
            inc hl		; Hyp.cls 3112
            djnz asm_1_2437_n_fl_wr_lp		; Hyp.cls 3113
            ld hl, (asm_1_2437_n_fl_outrec)		; Hyp.cls 3114
            inc hl		; Hyp.cls 3115
            ld (asm_1_2437_n_fl_outrec), hl		; Hyp.cls 3116
            jp asm_1_2437_n_fl_ok		; Hyp.cls 3117
; ---- 35: the file's size in records (r0-r2): counted, reading it through. The file this slot
; is reading is opened again after, at its record; another slot's being read: 255
asm_1_2437_n_fl_size:		; Hyp.cls 3120
            ld a, (var_hyp_fin)		; Hyp.cls 3121
            or a		; Hyp.cls 3122
            jr z, asm_1_2437_n_fl_sz_free		; Hyp.cls 3123
            ld b, a		; Hyp.cls 3124
            ld a, (asm_1_2437_n_fl_slot)		; Hyp.cls 3125
            cp b		; Hyp.cls 3126
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 3127
            call asm_1_2437_n_fl_inclose		; Hyp.cls 3128
            ld a, 1		; Hyp.cls 3129
asm_1_2437_n_fl_sz_free:		; Hyp.cls 3130
            ld (asm_1_2437_n_fl_had), a		; Hyp.cls 3131
            call asm_1_2437_n_fl_name		; Hyp.cls 3132
            call asm_1_2437_n_fl_inopen		; Hyp.cls 3133
            jr nc, asm_1_2437_n_fl_sz_back		; Hyp.cls 3134
            ld hl, 0		; Hyp.cls 3135
            ld (asm_1_2437_n_fl_cnt), hl		; Hyp.cls 3136
asm_1_2437_n_fl_sz_lp:		; Hyp.cls 3137
            call asm_1_2437_n_fl_rdrec		; Hyp.cls 3138
            jr z, asm_1_2437_n_fl_sz_end		; Hyp.cls 3139
            ld hl, (asm_1_2437_n_fl_cnt)		; Hyp.cls 3140
            inc hl		; Hyp.cls 3141
            ld (asm_1_2437_n_fl_cnt), hl		; Hyp.cls 3142
            cp 128		; Hyp.cls 3143
            jr z, asm_1_2437_n_fl_sz_lp		; Hyp.cls 3144
asm_1_2437_n_fl_sz_end:		; Hyp.cls 3145
            call asm_1_2437_n_fl_inclose		; Hyp.cls 3146
            ld hl, (asm_1_2437_n_fl_cnt)		; Hyp.cls 3147
            call asm_1_2437_n_fl_ranput		; Hyp.cls 3148
            xor a		; Hyp.cls 3149
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 3150
asm_1_2437_n_fl_sz_back:		; Hyp.cls 3151
            ld a, (asm_1_2437_n_fl_had)		; Hyp.cls 3152
            or a		; Hyp.cls 3153
            jp z, asm_1_2437_n_fp_done		; Hyp.cls 3154
            ld hl, asm_1_2437_n_fl_inname        ; the slot's read file again, on to its record [3155]
            ld de, asm_1_2437_n_fl_name_s		; Hyp.cls 3156
            ld bc, asm_1_2437_n_FL_NL		; Hyp.cls 3157
            ldir		; Hyp.cls 3158
            call asm_1_2437_n_fl_inopen		; Hyp.cls 3159
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3160
            ld a, (asm_1_2437_n_fl_slot)		; Hyp.cls 3161
            ld (var_hyp_fin), a		; Hyp.cls 3162
            ld hl, (asm_1_2437_n_fl_inrec)		; Hyp.cls 3163
asm_1_2437_n_fl_sz_skip:		; Hyp.cls 3164
            ld a, h		; Hyp.cls 3165
            or l		; Hyp.cls 3166
            jp z, asm_1_2437_n_fp_done		; Hyp.cls 3167
            push hl		; Hyp.cls 3168
            call asm_1_2437_n_fl_rdrec		; Hyp.cls 3169
            pop hl		; Hyp.cls 3170
            dec hl		; Hyp.cls 3171
            jr asm_1_2437_n_fl_sz_skip		; Hyp.cls 3172
; ---- 36: set the random record (r0-r2) from where the file is: the next record read or
; written; a file not open here: from the FCB's extent and record (ex * 128 + cr)
asm_1_2437_n_fl_setran:		; Hyp.cls 3175
            call asm_1_2437_n_fl_isin		; Hyp.cls 3176
            ld hl, (asm_1_2437_n_fl_inrec)		; Hyp.cls 3177
            jr z, asm_1_2437_n_fl_sr_put		; Hyp.cls 3178
            call asm_1_2437_n_fl_isout		; Hyp.cls 3179
            ld hl, (asm_1_2437_n_fl_outrec)		; Hyp.cls 3180
            jr z, asm_1_2437_n_fl_sr_put		; Hyp.cls 3181
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3182
            ld de, 32		; Hyp.cls 3183
            add hl, de		; Hyp.cls 3184
            call asm_1_2437_n_fl_peek            ; cr [3185]
            ld e, a		; Hyp.cls 3186
            ld bc, -20		; Hyp.cls 3187
            add hl, bc		; Hyp.cls 3188
            call asm_1_2437_n_fl_peek            ; ex [3189]
            ld h, a		; Hyp.cls 3190
            srl h		; Hyp.cls 3191
            ld a, e		; Hyp.cls 3192
            jr nc, asm_1_2437_n_fl_sr_lo		; Hyp.cls 3193
            or #80		; Hyp.cls 3194
asm_1_2437_n_fl_sr_lo:		; Hyp.cls 3195
            ld l, a		; Hyp.cls 3196
asm_1_2437_n_fl_sr_put:		; Hyp.cls 3197
            call asm_1_2437_n_fl_ranput		; Hyp.cls 3198
            jp asm_1_2437_n_fl_ok		; Hyp.cls 3199
; ---- 17 / 18: search the folder (UniDOS: the FCB's drive's, else the slot's) for BDOS 17's
; name ("?" any character; kept at SRCH in the bank, SRCH + 12 the entries passed - 18 goes on
; from there): the next one, as a CP/M directory entry at the DMA (its record count from its
; length, 128 at most). 17 examines the folder (Ctrl J) into the hypervisor's page (#6000-#7BFF:
; 112 entries at most), then 17 and 18 look there. No UniDOS (or an AMSDOS floppy): none (255)
asm_1_2437_n_fl_srch1:		; Hyp.cls 3205
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3206
            ld de, 63216		; Hyp.cls 3207
            ld b, 12		; Hyp.cls 3208
asm_1_2437_n_fl_s1_lp:		; Hyp.cls 3209
            call asm_1_2437_n_fl_peek		; Hyp.cls 3210
            ex de, hl		; Hyp.cls 3211
            call asm_1_2437_n_fl_poke		; Hyp.cls 3212
            ex de, hl		; Hyp.cls 3213
            inc hl		; Hyp.cls 3214
            inc de		; Hyp.cls 3215
            djnz asm_1_2437_n_fl_s1_lp		; Hyp.cls 3216
            ex de, hl		; Hyp.cls 3217
            xor a		; Hyp.cls 3218
            call asm_1_2437_n_fl_poke            ; none passed [3219]
            xor a		; Hyp.cls 3220
            ld (asm_1_2437_n_fl_cn), a		; Hyp.cls 3221
            ld hl, #6000		; Hyp.cls 3222
            ld (asm_1_2437_n_fl_at), hl		; Hyp.cls 3223
            ld de, asm_1_2437_n_fl_name_s + 1    ; "B:" (or B's path) [3224]
            ld hl, 63216		; Hyp.cls 3225
            call asm_1_2437_n_fl_peek		; Hyp.cls 3226
            or a		; Hyp.cls 3227
            jr z, asm_1_2437_n_fl_s_own		; Hyp.cls 3228
            add a, 64		; Hyp.cls 3229
            jr asm_1_2437_n_fl_s_drv		; Hyp.cls 3230
asm_1_2437_n_fl_s_own:		; Hyp.cls 3231
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 3232
            or a		; Hyp.cls 3233
            jr z, asm_1_2437_n_fl_s_nod		; Hyp.cls 3234
asm_1_2437_n_fl_s_drv:		; Hyp.cls 3235
            call asm_1_2437_n_fl_pfx		; Hyp.cls 3236
asm_1_2437_n_fl_s_nod:		; Hyp.cls 3237
; UniDOS: the directory itself (Ctrl J examine), its files into the cache - no file opened (so
; not held up by another slot's reading)
            push de		; Hyp.cls 3240
            call asm_1_2437_n_fl_exdir		; Hyp.cls 3241
            pop de		; Hyp.cls 3242
            jp nz, asm_1_2437_n_fp_done          ; (none to list: no UniDOS, an AMSDOS floppy - 255) [3243]
asm_1_2437_n_fl_sx_lp:		; Hyp.cls 3244
            ld hl, (asm_1_2437_n_fl_at)		; Hyp.cls 3245
            inc hl                  ; (the name straight into the entry) [3246]
            ld ix, asm_1_2437_n_FL_DATE		; Hyp.cls 3247
            ld c, 13                ; examine next [3248]
            call asm_1_2437_n_fl_cjc		; Hyp.cls 3249
            jr nc, asm_1_2437_n_fl_sx_end		; Hyp.cls 3250
            jr nz, asm_1_2437_n_fl_sx_end		; Hyp.cls 3251
            bit 4, a		; Hyp.cls 3252
            jr nz, asm_1_2437_n_fl_sx_lp         ; (a folder: not for CP/M) [3253]
            ld hl, (asm_1_2437_n_fl_at)		; Hyp.cls 3254
            ld (hl), 1              ; in use [3255]
            ld a, b		; Hyp.cls 3256
            or c		; Hyp.cls 3257
            jr z, asm_1_2437_n_fl_sx_sz		; Hyp.cls 3258
            ld de, #FFFF            ; (64K or more) [3259]
asm_1_2437_n_fl_sx_sz:		; Hyp.cls 3260
            ld bc, 12		; Hyp.cls 3261
            add hl, bc		; Hyp.cls 3262
            ld (hl), b              ; kind, flags 0 [3263]
            inc hl		; Hyp.cls 3264
            ld (hl), b		; Hyp.cls 3265
            inc hl		; Hyp.cls 3266
            ld (hl), e              ; its length [3267]
            inc hl		; Hyp.cls 3268
            ld (hl), d		; Hyp.cls 3269
            ld hl, (asm_1_2437_n_fl_at)		; Hyp.cls 3270
            ld bc, 64		; Hyp.cls 3271
            add hl, bc		; Hyp.cls 3272
            ld (asm_1_2437_n_fl_at), hl		; Hyp.cls 3273
            ld hl, asm_1_2437_n_fl_cn		; Hyp.cls 3274
            inc (hl)		; Hyp.cls 3275
            ld a, (hl)		; Hyp.cls 3276
            cp asm_1_2437_n_FL_CMAX		; Hyp.cls 3277
            jr c, asm_1_2437_n_fl_sx_lp		; Hyp.cls 3278
asm_1_2437_n_fl_sx_end:		; Hyp.cls 3279
            jp asm_1_2437_n_fl_srch		; Hyp.cls 3280
asm_1_2437_n_fl_srch:		; Hyp.cls 3281
            ld hl, 63216 + 12		; Hyp.cls 3282
            call asm_1_2437_n_fl_peek		; Hyp.cls 3283
            ld (asm_1_2437_n_fl_skip), a		; Hyp.cls 3284
            xor a		; Hyp.cls 3285
            ld (asm_1_2437_n_fl_k), a		; Hyp.cls 3286
asm_1_2437_n_fl_s_lp:		; Hyp.cls 3287
            ld a, (asm_1_2437_n_fl_cn)           ; the next entry, from the cache [3288]
            ld b, a		; Hyp.cls 3289
            ld a, (asm_1_2437_n_fl_k)		; Hyp.cls 3290
            cp b		; Hyp.cls 3291
            jp nc, asm_1_2437_n_fp_done          ; (none: 255) [3292]
            ld l, a		; Hyp.cls 3293
            ld h, 0		; Hyp.cls 3294
            add hl, hl		; Hyp.cls 3295
            add hl, hl		; Hyp.cls 3296
            add hl, hl		; Hyp.cls 3297
            add hl, hl		; Hyp.cls 3298
            add hl, hl		; Hyp.cls 3299
            add hl, hl		; Hyp.cls 3300
            ld de, #6000		; Hyp.cls 3301
            add hl, de		; Hyp.cls 3302
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3303
            ld bc, 64		; Hyp.cls 3304
            ldir		; Hyp.cls 3305
            ld hl, asm_1_2437_n_fl_k		; Hyp.cls 3306
            inc (hl)		; Hyp.cls 3307
            ld a, (asm_1_2437_n_fl_skip)		; Hyp.cls 3308
            cp (hl)		; Hyp.cls 3309
            jr nc, asm_1_2437_n_fl_s_lp          ; passed already [3310]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3311
            ld a, (hl)		; Hyp.cls 3312
            dec a		; Hyp.cls 3313
            jr nz, asm_1_2437_n_fl_s_lp          ; not in use (1) [3314]
            inc hl		; Hyp.cls 3315
            ld de, 63216 + 1		; Hyp.cls 3316
            ld b, 11		; Hyp.cls 3317
asm_1_2437_n_fl_s_cmp:		; Hyp.cls 3318
            ex de, hl		; Hyp.cls 3319
            call asm_1_2437_n_fl_peek		; Hyp.cls 3320
            ex de, hl		; Hyp.cls 3321
            and #7F		; Hyp.cls 3322
            cp '?'		; Hyp.cls 3323
            jr z, asm_1_2437_n_fl_s_any		; Hyp.cls 3324
            ld c, a		; Hyp.cls 3325
            ld a, (hl)		; Hyp.cls 3326
            and #7F		; Hyp.cls 3327
            cp c		; Hyp.cls 3328
            jr nz, asm_1_2437_n_fl_s_lp		; Hyp.cls 3329
asm_1_2437_n_fl_s_any:		; Hyp.cls 3330
            inc hl		; Hyp.cls 3331
            inc de		; Hyp.cls 3332
            djnz asm_1_2437_n_fl_s_cmp		; Hyp.cls 3333
            ld hl, (var_hyp_filecall_buf)          ; the entry: user 0, the name, extent 0, the records, no blocks [3334]
            ld (hl), 0		; Hyp.cls 3335
            ld de, 14		; Hyp.cls 3336
            add hl, de		; Hyp.cls 3337
            ld e, (hl)		; Hyp.cls 3338
            inc hl		; Hyp.cls 3339
            ld d, (hl)		; Hyp.cls 3340
            ex de, hl		; Hyp.cls 3341
            ld bc, 127		; Hyp.cls 3342
            add hl, bc		; Hyp.cls 3343
            jr c, asm_1_2437_n_fl_s_big		; Hyp.cls 3344
            ld a, h		; Hyp.cls 3345
            cp #40		; Hyp.cls 3346
            jr nc, asm_1_2437_n_fl_s_big		; Hyp.cls 3347
            sla l		; Hyp.cls 3348
            rla		; Hyp.cls 3349
            jr asm_1_2437_n_fl_s_rc		; Hyp.cls 3350
asm_1_2437_n_fl_s_big:		; Hyp.cls 3351
            ld a, 128		; Hyp.cls 3352
asm_1_2437_n_fl_s_rc:		; Hyp.cls 3353
            ex de, hl		; Hyp.cls 3354
            ld (hl), a		; Hyp.cls 3355
            ld b, 3		; Hyp.cls 3356
asm_1_2437_n_fl_s_z1:		; Hyp.cls 3357
            dec hl		; Hyp.cls 3358
            ld (hl), 0		; Hyp.cls 3359
            djnz asm_1_2437_n_fl_s_z1		; Hyp.cls 3360
            ld de, 4		; Hyp.cls 3361
            add hl, de		; Hyp.cls 3362
            ld b, 16		; Hyp.cls 3363
asm_1_2437_n_fl_s_z2:		; Hyp.cls 3364
            ld (hl), 0		; Hyp.cls 3365
            inc hl		; Hyp.cls 3366
            djnz asm_1_2437_n_fl_s_z2		; Hyp.cls 3367
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 3368
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3369
            ld b, 32		; Hyp.cls 3370
asm_1_2437_n_fl_s_put:		; Hyp.cls 3371
            ld a, (de)		; Hyp.cls 3372
            call asm_1_2437_n_fl_poke		; Hyp.cls 3373
            inc hl		; Hyp.cls 3374
            inc de		; Hyp.cls 3375
            djnz asm_1_2437_n_fl_s_put		; Hyp.cls 3376
            ld hl, 63216 + 12		; Hyp.cls 3377
            ld a, (asm_1_2437_n_fl_k)		; Hyp.cls 3378
            call asm_1_2437_n_fl_poke		; Hyp.cls 3379
            jp asm_1_2437_n_fl_ok		; Hyp.cls 3380
asm_1_2437_n_fl_skip:    db 0		; Hyp.cls 3381
asm_1_2437_n_fl_k:       db 0		; Hyp.cls 3382
asm_1_2437_n_fl_cn:      db 0                    ; the folder's entries in the cache (#6000) [3383]
asm_1_2437_n_fl_ranput:                          ; the FCB's r0-r2 = HL [3384]
            ex de, hl		; Hyp.cls 3385
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3386
            ld bc, 33		; Hyp.cls 3387
            add hl, bc		; Hyp.cls 3388
            ld a, e		; Hyp.cls 3389
            call asm_1_2437_n_fl_poke		; Hyp.cls 3390
            inc hl		; Hyp.cls 3391
            ld a, d		; Hyp.cls 3392
            call asm_1_2437_n_fl_poke		; Hyp.cls 3393
            inc hl		; Hyp.cls 3394
            xor a		; Hyp.cls 3395
            jp asm_1_2437_n_fl_poke		; Hyp.cls 3396
; ---- the parts
asm_1_2437_n_fl_inopen:                          ; open fl_name_s to read: carry = done [3398]
            call asm_1_2437_n_fl_plain		; Hyp.cls 3399
            ld hl, asm_1_2437_n_fl_name_s + 1		; Hyp.cls 3400
            ld a, (asm_1_2437_n_fl_name_s)		; Hyp.cls 3401
            ld b, a		; Hyp.cls 3402
            ld de, #4000		; Hyp.cls 3403
            call #BC77              ; CAS IN OPEN [3404]
            di		; Hyp.cls 3405
            ld (asm_1_2437_n_fl_hdr), hl         ; (its header: BDOS 30 #C7) [3406]
            ret		; Hyp.cls 3407
asm_1_2437_n_fl_inclose:		; Hyp.cls 3408
            xor a		; Hyp.cls 3409
            ld (var_hyp_fin), a		; Hyp.cls 3410
            call asm_1_2437_n_fl_plain		; Hyp.cls 3411
            call #BC7A              ; CAS IN CLOSE [3412]
            di		; Hyp.cls 3413
            ret		; Hyp.cls 3414
asm_1_2437_n_fl_rdrec:                           ; read up to fl_n bytes (128) into buf: A = how many (Z [3415]
            call asm_1_2437_n_fl_plain           ; none), HL past them. A #1A is a byte (the soft end of file) [3416]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3417
            ld a, (asm_1_2437_n_fl_n)		; Hyp.cls 3418
            ld b, a		; Hyp.cls 3419
asm_1_2437_n_fl_rr_lp:		; Hyp.cls 3420
            push bc		; Hyp.cls 3421
            push hl		; Hyp.cls 3422
            call #BC80              ; CAS IN CHAR [3423]
            di		; Hyp.cls 3424
            pop hl		; Hyp.cls 3425
            pop bc		; Hyp.cls 3426
            jr c, asm_1_2437_n_fl_rr_b		; Hyp.cls 3427
            cp #1A		; Hyp.cls 3428
            jr nz, asm_1_2437_n_fl_rr_end		; Hyp.cls 3429
asm_1_2437_n_fl_rr_b:		; Hyp.cls 3430
            ld (hl), a		; Hyp.cls 3431
            inc hl		; Hyp.cls 3432
            djnz asm_1_2437_n_fl_rr_lp		; Hyp.cls 3433
asm_1_2437_n_fl_rr_end:		; Hyp.cls 3434
            ld a, (asm_1_2437_n_fl_n)		; Hyp.cls 3435
            sub b		; Hyp.cls 3436
            ld c, a		; Hyp.cls 3437
            ld a, 128		; Hyp.cls 3438
            ld (asm_1_2437_n_fl_n), a            ; (128 again for the next) [3439]
            ld a, c		; Hyp.cls 3440
            or a		; Hyp.cls 3441
            ret		; Hyp.cls 3442
asm_1_2437_n_fl_fits:                            ; HL = a slot address, BC = bytes: NC = all in its 16K page. [3443]
            push hl                 ; Keeps BC, DE, HL [3444]
            ld a, h		; Hyp.cls 3445
            and #3F		; Hyp.cls 3446
            ld h, a		; Hyp.cls 3447
            add hl, bc		; Hyp.cls 3448
            ld a, h		; Hyp.cls 3449
            cp #40		; Hyp.cls 3450
            jr c, asm_1_2437_n_fl_ft_ok		; Hyp.cls 3451
            jr nz, asm_1_2437_n_fl_ft_no		; Hyp.cls 3452
            ld a, l		; Hyp.cls 3453
            or a		; Hyp.cls 3454
            jr nz, asm_1_2437_n_fl_ft_no		; Hyp.cls 3455
asm_1_2437_n_fl_ft_ok:		; Hyp.cls 3456
            pop hl		; Hyp.cls 3457
            or a		; Hyp.cls 3458
            ret		; Hyp.cls 3459
asm_1_2437_n_fl_ft_no:		; Hyp.cls 3460
            pop hl		; Hyp.cls 3461
            scf		; Hyp.cls 3462
            ret		; Hyp.cls 3463
asm_1_2437_n_fl_plain:                           ; the hypervisor's page in the window (the buffers) [3464]
            ld bc, (var_hyp_hps)		; Hyp.cls 3465
            out (c), c		; Hyp.cls 3466
            ret		; Hyp.cls 3467
asm_1_2437_n_fl_name:                            ; fl_name_s = the FCB's file: length, "B:NAME.EXT" [3468]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3469
asm_1_2437_n_fl_namehl:                          ; (HL = an FCB in the slot) [3470]
            ld de, asm_1_2437_n_fl_name_s + 1		; Hyp.cls 3471
            call asm_1_2437_n_fl_peek            ; its drive: 0 = the slot's (or fl_dfl's) [3472]
            or a		; Hyp.cls 3473
            jr nz, asm_1_2437_n_fl_nm_d		; Hyp.cls 3474
            ld a, (asm_1_2437_n_fl_dfl)		; Hyp.cls 3475
            or a		; Hyp.cls 3476
            jr nz, asm_1_2437_n_fl_nm_d		; Hyp.cls 3477
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 3478
            or a		; Hyp.cls 3479
            jr z, asm_1_2437_n_fl_nm_nod		; Hyp.cls 3480
            sub 64		; Hyp.cls 3481
asm_1_2437_n_fl_nm_d:		; Hyp.cls 3482
            add a, 64		; Hyp.cls 3483
            call asm_1_2437_n_fl_pfx             ; "B:", or B's path (UniDOS: "IDE:GAMES/") [3484]
asm_1_2437_n_fl_nm_nod:		; Hyp.cls 3485
            ld b, 11		; Hyp.cls 3486
asm_1_2437_n_fl_nm_lp:		; Hyp.cls 3487
            inc hl		; Hyp.cls 3488
            ld a, b		; Hyp.cls 3489
            cp 3		; Hyp.cls 3490
            jr nz, asm_1_2437_n_fl_nm_c		; Hyp.cls 3491
            ld a, '.'		; Hyp.cls 3492
            ld (de), a		; Hyp.cls 3493
            inc de		; Hyp.cls 3494
asm_1_2437_n_fl_nm_c:		; Hyp.cls 3495
            call asm_1_2437_n_fl_peek		; Hyp.cls 3496
            and #7F		; Hyp.cls 3497
            cp ' ' + 1		; Hyp.cls 3498
            jr c, asm_1_2437_n_fl_nm_sk		; Hyp.cls 3499
            ld (de), a		; Hyp.cls 3500
            inc de		; Hyp.cls 3501
asm_1_2437_n_fl_nm_sk:		; Hyp.cls 3502
            djnz asm_1_2437_n_fl_nm_lp		; Hyp.cls 3503
            ex de, hl		; Hyp.cls 3504
            ld de, asm_1_2437_n_fl_name_s + 1		; Hyp.cls 3505
            or a		; Hyp.cls 3506
            sbc hl, de		; Hyp.cls 3507
            ld a, l		; Hyp.cls 3508
            ld (asm_1_2437_n_fl_name_s), a		; Hyp.cls 3509
            ret		; Hyp.cls 3510
asm_1_2437_n_fl_ok:		; Hyp.cls 3511
            xor a		; Hyp.cls 3512
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 3513
asm_1_2437_n_fp_done:                            ; back to FileCall in main RAM (fp_done) [3514]
            ld sp, (asm_1_2437_n_fp_sp)		; Hyp.cls 3515
            ret		; Hyp.cls 3516
asm_1_2437_n_fl_era:     db "ER", "A" + #80		; Hyp.cls 3517
asm_1_2437_n_fl_rencmd:  db "RE", "N" + #80		; Hyp.cls 3518
asm_1_2437_n_fl_par2:    dw asm_1_2437_n_fl_desc, asm_1_2437_n_fl_desc2		; Hyp.cls 3519
asm_1_2437_n_fl_desc2:   db 0		; Hyp.cls 3520
            dw 0		; Hyp.cls 3521
asm_1_2437_n_fl_dfl:     db 0                    ; fl_name: the drive for an FCB whose own is 0 (rename) [3522]
asm_1_2437_n_fl_par:     dw asm_1_2437_n_fl_desc		; Hyp.cls 3523
asm_1_2437_n_fl_desc:    db 0		; Hyp.cls 3524
            dw 0		; Hyp.cls 3525
asm_1_2437_n_fl_n:       db 128                  ; bytes fl_rdrec reads [3526]
asm_1_2437_n_fl_cnt:     dw 0		; Hyp.cls 3527
asm_1_2437_n_fl_at:      dw 0		; Hyp.cls 3528
asm_1_2437_n_fl_infcb:   dw 0		; Hyp.cls 3529
            db 0                    ; (1: fl_infcb the open's - fl_is) [3530]
asm_1_2437_n_fl_inrec:   dw 0		; Hyp.cls 3531
asm_1_2437_n_fl_want:    dw 0		; Hyp.cls 3532
asm_1_2437_n_fl_outfcb:  dw 0		; Hyp.cls 3533
            db 0		; Hyp.cls 3534
asm_1_2437_n_fl_outrec:  dw 0                    ; the next record written (36) [3535]
asm_1_2437_n_fl_had:     db 0                    ; 35: this slot's read file closed for it [3536]
asm_1_2437_n_fp_sp:      dw 0		; Hyp.cls 3537
; ---- UniDOS: its Ctrl J BIOS command (found once, KL FIND COMMAND) - a drive letter can be a
; path (CD IDE:, CD SD:GAMES ...: any UniDOS device's folder), folders listed (examine). FL_MAP:
; letters A-P, 32 bytes each: the path's length (0 none: the letter itself, "B:"), the path
; ("IDE:GAMES/": a device or logical drive, its folders, the last "/" or ":"). Cleared when
; UniDOS is found, and only set with it: with AMSDOS no letter has a path. Up there with the
; names (48 characters: a path and NAME.EXT), BDOS 132's block, DIR's listing: the FILES.DIR
; cache is #6000-#7BFF (112 entries)
asm_1_2437_n_FL_CMAX:    equ 112                 ; the cache's entries [3545]
asm_1_2437_n_FL_NL:      equ 49                  ; a name: its length, then the characters [3546]
asm_1_2437_n_fl_name_s:  equ #7C00               ; length, then "B:NAME.EXT" (or "IDE:GAMES/NAME.EXT") [3547]
asm_1_2437_n_fl_inname:  equ asm_1_2437_n_fl_name_s + asm_1_2437_n_FL_NL   ; the one being read's (33 going back) [3548]
asm_1_2437_n_fl_new_s:   equ asm_1_2437_n_fl_inname + asm_1_2437_n_FL_NL   ; (23: the new name) [3549]
asm_1_2437_n_FL_UB:      equ #7D00               ; BDOS 132's block (72 bytes) [3550]
asm_1_2437_n_FL_EXK:     equ #7D48               ; the folder DIR lists (its path: length, 31 characters) [3551]
asm_1_2437_n_FL_DATE:    equ #7D68               ; a date examine gives (7), then a name (11) [3552]
asm_1_2437_n_FL_TN:      equ #7D70		; Hyp.cls 3553
asm_1_2437_n_FL_MAP:     equ #7E00		; Hyp.cls 3554
            ASSERT #6000 + asm_1_2437_n_FL_CMAX * 64 <= asm_1_2437_n_fl_name_s, "the search's cache, below the names"		; Hyp.cls 3555
            ASSERT asm_1_2437_n_fl_new_s + asm_1_2437_n_FL_NL <= asm_1_2437_n_FL_UB, "the names, below BDOS 132's block"		; Hyp.cls 3556
            ASSERT (asm_1_2437_n_FL_MAP & 255) = 0, "asm_1_2437_n_FL_MAP: a page's start (asm_1_2437_n_fl_mapa)"		; Hyp.cls 3557
asm_1_2437_n_fl_cjf:     db 0                    ; 0: not looked for yet, 1: UniDOS, 2: none [3558]
asm_1_2437_n_fl_cj:      dw 0                    ; Ctrl J's far address (address, ROM) [3559]
            db 0		; Hyp.cls 3560
asm_1_2437_n_fl_cjn:     db #8A                  ; (its name) [3561]
asm_1_2437_n_fl_exv:     db 0                    ; FL_EXK's listing is the one UniDOS examines now ... [3562]
asm_1_2437_n_fl_exi:     dw 0                    ; ... at this entry next [3563]
asm_1_2437_n_fl_ue:      dw 0		; Hyp.cls 3564
; carry: UniDOS here (the first time: looked for, the paths cleared)
asm_1_2437_n_fl_uni:		; Hyp.cls 3566
            ld a, (asm_1_2437_n_fl_cjf)		; Hyp.cls 3567
            cp 1		; Hyp.cls 3568
            jr z, asm_1_2437_n_fl_un_y		; Hyp.cls 3569
            or a		; Hyp.cls 3570
            ret nz                  ; (2: none - NC) [3571]
            ld hl, asm_1_2437_n_fl_cjn		; Hyp.cls 3572
            call #BCD4              ; KL FIND COMMAND: C = its ROM, HL = its address [3573]
            di		; Hyp.cls 3574
            ld a, 2		; Hyp.cls 3575
            jr nc, asm_1_2437_n_fl_un_s		; Hyp.cls 3576
            ld (asm_1_2437_n_fl_cj), hl		; Hyp.cls 3577
            ld a, c		; Hyp.cls 3578
            ld (asm_1_2437_n_fl_cj + 2), a		; Hyp.cls 3579
            ld hl, asm_1_2437_n_FL_MAP		; Hyp.cls 3580
            ld de, asm_1_2437_n_FL_MAP + 1		; Hyp.cls 3581
            ld bc, 511		; Hyp.cls 3582
            ld (hl), 0		; Hyp.cls 3583
            ldir		; Hyp.cls 3584
            ld a, 1		; Hyp.cls 3585
asm_1_2437_n_fl_un_s:		; Hyp.cls 3586
            ld (asm_1_2437_n_fl_cjf), a		; Hyp.cls 3587
            jr asm_1_2437_n_fl_uni		; Hyp.cls 3588
asm_1_2437_n_fl_un_y:		; Hyp.cls 3589
            scf		; Hyp.cls 3590
            ret		; Hyp.cls 3591
; Ctrl J command C (the other registers its input; its output back)
asm_1_2437_n_fl_cjc:		; Hyp.cls 3593
            rst #18                 ; (RST 3: a far call) [3594]
            dw asm_1_2437_n_fl_cj		; Hyp.cls 3595
            di		; Hyp.cls 3596
            ret		; Hyp.cls 3597
; A = a drive letter: HL = its FL_MAP entry, A = its path's length (Z: none). Carry: not A-P,
; or no UniDOS (no paths). A, HL only
asm_1_2437_n_fl_mapa:		; Hyp.cls 3600
            sub 'A'		; Hyp.cls 3601
            cp 16		; Hyp.cls 3602
            ccf		; Hyp.cls 3603
            ret c		; Hyp.cls 3604
            ld l, a		; Hyp.cls 3605
            ld a, (asm_1_2437_n_fl_cjf)		; Hyp.cls 3606
            cp 1		; Hyp.cls 3607
            scf		; Hyp.cls 3608
            ret nz		; Hyp.cls 3609
            ld h, 0		; Hyp.cls 3610
            add hl, hl		; Hyp.cls 3611
            add hl, hl		; Hyp.cls 3612
            add hl, hl		; Hyp.cls 3613
            add hl, hl		; Hyp.cls 3614
            add hl, hl		; Hyp.cls 3615
            ld a, h		; Hyp.cls 3616
            add a, asm_1_2437_n_FL_MAP / 256		; Hyp.cls 3617
            ld h, a		; Hyp.cls 3618
            ld a, (hl)		; Hyp.cls 3619
            or a		; Hyp.cls 3620
            ret		; Hyp.cls 3621
; A = a drive letter: "B:" at DE, or its path - DE past it (BC, HL kept). Without UniDOS the
; boot drive's letter is left off (the bare name: the current drive's): the M4's ROM knows no
; drive letters - "A:KERNEL.CYB" isn't found there. With UniDOS "A:" stays: it's A's own folder
; (IDE:CYBORGOS ...) there, and DIR's listings need it
asm_1_2437_n_fl_pfx:		; Hyp.cls 3626
            push af		; Hyp.cls 3627
            call asm_1_2437_n_fl_pfxm		; Hyp.cls 3628
            jr nz, asm_1_2437_n_fl_px_d		; Hyp.cls 3629
            push bc		; Hyp.cls 3630
            push de		; Hyp.cls 3631
            push hl		; Hyp.cls 3632
            call asm_1_2437_n_fl_uni             ; (carry: UniDOS - looked for the first time) [3633]
            pop hl		; Hyp.cls 3634
            pop de		; Hyp.cls 3635
            pop bc		; Hyp.cls 3636
            jr c, asm_1_2437_n_fl_px_u		; Hyp.cls 3637
            pop af		; Hyp.cls 3638
            push hl		; Hyp.cls 3639
            ld hl, var_hyp_svbd		; Hyp.cls 3640
            cp (hl)		; Hyp.cls 3641
            pop hl		; Hyp.cls 3642
            ret z		; Hyp.cls 3643
            jr asm_1_2437_n_fl_px_l		; Hyp.cls 3644
asm_1_2437_n_fl_px_u:		; Hyp.cls 3645
            pop af		; Hyp.cls 3646
asm_1_2437_n_fl_px_l:		; Hyp.cls 3647
            ld (de), a		; Hyp.cls 3648
            inc de		; Hyp.cls 3649
            ld a, ':'		; Hyp.cls 3650
            ld (de), a		; Hyp.cls 3651
            inc de		; Hyp.cls 3652
            ret		; Hyp.cls 3653
asm_1_2437_n_fl_px_d:		; Hyp.cls 3654
            pop af		; Hyp.cls 3655
            ret		; Hyp.cls 3656
; ... its path only, if it has one (NZ; Z: none, nothing put)
asm_1_2437_n_fl_pfxm:		; Hyp.cls 3658
            push hl		; Hyp.cls 3659
            call asm_1_2437_n_fl_mapa		; Hyp.cls 3660
            jr c, asm_1_2437_n_fl_pm_no		; Hyp.cls 3661
            jr z, asm_1_2437_n_fl_pm_no		; Hyp.cls 3662
            push bc		; Hyp.cls 3663
            ld c, a		; Hyp.cls 3664
            ld b, 0		; Hyp.cls 3665
            inc hl		; Hyp.cls 3666
            ldir		; Hyp.cls 3667
            pop bc		; Hyp.cls 3668
            or a		; Hyp.cls 3669
            jr asm_1_2437_n_fl_pm_r		; Hyp.cls 3670
asm_1_2437_n_fl_pm_no:		; Hyp.cls 3671
            xor a		; Hyp.cls 3672
asm_1_2437_n_fl_pm_r:		; Hyp.cls 3673
            pop hl		; Hyp.cls 3674
            ret		; Hyp.cls 3675
asm_1_2437_n_fl_nlen:                            ; fl_name_s's length: its characters end at DE [3676]
            ld hl, -(asm_1_2437_n_fl_name_s + 1)		; Hyp.cls 3677
            add hl, de		; Hyp.cls 3678
            ld a, l		; Hyp.cls 3679
            ld (asm_1_2437_n_fl_name_s), a		; Hyp.cls 3680
            ret		; Hyp.cls 3681
; the folder whose path is at fl_name_s + 1 to DE (fl_exdir2: fl_name_s, its length set)
; examined (Ctrl J 12): Z its listing ready (examine next: Ctrl J 13), NZ no UniDOS, a drive
; it can't examine (AMSDOS's floppies), not a folder
asm_1_2437_n_fl_exdir:		; Hyp.cls 3685
            call asm_1_2437_n_fl_nlen		; Hyp.cls 3686
asm_1_2437_n_fl_exdir2:		; Hyp.cls 3687
            call asm_1_2437_n_fl_uni		; Hyp.cls 3688
            jr nc, asm_1_2437_n_fl_ed_no		; Hyp.cls 3689
            xor a		; Hyp.cls 3690
            ld (asm_1_2437_n_fl_exv), a		; Hyp.cls 3691
            ld hl, asm_1_2437_n_fl_name_s		; Hyp.cls 3692
            ld b, (hl)		; Hyp.cls 3693
            inc hl		; Hyp.cls 3694
            ld ix, asm_1_2437_n_FL_DATE		; Hyp.cls 3695
            ld c, 12		; Hyp.cls 3696
            call asm_1_2437_n_fl_cjc		; Hyp.cls 3697
            ret c		; Hyp.cls 3698
asm_1_2437_n_fl_ed_no:		; Hyp.cls 3699
            ld a, 254               ; (254: no UniDOS, or a drive it can't examine) [3700]
            or a		; Hyp.cls 3701
            ret		; Hyp.cls 3702
; ---- 30: CP/M's set file attributes - not done here (255) - unless the block at DE (72 bytes)
; is CyborgOS's UniDOS call (CD, DIR): Byte(0) #C0 + the call (an FCB's drive byte is 0-16:
; never that), Byte(1) a drive letter (A-P). 255: no UniDOS (or a bad block). So Main sends it
; here with the other file calls, nothing of its own
;   0  UniDOS here: 0
;   1  the letter's path to Byte(2) (its length - 0 none -, the path)
;   2  the letter's path from Byte(2) (length, 31 at most - a "/" put at its end if it has no
;      "/" or ":" there -; 0: none, the letter itself again): it must be a folder (examined;
;      a drive UniDOS can't examine - DFA:, DFB:, AMSDOS's floppies - is taken as it is):
;      0 set, else UniDOS's error (not 0; 254 a drive it can't examine - a floppy AMSDOS has)
;   3  the devices (Ctrl J 1): 64 bytes at Byte(2) (names, the last character + #80, 255 the end)
;   4  a device (Ctrl J 2): its name at Byte(2) (the last character + #80) - 64 bytes at
;      Byte(8): the status (bit 0 there, 1 folders, 2 read only, 3 removable, 4 a stream, 5
;      the new API), -, free K (4 bytes), all K (4), the description (the last + #80)
;   5  the letter's folder's entry Word(2) (0 the first): Byte(4) its protection bits (bit 0
;      read only, 1 hidden, 2 system, 4 a folder), Byte(5-8) its size, Byte(9-15) its date (year
;      word, month, day, hours, minutes, seconds), Byte(16-26) its name (8 + 3): 0; 1 no more.
;      Byte(1) 0: the folder's path at Byte(28) (length, path) instead. One after another
;      (0, 1, 2 ...) each is the next examined, else the folder is examined again to it
;   6  a folder made: its path at Byte(2) (length, path ending "/": "IDE:GAMES/NEW/"): 0, else
;      UniDOS's error (255 also while a file is being written)
;   7  the header of the file this slot reads (the disc ROM's copy, 69 bytes - UniDOS's made-up
;      one for a file with none: its 24 bit length at 64 #800000) at Byte(2): 0; 255 none open
asm_1_2437_n_fl_unicall:		; Hyp.cls 3726
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3727
            ld de, asm_1_2437_n_FL_UB		; Hyp.cls 3728
            ld b, 72		; Hyp.cls 3729
asm_1_2437_n_fl_uc_in:		; Hyp.cls 3730
            call asm_1_2437_n_fl_peek		; Hyp.cls 3731
            ld (de), a		; Hyp.cls 3732
            inc hl		; Hyp.cls 3733
            inc de		; Hyp.cls 3734
            djnz asm_1_2437_n_fl_uc_in		; Hyp.cls 3735
            ld a, (asm_1_2437_n_FL_UB)		; Hyp.cls 3736
            sub #C0		; Hyp.cls 3737
            cp 9		; Hyp.cls 3738
            jp nc, asm_1_2437_n_fp_done          ; (CP/M's 30) [3739]
            ld (asm_1_2437_n_FL_UB), a		; Hyp.cls 3740
            call asm_1_2437_n_fl_uni		; Hyp.cls 3741
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3742
            ld a, (asm_1_2437_n_FL_UB)		; Hyp.cls 3743
            or a		; Hyp.cls 3744
            jp z, asm_1_2437_n_fl_ok		; Hyp.cls 3745
            dec a		; Hyp.cls 3746
            jp z, asm_1_2437_n_fl_uc_get		; Hyp.cls 3747
            dec a		; Hyp.cls 3748
            jp z, asm_1_2437_n_fl_uc_set		; Hyp.cls 3749
            dec a		; Hyp.cls 3750
            jp z, asm_1_2437_n_fl_uc_dev		; Hyp.cls 3751
            dec a		; Hyp.cls 3752
            jp z, asm_1_2437_n_fl_uc_inf		; Hyp.cls 3753
            dec a		; Hyp.cls 3754
            jp z, asm_1_2437_n_fl_uc_dir		; Hyp.cls 3755
            dec a		; Hyp.cls 3756
            jr z, asm_1_2437_n_fl_uc_md		; Hyp.cls 3757
            cp 2		; Hyp.cls 3758
            jr z, asm_1_2437_n_fl_uc_yes		; Hyp.cls 3759
            ld a, (var_hyp_fin)           ; 7: the header of the file this slot reads (the disc ROM's, [3760]
            ld hl, asm_1_2437_n_fl_slot          ; from CAS IN OPEN: 69 bytes) to Byte(2) [3761]
            cp (hl)		; Hyp.cls 3762
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 3763
            ld hl, (asm_1_2437_n_fl_hdr)		; Hyp.cls 3764
            ld de, asm_1_2437_n_FL_UB + 2		; Hyp.cls 3765
            ld bc, 69		; Hyp.cls 3766
            ldir		; Hyp.cls 3767
            xor a		; Hyp.cls 3768
            ld b, 71		; Hyp.cls 3769
            jp asm_1_2437_n_fl_uc_back		; Hyp.cls 3770
asm_1_2437_n_fl_hdr:     dw 0		; Hyp.cls 3771
asm_1_2437_n_fl_uc_yes:                          ; 8: the next delete (19) may take a folder (RMDIR's) [3772]
            ld a, 1		; Hyp.cls 3773
            ld (asm_1_2437_n_fl_yes), a		; Hyp.cls 3774
            jp asm_1_2437_n_fl_ok		; Hyp.cls 3775
asm_1_2437_n_fl_yes:     db 0		; Hyp.cls 3776
asm_1_2437_n_fl_uc_md:                           ; 6: a folder made (CAS OUT OPEN, the path ending "/") [3777]
            ld a, (var_hyp_fout)		; Hyp.cls 3778
            or a		; Hyp.cls 3779
            jp nz, asm_1_2437_n_fp_done		; Hyp.cls 3780
            ld hl, asm_1_2437_n_FL_UB + 2		; Hyp.cls 3781
            ld a, (hl)		; Hyp.cls 3782
            or a		; Hyp.cls 3783
            jp z, asm_1_2437_n_fp_done		; Hyp.cls 3784
            ld b, a		; Hyp.cls 3785
            inc hl		; Hyp.cls 3786
            ld de, #4800		; Hyp.cls 3787
            call #BC8C              ; CAS OUT OPEN [3788]
            di		; Hyp.cls 3789
            jr nc, asm_1_2437_n_fl_md_nc		; Hyp.cls 3790
            call #BC92              ; (a file: CAS OUT ABANDON - not made) [3791]
            di		; Hyp.cls 3792
            ld a, 1		; Hyp.cls 3793
            jr asm_1_2437_n_fl_md_r		; Hyp.cls 3794
asm_1_2437_n_fl_md_nc:		; Hyp.cls 3795
            and #7F		; Hyp.cls 3796
            cp #17                  ; (DSK_ERR_DIRECTORY_FOUND: made) [3797]
            jp z, asm_1_2437_n_fl_ok		; Hyp.cls 3798
            or a		; Hyp.cls 3799
            jr nz, asm_1_2437_n_fl_md_r		; Hyp.cls 3800
            inc a		; Hyp.cls 3801
asm_1_2437_n_fl_md_r:		; Hyp.cls 3802
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 3803
            jp asm_1_2437_n_fp_done		; Hyp.cls 3804
asm_1_2437_n_fl_uc_back:                         ; A the answer, the block's first B bytes back to the slot [3805]
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 3806
            ld a, (asm_1_2437_n_FL_UB)		; Hyp.cls 3807
            add a, #C0		; Hyp.cls 3808
            ld (asm_1_2437_n_FL_UB), a		; Hyp.cls 3809
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3810
            ld de, asm_1_2437_n_FL_UB		; Hyp.cls 3811
asm_1_2437_n_fl_uc_out:		; Hyp.cls 3812
            ld a, (de)		; Hyp.cls 3813
            call asm_1_2437_n_fl_poke		; Hyp.cls 3814
            inc hl		; Hyp.cls 3815
            inc de		; Hyp.cls 3816
            djnz asm_1_2437_n_fl_uc_out		; Hyp.cls 3817
            jp asm_1_2437_n_fp_done		; Hyp.cls 3818
asm_1_2437_n_fl_uc_get:		; Hyp.cls 3819
            ld a, (asm_1_2437_n_FL_UB + 1)		; Hyp.cls 3820
            call asm_1_2437_n_fl_mapa		; Hyp.cls 3821
            jp c, asm_1_2437_n_fp_done		; Hyp.cls 3822
            ld de, asm_1_2437_n_FL_UB + 2		; Hyp.cls 3823
            ld c, (hl)		; Hyp.cls 3824
            ld b, 0		; Hyp.cls 3825
            inc bc		; Hyp.cls 3826
            ldir		; Hyp.cls 3827
            xor a		; Hyp.cls 3828
            ld b, 34		; Hyp.cls 3829
            jr asm_1_2437_n_fl_uc_back		; Hyp.cls 3830
asm_1_2437_n_fl_uc_dev:		; Hyp.cls 3831
            ld de, asm_1_2437_n_FL_UB + 2		; Hyp.cls 3832
            ld c, 1		; Hyp.cls 3833
            call asm_1_2437_n_fl_cjc		; Hyp.cls 3834
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3835
            xor a		; Hyp.cls 3836
            ld b, 66		; Hyp.cls 3837
            jr asm_1_2437_n_fl_uc_back		; Hyp.cls 3838
asm_1_2437_n_fl_uc_inf:		; Hyp.cls 3839
            ld hl, asm_1_2437_n_FL_UB + 2		; Hyp.cls 3840
            ld de, asm_1_2437_n_FL_UB + 8		; Hyp.cls 3841
            ld c, 2		; Hyp.cls 3842
            call asm_1_2437_n_fl_cjc		; Hyp.cls 3843
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3844
            xor a		; Hyp.cls 3845
            ld b, 72		; Hyp.cls 3846
            jr asm_1_2437_n_fl_uc_back		; Hyp.cls 3847
asm_1_2437_n_fl_uc_set:		; Hyp.cls 3848
            ld a, (asm_1_2437_n_FL_UB + 1)		; Hyp.cls 3849
            call asm_1_2437_n_fl_mapa		; Hyp.cls 3850
            jp c, asm_1_2437_n_fp_done		; Hyp.cls 3851
            ld (asm_1_2437_n_fl_ue), hl		; Hyp.cls 3852
            xor a		; Hyp.cls 3853
            ld (asm_1_2437_n_fl_exv), a		; Hyp.cls 3854
            ld a, (asm_1_2437_n_FL_UB + 2)		; Hyp.cls 3855
            or a		; Hyp.cls 3856
            jr z, asm_1_2437_n_fl_us_put         ; none: the letter itself again [3857]
            cp 32		; Hyp.cls 3858
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3859
            ld b, a		; Hyp.cls 3860
            ld hl, asm_1_2437_n_FL_UB + 3		; Hyp.cls 3861
asm_1_2437_n_fl_us_up:                           ; capitals [3862]
            ld a, (hl)		; Hyp.cls 3863
            cp 'a'		; Hyp.cls 3864
            jr c, asm_1_2437_n_fl_us_c		; Hyp.cls 3865
            cp 'z' + 1		; Hyp.cls 3866
            jr nc, asm_1_2437_n_fl_us_c		; Hyp.cls 3867
            sub 32		; Hyp.cls 3868
            ld (hl), a		; Hyp.cls 3869
asm_1_2437_n_fl_us_c:		; Hyp.cls 3870
            inc hl		; Hyp.cls 3871
            djnz asm_1_2437_n_fl_us_up		; Hyp.cls 3872
            dec hl		; Hyp.cls 3873
            ld a, (hl)		; Hyp.cls 3874
            cp ':'		; Hyp.cls 3875
            jr z, asm_1_2437_n_fl_us_ex		; Hyp.cls 3876
            cp '/'		; Hyp.cls 3877
            jr z, asm_1_2437_n_fl_us_ex		; Hyp.cls 3878
            ld a, (asm_1_2437_n_FL_UB + 2)		; Hyp.cls 3879
            cp 31		; Hyp.cls 3880
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3881
            inc a		; Hyp.cls 3882
            ld (asm_1_2437_n_FL_UB + 2), a		; Hyp.cls 3883
            inc hl		; Hyp.cls 3884
            ld (hl), '/'		; Hyp.cls 3885
asm_1_2437_n_fl_us_ex:		; Hyp.cls 3886
            ld hl, asm_1_2437_n_FL_UB + 2        ; a folder? [3887]
            ld de, asm_1_2437_n_fl_name_s		; Hyp.cls 3888
            ld bc, 32		; Hyp.cls 3889
            ldir		; Hyp.cls 3890
            call asm_1_2437_n_fl_exdir2		; Hyp.cls 3891
            jr z, asm_1_2437_n_fl_us_put		; Hyp.cls 3892
            cp 254		; Hyp.cls 3893
            jr z, asm_1_2437_n_fl_us_put         ; (a floppy AMSDOS runs - DFA:, DFB: - can't be examined: taken) [3894]
            or a		; Hyp.cls 3895
            jr nz, asm_1_2437_n_fl_us_err		; Hyp.cls 3896
            inc a		; Hyp.cls 3897
asm_1_2437_n_fl_us_err:		; Hyp.cls 3898
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 3899
            jp asm_1_2437_n_fp_done		; Hyp.cls 3900
asm_1_2437_n_fl_us_put:		; Hyp.cls 3901
            ld hl, asm_1_2437_n_FL_UB + 2		; Hyp.cls 3902
            ld de, (asm_1_2437_n_fl_ue)		; Hyp.cls 3903
            ld bc, 32		; Hyp.cls 3904
            ldir		; Hyp.cls 3905
            jp asm_1_2437_n_fl_ok		; Hyp.cls 3906
asm_1_2437_n_fl_uc_dir:		; Hyp.cls 3907
            ld de, asm_1_2437_n_fl_name_s + 1    ; the folder's path [3908]
            ld a, (asm_1_2437_n_FL_UB + 1)		; Hyp.cls 3909
            or a		; Hyp.cls 3910
            jr z, asm_1_2437_n_fl_ud_p		; Hyp.cls 3911
            call asm_1_2437_n_fl_pfx		; Hyp.cls 3912
            jr asm_1_2437_n_fl_ud_k		; Hyp.cls 3913
asm_1_2437_n_fl_ud_p:		; Hyp.cls 3914
            ld hl, asm_1_2437_n_FL_UB + 28		; Hyp.cls 3915
            ld a, (hl)		; Hyp.cls 3916
            cp 32		; Hyp.cls 3917
            jp nc, asm_1_2437_n_fp_done		; Hyp.cls 3918
            ld c, a		; Hyp.cls 3919
            ld b, 0		; Hyp.cls 3920
            inc hl		; Hyp.cls 3921
            ldir		; Hyp.cls 3922
asm_1_2437_n_fl_ud_k:		; Hyp.cls 3923
            call asm_1_2437_n_fl_nlen		; Hyp.cls 3924
            ld hl, asm_1_2437_n_fl_name_s        ; the same folder, still the one examined, at this entry: [3925]
            ld de, asm_1_2437_n_FL_EXK           ; on from there [3926]
            ld a, (asm_1_2437_n_fl_exv)		; Hyp.cls 3927
            or a		; Hyp.cls 3928
            jr z, asm_1_2437_n_fl_ud_new		; Hyp.cls 3929
            ld a, (hl)		; Hyp.cls 3930
            inc a		; Hyp.cls 3931
            ld b, a		; Hyp.cls 3932
asm_1_2437_n_fl_ud_cmp:		; Hyp.cls 3933
            ld a, (de)		; Hyp.cls 3934
            cp (hl)		; Hyp.cls 3935
            jr nz, asm_1_2437_n_fl_ud_new		; Hyp.cls 3936
            inc hl		; Hyp.cls 3937
            inc de		; Hyp.cls 3938
            djnz asm_1_2437_n_fl_ud_cmp		; Hyp.cls 3939
            ld hl, (asm_1_2437_n_fl_exi)		; Hyp.cls 3940
            ld de, (asm_1_2437_n_FL_UB + 2)		; Hyp.cls 3941
            or a		; Hyp.cls 3942
            sbc hl, de		; Hyp.cls 3943
            jr z, asm_1_2437_n_fl_ud_next		; Hyp.cls 3944
asm_1_2437_n_fl_ud_new:		; Hyp.cls 3945
            ld hl, asm_1_2437_n_fl_name_s		; Hyp.cls 3946
            ld de, asm_1_2437_n_FL_EXK		; Hyp.cls 3947
            ld bc, 32		; Hyp.cls 3948
            ldir		; Hyp.cls 3949
            call asm_1_2437_n_fl_exdir2		; Hyp.cls 3950
            jr z, asm_1_2437_n_fl_ud_ok		; Hyp.cls 3951
            or a		; Hyp.cls 3952
            jr nz, asm_1_2437_n_fl_us_err		; Hyp.cls 3953
            inc a		; Hyp.cls 3954
            jr asm_1_2437_n_fl_us_err		; Hyp.cls 3955
asm_1_2437_n_fl_ud_ok:		; Hyp.cls 3956
            ld hl, 0		; Hyp.cls 3957
            ld (asm_1_2437_n_fl_exi), hl		; Hyp.cls 3958
            ld a, 1		; Hyp.cls 3959
            ld (asm_1_2437_n_fl_exv), a		; Hyp.cls 3960
asm_1_2437_n_fl_ud_skip:                         ; on to entry Word(2) [3961]
            ld hl, (asm_1_2437_n_fl_exi)		; Hyp.cls 3962
            ld de, (asm_1_2437_n_FL_UB + 2)		; Hyp.cls 3963
            or a		; Hyp.cls 3964
            sbc hl, de		; Hyp.cls 3965
            jr z, asm_1_2437_n_fl_ud_next		; Hyp.cls 3966
            ld hl, asm_1_2437_n_FL_TN		; Hyp.cls 3967
            ld ix, asm_1_2437_n_FL_DATE		; Hyp.cls 3968
            ld c, 13		; Hyp.cls 3969
            call asm_1_2437_n_fl_cjc		; Hyp.cls 3970
            jr nc, asm_1_2437_n_fl_ud_end		; Hyp.cls 3971
            jr nz, asm_1_2437_n_fl_ud_end		; Hyp.cls 3972
            ld hl, (asm_1_2437_n_fl_exi)		; Hyp.cls 3973
            inc hl		; Hyp.cls 3974
            ld (asm_1_2437_n_fl_exi), hl		; Hyp.cls 3975
            jr asm_1_2437_n_fl_ud_skip		; Hyp.cls 3976
asm_1_2437_n_fl_ud_next:		; Hyp.cls 3977
            ld hl, asm_1_2437_n_FL_UB + 16		; Hyp.cls 3978
            ld ix, asm_1_2437_n_FL_UB + 9		; Hyp.cls 3979
            ld c, 13		; Hyp.cls 3980
            call asm_1_2437_n_fl_cjc		; Hyp.cls 3981
            jr nc, asm_1_2437_n_fl_ud_end		; Hyp.cls 3982
            jr nz, asm_1_2437_n_fl_ud_end		; Hyp.cls 3983
            ld (asm_1_2437_n_FL_UB + 4), a		; Hyp.cls 3984
            ld (asm_1_2437_n_FL_UB + 5), de		; Hyp.cls 3985
            ld (asm_1_2437_n_FL_UB + 7), bc		; Hyp.cls 3986
            ld hl, (asm_1_2437_n_fl_exi)		; Hyp.cls 3987
            inc hl		; Hyp.cls 3988
            ld (asm_1_2437_n_fl_exi), hl		; Hyp.cls 3989
            xor a		; Hyp.cls 3990
            ld b, 28		; Hyp.cls 3991
            jp asm_1_2437_n_fl_uc_back		; Hyp.cls 3992
asm_1_2437_n_fl_ud_end:		; Hyp.cls 3993
            xor a		; Hyp.cls 3994
            ld (asm_1_2437_n_fl_exv), a		; Hyp.cls 3995
            inc a		; Hyp.cls 3996
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 3997
            jp asm_1_2437_n_fp_done		; Hyp.cls 3998
asm_1_2437_n_fp_end:		; Hyp.cls 3999
            ASSERT asm_1_2437_n_fp_end <= #6000, "FileCall's page code: below the search's cache (#6000)"		; Hyp.cls 4000
; ---- the service page's code (window data from #6000, copied there by FileCall 99)
            ds #6000 - $		; Hyp.cls 4218
asm_1_4086_n_sv_go:		; Hyp.cls 4219
            ld (asm_1_4086_n_sv_sp), sp		; Hyp.cls 4220
            ld hl, (var_hyp_svc_p)            ; p 0: slot t's claims freed (Main's FilesShut) [4221]
            ld a, h		; Hyp.cls 4222
            or l		; Hyp.cls 4223
            jp z, asm_1_4086_n_sv_cfree		; Hyp.cls 4224
            ld hl, (var_hyp_svc_p)            ; the request (16 bytes) from the slot [4225]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 4226
            call asm_1_4086_n_sv_sw		; Hyp.cls 4227
            push bc		; Hyp.cls 4228
            pop ix		; Hyp.cls 4229
            ld iy, (var_hyp_svp)		; Hyp.cls 4230
            ld de, asm_1_4086_n_sv_blk		; Hyp.cls 4231
            ld a, 16		; Hyp.cls 4232
            call asm_1_4086_n_sv_dx		; Hyp.cls 4233
            ld hl, (asm_1_4086_n_sv_blk + 8)     ; how many: 2K at most [4234]
            bit 7, h		; Hyp.cls 4235
            jr nz, asm_1_4086_n_sv_n2		; Hyp.cls 4236
            ld de, 2049		; Hyp.cls 4237
            or a		; Hyp.cls 4238
            sbc hl, de		; Hyp.cls 4239
            add hl, de		; Hyp.cls 4240
            jr c, asm_1_4086_n_sv_n1		; Hyp.cls 4241
asm_1_4086_n_sv_n2:		; Hyp.cls 4242
            ld hl, 2048		; Hyp.cls 4243
asm_1_4086_n_sv_n1:		; Hyp.cls 4244
            ld (asm_1_4086_n_sv_n), hl		; Hyp.cls 4245
            xor a		; Hyp.cls 4246
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 4247
            ld a, 2                 ; (the copies to the slot: its bank) [4248]
            ld (asm_1_4086_n_sv_dk), a		; Hyp.cls 4249
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 4250
            ld (asm_1_4086_n_sv_ds), hl		; Hyp.cls 4251
            ld hl, (asm_1_4086_n_sv_blk + 6)		; Hyp.cls 4252
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4253
            ld a, (asm_1_4086_n_sv_blk)		; Hyp.cls 4254
            cp 10		; Hyp.cls 4255
            jp z, asm_1_4086_n_sv_mem		; Hyp.cls 4256
            cp 11		; Hyp.cls 4257
            jp z, asm_1_4086_n_sv_ptr		; Hyp.cls 4258
            cp 13		; Hyp.cls 4259
            jp z, asm_1_4086_n_sv_store		; Hyp.cls 4260
            cp 14		; Hyp.cls 4261
            jp z, asm_1_4086_n_sv_store		; Hyp.cls 4262
            cp 15		; Hyp.cls 4263
            jp z, asm_1_4086_n_sv_tab		; Hyp.cls 4264
            cp 16		; Hyp.cls 4265
            jp c, asm_1_4086_n_sv_err		; Hyp.cls 4266
            cp 20		; Hyp.cls 4267
            jp c, asm_1_4086_n_sv_claim		; Hyp.cls 4268
            cp 28		; Hyp.cls 4269
            jp c, asm_1_4086_n_sv_net		; Hyp.cls 4270
            cp 34		; Hyp.cls 4271
            jp c, asm_1_4086_n_sv_port		; Hyp.cls 4272
            jp z, asm_1_4086_n_pt_list		; Hyp.cls 4273
asm_1_4086_n_sv_err:		; Hyp.cls 4274
            ld sp, (asm_1_4086_n_sv_sp)		; Hyp.cls 4275
            ld a, 255		; Hyp.cls 4276
            ret		; Hyp.cls 4277
asm_1_4086_n_sv_ok:		; Hyp.cls 4278
            ld sp, (asm_1_4086_n_sv_sp)		; Hyp.cls 4279
            xor a		; Hyp.cls 4280
            ret		; Hyp.cls 4281
; 10: memory
asm_1_4086_n_sv_mem:		; Hyp.cls 4283
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 4284
            cp 4		; Hyp.cls 4285
            jr z, asm_1_4086_n_sv_m4             ; 4: the caller's Word(6) into slot Word(2) at Word(4) [4286]
            ld hl, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 4287
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 4288
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 4289
            or a		; Hyp.cls 4290
            jr nz, asm_1_4086_n_sv_m1		; Hyp.cls 4291
            ld de, (mem_count)      ; 0: a page (below Pages) [4292]
            push hl		; Hyp.cls 4293
            or a		; Hyp.cls 4294
            sbc hl, de		; Hyp.cls 4295
            pop hl		; Hyp.cls 4296
            jp nc, asm_1_4086_n_sv_err		; Hyp.cls 4297
            call asm_1_4086_n_sv_pgset		; Hyp.cls 4298
            ld (asm_1_4086_n_sv_ss), bc		; Hyp.cls 4299
            ld a, 1		; Hyp.cls 4300
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 4301
            jr asm_1_4086_n_sv_mgo		; Hyp.cls 4302
asm_1_4086_n_sv_m1:		; Hyp.cls 4303
            dec a		; Hyp.cls 4304
            jr nz, asm_1_4086_n_sv_m2		; Hyp.cls 4305
            ld (asm_1_4086_n_sv_ss), hl          ; 1: a ROM [4306]
            ld a, 1		; Hyp.cls 4307
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 4308
            ld a, 3		; Hyp.cls 4309
            jr asm_1_4086_n_sv_mgo1		; Hyp.cls 4310
asm_1_4086_n_sv_m2:		; Hyp.cls 4311
            dec a		; Hyp.cls 4312
            jr nz, asm_1_4086_n_sv_m3		; Hyp.cls 4313
            ld a, 4                 ; 2: main RAM [4314]
            jr asm_1_4086_n_sv_mgo1		; Hyp.cls 4315
asm_1_4086_n_sv_m3:		; Hyp.cls 4316
            dec a		; Hyp.cls 4317
            jp nz, asm_1_4086_n_sv_err		; Hyp.cls 4318
            call asm_1_4086_n_sv_slot            ; 3: a slot's memory (one in use) [4319]
            jp z, asm_1_4086_n_sv_err		; Hyp.cls 4320
            ld (asm_1_4086_n_sv_ss), de		; Hyp.cls 4321
            ld a, 2		; Hyp.cls 4322
            jr asm_1_4086_n_sv_mgo1		; Hyp.cls 4323
asm_1_4086_n_sv_mgo:		; Hyp.cls 4324
            ld a, 1		; Hyp.cls 4325
asm_1_4086_n_sv_mgo1:		; Hyp.cls 4326
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 4327
            call asm_1_4086_n_sv_copy		; Hyp.cls 4328
            jr asm_1_4086_n_sv_ok		; Hyp.cls 4329
; 10 Byte(1) 4: the caller's own Word(6) written into slot Word(2) at Word(4), Word(8) bytes
asm_1_4086_n_sv_m4:		; Hyp.cls 4331
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 4332
            call asm_1_4086_n_sv_slot            ; the target slot (one in use): DE its RAM setting [4333]
            jp z, asm_1_4086_n_sv_err		; Hyp.cls 4334
            ld (asm_1_4086_n_sv_ds), de          ; dest: that slot's bank, at Word(4) [4335]
            ld a, 2		; Hyp.cls 4336
            ld (asm_1_4086_n_sv_dk), a		; Hyp.cls 4337
            ld hl, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 4338
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4339
            ld hl, (var_hyp_svc_setting)      ; source: the caller's bank, at Word(6) [4340]
            ld (asm_1_4086_n_sv_ss), hl		; Hyp.cls 4341
            ld a, 2		; Hyp.cls 4342
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 4343
            ld hl, (asm_1_4086_n_sv_blk + 6)		; Hyp.cls 4344
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 4345
            xor a		; Hyp.cls 4346
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 4347
            call asm_1_4086_n_sv_copy		; Hyp.cls 4348
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4349
; HL = a slot number: Z when it isn't one in use, else DE = its RAM setting
asm_1_4086_n_sv_slot:		; Hyp.cls 4351
            ld a, h		; Hyp.cls 4352
            or a		; Hyp.cls 4353
            jr nz, asm_1_4086_n_sv_sl0		; Hyp.cls 4354
            or l		; Hyp.cls 4355
            ret z		; Hyp.cls 4356
            ld de, (var_hyp_svns)		; Hyp.cls 4357
            ld a, (de)		; Hyp.cls 4358
            cp l		; Hyp.cls 4359
            jr c, asm_1_4086_n_sv_sl0		; Hyp.cls 4360
            add hl, hl		; Hyp.cls 4361
            push hl		; Hyp.cls 4362
            ld de, (var_hyp_svst)		; Hyp.cls 4363
            add hl, de		; Hyp.cls 4364
            ld a, (hl)		; Hyp.cls 4365
            pop hl		; Hyp.cls 4366
            or a		; Hyp.cls 4367
            ret z		; Hyp.cls 4368
            ld de, (var_hyp_svsg)		; Hyp.cls 4369
            add hl, de		; Hyp.cls 4370
            ld e, (hl)		; Hyp.cls 4371
            inc hl		; Hyp.cls 4372
            ld d, (hl)		; Hyp.cls 4373
            or 1                    ; (NZ) [4374]
            ret		; Hyp.cls 4375
asm_1_4086_n_sv_sl0:		; Hyp.cls 4376
            xor a		; Hyp.cls 4377
            ret		; Hyp.cls 4378
; 13 / 14: a 2K block of the store (13 from the slot, 14 to it) - Byte(1) 1: from Word(4) bytes into
; the block (any part of its 16K page, not past the page's end: Pluto's KEYMAN reads a key a byte at a time)
asm_1_4086_n_sv_store:		; Hyp.cls 4381
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 4382
            ld a, h		; Hyp.cls 4383
            or a		; Hyp.cls 4384
            jp nz, asm_1_4086_n_sv_err		; Hyp.cls 4385
            ld a, l		; Hyp.cls 4386
            and 7		; Hyp.cls 4387
            add a, a		; Hyp.cls 4388
            add a, a		; Hyp.cls 4389
            add a, a		; Hyp.cls 4390
            ld (asm_1_4086_n_sv_sa + 1), a       ; the block's place in its page [4391]
            xor a		; Hyp.cls 4392
            ld (asm_1_4086_n_sv_sa), a		; Hyp.cls 4393
            srl l		; Hyp.cls 4394
            srl l		; Hyp.cls 4395
            srl l		; Hyp.cls 4396
            ld a, (asm_1_4086_n_sv_blk + 1)      ; Byte(1) 1: Word(4) bytes on from the block's start (its page's end the limit) [4397]
            or a		; Hyp.cls 4398
            jr z, asm_1_4086_n_sv_sto0		; Hyp.cls 4399
            ld a, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 4400
            ld (asm_1_4086_n_sv_sa), a		; Hyp.cls 4401
            ld a, (asm_1_4086_n_sv_blk + 5)		; Hyp.cls 4402
            ld b, a		; Hyp.cls 4403
            ld a, (asm_1_4086_n_sv_sa + 1)		; Hyp.cls 4404
            add a, b		; Hyp.cls 4405
            and #3F		; Hyp.cls 4406
            ld (asm_1_4086_n_sv_sa + 1), a		; Hyp.cls 4407
asm_1_4086_n_sv_sto0:		; Hyp.cls 4408
            ld h, #FF               ; its page: the slot's byte at #FF00 + block / 8 [4409]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 4410
            call asm_1_4086_n_sv_sw		; Hyp.cls 4411
            push bc		; Hyp.cls 4412
            pop ix		; Hyp.cls 4413
            ld iy, (var_hyp_svp)		; Hyp.cls 4414
            ld de, asm_1_4086_n_sv_tmp		; Hyp.cls 4415
            ld a, 1		; Hyp.cls 4416
            call asm_1_4086_n_sv_dx		; Hyp.cls 4417
            ld a, (asm_1_4086_n_sv_tmp)		; Hyp.cls 4418
            or a		; Hyp.cls 4419
            jp z, asm_1_4086_n_sv_err		; Hyp.cls 4420
            ld l, a		; Hyp.cls 4421
            ld h, 0		; Hyp.cls 4422
            call asm_1_4086_n_sv_pgset		; Hyp.cls 4423
            ld (asm_1_4086_n_sv_ss), bc		; Hyp.cls 4424
            ld a, 1		; Hyp.cls 4425
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 4426
            ld a, (asm_1_4086_n_sv_blk)		; Hyp.cls 4427
            cp 14		; Hyp.cls 4428
            jr z, asm_1_4086_n_sv_st1		; Hyp.cls 4429
            ld hl, (asm_1_4086_n_sv_sa)          ; 13: the slot to the page [4430]
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4431
            ld hl, (asm_1_4086_n_sv_ss)		; Hyp.cls 4432
            ld (asm_1_4086_n_sv_ds), hl		; Hyp.cls 4433
            ld a, 1		; Hyp.cls 4434
            ld (asm_1_4086_n_sv_dk), a		; Hyp.cls 4435
            ld hl, (asm_1_4086_n_sv_blk + 6)		; Hyp.cls 4436
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 4437
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 4438
            ld (asm_1_4086_n_sv_ss), hl		; Hyp.cls 4439
            ld a, 2		; Hyp.cls 4440
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 4441
asm_1_4086_n_sv_st1:		; Hyp.cls 4442
            call asm_1_4086_n_sv_copy		; Hyp.cls 4443
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4444
; 11: the pointer, while the slot is in front
asm_1_4086_n_sv_ptr:		; Hyp.cls 4446
            ld hl, (var_hyp_svfr)		; Hyp.cls 4447
            ld a, (hl)		; Hyp.cls 4448
            ld hl, var_hyp_svc_t		; Hyp.cls 4449
            cp (hl)		; Hyp.cls 4450
            jp nz, asm_1_4086_n_sv_ok		; Hyp.cls 4451
            ld a, (var_hyp_pon)		; Hyp.cls 4452
            or a		; Hyp.cls 4453
            call nz, asm_1_4086_n_pt_xor		; Hyp.cls 4454
            xor a		; Hyp.cls 4455
            ld (var_hyp_pon), a		; Hyp.cls 4456
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 4457
            or a		; Hyp.cls 4458
            jp z, asm_1_4086_n_sv_ok		; Hyp.cls 4459
            ld a, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 4460
            ld hl, var_hyp_scc		; Hyp.cls 4461
            cp (hl)		; Hyp.cls 4462
            jp nc, asm_1_4086_n_sv_ok            ; (off the screen: none) [4463]
            ld (var_hyp_pox), a		; Hyp.cls 4464
            ld a, (asm_1_4086_n_sv_blk + 3)		; Hyp.cls 4465
            ld (var_hyp_poy), a		; Hyp.cls 4466
            call asm_1_4086_n_pt_xor		; Hyp.cls 4467
            ld a, 1		; Hyp.cls 4468
            ld (var_hyp_pon), a		; Hyp.cls 4469
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4470
; 15: a table
asm_1_4086_n_sv_tab:		; Hyp.cls 4472
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 4473
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4474
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 4475
            or a		; Hyp.cls 4476
            jr z, asm_1_4086_n_sv_t0		; Hyp.cls 4477
            dec a		; Hyp.cls 4478
            jp z, asm_1_4086_n_sv_t1		; Hyp.cls 4479
            dec a		; Hyp.cls 4480
            jp z, asm_1_4086_n_sv_t2		; Hyp.cls 4481
            dec a		; Hyp.cls 4482
            jp z, asm_1_4086_n_sv_t3		; Hyp.cls 4483
            dec a		; Hyp.cls 4484
            jp z, asm_1_4086_n_sv_t4		; Hyp.cls 4485
            jp asm_1_4086_n_sv_err		; Hyp.cls 4486
; 4: the claims - CL_N records of 10 bytes: the slot holding it (0: a free record), the unit,
; the name (8 characters, spaces after it)
asm_1_4086_n_sv_t4:		; Hyp.cls 4489
            ld hl, asm_1_4086_n_sv_cl		; Hyp.cls 4490
            ld de, (asm_1_4086_n_sv_da)		; Hyp.cls 4491
            ld bc, asm_1_4086_n_CL_N * 10		; Hyp.cls 4492
            call asm_1_4086_n_sv_out		; Hyp.cls 4493
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4494
; 0: the slots - a word how many, then from 16 a record each: state, in front, MODE, the name's
; length, the name
asm_1_4086_n_sv_t0:		; Hyp.cls 4497
            call asm_1_4086_n_sv_clr		; Hyp.cls 4498
            ld hl, (var_hyp_svns)		; Hyp.cls 4499
            ld a, (hl)		; Hyp.cls 4500
            ld (asm_1_4086_n_sv_rec), a		; Hyp.cls 4501
            ld (asm_1_4086_n_sv_tn), a		; Hyp.cls 4502
            call asm_1_4086_n_sv_out16		; Hyp.cls 4503
            ld a, 1		; Hyp.cls 4504
            ld (asm_1_4086_n_sv_tj), a		; Hyp.cls 4505
asm_1_4086_n_sv_t0lp:		; Hyp.cls 4506
            ld a, (asm_1_4086_n_sv_tn)		; Hyp.cls 4507
            ld b, a		; Hyp.cls 4508
            ld a, (asm_1_4086_n_sv_tj)		; Hyp.cls 4509
            cp b		; Hyp.cls 4510
            jr z, asm_1_4086_n_sv_t0a		; Hyp.cls 4511
            jp nc, asm_1_4086_n_sv_ok		; Hyp.cls 4512
asm_1_4086_n_sv_t0a:		; Hyp.cls 4513
            ld hl, (asm_1_4086_n_sv_da)		; Hyp.cls 4514
            ld de, 16		; Hyp.cls 4515
            add hl, de		; Hyp.cls 4516
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4517
            call asm_1_4086_n_sv_clr		; Hyp.cls 4518
            ld a, (asm_1_4086_n_sv_tj)		; Hyp.cls 4519
            ld l, a		; Hyp.cls 4520
            ld h, 0		; Hyp.cls 4521
            add hl, hl		; Hyp.cls 4522
            ld de, (var_hyp_svst)		; Hyp.cls 4523
            add hl, de		; Hyp.cls 4524
            ld a, (hl)		; Hyp.cls 4525
            ld (asm_1_4086_n_sv_rec), a          ; its state [4526]
            ld hl, (var_hyp_svfr)		; Hyp.cls 4527
            ld a, (asm_1_4086_n_sv_tj)		; Hyp.cls 4528
            cp (hl)		; Hyp.cls 4529
            jr nz, asm_1_4086_n_sv_t0b		; Hyp.cls 4530
            ld a, 1		; Hyp.cls 4531
            ld (asm_1_4086_n_sv_rec + 1), a      ; in front [4532]
asm_1_4086_n_sv_t0b:		; Hyp.cls 4533
            ld a, (asm_1_4086_n_sv_rec)		; Hyp.cls 4534
            or a		; Hyp.cls 4535
            jr z, asm_1_4086_n_sv_t0d		; Hyp.cls 4536
            ld a, (asm_1_4086_n_sv_tj)           ; its RAM setting [4537]
            ld l, a		; Hyp.cls 4538
            ld h, 0		; Hyp.cls 4539
            add hl, hl		; Hyp.cls 4540
            ld de, (var_hyp_svsg)		; Hyp.cls 4541
            add hl, de		; Hyp.cls 4542
            ld e, (hl)		; Hyp.cls 4543
            inc hl		; Hyp.cls 4544
            ld d, (hl)		; Hyp.cls 4545
            ld (asm_1_4086_n_sv_tsg), de		; Hyp.cls 4546
            ld hl, 63113          ; MODE [4547]
            ld a, 1		; Hyp.cls 4548
            call asm_1_4086_n_sv_from		; Hyp.cls 4549
            ld a, (asm_1_4086_n_sv_tmp)		; Hyp.cls 4550
            ld (asm_1_4086_n_sv_rec + 2), a		; Hyp.cls 4551
            ld a, (asm_1_4086_n_sv_rec)		; Hyp.cls 4552
            cp 2		; Hyp.cls 4553
            jr nz, asm_1_4086_n_sv_t0d		; Hyp.cls 4554
            ld de, (asm_1_4086_n_sv_tsg)		; Hyp.cls 4555
            ld hl, #F6D8            ; the program's name: its length, then 12 [4556]
            ld a, 13		; Hyp.cls 4557
            call asm_1_4086_n_sv_from		; Hyp.cls 4558
            ld a, (asm_1_4086_n_sv_tmp)		; Hyp.cls 4559
            cp 13		; Hyp.cls 4560
            jr c, asm_1_4086_n_sv_t0c		; Hyp.cls 4561
            ld a, 12		; Hyp.cls 4562
asm_1_4086_n_sv_t0c:		; Hyp.cls 4563
            ld (asm_1_4086_n_sv_rec + 3), a		; Hyp.cls 4564
            ld hl, asm_1_4086_n_sv_tmp + 1		; Hyp.cls 4565
            ld de, asm_1_4086_n_sv_rec + 4		; Hyp.cls 4566
            ld bc, 12		; Hyp.cls 4567
            ldir		; Hyp.cls 4568
asm_1_4086_n_sv_t0d:		; Hyp.cls 4569
            ld hl, asm_1_4086_n_sv_tj		; Hyp.cls 4570
            push hl		; Hyp.cls 4571
            call asm_1_4086_n_sv_out16		; Hyp.cls 4572
            pop hl		; Hyp.cls 4573
            inc (hl)		; Hyp.cls 4574
            jp asm_1_4086_n_sv_t0lp		; Hyp.cls 4575
; 1: the memory - words: the tables' end, the top, the pages, total K, free pages; from 16 a byte a page
asm_1_4086_n_sv_t1:		; Hyp.cls 4577
            call asm_1_4086_n_sv_clr		; Hyp.cls 4578
            ld hl, (mem_tend)		; Hyp.cls 4579
            ld (asm_1_4086_n_sv_rec), hl		; Hyp.cls 4580
            call mem_top		; Hyp.cls 4581
            ld (asm_1_4086_n_sv_rec + 2), hl		; Hyp.cls 4582
            ld hl, (mem_count)		; Hyp.cls 4583
            ld (asm_1_4086_n_sv_rec + 4), hl		; Hyp.cls 4584
            call mem_ramsize		; Hyp.cls 4585
            ld (asm_1_4086_n_sv_rec + 6), hl		; Hyp.cls 4586
            call mem_freepages		; Hyp.cls 4587
            ld (asm_1_4086_n_sv_rec + 8), hl		; Hyp.cls 4588
            ld hl, asm_1_4086_n_sv_rec		; Hyp.cls 4589
            ld de, (asm_1_4086_n_sv_da)		; Hyp.cls 4590
            ld bc, 18               ; (and pages 0, 1: 0) [4591]
            call asm_1_4086_n_sv_out		; Hyp.cls 4592
            ld hl, (mem_count)      ; pages 2 on: the RAT (2030 at most) [4593]
            dec hl		; Hyp.cls 4594
            ld a, h		; Hyp.cls 4595
            or l		; Hyp.cls 4596
            jp z, asm_1_4086_n_sv_ok		; Hyp.cls 4597
            ld de, 2031		; Hyp.cls 4598
            or a		; Hyp.cls 4599
            sbc hl, de		; Hyp.cls 4600
            add hl, de		; Hyp.cls 4601
            jr c, asm_1_4086_n_sv_t1a		; Hyp.cls 4602
            ld hl, 2030		; Hyp.cls 4603
asm_1_4086_n_sv_t1a:		; Hyp.cls 4604
            ld (asm_1_4086_n_sv_n), hl		; Hyp.cls 4605
            ld hl, (mem_ttype)		; Hyp.cls 4606
            inc hl		; Hyp.cls 4607
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 4608
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 4609
            ld de, 18		; Hyp.cls 4610
            add hl, de		; Hyp.cls 4611
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4612
            xor a		; Hyp.cls 4613
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 4614
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 4615
            call asm_1_4086_n_sv_copy		; Hyp.cls 4616
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4617
; 2: the upper ROMs 0-31 - 64 bytes each: the first 16, then 48 of the name table (0s if none)
asm_1_4086_n_sv_t2:		; Hyp.cls 4619
            xor a		; Hyp.cls 4620
            ld (asm_1_4086_n_sv_tj), a		; Hyp.cls 4621
asm_1_4086_n_sv_t2lp:		; Hyp.cls 4622
            call asm_1_4086_n_sv_clr		; Hyp.cls 4623
            ld a, (asm_1_4086_n_sv_tj)		; Hyp.cls 4624
            ld c, a		; Hyp.cls 4625
            call #B90F              ; KL ROM SELECT (#C000 only: this code at #6000 stays) [4626]
            di		; Hyp.cls 4627
            push bc		; Hyp.cls 4628
            ld hl, #C000		; Hyp.cls 4629
            ld de, asm_1_4086_n_sv_rec		; Hyp.cls 4630
            ld bc, 16		; Hyp.cls 4631
            ldir		; Hyp.cls 4632
            ld hl, (asm_1_4086_n_sv_rec + 4)		; Hyp.cls 4633
            ld a, h		; Hyp.cls 4634
            and #C0		; Hyp.cls 4635
            cp #C0		; Hyp.cls 4636
            jr nz, asm_1_4086_n_sv_t2a		; Hyp.cls 4637
            ld de, #FF90		; Hyp.cls 4638
            or a		; Hyp.cls 4639
            sbc hl, de		; Hyp.cls 4640
            add hl, de		; Hyp.cls 4641
            jr nc, asm_1_4086_n_sv_t2a		; Hyp.cls 4642
            ld de, asm_1_4086_n_sv_rec + 16		; Hyp.cls 4643
            ld bc, 48		; Hyp.cls 4644
            ldir		; Hyp.cls 4645
asm_1_4086_n_sv_t2a:		; Hyp.cls 4646
            pop bc		; Hyp.cls 4647
            call #B918              ; KL ROM DESELECT [4648]
            di		; Hyp.cls 4649
            ld hl, asm_1_4086_n_sv_rec		; Hyp.cls 4650
            ld de, (asm_1_4086_n_sv_da)		; Hyp.cls 4651
            ld bc, 64		; Hyp.cls 4652
            call asm_1_4086_n_sv_out		; Hyp.cls 4653
            ld hl, (asm_1_4086_n_sv_da)		; Hyp.cls 4654
            ld de, 64		; Hyp.cls 4655
            add hl, de		; Hyp.cls 4656
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4657
            ld hl, asm_1_4086_n_sv_tj		; Hyp.cls 4658
            inc (hl)		; Hyp.cls 4659
            ld a, (hl)		; Hyp.cls 4660
            cp 32		; Hyp.cls 4661
            jr c, asm_1_4086_n_sv_t2lp		; Hyp.cls 4662
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4663
; 3: the RAM discs - the driver's table (its page, #6A00: 128 bytes), 0s if none
asm_1_4086_n_sv_t3:		; Hyp.cls 4665
            call asm_1_4086_n_sv_clr		; Hyp.cls 4666
            ld hl, (var_hyp_svdp)		; Hyp.cls 4667
            ld e, (hl)		; Hyp.cls 4668
            inc hl		; Hyp.cls 4669
            ld d, (hl)		; Hyp.cls 4670
            ld a, d		; Hyp.cls 4671
            or e		; Hyp.cls 4672
            jr z, asm_1_4086_n_sv_t3a		; Hyp.cls 4673
            ex de, hl		; Hyp.cls 4674
            call asm_1_4086_n_sv_pgset		; Hyp.cls 4675
            ld (asm_1_4086_n_sv_ss), bc		; Hyp.cls 4676
            ld hl, #6A00		; Hyp.cls 4677
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 4678
            ld hl, 128		; Hyp.cls 4679
            ld (asm_1_4086_n_sv_n), hl		; Hyp.cls 4680
            ld a, 1		; Hyp.cls 4681
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 4682
            xor a		; Hyp.cls 4683
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 4684
            call asm_1_4086_n_sv_copy		; Hyp.cls 4685
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4686
asm_1_4086_n_sv_t3a:		; Hyp.cls 4687
            ld hl, asm_1_4086_n_sv_rec		; Hyp.cls 4688
            ld de, (asm_1_4086_n_sv_da)		; Hyp.cls 4689
            ld bc, 128		; Hyp.cls 4690
            call asm_1_4086_n_sv_out		; Hyp.cls 4691
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4692
; sv_from - A bytes from slot (sv_tsg's) HL into sv_tmp
asm_1_4086_n_sv_from:		; Hyp.cls 4694
            ld de, (asm_1_4086_n_sv_tsg)		; Hyp.cls 4695
            push af		; Hyp.cls 4696
            call asm_1_4086_n_sv_sw		; Hyp.cls 4697
            push bc		; Hyp.cls 4698
            pop ix		; Hyp.cls 4699
            ld iy, (var_hyp_svp)		; Hyp.cls 4700
            ld de, asm_1_4086_n_sv_tmp		; Hyp.cls 4701
            pop af		; Hyp.cls 4702
            jp asm_1_4086_n_sv_dx		; Hyp.cls 4703
; sv_clr - sv_rec (128 bytes) 0
asm_1_4086_n_sv_clr:		; Hyp.cls 4705
            ld hl, asm_1_4086_n_sv_rec		; Hyp.cls 4706
            ld de, asm_1_4086_n_sv_rec + 1		; Hyp.cls 4707
            ld bc, 127		; Hyp.cls 4708
            ld (hl), 0		; Hyp.cls 4709
            ldir		; Hyp.cls 4710
            ret		; Hyp.cls 4711
; sv_out16 - sv_rec's first 16 to the slot at sv_da; sv_out - BC bytes from HL (here) to the slot's DE
asm_1_4086_n_sv_out16:		; Hyp.cls 4713
            ld hl, asm_1_4086_n_sv_rec		; Hyp.cls 4714
            ld de, (asm_1_4086_n_sv_da)		; Hyp.cls 4715
            ld bc, 16		; Hyp.cls 4716
asm_1_4086_n_sv_out:		; Hyp.cls 4717
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 4718
            ld (asm_1_4086_n_sv_da), de		; Hyp.cls 4719
            ld (asm_1_4086_n_sv_n), bc		; Hyp.cls 4720
            ld a, 1		; Hyp.cls 4721
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 4722
            ld hl, (var_hyp_svp)		; Hyp.cls 4723
            ld (asm_1_4086_n_sv_ss), hl		; Hyp.cls 4724
            xor a		; Hyp.cls 4725
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 4726
            ld hl, (asm_1_4086_n_sv_da)		; Hyp.cls 4727
            push hl		; Hyp.cls 4728
            call asm_1_4086_n_sv_copy		; Hyp.cls 4729
            pop hl		; Hyp.cls 4730
            ld (asm_1_4086_n_sv_da), hl          ; (where it went: kept) [4731]
            ret		; Hyp.cls 4732
; sv_copy - sv_n bytes from the source (sv_sk: 0 main RAM outside the window, 1 a page - RAM setting
; sv_ss, 2 a bank - C2 setting sv_ss, 3 ROM sv_ss, 4 main RAM anywhere) at sv_sa to the
; destination (sv_dk: 1 a page, 2 a bank; sv_ds) at sv_da, 128 at most a go, none across a 16K
; page's end; sv_stop: at the source's page end, stop
asm_1_4086_n_sv_copy:		; Hyp.cls 4737
            ld hl, (asm_1_4086_n_sv_n)		; Hyp.cls 4738
            ld a, h		; Hyp.cls 4739
            or l		; Hyp.cls 4740
            ret z		; Hyp.cls 4741
            ld bc, 128		; Hyp.cls 4742
            or a		; Hyp.cls 4743
            sbc hl, bc		; Hyp.cls 4744
            add hl, bc		; Hyp.cls 4745
            jr nc, asm_1_4086_n_sc_c1		; Hyp.cls 4746
            ld b, h		; Hyp.cls 4747
            ld c, l		; Hyp.cls 4748
asm_1_4086_n_sc_c1:		; Hyp.cls 4749
            ld (asm_1_4086_n_sv_c), bc		; Hyp.cls 4750
            ld a, (asm_1_4086_n_sv_sk)		; Hyp.cls 4751
            or a		; Hyp.cls 4752
            jr z, asm_1_4086_n_sc_dl		; Hyp.cls 4753
            ld hl, (asm_1_4086_n_sv_sa)		; Hyp.cls 4754
            call asm_1_4086_n_sc_room		; Hyp.cls 4755
asm_1_4086_n_sc_dl:		; Hyp.cls 4756
            ld hl, (asm_1_4086_n_sv_da)		; Hyp.cls 4757
            call asm_1_4086_n_sc_room		; Hyp.cls 4758
            ld a, (asm_1_4086_n_sv_sk)           ; the source: IX its RAM setting, HL where [4759]
            ld hl, (asm_1_4086_n_sv_sa)		; Hyp.cls 4760
            ld ix, 0		; Hyp.cls 4761
            or a		; Hyp.cls 4762
            jr z, asm_1_4086_n_sc_sok		; Hyp.cls 4763
            cp 1		; Hyp.cls 4764
            jr nz, asm_1_4086_n_sc_s2		; Hyp.cls 4765
            ld ix, (asm_1_4086_n_sv_ss)		; Hyp.cls 4766
            call asm_1_4086_n_sc_win		; Hyp.cls 4767
            jr asm_1_4086_n_sc_sok		; Hyp.cls 4768
asm_1_4086_n_sc_s2:		; Hyp.cls 4769
            cp 2		; Hyp.cls 4770
            jr nz, asm_1_4086_n_sc_s3		; Hyp.cls 4771
            ld de, (asm_1_4086_n_sv_ss)		; Hyp.cls 4772
            call asm_1_4086_n_sv_sw		; Hyp.cls 4773
            push bc		; Hyp.cls 4774
            pop ix		; Hyp.cls 4775
            jr asm_1_4086_n_sc_sok		; Hyp.cls 4776
asm_1_4086_n_sc_s3:		; Hyp.cls 4777
            cp 3		; Hyp.cls 4778
            jr nz, asm_1_4086_n_sc_s4		; Hyp.cls 4779
            ld a, (asm_1_4086_n_sv_ss)           ; a ROM: its bytes into buf first [4780]
            ld c, a		; Hyp.cls 4781
            call #B90F              ; KL ROM SELECT [4782]
            di		; Hyp.cls 4783
            push bc		; Hyp.cls 4784
            ld hl, (asm_1_4086_n_sv_sa)		; Hyp.cls 4785
            ld a, h		; Hyp.cls 4786
            or #C0		; Hyp.cls 4787
            ld h, a		; Hyp.cls 4788
            ld de, (var_hyp_svc_buf)		; Hyp.cls 4789
            ld bc, (asm_1_4086_n_sv_c)		; Hyp.cls 4790
            ldir		; Hyp.cls 4791
            pop bc		; Hyp.cls 4792
            call #B918              ; KL ROM DESELECT [4793]
            di		; Hyp.cls 4794
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 4795
            jr asm_1_4086_n_sc_sok		; Hyp.cls 4796
asm_1_4086_n_sc_s4:		; Hyp.cls 4797
            ld a, h                 ; main RAM: its #4000-#7FFF is page 1 [4798]
            and #C0		; Hyp.cls 4799
            cp #40		; Hyp.cls 4800
            jr nz, asm_1_4086_n_sc_sok		; Hyp.cls 4801
            push hl		; Hyp.cls 4802
            ld hl, 1		; Hyp.cls 4803
            call asm_1_4086_n_sv_pgset		; Hyp.cls 4804
            pop hl		; Hyp.cls 4805
            push bc		; Hyp.cls 4806
            pop ix		; Hyp.cls 4807
asm_1_4086_n_sc_sok:		; Hyp.cls 4808
            push hl		; Hyp.cls 4809
            ld a, (asm_1_4086_n_sv_dk)           ; the destination: IY, DE [4810]
            ld hl, (asm_1_4086_n_sv_da)		; Hyp.cls 4811
            cp 1		; Hyp.cls 4812
            jr nz, asm_1_4086_n_sc_d2		; Hyp.cls 4813
            ld iy, (asm_1_4086_n_sv_ds)		; Hyp.cls 4814
            call asm_1_4086_n_sc_win		; Hyp.cls 4815
            jr asm_1_4086_n_sc_dok		; Hyp.cls 4816
asm_1_4086_n_sc_d2:		; Hyp.cls 4817
            ld de, (asm_1_4086_n_sv_ds)		; Hyp.cls 4818
            call asm_1_4086_n_sv_sw		; Hyp.cls 4819
            push bc		; Hyp.cls 4820
            pop iy		; Hyp.cls 4821
asm_1_4086_n_sc_dok:		; Hyp.cls 4822
            ex de, hl		; Hyp.cls 4823
            pop hl		; Hyp.cls 4824
            ld a, (asm_1_4086_n_sv_c)		; Hyp.cls 4825
            call asm_1_4086_n_sv_dx		; Hyp.cls 4826
            ld bc, (asm_1_4086_n_sv_c)		; Hyp.cls 4827
            ld hl, (asm_1_4086_n_sv_sa)		; Hyp.cls 4828
            add hl, bc		; Hyp.cls 4829
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 4830
            ld hl, (asm_1_4086_n_sv_da)		; Hyp.cls 4831
            add hl, bc		; Hyp.cls 4832
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 4833
            ld hl, (asm_1_4086_n_sv_n)		; Hyp.cls 4834
            or a		; Hyp.cls 4835
            sbc hl, bc		; Hyp.cls 4836
            ld (asm_1_4086_n_sv_n), hl		; Hyp.cls 4837
            ld a, (asm_1_4086_n_sv_stop)		; Hyp.cls 4838
            or a		; Hyp.cls 4839
            jp z, asm_1_4086_n_sv_copy		; Hyp.cls 4840
            ld a, (asm_1_4086_n_sv_sa + 1)		; Hyp.cls 4841
            and #3F		; Hyp.cls 4842
            ld b, a		; Hyp.cls 4843
            ld a, (asm_1_4086_n_sv_sa)		; Hyp.cls 4844
            or b		; Hyp.cls 4845
            jp nz, asm_1_4086_n_sv_copy		; Hyp.cls 4846
            ret		; Hyp.cls 4847
asm_1_4086_n_sc_room:                            ; sv_c no more than to HL's 16K page's end [4848]
            ld a, h		; Hyp.cls 4849
            and #3F		; Hyp.cls 4850
            ld h, a		; Hyp.cls 4851
            ex de, hl		; Hyp.cls 4852
            ld hl, 16384		; Hyp.cls 4853
            or a		; Hyp.cls 4854
            sbc hl, de		; Hyp.cls 4855
            ld de, (asm_1_4086_n_sv_c)		; Hyp.cls 4856
            or a		; Hyp.cls 4857
            sbc hl, de		; Hyp.cls 4858
            ret nc		; Hyp.cls 4859
            add hl, de		; Hyp.cls 4860
            ld (asm_1_4086_n_sv_c), hl		; Hyp.cls 4861
            ret		; Hyp.cls 4862
asm_1_4086_n_sc_win:                             ; HL: its place in the window [4863]
            ld a, h		; Hyp.cls 4864
            and #3F		; Hyp.cls 4865
            or #40		; Hyp.cls 4866
            ld h, a		; Hyp.cls 4867
            ret		; Hyp.cls 4868
; sv_sw - DE = a bank's C2 setting, HL = an address in it: BC = the setting with its page in the
; window, HL = the address there
asm_1_4086_n_sv_sw:		; Hyp.cls 4871
            ld a, h		; Hyp.cls 4872
            rlca		; Hyp.cls 4873
            rlca		; Hyp.cls 4874
            and 3		; Hyp.cls 4875
            add a, 4		; Hyp.cls 4876
            ld b, a		; Hyp.cls 4877
            ld a, e		; Hyp.cls 4878
            and #F8		; Hyp.cls 4879
            or b		; Hyp.cls 4880
            ld c, a		; Hyp.cls 4881
            ld b, d		; Hyp.cls 4882
            jr asm_1_4086_n_sc_win		; Hyp.cls 4883
; sv_pgset - HL = a page: BC = its RAM setting (the Memory class's port table; 0 main RAM)
asm_1_4086_n_sv_pgset:		; Hyp.cls 4885
            ld a, h		; Hyp.cls 4886
            or l		; Hyp.cls 4887
            ld bc, #7FC0		; Hyp.cls 4888
            ret z		; Hyp.cls 4889
            add hl, hl		; Hyp.cls 4890
            ld de, (mem_tport)		; Hyp.cls 4891
            add hl, de		; Hyp.cls 4892
            dec hl		; Hyp.cls 4893
            ld b, (hl)		; Hyp.cls 4894
            dec hl		; Hyp.cls 4895
            ld c, (hl)		; Hyp.cls 4896
            ret		; Hyp.cls 4897
; ---- 16-19: the claims - hardware a program drives itself (FDC, SOUND, MF2, NVRAM, M4 ...): a
; name (Byte(2-9): 8 characters, spaces after) and a unit (Byte(1): which of them - a LUN), held
; by one slot at a time; all a slot's freed when its program ends, is killed or reset (p 0). The
; answer: 16 claim - 0 yours (now, or already), else the slot holding it (255: CL_N in use);
; 17 release - 0 done, 1 not yours; 18 take - yours now, whoever had it: the slot that had it
; (0 nobody); 19 held - 0 yours, else the slot holding it (254 nobody)
asm_1_4086_n_CL_N:       equ 16		; Hyp.cls 4904
asm_1_4086_n_sv_claim:		; Hyp.cls 4905
            ld b, a                 ; B = the op [4906]
            call asm_1_4086_n_cl_find            ; Z: HL = its record [4907]
            ld a, (var_hyp_svc_t)		; Hyp.cls 4908
            ld c, a                 ; C = this slot [4909]
            jr nz, asm_1_4086_n_cl_none		; Hyp.cls 4910
            ld a, b		; Hyp.cls 4911
            cp 17		; Hyp.cls 4912
            jr z, asm_1_4086_n_cl_rel		; Hyp.cls 4913
            ld a, (hl)              ; who has it [4914]
            ld (asm_1_4086_n_sv_tn), a		; Hyp.cls 4915
            ld a, b		; Hyp.cls 4916
            cp 18		; Hyp.cls 4917
            jr nz, asm_1_4086_n_cl_who		; Hyp.cls 4918
            ld (hl), c              ; 18: taken [4919]
            ld a, (asm_1_4086_n_sv_tn)		; Hyp.cls 4920
            jr asm_1_4086_n_cl_ret		; Hyp.cls 4921
asm_1_4086_n_cl_who:		; Hyp.cls 4922
            ld a, (asm_1_4086_n_sv_tn)           ; 16, 19: 0 when it is this slot's [4923]
            cp c		; Hyp.cls 4924
            jp z, asm_1_4086_n_sv_ok		; Hyp.cls 4925
            jr asm_1_4086_n_cl_ret		; Hyp.cls 4926
asm_1_4086_n_cl_rel:		; Hyp.cls 4927
            ld a, (hl)		; Hyp.cls 4928
            cp c		; Hyp.cls 4929
            jr nz, asm_1_4086_n_cl_one		; Hyp.cls 4930
            ld (hl), 0		; Hyp.cls 4931
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4932
asm_1_4086_n_cl_none:		; Hyp.cls 4933
            ld a, b		; Hyp.cls 4934
            cp 17		; Hyp.cls 4935
            jr z, asm_1_4086_n_cl_one		; Hyp.cls 4936
            cp 19		; Hyp.cls 4937
            ld a, 254		; Hyp.cls 4938
            jr z, asm_1_4086_n_cl_ret		; Hyp.cls 4939
            ld hl, asm_1_4086_n_sv_cl            ; 16, 18: into a free record [4940]
            ld de, 10		; Hyp.cls 4941
            ld b, asm_1_4086_n_CL_N		; Hyp.cls 4942
asm_1_4086_n_cl_fr:		; Hyp.cls 4943
            ld a, (hl)		; Hyp.cls 4944
            or a		; Hyp.cls 4945
            jr z, asm_1_4086_n_cl_put		; Hyp.cls 4946
            add hl, de		; Hyp.cls 4947
            djnz asm_1_4086_n_cl_fr		; Hyp.cls 4948
            jp asm_1_4086_n_sv_err		; Hyp.cls 4949
asm_1_4086_n_cl_put:		; Hyp.cls 4950
            ld (hl), c		; Hyp.cls 4951
            inc hl		; Hyp.cls 4952
            ex de, hl		; Hyp.cls 4953
            ld hl, asm_1_4086_n_sv_blk + 1		; Hyp.cls 4954
            ld bc, 9		; Hyp.cls 4955
            ldir		; Hyp.cls 4956
            jp asm_1_4086_n_sv_ok		; Hyp.cls 4957
asm_1_4086_n_cl_one:		; Hyp.cls 4958
            ld a, 1		; Hyp.cls 4959
asm_1_4086_n_cl_ret:		; Hyp.cls 4960
            ld sp, (asm_1_4086_n_sv_sp)		; Hyp.cls 4961
            ret		; Hyp.cls 4962
; cl_find - Z: HL = the record with sv_blk's unit and name, else NZ (B kept)
asm_1_4086_n_cl_find:		; Hyp.cls 4964
            ld hl, asm_1_4086_n_sv_cl		; Hyp.cls 4965
            ld c, asm_1_4086_n_CL_N		; Hyp.cls 4966
asm_1_4086_n_cl_f1:		; Hyp.cls 4967
            ld a, (hl)		; Hyp.cls 4968
            or a		; Hyp.cls 4969
            jr z, asm_1_4086_n_cl_f3             ; (a free record) [4970]
            push hl		; Hyp.cls 4971
            push bc		; Hyp.cls 4972
            inc hl		; Hyp.cls 4973
            ld de, asm_1_4086_n_sv_blk + 1		; Hyp.cls 4974
            ld b, 9		; Hyp.cls 4975
asm_1_4086_n_cl_f2:		; Hyp.cls 4976
            ld a, (de)		; Hyp.cls 4977
            cp (hl)		; Hyp.cls 4978
            jr nz, asm_1_4086_n_cl_f4		; Hyp.cls 4979
            inc hl		; Hyp.cls 4980
            inc de		; Hyp.cls 4981
            djnz asm_1_4086_n_cl_f2		; Hyp.cls 4982
asm_1_4086_n_cl_f4:		; Hyp.cls 4983
            pop bc		; Hyp.cls 4984
            pop hl		; Hyp.cls 4985
            ret z		; Hyp.cls 4986
asm_1_4086_n_cl_f3:		; Hyp.cls 4987
            ld de, 10		; Hyp.cls 4988
            add hl, de		; Hyp.cls 4989
            dec c		; Hyp.cls 4990
            jr nz, asm_1_4086_n_cl_f1		; Hyp.cls 4991
            or 1		; Hyp.cls 4992
            ret		; Hyp.cls 4993
; p 0: slot t's claims all freed
asm_1_4086_n_sv_cfree:		; Hyp.cls 4995
            ld a, (var_hyp_svc_t)		; Hyp.cls 4996
            ld c, a		; Hyp.cls 4997
            ld hl, asm_1_4086_n_sv_cl		; Hyp.cls 4998
            ld de, 10		; Hyp.cls 4999
            ld b, asm_1_4086_n_CL_N		; Hyp.cls 5000
asm_1_4086_n_cl_cf:		; Hyp.cls 5001
            ld a, (hl)		; Hyp.cls 5002
            cp c		; Hyp.cls 5003
            jr nz, asm_1_4086_n_cl_cf1		; Hyp.cls 5004
            ld (hl), 0		; Hyp.cls 5005
asm_1_4086_n_cl_cf1:		; Hyp.cls 5006
            add hl, de		; Hyp.cls 5007
            djnz asm_1_4086_n_cl_cf		; Hyp.cls 5008
            call asm_1_4086_n_pt_free            ; its ports closed, its calls forgotten (C = the slot) [5009]
            ld a, (asm_1_4086_n_nt_rom)          ; its sockets closed [5010]
            inc a		; Hyp.cls 5011
            jp z, asm_1_4086_n_sv_ok		; Hyp.cls 5012
            ld b, 0		; Hyp.cls 5013
asm_1_4086_n_cl_cs:		; Hyp.cls 5014
            ld hl, asm_1_4086_n_nt_own		; Hyp.cls 5015
            ld e, b		; Hyp.cls 5016
            ld d, 0		; Hyp.cls 5017
            add hl, de		; Hyp.cls 5018
            ld a, (hl)		; Hyp.cls 5019
            cp c		; Hyp.cls 5020
            jr nz, asm_1_4086_n_cl_cs1		; Hyp.cls 5021
            push bc		; Hyp.cls 5022
            ld a, b		; Hyp.cls 5023
            call asm_1_4086_n_nt_close		; Hyp.cls 5024
            pop bc		; Hyp.cls 5025
asm_1_4086_n_cl_cs1:		; Hyp.cls 5026
            inc b		; Hyp.cls 5027
            ld a, b		; Hyp.cls 5028
            cp 8		; Hyp.cls 5029
            jr c, asm_1_4086_n_cl_cs		; Hyp.cls 5030
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5031
; ---- 20-27: the network - the M4's sockets (NET M4 turns it on: CyborgOS uses the M4, which is
; then claimed as M4 0 by CyborgOS itself - slot 255). A command to the M4: a packet (its size,
; the command - a word -, its data) out of #FE00 a byte at a time, a write to #FC00; its answer
; then in the M4's ROM, at the address its #FF02 holds (+3 the answer, +4 a word, +6 data); its
; sockets' table at #FF06's (16 bytes a socket: +0 the state - 0 ready, 1 connecting, 2 sending,
; 3 closed by the other end, 5 looking a name up -, +2 a word: bytes waiting, +4 an IP address;
; the lookup's in the first). A socket is the slot's that opened it (nt_own), closed when its
; program ends
;   20  Byte(1) 0: the M4's ROM number (255: no network); 1: on - Byte(2) the M4's ROM; 2: off;
;       3: the clock (300 a second: its low word) to the request's Word(6); 4: all 32 bits (since
;       the reset) to Word(6), Word(8) - network or not; 5: the host machine - 0 an Amstrad CPC,
;       1 a ZX Spectrum Next (a program built for the cyborgos platform runs on both); 6: the boot
;       drive's letter; 7: how many other slots are on drive letter Byte(2) (CD);
;       8: the network's details (IPCONFIG) - 64 bytes to Word(2): +0 0 off, 1 on (not connected),
;       2 connected; +1 the signal (255: none); +2 the IP, +6 the netmask, +10 the gateway, +14 DNS 1,
;       +18 DNS 2 (4 bytes each); +22 the MAC (6); +28 the board's own message (31 characters, 0 at
;       the end) - A that state; 9: the network set (NET SET: |NETSET's text at Word(2), Byte(4) its
;       length); 10: the sockets (NETSTAT) - 8 bytes each, 64 in all, to Word(2): the slot that has
;       it (0: free), its state, the bytes waiting (a word), its IP - A how many are in use
;   21  a name looked up: Word(2) where it is, Byte(4) its length (63 at most) - 1: started
;       (22 with 255 then: the state, 0 found - its IP at +4)
;   22  socket Byte(1)'s 16 bytes to Word(2) (255: the lookup's): its state
;   23  a TCP socket: its number (255 none)
;   24  socket Byte(1) connected to IP Byte(2-5), port Word(6): 0 started (22: 1 still, 0 done)
;   25  Word(4) bytes (1-240) from Word(2) sent on socket Byte(1): 0 done
;   26  up to Word(4) bytes (2048 at most) of socket Byte(1)'s to Word(2): 0 done - how many
;       written back to the request's Word(6)
;   27  socket Byte(1) closed
asm_1_4086_n_NT_N:       equ 8                   ; sockets 0-7 [5060]
asm_1_4086_n_sv_net:		; Hyp.cls 5061
            ld b, a		; Hyp.cls 5062
            cp 20		; Hyp.cls 5063
            jr z, asm_1_4086_n_nt_20		; Hyp.cls 5064
            ld a, (asm_1_4086_n_nt_rom)		; Hyp.cls 5065
            inc a		; Hyp.cls 5066
            jp z, asm_1_4086_n_sv_err            ; (no network) [5067]
            ld a, b		; Hyp.cls 5068
            cp 21		; Hyp.cls 5069
            jp z, asm_1_4086_n_nt_look		; Hyp.cls 5070
            cp 23		; Hyp.cls 5071
            jp z, asm_1_4086_n_nt_sock		; Hyp.cls 5072
            call asm_1_4086_n_nt_chk             ; (the rest: one of the slot's sockets) [5073]
            ld a, b		; Hyp.cls 5074
            cp 22		; Hyp.cls 5075
            jp z, asm_1_4086_n_nt_stat		; Hyp.cls 5076
            cp 24		; Hyp.cls 5077
            jp z, asm_1_4086_n_nt_conn		; Hyp.cls 5078
            cp 25		; Hyp.cls 5079
            jp z, asm_1_4086_n_nt_send		; Hyp.cls 5080
            cp 26		; Hyp.cls 5081
            jp z, asm_1_4086_n_nt_recv		; Hyp.cls 5082
            ld a, (asm_1_4086_n_sv_blk + 1)      ; 27 [5083]
            call asm_1_4086_n_nt_close		; Hyp.cls 5084
            jp asm_1_4086_n_nt_ans		; Hyp.cls 5085
asm_1_4086_n_nt_20:		; Hyp.cls 5086
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 5087
            or a		; Hyp.cls 5088
            jr nz, asm_1_4086_n_nt_20a		; Hyp.cls 5089
            ld a, (asm_1_4086_n_nt_rom)		; Hyp.cls 5090
            jp asm_1_4086_n_nt_ret		; Hyp.cls 5091
asm_1_4086_n_nt_20a:		; Hyp.cls 5092
            cp 10		; Hyp.cls 5093
            jp z, asm_1_4086_n_nt_list		; Hyp.cls 5094
            cp 9		; Hyp.cls 5095
            jp z, asm_1_4086_n_nt_set		; Hyp.cls 5096
            cp 8		; Hyp.cls 5097
            jp z, asm_1_4086_n_nt_info		; Hyp.cls 5098
            cp 7		; Hyp.cls 5099
            jp z, asm_1_4086_n_nt_shared		; Hyp.cls 5100
            cp 6		; Hyp.cls 5101
            jp z, asm_1_4086_n_nt_boot		; Hyp.cls 5102
            cp 5		; Hyp.cls 5103
            jp z, asm_1_4086_n_nt_host		; Hyp.cls 5104
            cp 4		; Hyp.cls 5105
            jp z, asm_1_4086_n_nt_uptime		; Hyp.cls 5106
            cp 3		; Hyp.cls 5107
            jp z, asm_1_4086_n_nt_time		; Hyp.cls 5108
            dec a		; Hyp.cls 5109
            jp nz, asm_1_4086_n_nt_off		; Hyp.cls 5110
            ld a, (asm_1_4086_n_sv_blk + 2)      ; on: the M4's ROM, where its answers and sockets are [5111]
            ld (asm_1_4086_n_nt_rom), a		; Hyp.cls 5112
            ld a, 1                 ; the network indicator: up [5113]
            ld (var_hyp_ntu), a		; Hyp.cls 5114
            ld hl, #FF02		; Hyp.cls 5115
            ld de, asm_1_4086_n_nt_rsp		; Hyp.cls 5116
            ld bc, 2		; Hyp.cls 5117
            call asm_1_4086_n_nt_rd		; Hyp.cls 5118
            ld hl, #FF06		; Hyp.cls 5119
            ld de, asm_1_4086_n_nt_skt		; Hyp.cls 5120
            ld bc, 2		; Hyp.cls 5121
            call asm_1_4086_n_nt_rd		; Hyp.cls 5122
            ld c, 255               ; M4 0: CyborgOS's [5123]
            call asm_1_4086_n_nt_m4c		; Hyp.cls 5124
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5125
asm_1_4086_n_nt_off:		; Hyp.cls 5126
            ld b, 0                 ; off: every socket closed, M4 0 given back [5127]
asm_1_4086_n_nt_of1:		; Hyp.cls 5128
            ld hl, asm_1_4086_n_nt_own		; Hyp.cls 5129
            ld e, b		; Hyp.cls 5130
            ld d, 0		; Hyp.cls 5131
            add hl, de		; Hyp.cls 5132
            ld a, (hl)		; Hyp.cls 5133
            or a		; Hyp.cls 5134
            jr z, asm_1_4086_n_nt_of2		; Hyp.cls 5135
            push bc		; Hyp.cls 5136
            ld a, b		; Hyp.cls 5137
            call asm_1_4086_n_nt_close		; Hyp.cls 5138
            pop bc		; Hyp.cls 5139
asm_1_4086_n_nt_of2:		; Hyp.cls 5140
            inc b		; Hyp.cls 5141
            ld a, b		; Hyp.cls 5142
            cp asm_1_4086_n_NT_N		; Hyp.cls 5143
            jr c, asm_1_4086_n_nt_of1		; Hyp.cls 5144
            ld c, 0		; Hyp.cls 5145
            call asm_1_4086_n_nt_m4c		; Hyp.cls 5146
            ld a, 255		; Hyp.cls 5147
            ld (asm_1_4086_n_nt_rom), a		; Hyp.cls 5148
            xor a                   ; the network indicator: off [5149]
            ld (var_hyp_ntu), a		; Hyp.cls 5150
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5151
asm_1_4086_n_nt_time:		; Hyp.cls 5152
            call #BD0D              ; 3: KL TIME PLEASE - its low word (300 a second) to Word(6) [5153]
            di		; Hyp.cls 5154
            ld (asm_1_4086_n_sv_tmp + 4), hl		; Hyp.cls 5155
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5156
            ld de, 6		; Hyp.cls 5157
            add hl, de		; Hyp.cls 5158
            ex de, hl		; Hyp.cls 5159
            ld hl, asm_1_4086_n_sv_tmp + 4		; Hyp.cls 5160
            ld bc, 2		; Hyp.cls 5161
            call asm_1_4086_n_sv_out		; Hyp.cls 5162
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5163
asm_1_4086_n_nt_uptime:		; Hyp.cls 5164
            call #BD0D              ; 4: KL TIME PLEASE - all 32 bits (300 a second since the reset) to Word(6), Word(8) [5165]
            di		; Hyp.cls 5166
            ld (asm_1_4086_n_sv_tmp + 4), hl		; Hyp.cls 5167
            ld (asm_1_4086_n_sv_tmp + 6), de		; Hyp.cls 5168
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5169
            ld de, 6		; Hyp.cls 5170
            add hl, de		; Hyp.cls 5171
            ex de, hl		; Hyp.cls 5172
            ld hl, asm_1_4086_n_sv_tmp + 4		; Hyp.cls 5173
            ld bc, 4		; Hyp.cls 5174
            call asm_1_4086_n_sv_out		; Hyp.cls 5175
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5176
asm_1_4086_n_nt_ans:		; Hyp.cls 5177
            ld a, (asm_1_4086_n_sv_tmp + 3)      ; the M4's answer [5178]
asm_1_4086_n_nt_ret:		; Hyp.cls 5179
            ld sp, (asm_1_4086_n_sv_sp)		; Hyp.cls 5180
            ret		; Hyp.cls 5181
asm_1_4086_n_nt_host:                            ; 5: the host machine (CybSys.Host): 0 an Amstrad CPC, 1 a ZX Spectrum Next [5182]
            xor a		; Hyp.cls 5183
            jp asm_1_4086_n_nt_ret		; Hyp.cls 5184
asm_1_4086_n_nt_boot:                            ; 6: the boot drive's letter (CybSys.BootDrive): CD on it gives the [5185]
            ld a, (var_hyp_svbd)          ; slot a free letter, as on A and B (the letter is every slot's: [5186]
            jp asm_1_4086_n_nt_ret               ; its path changed would move them all) [5187]
asm_1_4086_n_nt_shared:                          ; 7: the other slots (open) on drive letter Byte(2) - their dv(), [5188]
            ld a, (var_hyp_svc_t)             ; 0 being the boot drive's (CybSys.Shared: CD moves a letter only [5189]
            ld c, a                 ; nobody else is on - a letter's path is every slot's) [5190]
            ld b, 0                 ; B = the count [5191]
            ld hl, (var_hyp_svns)		; Hyp.cls 5192
            ld a, (hl)		; Hyp.cls 5193
            or a		; Hyp.cls 5194
            jr z, asm_1_4086_n_ns_end		; Hyp.cls 5195
            ld e, a                 ; E = the slot [5196]
asm_1_4086_n_ns_lp:		; Hyp.cls 5197
            ld a, e		; Hyp.cls 5198
            cp c		; Hyp.cls 5199
            jr z, asm_1_4086_n_ns_nx		; Hyp.cls 5200
            ld l, e		; Hyp.cls 5201
            ld h, 0		; Hyp.cls 5202
            add hl, hl		; Hyp.cls 5203
            push hl		; Hyp.cls 5204
            push de		; Hyp.cls 5205
            ld de, (var_hyp_svst)		; Hyp.cls 5206
            add hl, de		; Hyp.cls 5207
            ld a, (hl)		; Hyp.cls 5208
            pop de		; Hyp.cls 5209
            pop hl		; Hyp.cls 5210
            or a		; Hyp.cls 5211
            jr z, asm_1_4086_n_ns_nx		; Hyp.cls 5212
            push de		; Hyp.cls 5213
            ld de, (var_hyp_svdv)		; Hyp.cls 5214
            add hl, de		; Hyp.cls 5215
            pop de		; Hyp.cls 5216
            ld a, (hl)		; Hyp.cls 5217
            or a		; Hyp.cls 5218
            jr nz, asm_1_4086_n_ns_d		; Hyp.cls 5219
            ld a, (var_hyp_svbd)		; Hyp.cls 5220
asm_1_4086_n_ns_d:		; Hyp.cls 5221
            ld d, a		; Hyp.cls 5222
            ld a, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5223
            cp d		; Hyp.cls 5224
            jr nz, asm_1_4086_n_ns_nx		; Hyp.cls 5225
            inc b		; Hyp.cls 5226
asm_1_4086_n_ns_nx:		; Hyp.cls 5227
            dec e		; Hyp.cls 5228
            jr nz, asm_1_4086_n_ns_lp		; Hyp.cls 5229
asm_1_4086_n_ns_end:		; Hyp.cls 5230
            ld a, b		; Hyp.cls 5231
            jp asm_1_4086_n_nt_ret		; Hyp.cls 5232
; 8: the network's details (IPCONFIG): the M4's NETSTAT (its message; 5 at its end: connected),
; then NETRSSI (the signal) and GETNETWORK (+112 the addresses, +190 the MAC) - as its |NETSTAT
asm_1_4086_n_nt_info:		; Hyp.cls 5235
            ld hl, asm_1_4086_n_nt_pk + 192      ; (the 64 bytes made at nt_pk + 192; the M4's answers read to nt_pk) [5236]
            ld b, 64		; Hyp.cls 5237
asm_1_4086_n_ni_clr:		; Hyp.cls 5238
            ld (hl), 0		; Hyp.cls 5239
            inc hl		; Hyp.cls 5240
            djnz asm_1_4086_n_ni_clr		; Hyp.cls 5241
            ld a, 255		; Hyp.cls 5242
            ld (asm_1_4086_n_nt_pk + 193), a     ; (the signal: none) [5243]
            ld a, (asm_1_4086_n_nt_rom)		; Hyp.cls 5244
            inc a		; Hyp.cls 5245
            jp z, asm_1_4086_n_ni_out            ; (off: 0) [5246]
            ld a, 2		; Hyp.cls 5247
            ld hl, #4323            ; C_NETSTAT [5248]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5249
            call asm_1_4086_n_nt_go		; Hyp.cls 5250
            ld hl, (asm_1_4086_n_nt_rsp)		; Hyp.cls 5251
            ld de, asm_1_4086_n_nt_pk		; Hyp.cls 5252
            ld bc, 64		; Hyp.cls 5253
            call asm_1_4086_n_nt_rd		; Hyp.cls 5254
            ld hl, asm_1_4086_n_nt_pk + 3        ; its message, to its end or a control character [5255]
            ld de, asm_1_4086_n_nt_pk + 220		; Hyp.cls 5256
            ld b, 31		; Hyp.cls 5257
asm_1_4086_n_ni_txt:		; Hyp.cls 5258
            ld a, (hl)		; Hyp.cls 5259
            cp 32		; Hyp.cls 5260
            jr c, asm_1_4086_n_ni_t1		; Hyp.cls 5261
            ld (de), a		; Hyp.cls 5262
            inc hl		; Hyp.cls 5263
            inc de		; Hyp.cls 5264
            djnz asm_1_4086_n_ni_txt		; Hyp.cls 5265
asm_1_4086_n_ni_t1:		; Hyp.cls 5266
            ld a, 1		; Hyp.cls 5267
            ld (asm_1_4086_n_nt_pk + 192), a     ; on (not connected) [5268]
            ld a, (asm_1_4086_n_nt_pk)           ; the state: at [the answer's length] [5269]
            cp 64		; Hyp.cls 5270
            jp nc, asm_1_4086_n_ni_out		; Hyp.cls 5271
            ld e, a		; Hyp.cls 5272
            ld d, 0		; Hyp.cls 5273
            ld hl, asm_1_4086_n_nt_pk		; Hyp.cls 5274
            add hl, de		; Hyp.cls 5275
            ld a, (hl)		; Hyp.cls 5276
            cp 5		; Hyp.cls 5277
            jp nz, asm_1_4086_n_ni_out		; Hyp.cls 5278
            ld a, 2		; Hyp.cls 5279
            ld (asm_1_4086_n_nt_pk + 192), a     ; connected [5280]
            ld hl, #4337            ; C_NETRSSI [5281]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5282
            call asm_1_4086_n_nt_go		; Hyp.cls 5283
            ld a, (asm_1_4086_n_sv_tmp + 3)		; Hyp.cls 5284
            ld (asm_1_4086_n_nt_pk + 193), a		; Hyp.cls 5285
            ld a, 2		; Hyp.cls 5286
            ld hl, #433B            ; C_GETNETWORK [5287]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5288
            call asm_1_4086_n_nt_go		; Hyp.cls 5289
            ld hl, (asm_1_4086_n_nt_rsp)		; Hyp.cls 5290
            ld de, 115		; Hyp.cls 5291
            add hl, de		; Hyp.cls 5292
            ld de, asm_1_4086_n_nt_pk		; Hyp.cls 5293
            ld bc, 84               ; (its +115 to +198: the addresses, the MAC) [5294]
            call asm_1_4086_n_nt_rd		; Hyp.cls 5295
            ld hl, asm_1_4086_n_nt_pk		; Hyp.cls 5296
            ld de, asm_1_4086_n_nt_pk + 194		; Hyp.cls 5297
            ld bc, 20		; Hyp.cls 5298
            ldir		; Hyp.cls 5299
            ld hl, asm_1_4086_n_nt_pk + 78		; Hyp.cls 5300
            ld de, asm_1_4086_n_nt_pk + 214		; Hyp.cls 5301
            ld bc, 6		; Hyp.cls 5302
            ldir		; Hyp.cls 5303
asm_1_4086_n_ni_out:		; Hyp.cls 5304
            ld hl, asm_1_4086_n_nt_pk + 192		; Hyp.cls 5305
            ld de, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5306
            ld bc, 64		; Hyp.cls 5307
            call asm_1_4086_n_sv_out		; Hyp.cls 5308
            ld a, (asm_1_4086_n_nt_pk + 192)		; Hyp.cls 5309
            jp asm_1_4086_n_nt_ret		; Hyp.cls 5310
; 9: the network set - the M4's SETNETWORK with the text (what |NETSET takes)
asm_1_4086_n_nt_set:		; Hyp.cls 5312
            ld a, (asm_1_4086_n_nt_rom)		; Hyp.cls 5313
            inc a		; Hyp.cls 5314
            jp z, asm_1_4086_n_sv_err		; Hyp.cls 5315
            ld a, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 5316
            cp 120		; Hyp.cls 5317
            jp nc, asm_1_4086_n_sv_err		; Hyp.cls 5318
            ld c, a		; Hyp.cls 5319
            ld b, 0		; Hyp.cls 5320
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5321
            ld de, asm_1_4086_n_nt_pk + 3		; Hyp.cls 5322
            push bc		; Hyp.cls 5323
            call asm_1_4086_n_sv_in		; Hyp.cls 5324
            pop bc		; Hyp.cls 5325
            ld hl, asm_1_4086_n_nt_pk + 3		; Hyp.cls 5326
            add hl, bc		; Hyp.cls 5327
            ld (hl), 0		; Hyp.cls 5328
            ld a, c		; Hyp.cls 5329
            add a, 3		; Hyp.cls 5330
            ld hl, #4321            ; C_SETNETWORK [5331]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5332
            call asm_1_4086_n_nt_go		; Hyp.cls 5333
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5334
; 10: the sockets (NETSTAT): 8 bytes each - the slot, the state, the bytes waiting, the IP
asm_1_4086_n_nt_list:		; Hyp.cls 5336
            ld hl, asm_1_4086_n_nt_pk + 192		; Hyp.cls 5337
            ld b, 64		; Hyp.cls 5338
asm_1_4086_n_nl_clr:		; Hyp.cls 5339
            ld (hl), 0		; Hyp.cls 5340
            inc hl		; Hyp.cls 5341
            djnz asm_1_4086_n_nl_clr		; Hyp.cls 5342
            xor a		; Hyp.cls 5343
            ld (asm_1_4086_n_sv_tmp), a		; Hyp.cls 5344
            ld a, (asm_1_4086_n_nt_rom)		; Hyp.cls 5345
            inc a		; Hyp.cls 5346
            jp z, asm_1_4086_n_nl_out		; Hyp.cls 5347
            ld bc, 0                ; B the socket, C how many in use [5348]
asm_1_4086_n_nl_lp:		; Hyp.cls 5349
            push bc		; Hyp.cls 5350
            ld hl, asm_1_4086_n_nt_own		; Hyp.cls 5351
            ld e, b		; Hyp.cls 5352
            ld d, 0		; Hyp.cls 5353
            add hl, de		; Hyp.cls 5354
            ld a, (hl)		; Hyp.cls 5355
            or a		; Hyp.cls 5356
            jr z, asm_1_4086_n_nl_nx		; Hyp.cls 5357
            ld l, b		; Hyp.cls 5358
            ld h, 0		; Hyp.cls 5359
            add hl, hl		; Hyp.cls 5360
            add hl, hl		; Hyp.cls 5361
            add hl, hl		; Hyp.cls 5362
            ld de, asm_1_4086_n_nt_pk + 192		; Hyp.cls 5363
            add hl, de		; Hyp.cls 5364
            ld (hl), a              ; the slot [5365]
            push hl		; Hyp.cls 5366
            ld a, b		; Hyp.cls 5367
            call asm_1_4086_n_nt_ent		; Hyp.cls 5368
            ld de, asm_1_4086_n_sv_tmp + 8       ; (its 16 bytes: the state, +2 the bytes waiting, +4 the IP) [5369]
            ld bc, 8		; Hyp.cls 5370
            call asm_1_4086_n_nt_rd		; Hyp.cls 5371
            pop de		; Hyp.cls 5372
            inc de		; Hyp.cls 5373
            ld hl, asm_1_4086_n_sv_tmp + 8		; Hyp.cls 5374
            ldi                     ; the state [5375]
            inc hl		; Hyp.cls 5376
            ldi                     ; the bytes waiting [5377]
            ldi		; Hyp.cls 5378
            ldi                     ; the IP [5379]
            ldi		; Hyp.cls 5380
            ldi		; Hyp.cls 5381
            ldi		; Hyp.cls 5382
            pop bc		; Hyp.cls 5383
            inc c		; Hyp.cls 5384
            push bc		; Hyp.cls 5385
asm_1_4086_n_nl_nx:		; Hyp.cls 5386
            pop bc		; Hyp.cls 5387
            inc b		; Hyp.cls 5388
            ld a, b		; Hyp.cls 5389
            cp asm_1_4086_n_NT_N		; Hyp.cls 5390
            jr c, asm_1_4086_n_nl_lp		; Hyp.cls 5391
            ld a, c		; Hyp.cls 5392
            ld (asm_1_4086_n_sv_tmp), a		; Hyp.cls 5393
asm_1_4086_n_nl_out:		; Hyp.cls 5394
            ld hl, asm_1_4086_n_nt_pk + 192		; Hyp.cls 5395
            ld de, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5396
            ld bc, 64		; Hyp.cls 5397
            call asm_1_4086_n_sv_out		; Hyp.cls 5398
            ld a, (asm_1_4086_n_sv_tmp)		; Hyp.cls 5399
            jp asm_1_4086_n_nt_ret		; Hyp.cls 5400
; 21: a name looked up
asm_1_4086_n_nt_look:		; Hyp.cls 5402
            ld a, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 5403
            cp 64		; Hyp.cls 5404
            jp nc, asm_1_4086_n_sv_err		; Hyp.cls 5405
            ld c, a		; Hyp.cls 5406
            ld b, 0		; Hyp.cls 5407
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5408
            ld de, asm_1_4086_n_nt_pk + 3		; Hyp.cls 5409
            push bc		; Hyp.cls 5410
            call asm_1_4086_n_sv_in		; Hyp.cls 5411
            pop bc		; Hyp.cls 5412
            ld hl, asm_1_4086_n_nt_pk + 3		; Hyp.cls 5413
            add hl, bc		; Hyp.cls 5414
            ld (hl), 0		; Hyp.cls 5415
            ld a, c		; Hyp.cls 5416
            add a, 3		; Hyp.cls 5417
            ld hl, #4336            ; C_NETHOSTIP [5418]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5419
            call asm_1_4086_n_nt_go		; Hyp.cls 5420
            jp asm_1_4086_n_nt_ans		; Hyp.cls 5421
; 22: a socket's 16 bytes to the slot
asm_1_4086_n_nt_stat:		; Hyp.cls 5423
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 5424
            call asm_1_4086_n_nt_ent		; Hyp.cls 5425
            ld de, asm_1_4086_n_sv_tmp		; Hyp.cls 5426
            ld bc, 16		; Hyp.cls 5427
            call asm_1_4086_n_nt_rd		; Hyp.cls 5428
            ld hl, asm_1_4086_n_sv_tmp		; Hyp.cls 5429
            ld de, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5430
            ld bc, 16		; Hyp.cls 5431
            call asm_1_4086_n_sv_out		; Hyp.cls 5432
            ld a, (asm_1_4086_n_sv_tmp)		; Hyp.cls 5433
            jp asm_1_4086_n_nt_ret		; Hyp.cls 5434
; 23: a TCP socket
asm_1_4086_n_nt_sock:		; Hyp.cls 5436
            ld hl, #0600            ; (domain 0, type 0, protocol 6: TCP) [5437]
            ld (asm_1_4086_n_nt_pk + 4), hl		; Hyp.cls 5438
            xor a		; Hyp.cls 5439
            ld (asm_1_4086_n_nt_pk + 3), a		; Hyp.cls 5440
            ld a, 5		; Hyp.cls 5441
            ld hl, #4331            ; C_NETSOCKET [5442]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5443
            call asm_1_4086_n_nt_go		; Hyp.cls 5444
            ld a, (asm_1_4086_n_sv_tmp + 3)		; Hyp.cls 5445
            cp asm_1_4086_n_NT_N		; Hyp.cls 5446
            jp nc, asm_1_4086_n_nt_sk1		; Hyp.cls 5447
            ld e, a		; Hyp.cls 5448
            ld d, 0		; Hyp.cls 5449
            ld hl, asm_1_4086_n_nt_own		; Hyp.cls 5450
            add hl, de		; Hyp.cls 5451
            ld a, (var_hyp_svc_t)		; Hyp.cls 5452
            ld (hl), a		; Hyp.cls 5453
            jp asm_1_4086_n_nt_ans		; Hyp.cls 5454
asm_1_4086_n_nt_sk1:		; Hyp.cls 5455
            cp 255		; Hyp.cls 5456
            jp z, asm_1_4086_n_nt_ret		; Hyp.cls 5457
            call asm_1_4086_n_nt_close           ; (one this can't keep: closed) [5458]
            ld a, 255		; Hyp.cls 5459
            jp asm_1_4086_n_nt_ret		; Hyp.cls 5460
; 24: connected to an IP address and port
asm_1_4086_n_nt_conn:		; Hyp.cls 5462
            ld hl, asm_1_4086_n_sv_blk + 1		; Hyp.cls 5463
            ld de, asm_1_4086_n_nt_pk + 3		; Hyp.cls 5464
            ld bc, 7		; Hyp.cls 5465
            ldir		; Hyp.cls 5466
            ld a, 9		; Hyp.cls 5467
            ld hl, #4332            ; C_NETCONNECT [5468]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5469
            call asm_1_4086_n_nt_go		; Hyp.cls 5470
            jp asm_1_4086_n_nt_ans		; Hyp.cls 5471
; 25: bytes sent
asm_1_4086_n_nt_send:		; Hyp.cls 5473
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [5474]
            ld (var_hyp_nta), a		; Hyp.cls 5475
            ld hl, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 5476
            ld a, h		; Hyp.cls 5477
            or a		; Hyp.cls 5478
            jp nz, asm_1_4086_n_sv_err		; Hyp.cls 5479
            ld a, l		; Hyp.cls 5480
            or a		; Hyp.cls 5481
            jp z, asm_1_4086_n_sv_err		; Hyp.cls 5482
            cp 241		; Hyp.cls 5483
            jp nc, asm_1_4086_n_sv_err		; Hyp.cls 5484
            ld (asm_1_4086_n_nt_pk + 4), hl		; Hyp.cls 5485
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 5486
            ld (asm_1_4086_n_nt_pk + 3), a		; Hyp.cls 5487
            ld b, h		; Hyp.cls 5488
            ld c, l		; Hyp.cls 5489
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5490
            ld de, asm_1_4086_n_nt_pk + 6		; Hyp.cls 5491
            call asm_1_4086_n_sv_in		; Hyp.cls 5492
            ld a, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 5493
            add a, 5		; Hyp.cls 5494
            ld hl, #4334            ; C_NETSEND [5495]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5496
            call asm_1_4086_n_nt_go		; Hyp.cls 5497
            jp asm_1_4086_n_nt_ans		; Hyp.cls 5498
; 26: bytes received
asm_1_4086_n_nt_recv:		; Hyp.cls 5500
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [5501]
            ld (var_hyp_nta), a		; Hyp.cls 5502
            ld hl, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 5503
            ld de, 2049		; Hyp.cls 5504
            or a		; Hyp.cls 5505
            sbc hl, de		; Hyp.cls 5506
            jp nc, asm_1_4086_n_sv_err		; Hyp.cls 5507
            ld hl, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 5508
            ld (asm_1_4086_n_nt_pk + 4), hl		; Hyp.cls 5509
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 5510
            ld (asm_1_4086_n_nt_pk + 3), a		; Hyp.cls 5511
            ld a, 5		; Hyp.cls 5512
            ld hl, #4335            ; C_NETRECV [5513]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5514
            call asm_1_4086_n_nt_go		; Hyp.cls 5515
            ld hl, 0		; Hyp.cls 5516
            ld a, (asm_1_4086_n_sv_tmp + 3)		; Hyp.cls 5517
            or a		; Hyp.cls 5518
            jr nz, asm_1_4086_n_nt_rc1		; Hyp.cls 5519
            ld hl, (asm_1_4086_n_sv_tmp + 4)     ; how many (no more than asked for) [5520]
            ld de, (asm_1_4086_n_sv_blk + 4)		; Hyp.cls 5521
            or a		; Hyp.cls 5522
            sbc hl, de		; Hyp.cls 5523
            add hl, de		; Hyp.cls 5524
            jr c, asm_1_4086_n_nt_rc0		; Hyp.cls 5525
            ex de, hl		; Hyp.cls 5526
asm_1_4086_n_nt_rc0:		; Hyp.cls 5527
            ld (asm_1_4086_n_sv_n), hl		; Hyp.cls 5528
            push hl		; Hyp.cls 5529
            ld hl, (asm_1_4086_n_nt_rsp)         ; from the M4's ROM to the slot [5530]
            ld de, 6		; Hyp.cls 5531
            add hl, de		; Hyp.cls 5532
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 5533
            ld a, (asm_1_4086_n_nt_rom)		; Hyp.cls 5534
            ld (asm_1_4086_n_sv_ss), a		; Hyp.cls 5535
            ld a, 3		; Hyp.cls 5536
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 5537
            ld hl, (asm_1_4086_n_sv_blk + 2)		; Hyp.cls 5538
            ld (asm_1_4086_n_sv_da), hl		; Hyp.cls 5539
            xor a		; Hyp.cls 5540
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 5541
            call asm_1_4086_n_sv_copy		; Hyp.cls 5542
            pop hl		; Hyp.cls 5543
asm_1_4086_n_nt_rc1:		; Hyp.cls 5544
            ld (asm_1_4086_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [5545]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5546
            ld de, 6		; Hyp.cls 5547
            add hl, de		; Hyp.cls 5548
            ex de, hl		; Hyp.cls 5549
            ld hl, asm_1_4086_n_sv_tmp + 4		; Hyp.cls 5550
            ld bc, 2		; Hyp.cls 5551
            call asm_1_4086_n_sv_out		; Hyp.cls 5552
            jp asm_1_4086_n_nt_ans		; Hyp.cls 5553
; nt_chk - Byte(1): a socket of this slot's (else the request fails)
asm_1_4086_n_nt_chk:		; Hyp.cls 5555
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 5556
            cp asm_1_4086_n_NT_N		; Hyp.cls 5557
            jp nc, asm_1_4086_n_nt_chk1		; Hyp.cls 5558
            ld e, a		; Hyp.cls 5559
            ld d, 0		; Hyp.cls 5560
            ld hl, asm_1_4086_n_nt_own		; Hyp.cls 5561
            add hl, de		; Hyp.cls 5562
            ld a, (var_hyp_svc_t)		; Hyp.cls 5563
            cp (hl)		; Hyp.cls 5564
            ret z		; Hyp.cls 5565
            jp asm_1_4086_n_sv_err		; Hyp.cls 5566
asm_1_4086_n_nt_chk1:		; Hyp.cls 5567
            cp 255                  ; (255: the lookup's - 22 only) [5568]
            jp nz, asm_1_4086_n_sv_err		; Hyp.cls 5569
            ld a, b		; Hyp.cls 5570
            cp 22		; Hyp.cls 5571
            ret z		; Hyp.cls 5572
            jp asm_1_4086_n_sv_err		; Hyp.cls 5573
; nt_close - socket A closed (no longer anyone's)
asm_1_4086_n_nt_close:		; Hyp.cls 5575
            ld (asm_1_4086_n_nt_pk + 3), a		; Hyp.cls 5576
            cp asm_1_4086_n_NT_N		; Hyp.cls 5577
            jr nc, asm_1_4086_n_nt_cl1		; Hyp.cls 5578
            ld e, a		; Hyp.cls 5579
            ld d, 0		; Hyp.cls 5580
            ld hl, asm_1_4086_n_nt_own		; Hyp.cls 5581
            add hl, de		; Hyp.cls 5582
            ld (hl), 0		; Hyp.cls 5583
asm_1_4086_n_nt_cl1:		; Hyp.cls 5584
            ld a, 3		; Hyp.cls 5585
            ld hl, #4333            ; C_NETCLOSE [5586]
            call asm_1_4086_n_nt_hdr		; Hyp.cls 5587
; nt_go - the packet at nt_pk to the M4 (its size first); the answer's first 8 bytes to sv_tmp
asm_1_4086_n_nt_go:		; Hyp.cls 5589
            ld hl, asm_1_4086_n_nt_pk		; Hyp.cls 5590
            ld bc, #FE00		; Hyp.cls 5591
            ld d, (hl)		; Hyp.cls 5592
            inc d		; Hyp.cls 5593
asm_1_4086_n_nt_go1:		; Hyp.cls 5594
            inc b		; Hyp.cls 5595
            outi		; Hyp.cls 5596
            dec d		; Hyp.cls 5597
            jr nz, asm_1_4086_n_nt_go1		; Hyp.cls 5598
            ld bc, #FC00		; Hyp.cls 5599
            out (c), c		; Hyp.cls 5600
            ld hl, (asm_1_4086_n_nt_rsp)		; Hyp.cls 5601
            ld de, asm_1_4086_n_sv_tmp		; Hyp.cls 5602
            ld bc, 8		; Hyp.cls 5603
; nt_rd - BC bytes of the M4's ROM from HL to DE (here)
asm_1_4086_n_nt_rd:		; Hyp.cls 5605
            push hl		; Hyp.cls 5606
            push de		; Hyp.cls 5607
            push bc		; Hyp.cls 5608
            ld a, (asm_1_4086_n_nt_rom)		; Hyp.cls 5609
            ld c, a		; Hyp.cls 5610
            call #B90F              ; KL ROM SELECT [5611]
            di		; Hyp.cls 5612
            ld (asm_1_4086_n_nt_old), bc		; Hyp.cls 5613
            pop bc		; Hyp.cls 5614
            pop de		; Hyp.cls 5615
            pop hl		; Hyp.cls 5616
            ld a, h		; Hyp.cls 5617
            or #C0		; Hyp.cls 5618
            ld h, a		; Hyp.cls 5619
            ldir		; Hyp.cls 5620
            ld bc, (asm_1_4086_n_nt_old)		; Hyp.cls 5621
            call #B918              ; KL ROM DESELECT [5622]
            di		; Hyp.cls 5623
            ret		; Hyp.cls 5624
; nt_hdr - the packet's size A, its command HL
asm_1_4086_n_nt_hdr:		; Hyp.cls 5626
            ld (asm_1_4086_n_nt_pk), a		; Hyp.cls 5627
            ld (asm_1_4086_n_nt_pk + 1), hl		; Hyp.cls 5628
            ret		; Hyp.cls 5629
; nt_ent - socket A's 16 bytes in the M4's table: HL (255: the first - the lookup's)
asm_1_4086_n_nt_ent:		; Hyp.cls 5631
            cp 255		; Hyp.cls 5632
            jr nz, asm_1_4086_n_nt_e1		; Hyp.cls 5633
            xor a		; Hyp.cls 5634
asm_1_4086_n_nt_e1:		; Hyp.cls 5635
            ld l, a		; Hyp.cls 5636
            ld h, 0		; Hyp.cls 5637
            add hl, hl		; Hyp.cls 5638
            add hl, hl		; Hyp.cls 5639
            add hl, hl		; Hyp.cls 5640
            add hl, hl		; Hyp.cls 5641
            ld de, (asm_1_4086_n_nt_skt)		; Hyp.cls 5642
            add hl, de		; Hyp.cls 5643
            ret		; Hyp.cls 5644
; nt_m4c - the claim on M4 0 held by C (255 CyborgOS, 0 given back)
asm_1_4086_n_nt_m4c:		; Hyp.cls 5646
            push bc		; Hyp.cls 5647
            ld hl, asm_1_4086_n_sv_blk + 1		; Hyp.cls 5648
            ld (hl), 0		; Hyp.cls 5649
            inc hl		; Hyp.cls 5650
            ld (hl), 'M'		; Hyp.cls 5651
            inc hl		; Hyp.cls 5652
            ld (hl), '4'		; Hyp.cls 5653
            ld b, 6		; Hyp.cls 5654
asm_1_4086_n_nt_m4c1:		; Hyp.cls 5655
            inc hl		; Hyp.cls 5656
            ld (hl), ' '		; Hyp.cls 5657
            djnz asm_1_4086_n_nt_m4c1		; Hyp.cls 5658
            call asm_1_4086_n_cl_find		; Hyp.cls 5659
            pop bc		; Hyp.cls 5660
            jr nz, asm_1_4086_n_nt_m4c2		; Hyp.cls 5661
            ld (hl), c              ; (CyborgOS's now - or no one's) [5662]
            ret		; Hyp.cls 5663
asm_1_4086_n_nt_m4c2:		; Hyp.cls 5664
            ld a, c		; Hyp.cls 5665
            or a		; Hyp.cls 5666
            ret z		; Hyp.cls 5667
            ld hl, asm_1_4086_n_sv_cl            ; into a free record [5668]
            ld de, 10		; Hyp.cls 5669
            ld b, asm_1_4086_n_CL_N		; Hyp.cls 5670
asm_1_4086_n_nt_m4c3:		; Hyp.cls 5671
            ld a, (hl)		; Hyp.cls 5672
            or a		; Hyp.cls 5673
            jr z, asm_1_4086_n_nt_m4c4		; Hyp.cls 5674
            add hl, de		; Hyp.cls 5675
            djnz asm_1_4086_n_nt_m4c3		; Hyp.cls 5676
            ret		; Hyp.cls 5677
asm_1_4086_n_nt_m4c4:		; Hyp.cls 5678
            ld (hl), c		; Hyp.cls 5679
            inc hl		; Hyp.cls 5680
            ex de, hl		; Hyp.cls 5681
            ld hl, asm_1_4086_n_sv_blk + 1		; Hyp.cls 5682
            ld bc, 9		; Hyp.cls 5683
            ldir		; Hyp.cls 5684
            ret		; Hyp.cls 5685
; sv_in - BC bytes from the slot's HL to DE (here, in the service page)
asm_1_4086_n_sv_in:		; Hyp.cls 5687
            ld (asm_1_4086_n_sv_sa), hl		; Hyp.cls 5688
            ld (asm_1_4086_n_sv_da), de		; Hyp.cls 5689
            ld (asm_1_4086_n_sv_n), bc		; Hyp.cls 5690
            ld a, 2		; Hyp.cls 5691
            ld (asm_1_4086_n_sv_sk), a		; Hyp.cls 5692
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 5693
            ld (asm_1_4086_n_sv_ss), hl		; Hyp.cls 5694
            ld a, 1		; Hyp.cls 5695
            ld (asm_1_4086_n_sv_dk), a		; Hyp.cls 5696
            ld hl, (var_hyp_svp)		; Hyp.cls 5697
            ld (asm_1_4086_n_sv_ds), hl		; Hyp.cls 5698
            xor a		; Hyp.cls 5699
            ld (asm_1_4086_n_sv_stop), a		; Hyp.cls 5700
            call asm_1_4086_n_sv_copy		; Hyp.cls 5701
            ld a, 2                 ; (the copies to the slot again) [5702]
            ld (asm_1_4086_n_sv_dk), a		; Hyp.cls 5703
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 5704
            ld (asm_1_4086_n_sv_ds), hl		; Hyp.cls 5705
            ret		; Hyp.cls 5706
; ---- 28-33: the ports - a program serving others: a service (RAT: decisions, a model: its
; weights ...) opens a port by name (8 characters); any slot calls it: its message (128 bytes at
; most) into the port's box, the server receives it, replies, the caller gets the answer. One call
; at a time a port (another caller meanwhile: 1, busy - try again). The request: Byte(2-9) the
; port's name, Word(10) where the message is / goes, Byte(12) its length; back in Byte(12) the
; length, Byte(13) the caller (32). The answers: 0 done, 1 not yet (busy, no answer, no message:
; Main lets the slot sleep a tick), 2 no such port / not this slot's, 255 no room (8 ports)
;   28  open the port (0: it is this slot's - now, or already; 2 another slot's)
;   29  close it (2: not this slot's)
;   30  call it: the message from Word(10), Byte(12) long, into its box
;   31  the answer to this slot's call: to Word(10), its length to Byte(12) (1: none yet)
;   32  the server's next message: to Word(10), its length to Byte(12), the caller to Byte(13)
;   33  the server's reply to it: from Word(10), Byte(12) long (a caller that has gone: dropped)
; A port: +0 its slot (0: free), +1 its name, +9 its state (0 free, 1 a message in, 2 received,
; 3 answered), +10 the caller, +11 the length, +12 the box (128 bytes). Freed with its slot
asm_1_4086_n_PT_N:       equ 8		; Hyp.cls 5722
asm_1_4086_n_PT_SZ:      equ 140		; Hyp.cls 5723
asm_1_4086_n_sv_port:		; Hyp.cls 5724
            ld (asm_1_4086_n_pt_op), a		; Hyp.cls 5725
            call asm_1_4086_n_pt_find            ; Z: HL = the port named Byte(2-9); pt_fr: a free record (0: none) [5726]
            ld (asm_1_4086_n_pt_rec), hl		; Hyp.cls 5727
            ld a, 0		; Hyp.cls 5728
            jr z, asm_1_4086_n_sp_f		; Hyp.cls 5729
            inc a		; Hyp.cls 5730
asm_1_4086_n_sp_f:		; Hyp.cls 5731
            ld (asm_1_4086_n_pt_has), a          ; 0 there, 1 not [5732]
            ld a, (var_hyp_svc_t)		; Hyp.cls 5733
            ld (asm_1_4086_n_pt_me), a		; Hyp.cls 5734
            ld a, (asm_1_4086_n_sv_blk + 12)     ; the length: 128 at most [5735]
            cp 129		; Hyp.cls 5736
            jr c, asm_1_4086_n_sp_l		; Hyp.cls 5737
            ld a, 128		; Hyp.cls 5738
            ld (asm_1_4086_n_sv_blk + 12), a		; Hyp.cls 5739
asm_1_4086_n_sp_l:		; Hyp.cls 5740
            ld a, (asm_1_4086_n_pt_op)		; Hyp.cls 5741
            cp 28		; Hyp.cls 5742
            jr z, asm_1_4086_n_pt_open		; Hyp.cls 5743
            ld a, (asm_1_4086_n_pt_has)		; Hyp.cls 5744
            or a		; Hyp.cls 5745
            jr nz, asm_1_4086_n_pt_two           ; (no such port) [5746]
            ld hl, (asm_1_4086_n_pt_rec)		; Hyp.cls 5747
            ld a, (asm_1_4086_n_pt_op)		; Hyp.cls 5748
            cp 29		; Hyp.cls 5749
            jr z, asm_1_4086_n_pt_close		; Hyp.cls 5750
            cp 30		; Hyp.cls 5751
            jp z, asm_1_4086_n_pt_call		; Hyp.cls 5752
            cp 31		; Hyp.cls 5753
            jp z, asm_1_4086_n_pt_poll		; Hyp.cls 5754
            cp 32		; Hyp.cls 5755
            jp z, asm_1_4086_n_pt_recv		; Hyp.cls 5756
            jp asm_1_4086_n_pt_reply		; Hyp.cls 5757
asm_1_4086_n_pt_two:		; Hyp.cls 5758
            ld a, 2		; Hyp.cls 5759
            jr asm_1_4086_n_pt_ret		; Hyp.cls 5760
asm_1_4086_n_pt_one:		; Hyp.cls 5761
            ld a, 1		; Hyp.cls 5762
asm_1_4086_n_pt_ret:		; Hyp.cls 5763
            ld sp, (asm_1_4086_n_sv_sp)		; Hyp.cls 5764
            ret		; Hyp.cls 5765
; 28: open
asm_1_4086_n_pt_open:		; Hyp.cls 5767
            ld a, (asm_1_4086_n_pt_has)		; Hyp.cls 5768
            or a		; Hyp.cls 5769
            jr nz, asm_1_4086_n_po_new		; Hyp.cls 5770
            ld hl, (asm_1_4086_n_pt_rec)		; Hyp.cls 5771
            ld a, (asm_1_4086_n_pt_me)		; Hyp.cls 5772
            cp (hl)		; Hyp.cls 5773
            jp z, asm_1_4086_n_sv_ok		; Hyp.cls 5774
            jr asm_1_4086_n_pt_two		; Hyp.cls 5775
asm_1_4086_n_po_new:		; Hyp.cls 5776
            ld hl, (asm_1_4086_n_pt_fr)		; Hyp.cls 5777
            ld a, h		; Hyp.cls 5778
            or l		; Hyp.cls 5779
            jp z, asm_1_4086_n_sv_err		; Hyp.cls 5780
            ld a, (asm_1_4086_n_pt_me)		; Hyp.cls 5781
            ld (hl), a		; Hyp.cls 5782
            inc hl		; Hyp.cls 5783
            ex de, hl		; Hyp.cls 5784
            ld hl, asm_1_4086_n_sv_blk + 2		; Hyp.cls 5785
            ld bc, 8		; Hyp.cls 5786
            ldir		; Hyp.cls 5787
            ex de, hl		; Hyp.cls 5788
            xor a		; Hyp.cls 5789
            ld (hl), a              ; free [5790]
            inc hl		; Hyp.cls 5791
            ld (hl), a              ; no caller [5792]
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5793
; 29: close
asm_1_4086_n_pt_close:		; Hyp.cls 5795
            ld a, (asm_1_4086_n_pt_me)		; Hyp.cls 5796
            cp (hl)		; Hyp.cls 5797
            jr nz, asm_1_4086_n_pt_two		; Hyp.cls 5798
            ld (hl), 0		; Hyp.cls 5799
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5800
; 30: call - the message into the box (the box busy: 1)
asm_1_4086_n_pt_call:		; Hyp.cls 5802
            ld de, 9		; Hyp.cls 5803
            add hl, de		; Hyp.cls 5804
            ld a, (hl)		; Hyp.cls 5805
            or a		; Hyp.cls 5806
            jr nz, asm_1_4086_n_pt_one		; Hyp.cls 5807
            inc hl		; Hyp.cls 5808
            ld a, (asm_1_4086_n_pt_me)		; Hyp.cls 5809
            ld (hl), a              ; the caller [5810]
            inc hl		; Hyp.cls 5811
            ld a, (asm_1_4086_n_sv_blk + 12)		; Hyp.cls 5812
            ld (hl), a              ; the length [5813]
            inc hl		; Hyp.cls 5814
            ex de, hl               ; DE = the box [5815]
            ld c, a		; Hyp.cls 5816
            ld b, 0		; Hyp.cls 5817
            ld a, b		; Hyp.cls 5818
            or c		; Hyp.cls 5819
            jr z, asm_1_4086_n_pc_0		; Hyp.cls 5820
            ld hl, (asm_1_4086_n_sv_blk + 10)		; Hyp.cls 5821
            call asm_1_4086_n_sv_in		; Hyp.cls 5822
asm_1_4086_n_pc_0:		; Hyp.cls 5823
            ld hl, (asm_1_4086_n_pt_rec)		; Hyp.cls 5824
            ld de, 9		; Hyp.cls 5825
            add hl, de		; Hyp.cls 5826
            ld (hl), 1              ; a message in [5827]
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5828
; 31: the answer to this slot's call
asm_1_4086_n_pt_poll:		; Hyp.cls 5830
            ld de, 9		; Hyp.cls 5831
            add hl, de		; Hyp.cls 5832
            ld a, (hl)		; Hyp.cls 5833
            or a		; Hyp.cls 5834
            jp z, asm_1_4086_n_pt_two            ; (no call) [5835]
            inc hl		; Hyp.cls 5836
            ld a, (asm_1_4086_n_pt_me)		; Hyp.cls 5837
            cp (hl)		; Hyp.cls 5838
            jp nz, asm_1_4086_n_pt_two           ; (not this slot's call) [5839]
            dec hl		; Hyp.cls 5840
            ld a, (hl)		; Hyp.cls 5841
            cp 3		; Hyp.cls 5842
            jp nz, asm_1_4086_n_pt_one           ; not answered yet [5843]
            ld (hl), 0              ; the box free again [5844]
            inc hl		; Hyp.cls 5845
            ld (hl), 0		; Hyp.cls 5846
            call asm_1_4086_n_pt_give            ; the answer to the slot, its length to Byte(12) [5847]
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5848
; 32: the server's next message
asm_1_4086_n_pt_recv:		; Hyp.cls 5850
            ld a, (asm_1_4086_n_pt_me)		; Hyp.cls 5851
            cp (hl)		; Hyp.cls 5852
            jp nz, asm_1_4086_n_pt_two		; Hyp.cls 5853
            ld de, 9		; Hyp.cls 5854
            add hl, de		; Hyp.cls 5855
            ld a, (hl)		; Hyp.cls 5856
            cp 1		; Hyp.cls 5857
            jp nz, asm_1_4086_n_pt_one           ; nothing in [5858]
            ld (hl), 2              ; received [5859]
            call asm_1_4086_n_pt_give		; Hyp.cls 5860
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5861
; 33: the server's reply
asm_1_4086_n_pt_reply:		; Hyp.cls 5863
            ld a, (asm_1_4086_n_pt_me)		; Hyp.cls 5864
            cp (hl)		; Hyp.cls 5865
            jp nz, asm_1_4086_n_pt_two		; Hyp.cls 5866
            ld de, 9		; Hyp.cls 5867
            add hl, de		; Hyp.cls 5868
            ld a, (hl)		; Hyp.cls 5869
            cp 2		; Hyp.cls 5870
            jp nz, asm_1_4086_n_pt_two           ; (nothing received to reply to) [5871]
            inc hl		; Hyp.cls 5872
            ld a, (hl)		; Hyp.cls 5873
            dec hl		; Hyp.cls 5874
            or a		; Hyp.cls 5875
            jr nz, asm_1_4086_n_pr_1		; Hyp.cls 5876
            ld (hl), a              ; its caller gone: dropped, the box free [5877]
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5878
asm_1_4086_n_pr_1:		; Hyp.cls 5879
            ld (hl), 3              ; answered [5880]
            inc hl		; Hyp.cls 5881
            inc hl		; Hyp.cls 5882
            ld a, (asm_1_4086_n_sv_blk + 12)		; Hyp.cls 5883
            ld (hl), a		; Hyp.cls 5884
            inc hl		; Hyp.cls 5885
            ex de, hl		; Hyp.cls 5886
            ld c, a		; Hyp.cls 5887
            ld b, 0		; Hyp.cls 5888
            ld a, b		; Hyp.cls 5889
            or c		; Hyp.cls 5890
            jp z, asm_1_4086_n_sv_ok		; Hyp.cls 5891
            ld hl, (asm_1_4086_n_sv_blk + 10)		; Hyp.cls 5892
            call asm_1_4086_n_sv_in		; Hyp.cls 5893
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5894
; 34: port Byte(1) (0-7) - its name to the request's Byte(2-9), its slot to Byte(10) (0: free);
; 255 no such port number (PROBE lists the services with it)
asm_1_4086_n_pt_list:		; Hyp.cls 5897
            ld a, (asm_1_4086_n_sv_blk + 1)		; Hyp.cls 5898
            cp asm_1_4086_n_PT_N		; Hyp.cls 5899
            jp nc, asm_1_4086_n_sv_err		; Hyp.cls 5900
            ld hl, asm_1_4086_n_pt_tab		; Hyp.cls 5901
            ld de, asm_1_4086_n_PT_SZ		; Hyp.cls 5902
            or a		; Hyp.cls 5903
            jr z, asm_1_4086_n_pl_2		; Hyp.cls 5904
            ld b, a		; Hyp.cls 5905
asm_1_4086_n_pl_1:		; Hyp.cls 5906
            add hl, de		; Hyp.cls 5907
            djnz asm_1_4086_n_pl_1		; Hyp.cls 5908
asm_1_4086_n_pl_2:		; Hyp.cls 5909
            ld a, (hl)              ; the slot (0 free) [5910]
            inc hl		; Hyp.cls 5911
            ld de, asm_1_4086_n_sv_rec		; Hyp.cls 5912
            ld bc, 8		; Hyp.cls 5913
            ldir		; Hyp.cls 5914
            ld (de), a		; Hyp.cls 5915
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5916
            ld de, 2		; Hyp.cls 5917
            add hl, de		; Hyp.cls 5918
            ex de, hl		; Hyp.cls 5919
            ld hl, asm_1_4086_n_sv_rec		; Hyp.cls 5920
            ld bc, 9		; Hyp.cls 5921
            call asm_1_4086_n_sv_out		; Hyp.cls 5922
            jp asm_1_4086_n_sv_ok		; Hyp.cls 5923
; pt_give - the port's box (pt_rec) to the slot's Word(10); its length and the caller to the
; request's Byte(12), Byte(13)
asm_1_4086_n_pt_give:		; Hyp.cls 5926
            ld hl, (asm_1_4086_n_pt_rec)		; Hyp.cls 5927
            ld de, 10		; Hyp.cls 5928
            add hl, de		; Hyp.cls 5929
            ld a, (hl)		; Hyp.cls 5930
            ld (asm_1_4086_n_pt_tmp + 1), a      ; the caller [5931]
            inc hl		; Hyp.cls 5932
            ld a, (hl)		; Hyp.cls 5933
            ld (asm_1_4086_n_pt_tmp), a          ; the length [5934]
            inc hl		; Hyp.cls 5935
            ld c, a		; Hyp.cls 5936
            ld b, 0		; Hyp.cls 5937
            or a		; Hyp.cls 5938
            jr z, asm_1_4086_n_pg_0		; Hyp.cls 5939
            ld de, (asm_1_4086_n_sv_blk + 10)		; Hyp.cls 5940
            call asm_1_4086_n_sv_out		; Hyp.cls 5941
asm_1_4086_n_pg_0:		; Hyp.cls 5942
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5943
            ld de, 12		; Hyp.cls 5944
            add hl, de		; Hyp.cls 5945
            ex de, hl		; Hyp.cls 5946
            ld hl, asm_1_4086_n_pt_tmp		; Hyp.cls 5947
            ld bc, 2		; Hyp.cls 5948
            jp asm_1_4086_n_sv_out		; Hyp.cls 5949
; pt_find - Z: HL = the port named sv_blk's Byte(2-9), else NZ; pt_fr: a free record (0 none)
asm_1_4086_n_pt_find:		; Hyp.cls 5951
            ld hl, 0		; Hyp.cls 5952
            ld (asm_1_4086_n_pt_fr), hl		; Hyp.cls 5953
            ld hl, asm_1_4086_n_pt_tab		; Hyp.cls 5954
            ld b, asm_1_4086_n_PT_N		; Hyp.cls 5955
asm_1_4086_n_pf_1:		; Hyp.cls 5956
            ld a, (hl)		; Hyp.cls 5957
            or a		; Hyp.cls 5958
            jr nz, asm_1_4086_n_pf_2		; Hyp.cls 5959
            ld a, (asm_1_4086_n_pt_fr + 1)		; Hyp.cls 5960
            or a		; Hyp.cls 5961
            jr nz, asm_1_4086_n_pf_n		; Hyp.cls 5962
            ld (asm_1_4086_n_pt_fr), hl		; Hyp.cls 5963
            jr asm_1_4086_n_pf_n		; Hyp.cls 5964
asm_1_4086_n_pf_2:		; Hyp.cls 5965
            push hl		; Hyp.cls 5966
            push bc		; Hyp.cls 5967
            inc hl		; Hyp.cls 5968
            ld de, asm_1_4086_n_sv_blk + 2		; Hyp.cls 5969
            ld b, 8		; Hyp.cls 5970
asm_1_4086_n_pf_3:		; Hyp.cls 5971
            ld a, (de)		; Hyp.cls 5972
            cp (hl)		; Hyp.cls 5973
            jr nz, asm_1_4086_n_pf_4		; Hyp.cls 5974
            inc hl		; Hyp.cls 5975
            inc de		; Hyp.cls 5976
            djnz asm_1_4086_n_pf_3		; Hyp.cls 5977
asm_1_4086_n_pf_4:		; Hyp.cls 5978
            pop bc		; Hyp.cls 5979
            pop hl		; Hyp.cls 5980
            ret z		; Hyp.cls 5981
asm_1_4086_n_pf_n:		; Hyp.cls 5982
            ld de, asm_1_4086_n_PT_SZ		; Hyp.cls 5983
            add hl, de		; Hyp.cls 5984
            djnz asm_1_4086_n_pf_1		; Hyp.cls 5985
            or 1		; Hyp.cls 5986
            ret		; Hyp.cls 5987
; pt_free - slot C's ports closed; its calls forgotten (a message not received yet, an answer not
; taken: the box free; one being worked on: its reply dropped). Keeps C
asm_1_4086_n_pt_free:		; Hyp.cls 5990
            ld hl, asm_1_4086_n_pt_tab		; Hyp.cls 5991
            ld b, asm_1_4086_n_PT_N		; Hyp.cls 5992
asm_1_4086_n_pt_fr1:		; Hyp.cls 5993
            ld a, (hl)		; Hyp.cls 5994
            cp c		; Hyp.cls 5995
            jr nz, asm_1_4086_n_pt_fr2		; Hyp.cls 5996
            ld (hl), 0		; Hyp.cls 5997
asm_1_4086_n_pt_fr2:		; Hyp.cls 5998
            push hl		; Hyp.cls 5999
            ld de, 10		; Hyp.cls 6000
            add hl, de		; Hyp.cls 6001
            ld a, (hl)		; Hyp.cls 6002
            cp c		; Hyp.cls 6003
            jr nz, asm_1_4086_n_pt_fr4		; Hyp.cls 6004
            ld (hl), 0              ; no caller [6005]
            dec hl		; Hyp.cls 6006
            ld a, (hl)		; Hyp.cls 6007
            cp 2		; Hyp.cls 6008
            jr z, asm_1_4086_n_pt_fr4            ; (being worked on: its reply dropped then) [6009]
            ld (hl), 0		; Hyp.cls 6010
asm_1_4086_n_pt_fr4:		; Hyp.cls 6011
            pop hl		; Hyp.cls 6012
            ld de, asm_1_4086_n_PT_SZ		; Hyp.cls 6013
            add hl, de		; Hyp.cls 6014
            djnz asm_1_4086_n_pt_fr1		; Hyp.cls 6015
            ret		; Hyp.cls 6016
asm_1_4086_n_pt_op:      db 0		; Hyp.cls 6017
asm_1_4086_n_pt_has:     db 0		; Hyp.cls 6018
asm_1_4086_n_pt_me:      db 0		; Hyp.cls 6019
asm_1_4086_n_pt_rec:     dw 0		; Hyp.cls 6020
asm_1_4086_n_pt_fr:      dw 0		; Hyp.cls 6021
asm_1_4086_n_pt_tmp:     dw 0		; Hyp.cls 6022
asm_1_4086_n_nt_rom:     db 255		; Hyp.cls 6023
asm_1_4086_n_nt_old:     dw 0		; Hyp.cls 6024
asm_1_4086_n_nt_rsp:     dw 0		; Hyp.cls 6025
asm_1_4086_n_nt_skt:     dw 0		; Hyp.cls 6026
asm_1_4086_n_nt_own:     ds asm_1_4086_n_NT_N		; Hyp.cls 6027
asm_1_4086_n_sv_sp:      dw 0		; Hyp.cls 6028
asm_1_4086_n_sv_n:       dw 0		; Hyp.cls 6029
asm_1_4086_n_sv_c:       dw 0		; Hyp.cls 6030
asm_1_4086_n_sv_sk:      db 0		; Hyp.cls 6031
asm_1_4086_n_sv_ss:      dw 0		; Hyp.cls 6032
asm_1_4086_n_sv_sa:      dw 0		; Hyp.cls 6033
asm_1_4086_n_sv_dk:      db 0		; Hyp.cls 6034
asm_1_4086_n_sv_ds:      dw 0		; Hyp.cls 6035
asm_1_4086_n_sv_da:      dw 0		; Hyp.cls 6036
asm_1_4086_n_sv_stop:    db 0		; Hyp.cls 6037
asm_1_4086_n_sv_tj:      db 0		; Hyp.cls 6038
asm_1_4086_n_sv_tn:      db 0		; Hyp.cls 6039
asm_1_4086_n_sv_tsg:     dw 0		; Hyp.cls 6040
asm_1_4086_n_sv_blk:     ds 16		; Hyp.cls 6041
asm_1_4086_n_sv_tmp:     ds 16		; Hyp.cls 6042
asm_1_4086_n_sv_rec:     ds 128		; Hyp.cls 6043
asm_1_4086_n_sv_cl:      ds asm_1_4086_n_CL_N * 10            ; the claims (16-19; table 4) [6044]
asm_1_4086_n_nt_pk:      ds 256                  ; a packet to the M4 (21-27) [6045]
asm_1_4086_n_pt_tab:     ds asm_1_4086_n_PT_N * asm_1_4086_n_PT_SZ         ; the ports (28-33) [6046]
asm_1_4086_n_sv_end:		; Hyp.cls 6047
            ASSERT asm_1_4086_n_sv_end <= #8000, "the service page's code"		; Hyp.cls 6048
			ENDM
; ============================================================
; NTC program - generated by NTC BASIC (VB style BASIC to NTC)
; platform: cpcfw (Amstrad CPC - firmware text and keys), starts in normal mode
; ============================================================

			DEVICE AMSTRADCPC6128		; for SAVEAMSDOS at the end
			org #0040

NTC_TERM	equ 0		; Option Terminal: 0 none, 1 VT52, 2 ANSI, 3 ADM-3A, 4 Televideo (CP/M)
NTC_TERM_RT	equ 0		; 1: the program calls StdIO.SetTerminal (the terminal is chosen while it runs)
NTC_STRMAX	equ 82		; the longest string (library buffers, temps)
NTC_MEMBANKS	equ 64		; Option Memory: the most 64K banks the Memory class looks for
NTC_ROMENABLE	equ 1		; Option RomEnable (cpcfw, cpcmin): the start code starts the ROMs
NTC_ROMLIB	equ 0		; 1 = the library is the keyword ROM (Library: ROM; ntcRomAsm builds it)
NTC_WINHOLE	equ 1		; 1 = the program is built round an Option Reserve range over the window #4000-#7FFF
NTC_WINPAGED	equ 0		; (Option HighCode: nothing under the window)
NTC_BUFSIZE	equ 128		; the library's buffer (ntc_buf: FileSystem, Memory.Copy): Option Buffer
NTC_ISLN	equ 1		; interrupt classes (Option Class Interrupt): the slots ntc_isl has (8 bytes each)
NTC_INTS	equ 1		; 0 = the platform never lets interrupts in (;@ints 0: ntc_xn's safe point has no ei)
NTC_PLATRSV	equ 0		; 1 = the platform's fixed areas (;@reserved) are Reserved in the memory map: the build goes round them (the old top-of-RAM asserts are off)
NTC_CPMGFX	equ 0		; 1 = CP/M: Graphics draws on an Amstrad CPC's screen (2.2: #C000, Plus: block 1 from common memory)

ntc_start:
			jr ntc_start2
ntc_bk_sp:		dw 0			; #0042: main RAM's SP while a bank runs
ntc_bk_out:
			out (c), c		; #0044: BC = the other side's RAM setting
			jp ntc_bk_land		; #0046: main RAM switched in
ntc_bk_land:
			ld sp, (ntc_bk_sp)
			ret				; to where main RAM handed over
			ASSERT ntc_bk_out == #0044, "the bank switch must be at #0044"
ntc_start2:
			di
			ld (ntc_csp), sp
			ld a, (#BC77)		; Option RomEnable: start the ROMs again
			cp #DF			; AMSDOS has the cassette calls: they are running
			jp z, ntc_roms_on
			ei
			ld de, ntc_free		; the lowest address the ROMs may use (above the arrays)
			ld hl, #ABFF		; the highest (as usual for AMSDOS: it takes about #A700-#ABFF)
			call #BCCB		; KL ROM WALK: every background ROM
			inc hl			; the first byte the ROMs took
			ld (ntc_roms_at), hl
			ld de, #A600
			or a
			sbc hl, de
			jp nc, ntc_roms_fit	; AMSDOS alone (or no more): as usual
			ld hl, (ntc_roms_at)
			ld de, -16
			add hl, de		; the event block under the ROMs' RAM: the new top
			ld (ntc_fwblk), hl
			ld (ntc_fwtop), hl
			ld de, ntc_free
			or a
			sbc hl, de
			jp nc, ntc_roms_fit	; the program still ends below it
			ld hl, ntc_roms_msg
			call ntc_roms_puts
			ld a, (ntc_roms_at + 1)
			call ntc_roms_hex
			ld a, (ntc_roms_at)
			call ntc_roms_hex
			ld hl, ntc_roms_msg2
			call ntc_roms_puts
			call #BB06		; KM WAIT CHAR
			rst 0			; (the machine starts again)
ntc_roms_puts:
			ld a, (hl)
			or a
			ret z
			call #BB5A		; TXT OUTPUT
			inc hl
			jr ntc_roms_puts
ntc_roms_hex:
			push af
			rrca
			rrca
			rrca
			rrca
			call ntc_roms_dig
			pop af
ntc_roms_dig:
			and 15
			add a, #90
			daa
			adc a, #40
			daa
			jp #BB5A
ntc_roms_at:	dw 0
ntc_roms_msg:	db "The ROMs' RAM reaches down to #", 0
ntc_roms_msg2:	db ": no room for this program", 13, 10, "(fewer ROMs, or a smaller program)", 13, 10, "Press a key", 13, 10, 0
ntc_roms_fit:
			di
			IF NTC_PLATRSV == 0		; (with the platform's #A600-#BFFF Reserved in the map, the build goes round it)
			ASSERT ntc_free <= #A600, "Option RomEnable: the program and its arrays must end below #A600 (the ROMs take their RAM from #ABFF down)"
			ENDIF
ntc_roms_on:
			ld a, 1
			ld (ntc_nmode), a		; normal mode: waits let interrupts in
			; Option Class Interrupt: the classes' Tick subs, run at safe points (normal mode)
			ld hl, 6		; hot: every 6 interrupts
			ld (ntc_isl + 2), hl
			ld hl, 7			; the first after one period (+ the slot, so they take turns)
			ld (ntc_isl + 0), hl
			ld hl, p_hot_tick_c
			ld (ntc_isl + 6), hl
			ld a, 1
			ld (ntc_isln), a
			ld hl, ntc_isl_tick
			ld (ntc_irqv), hl		; the interrupt handler counts for them
			ld ix, ntc_go
			jp ntc_plat_irqon		; interrupt handler for normal mode
ntc_go:
			call #B903		; KL U ROM DISABLE: #C000 is RAM to run (RUN" may leave a ROM on there)
			ld hl, #4000
			ld de, #C000
			ld bc, #4000
			ldir			; Option HighCode: #C000-#FFFF's code up from the file
			ld a, #40
			call #BC08		; SCR SET BASE: the screen at #4000
			di
			ld sp, main_thread
			ret

; ---- Option HighCode: below #4000 - the library's code, the Option Place classes
; ============================================================
; Keyword library (used)
; ============================================================

;## kw_stop ntc_data ntc_plat_exit @shared
kw_stop:
			ld ix, ntc_stop_back
			jp ntc_plat_exit
ntc_stop_back:
			ld sp, (ntc_csp)
			ei
			ret

;## kw_waitkey ntc_data ntc_plat_key
; kw_waitkey - wait for a key (Option PressAnyKeyOnEnd, before kw_stop)
kw_waitkey:
			ld ix, ntc_next
			jp ntc_plat_getkey

;## ntc_xnh ntc_data ntc_islots @shared
; ntc_xn for a program with an Interrupt hook (Interrupt MySub) or interrupt
; classes (Option Class Interrupt): the same window, then a pending hook
; runs as a call of the hook Sub from this point (its return goes back into
; the thread), else a due class's Tick (not one still running). Flags are
; kept when nothing runs. Linked instead of ntc_xn.
ntc_xn:
			ld (ntc_ip), sp
			ld sp, (ntc_csp)
	IF NTC_INTS
			ei
			nop					; an interrupt can be taken here
			di
	ENDIF
			push af
			ld a, (ntc_hookpend)
			or a
			jr nz, ntc_xn_hookp
			ld a, (ntc_isldue)
			or a
			jr nz, ntc_xn_isl
ntc_xn_none:
			pop af
			ld sp, (ntc_ip)
			ret
ntc_xn_isl:
			ld hl, ntc_isl + 4		; the first slot due and not running
			ld a, (ntc_isln)
			ld b, a
			ld c, 0					; due but still running: stays due
ntc_xi_lp:
			ld a, (hl)
			or a
			jr nz, ntc_xi_skip
			inc hl
			ld a, (hl)
			dec hl
			or a
			jr nz, ntc_xi_run
ntc_xi_skip:
			inc hl
			ld a, (hl)
			dec hl
			or c
			ld c, a
			ld de, 8
			add hl, de
			djnz ntc_xi_lp
			ld a, c
			ld (ntc_isldue), a
			jr ntc_xn_none
ntc_xi_run:
			ld (hl), 1				; running (its return stub clears it)
			inc hl
			ld (hl), 0				; not due
			inc hl
			ld e, (hl)				; Tick's call stub
			inc hl
			ld d, (hl)
			pop af
			ld sp, (ntc_ip)
			ex de, hl
			jp (hl)
ntc_xn_hookp:
			pop af
ntc_xn_hook:
			xor a
			ld (ntc_hookpend), a
			ld (ntc_hookon), a	; not again until the hook returns
			ld sp, (ntc_ip)
			ld hl, (ntc_hook)
			jp (hl)

;## kw_goto_iffalse (normal mode copy)
;kw_goto_iffalse, <label>  - branch if NZ (false)
kw_goto_iffalse_n:
			pop hl
			jp z, ntc_xn
			ld sp, hl
			jp ntc_xn

;## kw_goto_iftrue (normal mode copy)
;kw_goto_iftrue, <label>  - branch if Z (true)
kw_goto_iftrue_n:
			pop hl
			jp nz, ntc_xn
			ld sp, hl
			jp ntc_xn

;## kw_goto_ifzero (normal mode copy)
;kw_goto_ifzero, <var>, <label>  - branch if var = 0
kw_goto_ifzero_n:
			pop hl
			ld a, (hl)
			inc hl
			or (hl)
			pop hl
			jp nz, ntc_xn
			ld sp, hl
			jp ntc_xn

;## ntc_for_jump (normal mode copy)
; tails for the FOR / NEXT keywords. DE = var value, HL = limit,
; SP = thread at the label word. Signed compare by flipping bit 15.
; ntc_for_gt: jump to the label if var > limit, else skip it
ntc_for_gt_n:
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
			or a
			sbc hl, de			; limit - var, carry = var > limit
			pop hl
			jp nc, ntc_xn
			ld sp, hl
			jp ntc_xn
; ntc_for_lt: jump to the label if var < limit, else skip it
ntc_for_lt_n:
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
			ex de, hl
			or a
			sbc hl, de			; var - limit, carry = var < limit
			pop hl
			jp nc, ntc_xn
			ld sp, hl
			jp ntc_xn
; ntc_for_le: jump to the label if var <= limit (loop again). A not 0: the
; step took var past 32767 (or -32768): the loop ends (ntc_for_ge too)
ntc_for_le_n:
			or a
			jr nz, ntc_for_end_n
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
			or a
			sbc hl, de			; limit - var, no carry = var <= limit
			pop hl
			jp c, ntc_xn
			ld sp, hl
			jp ntc_xn
; ntc_for_ge: jump to the label if var >= limit (loop again)
ntc_for_ge_n:
			or a
			jr nz, ntc_for_end_n
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
			ex de, hl
			or a
			sbc hl, de			; var - limit, no carry = var >= limit
			pop hl
			jp c, ntc_xn
			ld sp, hl
			jp ntc_xn
ntc_for_end_n:
			pop hl
			jp ntc_xn

;## kw_forupv (normal mode copy) ntc_for_jump
;kw_forupv, <var>, <limit var>, <endlabel>
kw_forupv_n:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jp ntc_for_gt_n

;## kw_next1l (normal mode copy) ntc_for_jump
;kw_next1l, <var>, <literal limit>, <toplabel>
;  NEXT for STEP 1: inc var, back to the top while var <= limit
kw_next1l_n:
			pop hl
			inc (hl)
			ld e, (hl)
			inc hl
			jr nz, ntc_n1l_nc_n
			inc (hl)
ntc_n1l_nc_n:
			ld d, (hl)
			pop hl
			ld a, d					; A = #FF when it went past 32767 (#8000)
			xor #80
			or e
			sub 1
			sbc a, a
			jp ntc_for_le_n

;## kw_next1v (normal mode copy) ntc_for_jump
;kw_next1v, <var>, <limit var>, <toplabel>
kw_next1v_n:
			pop hl
			inc (hl)
			ld e, (hl)
			inc hl
			jr nz, ntc_n1v_nc_n
			inc (hl)
ntc_n1v_nc_n:
			ld d, (hl)
			pop hl
			ld c, (hl)
			inc hl
			ld h, (hl)
			ld l, c
			ld a, d					; A = #FF when it went past 32767 (#8000)
			xor #80
			or e
			sub 1
			sbc a, a
			jp ntc_for_le_n

;## ntc_nextadd
; var += literal step. Pops var and step. Leaves DE = new value, A = #FF when
; it went past 32767 or -32768 (the loop ends), else 0.
ntc_nextadd:
			pop hl				; var
			pop bc				; step
			ld e, (hl)
			inc hl
			ld d, (hl)
			ex de, hl
			or a
			adc hl, bc			; P/V = past the end of the Integers
			ex de, hl			; DE = new value
			ld (hl), d
			dec hl
			ld (hl), e
			ld a, 0
			jp po, ntc_na_ok
			dec a
ntc_na_ok:
			jp (ix)

;## kw_nextupl (normal mode copy) ntc_nextadd ntc_for_jump
;kw_nextupl, <var>, <literal step>, <literal limit>, <toplabel>
;  NEXT for a positive STEP: add, back to the top while var <= limit
kw_nextupl_n:
			ld ix, ntc_nul_back_n
			jp ntc_nextadd
ntc_nul_back_n:
			pop hl
			jp ntc_for_le_n

;## kw_ltov
;kw_ltov, <literal>, <destvar>
kw_ltov:
			pop de
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_vtov
;kw_vtov, <sourcevar>, <destvar>
kw_vtov:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_ztov
;kw_ztov, <destvar>
kw_ztov:
			xor a
			pop hl
			ld (hl), a
			inc hl
			ld (hl), a
			ret

;## kw_ftov
;kw_ftov, <destvar>  - Z flag to var: true = -1, false = 0
kw_ftov:
			pop hl
			jr z, ntc_ftov_t
			ld (hl), 0
			inc hl
			ld (hl), 0
			ret
ntc_ftov_t:
			ld (hl), #ff
			inc hl
			ld (hl), #ff
			ret

; ============================================================
; Arithmetic
; ============================================================

;## kw_inc
;kw_inc, <var>
kw_inc:
			pop hl
			inc (hl)
			ret nz
			inc hl
			inc (hl)
			ret

;## kw_dec
;kw_dec, <var>
kw_dec:
			pop hl
			ld a, (hl)
			dec (hl)
			or a
			ret nz
			inc hl
			dec (hl)
			ret

;## kw_add
;kw_add, <var1>, <var2>, <destvar>
kw_add:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, de
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_addl
;kw_addl, <var>, <literal>, <destvar>
kw_addl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			add hl, de
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_subvv
;kw_subvv, <var1>, <var2>, <destvar>  - var1 - var2
kw_subvv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			ex de, hl
			or a
			sbc hl, de
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_2x
;kw_2x, <var>, <destvar>
kw_2x:
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, hl
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_4x
;kw_4x, <var>, <destvar>
kw_4x:
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, hl
			add hl, hl
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## ntc_mul
; BC * DE -> pop destvar, store. Low 16 bits (same signed/unsigned)
ntc_mul:
			ld hl, 0
			ld a, 16
ntc_mul_loop:
			add hl, hl
			sla e
			rl d
			jr nc, ntc_mul_skip
			add hl, bc
ntc_mul_skip:
			dec a
			jr nz, ntc_mul_loop
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_mulvl ntc_mul
;kw_mulvl, <var>, <literal>, <destvar>
kw_mulvl:
			pop hl
			ld c, (hl)
			inc hl
			ld b, (hl)
			pop de
			jp ntc_mul

;## ntc_div ntc_data
; HL / DE signed, truncating. (ntc_mode) 0 = quotient, 1 = remainder.
; Remainder takes the dividend's sign. Divide by zero gives
; quotient 0, remainder = dividend. Pops destvar and stores.
ntc_div:
			ld a, d
			or e
			jr nz, ntc_div_nz
			ld a, (ntc_mode)
			or a
			jr nz, ntc_div_store
			ld hl, 0
			jr ntc_div_store
ntc_div_nz:
			ld a, h
			ld (ntc_sgnr), a
			xor d
			ld (ntc_sgnq), a
			bit 7, h
			jr z, ntc_div_hpos
			xor a
			sub l
			ld l, a
			sbc a, a
			sub h
			ld h, a
ntc_div_hpos:
			bit 7, d
			jr z, ntc_div_dpos
			xor a
			sub e
			ld e, a
			sbc a, a
			sub d
			ld d, a
ntc_div_dpos:
			ld a, h
			ld c, l
			ld hl, 0
			ld b, 16
ntc_div_loop:
			sla c
			rla
			adc hl, hl
			sbc hl, de
			jr nc, ntc_div_one
			add hl, de
			djnz ntc_div_loop
			jr ntc_div_done
ntc_div_one:
			inc c
			djnz ntc_div_loop
ntc_div_done:
			ld b, a
			ld a, (ntc_mode)
			or a
			jr z, ntc_div_q
			ld a, (ntc_sgnr)
			jr ntc_div_sign
ntc_div_q:
			ld h, b
			ld l, c
			ld a, (ntc_sgnq)
ntc_div_sign:
			rla
			jr nc, ntc_div_store
			xor a
			sub l
			ld l, a
			sbc a, a
			sub h
			ld h, a
ntc_div_store:
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_divvv ntc_div
;kw_divvv, <var1>, <var2>, <destvar>  - var1 / var2
kw_divvv:
			xor a
			ld (ntc_mode), a
ntc_divvv:
			pop hl
			ld c, (hl)
			inc hl
			ld b, (hl)
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld h, b
			ld l, c
			jp ntc_div

;## kw_divvl ntc_div
;kw_divvl, <var>, <literal>, <destvar>
kw_divvl:
			xor a
			ld (ntc_mode), a
ntc_divvl:
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			pop de
			jp ntc_div

;## kw_andvv
;kw_andvv, <var1>, <var2>, <destvar>
kw_andvv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			and e
			ld e, a
			inc hl
			ld a, (hl)
			and d
			ld d, a
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_andvl
;kw_andvl, <var>, <literal>, <destvar>
kw_andvl:
			pop hl
			pop de
			ld a, (hl)
			and e
			ld e, a
			inc hl
			ld a, (hl)
			and d
			ld d, a
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_orvv
;kw_orvv, <var1>, <var2>, <destvar>
kw_orvv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			or e
			ld e, a
			inc hl
			ld a, (hl)
			or d
			ld d, a
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_orvl
;kw_orvl, <var>, <literal>, <destvar>
kw_orvl:
			pop hl
			pop de
			ld a, (hl)
			or e
			ld e, a
			inc hl
			ld a, (hl)
			or d
			ld d, a
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_xorvv
;kw_xorvv, <var1>, <var2>, <destvar>
kw_xorvv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			xor e
			ld e, a
			inc hl
			ld a, (hl)
			xor d
			ld d, a
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_notv
;kw_notv, <var>, <destvar>
kw_notv:
			pop hl
			ld a, (hl)
			cpl
			ld e, a
			inc hl
			ld a, (hl)
			cpl
			ld d, a
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

; ============================================================
; Compares - result in Z flag (Z = true)
; Tails take DE = a, HL = b and test a <rel> b.
; ============================================================

;## ntc_cmp
ntc_cmp_slt:
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
ntc_cmp_ult:
			ex de, hl
			or a
			sbc hl, de
			sbc a, a
			inc a
			ret
ntc_cmp_sge:
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
ntc_cmp_uge:
			ex de, hl
			or a
			sbc hl, de
			sbc a, a
			ret
ntc_cmp_sgt:
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
ntc_cmp_ugt:
			or a
			sbc hl, de
			sbc a, a
			inc a
			ret
ntc_cmp_sle:
			ld a, d
			xor #80
			ld d, a
			ld a, h
			xor #80
			ld h, a
ntc_cmp_ule:
			or a
			sbc hl, de
			sbc a, a
			ret
ntc_cmp_eq:
			or a
			sbc hl, de
			ret
ntc_cmp_ne:
			or a
			sbc hl, de
			jr z, ntc_cmp_ne_f
			xor a
			ret
ntc_cmp_ne_f:
			or 1
			ret

;## kw_scpltvv ntc_cmp
;kw_scpltvv, <var1>, <var2>  - signed var1 < var2
kw_scpltvv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jp ntc_cmp_slt

;## kw_scpltvl ntc_cmp
;kw_scpltvl, <var>, <literal>
kw_scpltvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_slt

;## kw_scplevv ntc_cmp
kw_scplevv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jp ntc_cmp_sle

;## kw_scplevl ntc_cmp
kw_scplevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sle

;## kw_scpgtvv ntc_cmp
kw_scpgtvv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jp ntc_cmp_sgt

;## kw_scpgtvl ntc_cmp
kw_scpgtvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sgt

;## kw_scpgevv ntc_cmp
kw_scpgevv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jp ntc_cmp_sge

;## kw_scpgevl ntc_cmp
kw_scpgevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sge

;## kw_cpeqvv ntc_cmp
;kw_cpeqvv, <var1>, <var2>
kw_cpeqvv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jp ntc_cmp_eq

;## kw_cpeqvl ntc_cmp
kw_cpeqvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_eq

;## kw_cpnevv ntc_cmp
kw_cpnevv:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jp ntc_cmp_ne

;## kw_cpnevl ntc_cmp
kw_cpnevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_ne

; ============================================================
; Memory (PEEK / POKE / DEEK / DOKE)
; ============================================================

;## kw_lptrtov8
;kw_lptrtov8, <literaladdr>, <destvar>  - PEEK(literal)
kw_lptrtov8:
			pop hl
			ld a, (hl)
			pop hl
			ld (hl), a
			inc hl
			ld (hl), 0
			ret

;## kw_vptrtov8
;kw_vptrtov8, <addrvar>, <destvar>  - PEEK(var)
kw_vptrtov8:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld a, (de)
			pop hl
			ld (hl), a
			inc hl
			ld (hl), 0
			ret

;## kw_ltolptr8
;kw_ltolptr8, <literal>, <literaladdr>  - POKE literal, literal
kw_ltolptr8:
			pop bc
			pop hl
			ld (hl), c
			ret

;## kw_aget
;kw_aget, <arraybase>, <indexvar>, <destvar>
kw_aget:
			pop de
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, hl
			add hl, de
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_aset
;kw_aset, <arraybase>, <indexvar>, <sourcevar>
kw_aset:
			pop de
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, hl
			add hl, de
			ex de, hl
			pop hl
			ld c, (hl)
			inc hl
			ld b, (hl)
			ex de, hl
			ld (hl), c
			inc hl
			ld (hl), b
			ret

;## kw_aget8
;kw_aget8, <arraybase>, <indexvar>, <destvar>  - Byte array element (0 .. 255)
kw_aget8:
			pop de
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, de
			ld a, (hl)
			pop hl
			ld (hl), a
			inc hl
			ld (hl), 0
			ret

;## kw_aset8
;kw_aset8, <arraybase>, <indexvar>, <sourcevar>  - set a Byte array element (low byte)
kw_aset8:
			pop de
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, de
			ex de, hl
			pop hl
			ld a, (hl)
			ld (de), a
			ret

;## kw_asetl
;kw_asetl, <arraybase>, <indexvar>, <literal>
kw_asetl:
			pop de
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			add hl, hl
			add hl, de
			pop bc
			ld (hl), c
			inc hl
			ld (hl), b
			ret

; ============================================================
; Random (16 bit xorshift 7,9,8 - period 65535)
; ============================================================

;## kw_strcpy
;kw_strcpy, <destaddr>, <srcaddr>  - cut at the destination's capacity byte
kw_strcpy:
			pop de
			pop hl
			dec de
			ld a, (de)
			ld b, a
			inc de
ntc_strcpy_loop:
			ld a, (hl)
			ld (de), a
			or a
			ret z
			inc hl
			inc de
			djnz ntc_strcpy_loop
			xor a
			ld (de), a
			ret

;## kw_strcat
;kw_strcat, <destaddr>, <srcaddr>  - cut at the destination's capacity byte
kw_strcat:
			pop de
			dec de
			ld a, (de)
			ld b, a
			inc de
ntc_strcat_end:
			ld a, (de)
			or a
			jr z, ntc_strcat_copy
			inc de
			djnz ntc_strcat_end
			pop hl
			ret
ntc_strcat_copy:
			pop hl
ntc_strcat_loop:
			ld a, (hl)
			ld (de), a
			or a
			ret z
			inc hl
			inc de
			djnz ntc_strcat_loop
			xor a
			ld (de), a
			ret

;## kw_strlen
;kw_strlen, <straddr>, <destvar>
kw_strlen:
			pop hl
			ld bc, 0
ntc_strlen_loop:
			ld a, (hl)
			or a
			jr z, ntc_strlen_done
			inc hl
			inc c
			jr ntc_strlen_loop
ntc_strlen_done:
			pop hl
			ld (hl), c
			inc hl
			ld (hl), b
			ret

;## kw_strcmpeq
;kw_strcmpeq, <addr1>, <addr2>  - Z if equal
kw_strcmpeq:
			pop de
			pop hl
ntc_streq_loop:
			ld a, (de)
			cp (hl)
			ret nz
			or a
			ret z
			inc hl
			inc de
			jr ntc_streq_loop

;## kw_strcmpne
;kw_strcmpne, <addr1>, <addr2>  - Z if not equal
kw_strcmpne:
			pop de
			pop hl
ntc_strne_loop:
			ld a, (de)
			cp (hl)
			jr nz, ntc_strne_t
			or a
			jr z, ntc_strne_f
			inc hl
			inc de
			jr ntc_strne_loop
ntc_strne_t:
			xor a
			ret
ntc_strne_f:
			inc a
			ret

; ============================================================
; I/O - no firmware, no call, no push. SP stays in the thread.
; Shared routines are entered with jp and the return address in
; IX, and end with jp (ix). Keywords that are done use
; ld ix, ntc_next (a ret) so the routine continues the thread.
; ============================================================

;## ntc_printbuf ntc_data ntc_plat_screen
; print the 0 terminated ASCII text at (ntc_sptr), then ret (thread)
ntc_printbuf:
			ld hl, (ntc_sptr)
			ld a, (hl)
			or a
			ret z
			inc hl
			ld (ntc_sptr), hl
			ld ix, ntc_printbuf
			jp ntc_plat_putc

;## kw_printstrvar ntc_printbuf
;kw_printstrvar, <straddr>
kw_printstrvar:
			pop hl
			ld (ntc_sptr), hl
			jp ntc_printbuf

;## ntc_itoa ntc_data
; HL = signed value, DE = buffer: writes the digits and a 0 (DE ends on
; the 0). jp (ix) back. Uses A, BC, IY.
ntc_itoa:
			bit 7, h
			jr z, ntc_ia_pos
			ld a, '-'
			ld (de), a
			inc de
			xor a
			sub l
			ld l, a
			sbc a, a
			sub h
			ld h, a
ntc_ia_pos:
			xor a
			ld (ntc_lead), a
			ld iy, ntc_pow10
ntc_ia_pow:
			ld c, (iy+0)
			ld b, (iy+1)
			ld a, b
			or c
			jr z, ntc_ia_last
			ld a, '0' - 1
ntc_ia_sub:
			inc a
			and a
			sbc hl, bc
			jr nc, ntc_ia_sub
			add hl, bc
			cp '0'
			jr nz, ntc_ia_out
			ld b, a
			ld a, (ntc_lead)
			or a
			ld a, b
			jr z, ntc_ia_skip
ntc_ia_out:
			ld (de), a
			inc de
			ld a, 1
			ld (ntc_lead), a
ntc_ia_skip:
			inc iy
			inc iy
			jr ntc_ia_pow
ntc_ia_last:
			ld a, l
			add a, '0'
			ld (de), a
			inc de
			xor a
			ld (de), a
			jp (ix)
ntc_pow10:		dw 10000, 1000, 100, 10, 0

;## kw_printint ntc_printbuf ntc_itoa
;kw_printint, <var>  - signed decimal
kw_printint:
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			ld de, ntc_numbuf
			ld ix, ntc_pi_done
			jp ntc_itoa
ntc_pi_done:
			ld hl, ntc_numbuf
			ld (ntc_sptr), hl
			jp ntc_printbuf

;## kw_printnl0 ntc_data ntc_plat_screen
;kw_printnl0  - new line unless the cursor is at the start of a line
kw_printnl0:
			ld a, (ntc_curx)
			or a
			ret z
			ld ix, ntc_next
			jp ntc_plat_newline

;## kw_printnl ntc_data ntc_plat_screen
;kw_printnl
kw_printnl:
			ld ix, ntc_next
			jp ntc_plat_newline

;## ntc_atoi ntc_data
; text to number into the var at (ntc_ivar). ntc_atoi reads ntc_inbuf,
; ntc_atoi_hl reads HL. Spaces first, then - , then digits (or &H hex).
ntc_atoi:
			ld hl, ntc_inbuf
ntc_atoi_hl:
			ld a, (hl)
			cp ' '
			jr nz, ntc_atoi_sign
			inc hl
			jr ntc_atoi_hl
ntc_atoi_sign:
			ld c, 0
			cp '-'
			jr nz, ntc_atoi_amp
			inc c
			inc hl
			ld a, (hl)
ntc_atoi_amp:
			ld de, 0
			cp '&'
			jr nz, ntc_atoi_loop
			inc hl
			ld a, (hl)
			or #20
			cp 'h'
			jr nz, ntc_atoi_done
			inc hl
ntc_atoi_hex:
			ld a, (hl)
			sub '0'
			jr c, ntc_atoi_done
			cp 10
			jr c, ntc_atoi_hd
			or #20
			sub 'a' - '0'
			jr c, ntc_atoi_done
			cp 6
			jr nc, ntc_atoi_done
			add a, 10
ntc_atoi_hd:
			ex de, hl
			add hl, hl
			add hl, hl
			add hl, hl
			add hl, hl
			or l
			ld l, a
			ex de, hl
			inc hl
			jr ntc_atoi_hex
ntc_atoi_loop:
			ld a, (hl)
			sub '0'
			jr c, ntc_atoi_done
			cp 10
			jr nc, ntc_atoi_done
			ld (ntc_aptr), hl
			ex de, hl
			ld d, h
			ld e, l
			add hl, hl
			add hl, hl
			add hl, de
			add hl, hl
			ld e, a
			ld d, 0
			add hl, de
			ex de, hl
			ld hl, (ntc_aptr)
			inc hl
			jr ntc_atoi_loop
ntc_atoi_done:
			ld a, c
			or a
			jr z, ntc_atoi_store
			xor a
			sub e
			ld e, a
			sbc a, a
			sub d
			ld d, a
ntc_atoi_store:
			ld hl, (ntc_ivar)
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## kw_inkey ntc_data ntc_plat_key
;kw_inkey, <destvar>  - new key press or 0, no wait
kw_inkey:
			pop hl
			ld (ntc_ivar), hl
			ld ix, ntc_inkey_got
			jp ntc_plat_scankey
ntc_inkey_got:
			ld hl, (ntc_ivar)
			ld (hl), a
			inc hl
			ld (hl), 0
			ret

;## kw_model ntc_data ntc_plat_screen
;kw_model, <literal>  - 0, 1 or 2, clears the screen
kw_model:
			pop hl
			ld a, l
			ld ix, ntc_next
			jp ntc_plat_mode

;## kw_frame ntc_data ntc_plat_frame
;kw_frame  - wait for the start of the next frame flyback
kw_frame:
			ld ix, ntc_next
			jp ntc_plat_frame

;## kw_ticks ntc_data ntc_plat_ticks
;kw_ticks, <destvar>  - tick count from the platform (CPC: interrupts, 300 a second,
;  only moving in normal mode)
kw_ticks:
			pop hl
			ld (ntc_ivar), hl
			ld ix, ntc_tk_got
			jp ntc_plat_ticks
ntc_tk_got:
			ex de, hl
			ld hl, (ntc_ivar)
			ld (hl), e
			inc hl
			ld (hl), d
			ret

; ============================================================
; String functions. Numbers are passed as the address of a word
; (a literal goes in as lit_n, a dw in the data). Results go to a
; string buffer (41 bytes). Dest may be the same as the source.
; ============================================================

;## ntc_getn ntc_data
; BC = address of a word: A = its value limited to 0..255
; (below 0 = 0, above 255 = 255). jp (ix) back. Keeps DE, HL.
ntc_getn:
			ld a, (bc)
			ld (ntc_gnlo), a
			inc bc
			ld a, (bc)
			or a
			jp m, ntc_gn_zero
			jr nz, ntc_gn_max
			ld a, (ntc_gnlo)
			jp (ix)
ntc_gn_zero:
			xor a
			jp (ix)
ntc_gn_max:
			ld a, 255
			jp (ix)

;## kw_strleft ntc_getn
;kw_strleft, <dest>, <src>, <nvar>  - Left$(src, n)
kw_strleft:
			pop de
			pop hl
			pop bc
			ld ix, ntc_sl_n
			jp ntc_getn
ntc_sl_n:
			ld b, a
; copy up to B chars from HL to DE, then the 0
ntc_strncpy:
			inc b
ntc_sn_loop:
			dec b
			jr z, ntc_sn_end
			ld a, (hl)
			or a
			jr z, ntc_sn_end
			ld (de), a
			inc hl
			inc de
			jr ntc_sn_loop
ntc_sn_end:
			xor a
			ld (de), a
			ret

;## kw_strright ntc_getn kw_strleft
;kw_strright, <dest>, <src>, <nvar>  - Right$(src, n)
kw_strright:
			pop de
			pop hl
			pop bc
			ld ix, ntc_sr_n
			jp ntc_getn
ntc_sr_n:
			ld c, a
			ld (ntc_sptr), hl
			ld b, 0
ntc_sr_len:
			ld a, (hl)
			or a
			jr z, ntc_sr_got
			inc hl
			inc b
			jr ntc_sr_len
ntc_sr_got:
			ld a, b
			sub c
			jr nc, ntc_sr_skip
			xor a
ntc_sr_skip:
			ld hl, (ntc_sptr)
			ld c, a
			ld b, 0
			add hl, bc
			ld b, 255
			jp ntc_strncpy

;## kw_strmid ntc_getn kw_strleft
;kw_strmid, <dest>, <src>, <startvar>, <lenvar>  - Mid$(src, start, len)
kw_strmid:
			pop de
			pop hl
			pop bc
			ld ix, ntc_sm_s
			jp ntc_getn
ntc_sm_s:
			or a
			jr z, ntc_sm_s1
			dec a
ntc_sm_s1:
			ld b, a
			inc b
ntc_sm_skip:
			dec b
			jr z, ntc_sm_len
			ld a, (hl)
			or a
			jr z, ntc_sm_len
			inc hl
			jr ntc_sm_skip
ntc_sm_len:
			pop bc
			ld ix, ntc_sm_n
			jp ntc_getn
ntc_sm_n:
			ld b, a
			jp ntc_strncpy

;## kw_strchr
;kw_strchr, <dest>, <nvar>  - Chr$(n)
kw_strchr:
			pop de
			pop hl
			ld a, (hl)
			ld (de), a
			inc de
			xor a
			ld (de), a
			ret

;## kw_strstr ntc_itoa
;kw_strstr, <dest>, <nvar>  - Str$(n): a space before 0 and positives
kw_strstr:
			pop de
			pop hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			bit 7, h
			jr nz, ntc_st_go
			ld a, ' '
			ld (de), a
			inc de
ntc_st_go:
			ld ix, ntc_next
			jp ntc_itoa

;## kw_strspace ntc_getn
;kw_strspace, <dest>, <nvar>  - Space$(n)
kw_strspace:
			pop de
			pop bc
			ld ix, ntc_sp_n
			jp ntc_getn
ntc_sp_n:
			ld c, ' '
; A = count (NTC_STRMAX at most), C = char, DE = dest
ntc_strfill:
	IF NTC_STRMAX < 255
			cp NTC_STRMAX + 1
			jr c, ntc_sf_ok
			ld a, NTC_STRMAX
ntc_sf_ok:
	ENDIF
			ld b, a
			inc b
ntc_sf_loop:
			dec b
			jr z, ntc_sf_end
			ld a, c
			ld (de), a
			inc de
			jr ntc_sf_loop
ntc_sf_end:
			xor a
			ld (de), a
			ret

;## kw_strucase
;kw_strucase, <dest>, <src>  - UCase$
kw_strucase:
			pop de
			pop hl
ntc_uc_loop:
			ld a, (hl)
			cp 'a'
			jr c, ntc_uc_put
			cp 'z' + 1
			jr nc, ntc_uc_put
			sub 32
ntc_uc_put:
			ld (de), a
			or a
			ret z
			inc hl
			inc de
			jr ntc_uc_loop

;## kw_strrtrim ntc_data
;kw_strrtrim, <dest>, <src>  - RTrim$
kw_strrtrim:
			pop de
			pop hl
			ld (ntc_sptr), de
ntc_rt_copy:
			ld a, (hl)
			ld (de), a
			or a
			jr z, ntc_rt_back
			inc hl
			inc de
			jr ntc_rt_copy
ntc_rt_back:
			ld hl, (ntc_sptr)
			ex de, hl
ntc_rt_loop:
			or a
			sbc hl, de
			add hl, de
			ret z
			dec hl
			ld a, (hl)
			cp ' '
			ret nz
			ld (hl), 0
			jr ntc_rt_loop

;## kw_strtrim kw_strrtrim
;kw_strtrim, <dest>, <src>  - Trim$
kw_strtrim:
			pop de
			pop hl
ntc_tr_skip:
			ld a, (hl)
			cp ' '
			jr nz, ntc_tr_go
			inc hl
			jr ntc_tr_skip
ntc_tr_go:
			ld (ntc_sptr), de
			jp ntc_rt_copy

;## kw_strasc
;kw_strasc, <src>, <destvar>  - Asc(src), 0 if empty
kw_strasc:
			pop hl
			ld a, (hl)
			pop hl
			ld (hl), a
			inc hl
			ld (hl), 0
			ret

;## kw_strval ntc_atoi
;kw_strval, <src>, <destvar>  - Val(src): decimal or &H hex
kw_strval:
			pop hl
			pop de
			ld (ntc_ivar), de
			jp ntc_atoi_hl

;## kw_strinstr ntc_getn ntc_data
;kw_strinstr, <startvar>, <s1>, <s2>, <destvar>  - InStr(start, s1, s2)
kw_strinstr:
			pop bc
			ld ix, ntc_in_s
			jp ntc_getn
ntc_in_s:
			or a
			jr nz, ntc_in_s1
			inc a
ntc_in_s1:
			ld c, a
			pop hl
			ld b, a
ntc_in_adv:
			dec b
			jr z, ntc_in_try0
			ld a, (hl)
			or a
			jr z, ntc_in_nfpop
			inc hl
			jr ntc_in_adv
ntc_in_try0:
			pop de
			ld (ntc_sptr), de
ntc_in_try:
			ld (ntc_iptr), hl
			ld de, (ntc_sptr)
ntc_in_cmp:
			ld a, (de)
			or a
			jr z, ntc_in_found
			cp (hl)
			jr nz, ntc_in_next
			inc hl
			inc de
			jr ntc_in_cmp
ntc_in_next:
			ld hl, (ntc_iptr)
			ld a, (hl)
			or a
			jr z, ntc_in_nf
			inc hl
			inc c
			jr ntc_in_try
ntc_in_nfpop:
			pop de
ntc_in_nf:
			ld c, 0
ntc_in_found:
			pop hl
			ld (hl), c
			inc hl
			ld (hl), 0
			ret

;## kw_l_mov
;kw_l_mov, <src>, <dest>  - dest = src (4 bytes)
kw_l_mov:
			pop hl
			pop de
			ldi
			ldi
			ldi
			ldi
			ret

;## kw_l_itol
;kw_l_itol, <intvar>, <dest>  - Integer to Long (sign extended)
kw_l_itol:
			pop hl
			pop de
			ld a, (hl)
			ld (de), a
			inc hl
			inc de
			ld a, (hl)
			ld (de), a
			inc de
			rla
			sbc a, a
			ld (de), a
			inc de
			ld (de), a
			ret

;## kw_l_add
;kw_l_add, <a>, <b>, <dest>  - a + b
kw_l_add:
			pop hl
			pop de
			pop ix
			ld a, (de)
			add a, (hl)
			ld (ix+0), a
			inc hl
			inc de
			ld a, (de)
			adc a, (hl)
			ld (ix+1), a
			inc hl
			inc de
			ld a, (de)
			adc a, (hl)
			ld (ix+2), a
			inc hl
			inc de
			ld a, (de)
			adc a, (hl)
			ld (ix+3), a
			ret

;## ntc_memcore ntc_data ntc_mem ntc_memcore2 ntc_plat_memtop @shared
; ------------------------------------------------------------
; ntc_memcore - the Memory class, the part every scheme shares. The scheme
; (Option Memory, else the platform's default) is the section ntc_mem -
; only the one chosen is in the library (@if:): CPCExpansion (16K pages
; through the #4000 window, up to 4MB) or Small (main RAM only, no paging).
; Each class method jumps to mem_go with HL = the routine: mem_go runs it
; on the real stack (call / push are fine there), interrupts on in normal
; mode (off in turbo), and stores its HL result at mem_res (mem_go4: a Long, high
; word in mem_hi; mem_go0: no store - the routine writes the result
; itself, or there is none). A routine that fails jumps to mem_err with
; HL = the status; mem_err puts back the page that was in the window
; and unwinds to mem_go.
; Far pointer = a Long: address, page (page 0 = plain memory).
; Heap: blocks from mem_hlo to mem_hhi (a D page, or Small's main RAM),
; each with a 2 byte header: length including the header (always even: any
; size up to the region's), bit 0 = in use. Free neighbours are joined.
; The scheme supplies: mem_start (the first call), mem_sel (HL = page
; into the window), mem_chk (HL = a page number, else BadPage).
; ------------------------------------------------------------
MEM_WIN		equ #4000
MEM_BADPAGE	equ -2

mem_a1:			dw 0
mem_a2:			dw 0
mem_a3:			dw 0
mem_res:		dw 0
mem_hi:			dw 0
mem_sp:			dw 0
mem_esp:		dw 0
mem_six:		dw 0
mem_siy:		dw 0
mem_need:		dw 0
mem_max:		dw 0
mem_srca:		dw 0
mem_dsta:		dw 0
mem_srcp:		dw 0
mem_dstp:		dw 0
mem_left:		dw 0
mem_chunk:		dw 0
mem_cur:		dw 1			; the page in the window
mem_keep:		dw 1			; the page to put back
mem_hlo:		dw MEM_WIN		; the heap region mem_fit / mem_big work in
mem_hhi:		dw #8000
mem_store:		db 0
mem_init:		db 0			; 1 = the first call has been

; mem_go / mem_go4 / mem_go0 - HL = the routine (see above)
mem_go0:
			xor a
			jr mem_gostart
mem_go4:
			ld a, 4
			jr mem_gostart
mem_go:
			ld a, 2
mem_gostart:
			ld (mem_store), a
			ld (mem_sp), sp
			ld sp, (ntc_csp)
			ld (mem_six), ix
			ld (mem_siy), iy
			ld de, 0
			ld (mem_hi), de
			push hl
			call mem_start
			pop hl
			ld de, (mem_cur)
			ld (mem_keep), de
			ld a, (ntc_nmode)		; normal mode: interrupts in during the call (Ticks keep
			or a					; counting through a long Sort or Copy); turbo: off
			jr z, mem_gocall
			ei
mem_gocall:
			ld (mem_esp), sp
			call mem_jphl
mem_back:
			di
			ld ix, (mem_six)
			ld iy, (mem_siy)
			ld a, (mem_store)
			or a
			jr z, mem_gone
			ex de, hl
			ld hl, (mem_res)
			ld (hl), e
			inc hl
			ld (hl), d
			cp 4
			jr nz, mem_gone
			ld de, (mem_hi)
			inc hl
			ld (hl), e
			inc hl
			ld (hl), d
mem_gone:
			ld sp, (mem_sp)
			ret
mem_jphl:
			jp (hl)
mem_err:
			ld sp, (mem_esp)
			push hl
			ld hl, (mem_keep)
			call mem_sel
			pop hl
			ld de, 0
			ld (mem_hi), de
			jr mem_back

mem_chk_bad:
			ld hl, MEM_BADPAGE
			jp mem_err

;## ntc_memcore2 ntc_memcore @shared @far
; ntc_memcore2 - the rest of the shared part: far pointers, the heap, bytes
; and words. Runs on the real stack (through mem_go), so a keyword ROM set
; can place it in another ROM of the set (@far).

; mem_far - HL = a far pointer's address (Long: address, page): DE = the
; address, HL = the page (0 = plain memory). Page not 0: it must be a page
; this machine has and the address in the window, else mem_err BadPage.
mem_far:
			ld e, (hl)
			inc hl
			ld d, (hl)
			inc hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			or h
			ret z
			call mem_chk
			ld a, d
			and #C0
			cp #40
			jp nz, mem_chk_bad		; (jr: another part - Option HighCode moves them)
			ret

; PageOf(ptr): a far pointer's page
mem_pageof:
			ld hl, (mem_a1)
			inc hl
			inc hl
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			ret

; Address(ptr): its page into the window (page 0: nothing); the address
mem_address:
			ld hl, (mem_a1)
			call mem_far
			ld a, h
			or l
			call nz, mem_sel
			ex de, hl
			ret

; HeapStart(), HeapEnd(): the heap region (CPCExpansion: the window, a D page at a time)
mem_heapstart:
			ld hl, (mem_hlo)
			ret
mem_heapend:
			ld hl, (mem_hhi)
			ret
; ProgramStart(), ProgramEnd() (the first byte after the program and its
; arrays), Top() (the platform's top of free RAM), StackTop() (the real stack)
mem_progstart:
			ld hl, ntc_start
			ret
mem_progend:
			ld hl, ntc_free
			ret
mem_top:
			jp ntc_plat_memtop
mem_stacktop:
			ld hl, (ntc_csp)
			ret

; mem_atend - Z when HL = mem_hhi (the heap region's end). Keeps BC, DE, HL.
mem_atend:
			ld a, (mem_hhi)
			cp l
			ret nz
			ld a, (mem_hhi + 1)
			cp h
			ret
; mem_fit - in the heap region (mem_hlo .. mem_hhi: a D page, or Small's main RAM): the first free block of mem_need
; bytes or more (free neighbours joined on the way), split when 4 or more
; bytes are left over, marked in use. Z: HL = its data. NZ: none.
mem_fit:
			ld hl, (mem_hlo)
mem_f_lp:
			call mem_atend
			jr z, mem_f_none
			ld e, (hl)
			inc hl
			ld d, (hl)
			dec hl
			bit 0, e
			jr z, mem_f_free
			res 0, e
mem_f_next:
			add hl, de
			jr mem_f_lp
mem_f_free:
			push hl
			add hl, de				; the block after
			call mem_atend
			jr z, mem_f_last
			ld c, (hl)
			inc hl
			ld b, (hl)
			bit 0, c
			jr nz, mem_f_last
			ld h, d					; free too: join them
			ld l, e
			add hl, bc
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			dec hl
			jr mem_f_free
mem_f_last:
			pop hl
			push hl
			ex de, hl				; HL = its length, DE = the block
			ld bc, (mem_need)
			or a
			sbc hl, bc				; what is left over
			jr c, mem_f_small
			ld a, h
			or a
			jr nz, mem_f_cut
			ld a, l
			cp 4
			jr nc, mem_f_cut
			add hl, bc				; all of it
			ld b, h
			ld c, l
			pop hl
			jr mem_f_take
mem_f_cut:
			ex de, hl				; DE = left over, HL = the block
			pop hl
			push hl
			add hl, bc				; the free block after it
			ld (hl), e
			inc hl
			ld (hl), d
			pop hl
mem_f_take:
			ld a, c
			or 1					; in use
			ld (hl), a
			inc hl
			ld (hl), b
			inc hl
			xor a
			ret
mem_f_small:
			add hl, bc				; HL = its length again
			ex de, hl
			pop hl
			jr mem_f_next
mem_f_none:
			or 1					; NZ
			ret

; mem_big - in the heap region: join free neighbours, mem_max =
; the biggest free block's length if bigger
mem_big:
			ld hl, (mem_hlo)
mem_b_lp:
			call mem_atend
			ret z
			ld e, (hl)
			inc hl
			ld d, (hl)
			dec hl
			bit 0, e
			jr z, mem_b_free
			res 0, e
mem_b_next:
			add hl, de
			jr mem_b_lp
mem_b_free:
			push hl
			add hl, de
			call mem_atend
			jr z, mem_b_end
			ld c, (hl)
			inc hl
			ld b, (hl)
			bit 0, c
			jr nz, mem_b_end
			ld h, d
			ld l, e
			add hl, bc
			ex de, hl
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			dec hl
			jr mem_b_free
mem_b_end:
			pop hl
			push hl
			ld hl, (mem_max)
			or a
			sbc hl, de
			pop hl
			jr nc, mem_b_next
			ld (mem_max), de
			jr mem_b_next

; ---- single bytes and words through far pointers (the window is put back)

; mem_at - mem_a1 = a far pointer's address: its page in, HL = the address
mem_at:
			ld hl, (mem_a1)
			call mem_far
			ld a, h
			or l
			call nz, mem_sel
			ex de, hl
			ret

mem_readbyte:
			call mem_at
			ld l, (hl)
			ld h, 0
			jr mem_putback
mem_readword:
			call mem_at
			ld a, (hl)
			inc hl
			ld h, (hl)
			ld l, a
			jr mem_putback
mem_writebyte:
			call mem_at
			ld a, (mem_a2)
			ld (hl), a
			jr mem_putback
mem_writeword:
			call mem_at
			ld de, (mem_a2)
			ld (hl), e
			inc hl
			ld (hl), d
mem_putback:
			push hl
			ld hl, (mem_keep)
			call mem_sel
			pop hl
			ret

;## ntc_mem ntc_memcore ntc_membank ntc_nxt_bank ntc_msx_bank ntc_dot_bank @shared @far
; ------------------------------------------------------------
; ntc_mem (CPCExpansion) - 16K RAM pages in the #4000-#7FFF window (CPC gate
; array RAM setting: C0 = plain, C4-C7 + bank * 8 = page 0-3 of a 64K bank;
; the port's high byte #7F .. #78 picks the 512K block), up to a 4MB
; expansion: 64 banks, 257 pages (NTC_MEMBANKS: Option Memory's limit).
;   Page 1  = main RAM #4000-#7FFF (setting #C0)
;   Page 2+ = 4 pages for each bank the probe finds, the standard 512K
;             (port #7F) first, then the blocks on #7E .. #78
;   Page numbers are 16 bit (a far pointer's high word); 0 = plain memory.
;   No pages at all when the program (ntc_start .. ntc_free) or the
;   real stack is in the window: switching would hide them.
; Tables, made by the first call (mem_start) from ntc_free up, sized to
; what the probe finds (3 bytes a page); fewer pages when there isn't room
; below #4000 (or below the real stack):
;   the port table - 2 bytes a page: the BC that selects it (out (c), c),
;                    so selecting a page is a look-up, nothing worked out
;   the RAT        - 1 byte a page, its type: - free, C, D, I, U, B (the 4
;                    pages of a whole bank, AllocBank)
; No lists: a free page or bank is found by scanning the RAT (CPIR), a page
; is freed by writing - back. C / I / U pages come from the low block first
; (main + the #7F block), D pages from the high one (#78-#7E); each falls
; back to the other. On 576K or less every page is low.
; The page in the window is kept in mem_cur, written before the port,
; so an interrupt handler can always put the right page back.
; A new D page is one free block of #4000.
; ------------------------------------------------------------
MEM_BANKS	equ NTC_MEMBANKS	; 0 - 64
MEM_LB		equ 6			; the whole-bank kind (mem_kinds)

mem_count:		dw 0			; pages (0 = no paging)
mem_tport:		dw 0			; the port table (2 bytes a page: its BC)
mem_ttype:		dw 0			; the RAT (1 byte a page: its type)
mem_tend:		dw 0			; the first byte after them
mem_fp:			dw 0			; (making the port table: the next bank found)
mem_banks:		db 0			; 64K banks found
mem_tl:			db 0
mem_sw:			db 0			; mem_scan: 0 low, 1 high, 2 any
mem_kinds:		db "--CDIUB"		; the type character of each kind (0, 1 free)
mem_found:		ds MEM_BANKS + 1	; probe: the banks found (0-63), in order
mem_save:		ds MEM_BANKS + 1	; probe: the bytes the markers replace
mem_bksp:		dw 0			; CallBank: the real stack while bank code runs
mem_bkrmr:		db 0			; and the ROM / mode byte to put back

; mem_start - the first call: can this program page, what is fitted, the tables
mem_start:
			ld a, (mem_init)
			or a
			ret nz
			inc a
			ld (mem_init), a
			ld hl, ntc_free
			ld (mem_tend), hl
	IF NTC_WINHOLE
			jr mem_st_prog			; the program is built round the window (Option Reserve)
	ENDIF
	IF NTC_ROMLIB					; the keyword ROM: free RAM from #8000 on = built round it
			ld a, h
			cp #80
			jr nc, mem_st_prog
	ENDIF
			ld de, MEM_WIN + 1		; the program must be out of the window:
			or a					; it ends by #4000 ...
			sbc hl, de
			jr c, mem_st_prog
			ld hl, ntc_start		; ... or starts at #8000 or above
			ld de, #8000
			or a
			sbc hl, de
			ret c
mem_st_prog:
			ld hl, (ntc_csp)		; and the real stack too: at or below #4000,
			ld de, MEM_WIN + 1		; or 64 bytes or more above #8000
			or a
			sbc hl, de
			jr c, mem_probe
			ld hl, (ntc_csp)
			ld de, #8040
			or a
			sbc hl, de
			ret c
; the probe: interrupts off, nothing written until every byte is saved.
; Markers go in bank 63 down to bank 0, then main RAM, so a bank the
; hardware doesn't decode (a 6128 has one bank, a 512K expansion ignores
; the port's block bits) reads back a lower bank's marker, and a 64K
; machine (C4-C7 do nothing) reads main RAM's.
mem_probe:
		IF MEM_BANKS > 0
	IFDEF NTC_MSXDOS
			call msx_mem_probe		; MSX: the mapper's segments from MSX-DOS 2 (ntc_lib_msx.asm), sets mem_banks
	ELSE
	IFDEF NTC_ZXNDOTL
			call dot_mem_probe		; a Next dot command: pages from NextZXOS's allocator (ntc_lib_dot.asm), sets mem_banks
	ELSE
	IFNDEF NTC_ZXN
			ld a, i					; P/V = interrupts were on
			di
			push af
			ld bc, #7FC0
			out (c), c
			ld a, (MEM_WIN)
			ld (mem_save + MEM_BANKS), a
			ld hl, mem_save
			ld e, 0
mem_pr_save:
			call mem_jbc
			out (c), c
			ld a, (MEM_WIN)
			ld (hl), a
			inc hl
			inc e
			ld a, e
			cp MEM_BANKS
			jr nz, mem_pr_save
			ld e, MEM_BANKS
mem_pr_mark:
			dec e
			call mem_jbc
			out (c), c
			ld a, e
			add a, #40
			ld (MEM_WIN), a
			ld a, e
			or a
			jr nz, mem_pr_mark
			ld bc, #7FC0
			out (c), c
			ld a, #A5
			ld (MEM_WIN), a
			ld hl, mem_found
			ld d, 0
			ld e, 0
mem_pr_read:
			call mem_jbc
			out (c), c
			ld a, e
			add a, #40
			push hl
			ld hl, MEM_WIN
			cp (hl)
			pop hl
			jr nz, mem_pr_none
			ld (hl), e				; this bank is there
			inc hl
			inc d
mem_pr_none:
			inc e
			ld a, e
			cp MEM_BANKS
			jr nz, mem_pr_read
			ld hl, mem_save + MEM_BANKS	; put the bytes back, bank 63 down to 0
			ld e, MEM_BANKS
mem_pr_back:
			dec e
			dec hl
			call mem_jbc
			out (c), c
			ld a, (hl)
			ld (MEM_WIN), a
			ld a, e
			or a
			jr nz, mem_pr_back
			ld bc, #7FC0
			out (c), c
			ld a, (mem_save + MEM_BANKS)
			ld (MEM_WIN), a
			ld a, d
			ld (mem_banks), a
			pop af
			jp po, mem_pr_di
			ei
mem_pr_di:
	ELSE
			call nxt_mem_probe		; Next: the RAM probe (ntc_lib_nxt.asm), sets mem_banks
	ENDIF
	ENDIF
	ENDIF
		ENDIF
			ld a, (mem_banks)		; pages = 1 + 4 a bank
			ld l, a
			ld h, 0
			add hl, hl
			add hl, hl
			inc hl
			ld (mem_count), hl
	IF NTC_WINHOLE
			call ntc_plat_memtop		; built round the window: the tables go above it
			jr mem_tb_lim			; (ntc_memtab), up to the platform's top
	ENDIF
	IF NTC_ROMLIB					; the keyword ROM: a program built round the window (it has no
			ld hl, ntc_free			; NTC_WINHOLE here) has its free RAM above it - up to the top
			ld a, h
			cp #80
			jr c, mem_tb_low
			call ntc_plat_memtop
			jr mem_tb_lim
mem_tb_low:
	ENDIF
			ld de, (ntc_csp)		; the tables must end by #4000, or 128 bytes
			ld hl, MEM_WIN			; under the real stack when it is lower
			or a
			sbc hl, de
			ld hl, MEM_WIN
			jr c, mem_tb_lim
			ld hl, -128
			add hl, de
mem_tb_lim:
			ld (mem_tend), hl		; the limit, for now
mem_tb_fit:
			ld hl, (mem_count)
			ld a, h
			or l
			jr z, mem_tb_none
			ld d, h
			ld e, l
			add hl, hl
			add hl, de				; 3 bytes a page
	IF NTC_WINHOLE
			ld de, ntc_memtab
	ELSE
			ld de, ntc_free
	ENDIF
			add hl, de
			ex de, hl				; DE = their end
			ld hl, (mem_tend)
			or a
			sbc hl, de
			jr nc, mem_tb_ok
			ld hl, (mem_count)		; no room: one page fewer
			dec hl
			ld (mem_count), hl
			jr mem_tb_fit
mem_tb_none:
	IF NTC_WINHOLE
			ld hl, ntc_memtab
	ELSE
			ld hl, ntc_free
	ENDIF
			ld (mem_tend), hl
			ret
mem_tb_ok:
			ld (mem_tend), de
	IF NTC_WINHOLE
			ld hl, ntc_memtab
	ELSE
			ld hl, ntc_free
	ENDIF
			ld (mem_tport), hl
			ld de, (mem_count)
			add hl, de
			add hl, de
			ld (mem_ttype), hl
			ld bc, (mem_count)		; the RAT: every page free
			ld (hl), '-'
			dec bc
			ld a, b
			or c
			jr z, mem_tb_pl0
			ld d, h
			ld e, l
			inc de
			ldir
mem_tb_pl0:
	IFDEF NTC_PGLOADED
			ld hl, ntc_pgloaded		; Option Page ... Loaded n: those pages are taken (C), already
			ld b, (hl)				; filled - AllocPage never hands them out
			inc hl
mem_tb_pl:
			ld e, (hl)
			inc hl
			ld d, (hl)
			inc hl
			push hl
			ld hl, (mem_count)		; (past the pages there are: nothing to mark)
			or a
			sbc hl, de
			jr c, mem_tb_pl2
			ld hl, (mem_ttype)
			add hl, de
			dec hl
			ld (hl), 'C'
mem_tb_pl2:
			pop hl
			djnz mem_tb_pl
	ENDIF
	IFDEF NTC_ZXN
			ld a, (zxn_usable)		; the Next: pages 2 .. usable + 1 are there; the table is in fours,
			ld e, a					; so the ones past that (the last four's leftovers) are marked taken
			ld d, 0
			inc de
mem_tb_zx:
			ld hl, (mem_count)
			or a
			sbc hl, de
			jr z, mem_tb_zxe
			jr c, mem_tb_zxe
			inc de
			ld hl, (mem_ttype)
			add hl, de
			dec hl
			ld (hl), 'C'
			jr mem_tb_zx
mem_tb_zxe:
	ENDIF
mem_tb_ports:						; the port table: page 1 main RAM, then 4 a bank found
	IF NTC_WINPAGED					; page 0 code under the window (Option Memory Paged): page 1, main
			ld hl, ntc_end			; RAM's own #4000-#7FFF, holds it - never handed out ('P')
			ld de, #4001
			or a
			sbc hl, de
			jr c, mem_tb_pt
			ld hl, (mem_ttype)
			ld (hl), 'P'
mem_tb_pt:
	ENDIF
			ld hl, (mem_tport)
			ld (hl), #C0
			inc hl
			ld (hl), #7F
			inc hl
			ld de, (mem_count)
			dec de					; DE = pages left
			ld bc, mem_found
			ld (mem_fp), bc
mem_tb_bk:
			ld a, d
			or e
			ret z
			push de
			ld bc, (mem_fp)
			ld a, (bc)
			inc bc
			ld (mem_fp), bc
			ld e, a
			call mem_jbc			; BC = its page 0's port (keeps DE, HL)
			pop de
			ld a, 4
mem_tb_pg:
			ld (hl), c
			inc hl
			ld (hl), b
			inc hl
			inc c
			dec de
			push af
			ld a, d
			or e
			jr z, mem_tb_pend		; (fewer pages than found: the rest left out)
			pop af
			dec a
			jr nz, mem_tb_pg
			jr mem_tb_bk
mem_tb_pend:
			pop af
			ret

; mem_jbc - E = bank 0-63: BC = the port for its page 0 (B = #7F - E / 8,
; C = #C4 + (E and 7) * 8). Keeps DE, HL.
mem_jbc:
	IFDEF NTC_MSXDOS
			jp msx_mem_jbc			; MSX: 64K bank E -> its page 0's setting (ntc_lib_msx.asm)
	ENDIF
	IFDEF NTC_ZXN
			jp nxt_mem_jbc			; Next: 64K bank E -> its first 16K Next bank (ntc_lib_nxt.asm)
	ENDIF
	IFDEF NTC_ZXNDOTL
			jp dot_mem_jbc			; a Next dot command: 64K bank E -> its page 0's setting (ntc_lib_dot.asm)
	ENDIF
			ld a, e
			rrca
			rrca
			rrca
			and 7
			ld b, a
			ld a, #7F
			sub b
			ld b, a
			ld a, e
			and 7
			add a, a
			add a, a
			add a, a
			add a, #C4
			ld c, a
			ret

; mem_sel - HL = page (valid): into the window. mem_cur first, then the
; port; nothing done when it is in already. Keeps BC, DE, HL.
mem_sel:
			push hl
			push de
			push bc
			ld de, (mem_cur)
			ld a, e
			cp l
			jr nz, mem_se_do
			ld a, d
			cp h
			jr z, mem_se_end
mem_se_do:
			ld (mem_cur), hl
			ld a, h
			or l
			ld bc, #7FC0			; (0: plain RAM)
			jr z, mem_se_out
			add hl, hl				; its port from the port table
			ld de, (mem_tport)
			add hl, de
			dec hl
			ld b, (hl)
			dec hl
			ld c, (hl)
mem_se_out:
	IFDEF NTC_MSXDOS
			jp msx_mem_se_out			; MSX: the segment into page 1 (PUT_P1: ntc_lib_msx.asm) -> mem_se_end
	ENDIF
	IFDEF NTC_ZXNDOTL
			jp dot_mem_se_out			; a Next dot command: the setting's two pages into slots 2, 3 (ntc_lib_dot.asm) -> mem_se_end
	ENDIF
	IFNDEF NTC_ZXN
			ld (ntc_rampt), bc
			out (c), c
	ELSE
			jp nxt_mem_se_out			; Next: window map via the MMU ports (ntc_lib_nxt.asm) -> mem_se_end
	ENDIF
mem_se_end:
			pop bc
			pop de
			pop hl
			ret

; mem_chk - HL = a page number: 1 .. mem_count, else mem_err BadPage.
; Keeps BC, DE, HL.
mem_chk:
			ld a, h
			or l
			jp z, mem_chk_bad
			push de
			push hl
			ex de, hl
			ld hl, (mem_count)
			or a
			sbc hl, de
			pop hl
			pop de
			ret nc
			jp mem_chk_bad
; ---- the tables (BC = a page)

; mem_tpb - HL = its type byte (in the RAT). Keeps A, BC, DE.
mem_tpb:
			ld hl, (mem_ttype)
			add hl, bc
			dec hl
			ret
; mem_push - A = a kind (mem_kinds: 2-6): the page is of that kind now. Keeps A, BC, DE.
mem_push:
			push af
			push de
			ld e, a
			ld d, 0
			ld hl, mem_kinds
			add hl, de
			ld a, (hl)
			call mem_tpb
			ld (hl), a
			pop de
			pop af
			ret
; mem_remove - (A = a kind) nothing to take it off: the RAT has no lists. NZ. Keeps BC, DE.
mem_remove:
			ld a, 1
			or a
			ret
; mem_lowhigh - A = the block the page is in: 0 low (main, or the #7F
; block) or 1 high. Keeps BC, DE.
mem_lowhigh:
			push de
			ld h, b
			ld l, c
			add hl, hl
			ld de, (mem_tport)
			add hl, de
			dec hl					; its port's high byte
			ld a, (hl)
			pop de
			cp #7F
			ld a, 0
			ret z
			inc a
			ret
; mem_tofree - the page free again. Keeps BC, DE.
mem_tofree:
			call mem_tpb
			ld (hl), '-'
			ret
; mem_scan - A = 0 low, 1 high, 2 either: BC = the first free page in it, NZ;
; Z = none
mem_scan:
			ld (mem_sw), a
			ld hl, (mem_ttype)
			ld bc, (mem_count)
mem_sc_lp:
			ld a, b
			or c
			ret z
			ld a, '-'
			cpir
			jr nz, mem_sc_none
			push bc
			push hl
			ld de, (mem_ttype)
			or a
			sbc hl, de				; the page: its entry is at HL - 1
			ld b, h
			ld c, l
			ld a, (mem_sw)
			cp 2
			jr z, mem_sc_hit
			call mem_lowhigh
			ld hl, mem_sw
			cp (hl)
			jr z, mem_sc_hit
			pop hl
			pop bc
			jr mem_sc_lp
mem_sc_hit:
			pop af
			pop af
			ld a, 1
			or a
			ret
mem_sc_none:
			xor a
			ret
; mem_dnext - BC = a page (0: before the first): BC = the next D page, NZ;
; Z = none
mem_dnext:
			ld hl, (mem_count)
			or a
			sbc hl, bc
			ret z
			push hl
			ld hl, (mem_ttype)
			add hl, bc
			pop bc
			ld a, 'D'
			cpir
			jr nz, mem_sc_none
			ld de, (mem_ttype)
			or a
			sbc hl, de
			ld b, h
			ld c, l
			ld a, 1
			or a
			ret
; mem_listof - A = the page's kind (2-6), or its free block (0, 1). Keeps BC, DE.
mem_listof:
			call mem_tpb
			ld a, (hl)
			push bc
			ld hl, mem_kinds + 2
			ld b, 5
			ld c, 2
mem_lo_lp:
			cp (hl)
			jr z, mem_lo_got
			inc hl
			inc c
			djnz mem_lo_lp
			pop bc
			jp mem_lowhigh
mem_lo_got:
			ld a, c
			pop bc
			ret
; mem_kindlist - A = a type character: A = its kind (2-5), NZ; Z = not one.
mem_kindlist:
			ld hl, mem_kinds + 2
			ld b, 4
			ld c, 2
mem_kl_lp:
			cp (hl)
			jr z, mem_kl_got
			inc hl
			inc c
			djnz mem_kl_lp
			xor a
			ret
mem_kl_got:
			ld a, c
			or a
			ret
; mem_take - A = a kind (2-5): a free page of that kind now - D from the
; high block first, the others from the low one - a D page made one free
; block. BC = the page, NZ; Z = none left.
mem_take:
			ld (mem_tl), a
			cp 3
			ld a, 1
			jr z, mem_tk_s
			xor a
mem_tk_s:
			call mem_scan
			jr nz, mem_tk_got
			ld a, 2
			call mem_scan
			ret z
mem_tk_got:
			ld a, (mem_tl)
			call mem_push
			cp 3
			jr nz, mem_tk_done
			ld h, b
			ld l, c
			call mem_sel
			ld hl, #4000
			ld (MEM_WIN), hl
			ld hl, (mem_keep)
			call mem_sel
mem_tk_done:
			ld a, 1
			or a
			ret

; ---- what's there

; Pages(): pages (0 = no paging, 1 = 64K, 5 = 128K ... 33 = 512K ... 257 = 4MB)
mem_pages:
			ld hl, (mem_count)
			ret

; FreePages(): the free pages (- in the RAT)
mem_freepages:
			ld hl, (mem_count)
			ld a, h
			or l
			ret z
			ld b, h
			ld c, l
			ld hl, (mem_ttype)
			ld de, 0
mem_fp_lp:
			ld a, '-'
			cpir
			jr nz, mem_fp_end
			inc de
			ld a, b
			or c
			jr nz, mem_fp_lp
mem_fp_end:
			ex de, hl
			ret

; RamSize(): K of RAM the probe found (64 + 64 a bank), 0 = not probed
mem_ramsize:
			ld hl, (mem_count)
			ld a, h
			or l
			ret z
			ld a, (mem_banks)
			ld l, a
			ld h, 0
			inc hl
			add hl, hl				; x 64
			add hl, hl
			add hl, hl
			add hl, hl
			add hl, hl
			add hl, hl
			ret

; Model(): 0 none, 1 small (1 page), 2 medium (up to 5), 3 large (up to
; 33, a 512K expansion), 4 huge (more)
mem_model:
			ld de, (mem_count)
			ld hl, 0
			ld a, d
			or a
			jr nz, mem_md_huge
			ld a, e
			or a
			ret z
			inc l
			cp 2
			ret c
			inc l
			cp 6
			ret c
			inc l
			cp 34
			ret c
mem_md_huge:
			ld l, 4
			ret

; TableEnd(): the first byte after Memory's tables (they start at the program's end)
mem_tableend:
			ld hl, (mem_tend)
			ret

; PageType(page): its type character
mem_pagetype:
			ld hl, (mem_a1)
			call mem_chk
			ld b, h
			ld c, l
			call mem_tpb
			ld l, (hl)
			ld h, 0
			ret

; Map(first, count): one character per page from first, into the string
; result (as many as fit; pages past the last are left out)
mem_map:
			ld hl, (mem_res)
			dec hl
			ld a, (hl)				; the string's capacity
			inc hl
			ld (mem_srca), hl
			ld (mem_chunk), a
			ld bc, (mem_a1)
			ld hl, (mem_a2)
			ld (mem_left), hl
mem_mp_lp:
			ld hl, (mem_left)
			bit 7, h
			jr nz, mem_mp_end
			ld a, h
			or l
			jr z, mem_mp_end
			ld a, b
			or c
			jr z, mem_mp_end
			ld hl, (mem_count)
			or a
			sbc hl, bc
			jr c, mem_mp_end
			ld a, (mem_chunk)
			or a
			jr z, mem_mp_end
			dec a
			ld (mem_chunk), a
			call mem_tpb
			ld a, (hl)
			ld hl, (mem_srca)
			ld (hl), a
			inc hl
			ld (mem_srca), hl
			inc bc
			ld hl, (mem_left)
			dec hl
			ld (mem_left), hl
			jr mem_mp_lp
mem_mp_end:
			ld hl, (mem_srca)
			ld (hl), 0
			ret

; ---- whole pages

; AllocPage(kind): a free page, now of that kind (C, D, I, U); 0 = none left
mem_allocpage:
			ld hl, (mem_count)
			ld a, h
			or l
			jr z, mem_ap_none
			ld hl, (mem_a1)
			ld a, h
			or a
			jr nz, mem_ap_none
			ld a, l
			call mem_kindlist
			jr z, mem_ap_none
			call mem_take
			jr z, mem_ap_none
			ld h, b
			ld l, c
			ret
mem_ap_none:
			ld hl, 0
			ret

; FreePage(page): back to free (a D page's blocks go with it). OK, or
; BadPage (not a page, or free already)
mem_freepage:
			ld hl, (mem_a1)
			call mem_chk
			ld b, h
			ld c, l
			call mem_listof
			cp 2
			jp c, mem_chk_bad
			call mem_remove
			call mem_tofree
			ld hl, 0
			ret

; SelectPage(page): into the window; #4000
mem_selpage:
			ld hl, (mem_a1)
			call mem_chk
			call mem_sel
			ld hl, MEM_WIN
			ret

; CurrentPage(): the page in the window (0 = no paging)
mem_curpage:
			ld hl, (mem_count)
			ld a, h
			or l
			ret z
			ld hl, (mem_cur)
			ret

; ---- whole 64K banks (page numbers 4 * bank - 2 .. 4 * bank + 1)

; Banks(): whole banks the tables cover (0 = none)
mem_bankcount:
			ld hl, (mem_count)
			ld a, h
			or l
			ret z
			dec hl
			srl h
			rr l
			srl h
			rr l
			ret

; mem_bkfirst - (mem_a1) = a bank, 1 .. Banks(): BC = its first page, else
; mem_err BadPage
mem_bkfirst:
			call mem_bankcount
			ld de, (mem_a1)
			ld a, d
			or e
			jp z, mem_chk_bad
			or a
			sbc hl, de
			jp c, mem_chk_bad
			ex de, hl
			dec hl
			add hl, hl
			add hl, hl
			inc hl
			inc hl
			ld b, h
			ld c, l
			ret

; AllocBank(): a bank whose 4 pages are all free, now type B; 0 = none
mem_allocbank:
			call mem_bankcount
			ld a, l
			or a
			jr z, mem_ab_none
			ld (mem_tl), a			; banks left to try
			ld bc, 2
mem_ab_lp:
			push bc
			ld d, 4
mem_ab_chk:
			call mem_listof
			cp 2
			jr nc, mem_ab_used
			inc bc
			dec d
			jr nz, mem_ab_chk
			pop bc					; all 4 free: onto the bank list
			push bc
			ld d, 4
mem_ab_take:
			call mem_listof
			call mem_remove
			ld a, MEM_LB
			call mem_push
			inc bc
			dec d
			jr nz, mem_ab_take
			pop hl					; bank = (first page + 2) / 4
			inc hl
			inc hl
			srl h
			rr l
			srl h
			rr l
			ret
mem_ab_used:
			pop bc
			ld hl, 4
			add hl, bc
			ld b, h
			ld c, l
			ld a, (mem_tl)
			dec a
			ld (mem_tl), a
			jr nz, mem_ab_lp
mem_ab_none:
			ld hl, 0
			ret

; FreeBank(bank): its 4 pages back to free. OK, or BadPage (not a bank,
; or not taken with AllocBank)
mem_bkstub:
			ld hl, ntc_bk_stub
			ret

mem_freebank:
			call mem_bkfirst
			push bc
			ld d, 4
mem_fb_chk:
			call mem_listof
			cp MEM_LB
			jp nz, mem_chk_bad
			inc bc
			dec d
			jr nz, mem_fb_chk
			pop bc
			ld d, 4
mem_fb_lp:
			ld a, MEM_LB
			call mem_remove
			call mem_tofree
			inc bc
			dec d
			jr nz, mem_fb_lp
			ld hl, 0
			ret

; CallBank(bank, address, value): runs the bank's code at address with the
; whole 64K being that bank (RAM setting C2), HL = value; its HL comes back.
; The bank must be taken (AllocBank). The switch code (ntc_bk_stub, about
; 20 bytes) is copied into the bank at its own address first, so those
; bytes of the bank are overwritten. Interrupts are off and both ROMs are
; off while the bank code runs; it starts with the stack at the bank's top
; (#FFFF down) and ends with ret. It must keep the alternate registers.
mem_callbank:
			call mem_bkfirst
			call mem_listof
			cp MEM_LB
			jp nz, mem_chk_bad
			ld hl, ntc_bk_stub		; copy the switch code into the bank
mem_cb_cp:
			push bc
			ld a, h					; its page in the bank: address / #4000
			rlca
			rlca
			and 3
			add a, c
			ld c, a
			jr nc, mem_cb_nc
			inc b
mem_cb_nc:
			push hl
			ld h, b
			ld l, c
			call mem_sel
			pop hl
			ld b, (hl)
			ld a, h
			and #3F
			or #40
			ld d, a
			ld e, l
			ld a, b
			ld (de), a
			pop bc
			inc hl
			ld a, l
			cp low ntc_bk_end
			jr nz, mem_cb_cp
			ld a, h
			cp high ntc_bk_end
			jr nz, mem_cb_cp
			ld hl, (mem_keep)
			call mem_sel
			call mem_bkfirst		; BC = C2 for the bank: its page 0's port
			ld h, b					; ((#C4 + bank bits) and #F8, or 2)
			ld l, c
			add hl, hl
			ld de, (mem_tport)
			add hl, de
			dec hl
			ld b, (hl)
			dec hl
			ld a, (hl)
			and #F8
			or 2
			ld c, a
			ld de, (mem_a2)
			ld hl, (mem_a3)
			jp ntc_bk_go

; ---- heap in D pages

; Alloc(size): a far pointer to size bytes in a D page, 0 = no room.
; Tries the page in the window, then the other D pages, then takes a free
; page. The window is left as it was.
mem_alloc:
			ld hl, (mem_count)
			ld a, h
			or l
			jr z, mem_al_fail
			ld hl, (mem_a1)
			ld a, h
			or l
			jr nz, mem_al_size
			inc hl
mem_al_size:
			ld de, #3FFF			; up to #3FFE: a page less its header
			or a
			push hl
			sbc hl, de
			pop hl
			jr nc, mem_al_fail
			inc hl
			inc hl
			inc hl
			res 0, l				; (with its header, made even)
			ld (mem_need), hl
			ld bc, (mem_keep)
			call mem_tpb
			ld a, (hl)
			cp 'D'
			jr nz, mem_al_scan
			ld h, b
			ld l, c
			call mem_try
			jr z, mem_al_got
mem_al_scan:
			ld bc, 0
mem_al_lp:
			call mem_dnext
			jr z, mem_al_new
			ld hl, (mem_keep)
			or a
			sbc hl, bc
			jr z, mem_al_lp
			push bc
			ld h, b
			ld l, c
			call mem_try
			pop bc
			jr z, mem_al_got
			jr mem_al_lp
mem_al_new:
			ld a, 3
			call mem_take
			jr z, mem_al_back
			ld h, b
			ld l, c
			call mem_try
mem_al_got:
			ld de, (mem_cur)		; HL = the data, its page is in
			ld (mem_hi), de
			push hl
			ld hl, (mem_keep)
			call mem_sel
			pop hl
			ret
mem_al_back:
			ld hl, (mem_keep)
			call mem_sel
mem_al_fail:
			ld hl, 0
			ld (mem_hi), hl
			ret

; mem_try - HL = a D page: select it, then mem_fit
mem_try:
			call mem_sel
			jp mem_fit

; Free(ptr): a block Alloc gave back. A page with nothing left in use
; goes back to free. OK, or BadPage (not a block in use in a D page)
mem_free:
			ld hl, (mem_a1)
			call mem_far
			ld a, h
			or l
			jp z, mem_chk_bad
			ld b, h
			ld c, l
			call mem_tpb
			ld a, (hl)
			cp 'D'
			jp nz, mem_chk_bad
			ld h, b
			ld l, c
			call mem_sel
			ex de, hl
			dec hl
			dec hl
			bit 0, (hl)
			jr z, mem_err_page
			res 0, (hl)
			ld hl, #4000			; is the whole page free now?
			ld (mem_need), hl
			push bc
			call mem_fit			; only a page with every block free fits
			pop bc
			jr nz, mem_fr_done
			ld a, 3
			call mem_remove
			call mem_tofree
mem_fr_done:
			ld hl, (mem_keep)
			call mem_sel
			ld hl, 0
			ret
mem_err_page:
			ld hl, (mem_keep)
			call mem_sel
			jp mem_chk_bad

; Largest(): the biggest block Alloc could give now
mem_largest:
			ld hl, 0
			ld (mem_max), hl
			call mem_freepages		; a free page: a whole page
			ld a, h
			or l
			ld hl, #3FFE
			ret nz
			ld bc, 0
mem_lg_lp:
			call mem_dnext
			jr z, mem_lg_end
			ld h, b
			ld l, c
			call mem_sel
			push bc
			call mem_big
			pop bc
			jr mem_lg_lp
mem_lg_end:
			ld hl, (mem_keep)
			call mem_sel
			ld hl, (mem_max)
			ld a, h
			or l
			ret z
			dec hl
			dec hl
			ret

;## ntc_membank ntc_plat_rmr @shared @romram
; ------------------------------------------------------------
; ntc_membank - Memory's CallBank switch (CPCExpansion). Runs from RAM
; (a keyword ROM can't be seen once both ROMs are off). BC = the C2
; setting and port for the bank, DE = the address in the bank, HL = value.
; ntc_bk_stub .. ntc_bk_end is also copied into the bank at the same
; address: each out is followed by the next byte from the other 64K.
; ------------------------------------------------------------
ntc_bk_go:
			ld a, i					; P/V = interrupts were on
			di
			push af
			ld (mem_bksp), sp
			call ntc_plat_rmr
			ld (mem_bkrmr), a
			or #0C					; both ROMs off
			push bc
			ld b, #7F
			out (c), a
			pop bc
ntc_bk_stub:
			out (c), c				; the bank is all 64K now
			ld sp, 0
			ld bc, ntc_bk_ret
			push bc
			push de
			ret						; to the bank's code, HL = value
ntc_bk_ret:
			ld bc, #7FC0
			out (c), c				; main RAM again
ntc_bk_end:
			ld sp, (mem_bksp)
			ld a, (mem_bkrmr)
			ld b, #7F
			out (c), a				; the ROMs as they were
			ld bc, (ntc_rampt)
			out (c), c				; and the window's page
			pop af
			jp po, ntc_bk_di
			ei
ntc_bk_di:
			ret

;## ntc_keys ntc_data @shared
; ------------------------------------------------------------
; ntc_keys - the Keys class (CPC): the keyboard matrix read straight from the
; hardware (PSG register 14 through the PPI), all 10 lines each time, so it
; works with or without the firmware, in turbo and normal mode. Entered
; with jp from a method, with the method's result pointer still on the
; thread: the result goes there and ret carries on. No stack used.
;   ntc_kdown - HL = a key number 0-79 (the CPC's, as INKEY(n)): -1 held, 0 not
;   ntc_kjoy  - HL = joystick 0 / 1: bits up 1, down 2, left 4, right 8,
;               fire 2 16, fire 1 32 (as JOY(n))
; ------------------------------------------------------------
ntc_kmat:		ds 10			; the matrix (0 = pressed)
ntc_karg:		db 0
ntc_kwhat:		db 0

ntc_kdown:
			ld a, h
			or a
			jr nz, ntc_kd_no
			ld a, l
			cp 80
			jr nc, ntc_kd_no
			ld (ntc_karg), a
			xor a
			jr ntc_kscan
ntc_kjoy:
			ld a, l
			and 1
			ld (ntc_karg), a
			ld a, 1
ntc_kscan:
			ld (ntc_kwhat), a
			ld bc, #F40E		; PSG register 14
			out (c), c
			ld bc, #F6C0		; PSG: select register
			out (c), c
			ld bc, #F600		; PSG: inactive
			out (c), c
			ld bc, #F792		; PPI port A input
			out (c), c
			ld hl, ntc_kmat
			ld a, #40			; PSG read + line 0
ntc_ksc_line:
			ld b, #F6
			out (c), a
			ld b, #F4
			in d, (c)
			ld (hl), d
			inc hl
			inc a
			cp #4A
			jr nz, ntc_ksc_line
			ld bc, #F782		; PPI port A output
			out (c), c
			ld bc, #F600
			out (c), c
			ld a, (ntc_kwhat)
			or a
			jr nz, ntc_kj_got
			ld a, (ntc_karg)	; line = n / 8, bit = n and 7
			ld c, a
			rrca
			rrca
			rrca
			and 31
			ld e, a
			ld d, 0
			ld hl, ntc_kmat
			add hl, de
			ld a, c
			and 7
			ld b, a
			inc b
			ld a, (hl)
ntc_kd_rot:
			rrca
			djnz ntc_kd_rot
			ld de, 0
			jr c, ntc_k_set		; 1 = not pressed
			dec de
			jr ntc_k_set
ntc_kd_no:
			ld de, 0
			jr ntc_k_set
ntc_kj_got:
			ld a, (ntc_karg)	; joystick 0 = line 9, 1 = line 6
			ld hl, ntc_kmat + 9
			or a
			jr z, ntc_kj_line
			ld hl, ntc_kmat + 6
ntc_kj_line:
			ld a, (hl)
			cpl
			and #3F
			ld e, a
			ld d, 0
ntc_k_set:
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

;## ntc_memcopy ntc_mem ntc_buf2k @shared @far
; Copy(src, dst, length): far pointer to far pointer, up to NTC_BUFSIZE at a
; time through ntc_buf (so page to page works with one window). A page's end
; (#8000) carries on at #4000 of the next page. The window is put back.
; OK, or BadPage.
mem_copy:
			ld hl, (mem_a1)
			call mem_far
			ld (mem_srca), de
			ld (mem_srcp), hl
			ld hl, (mem_a2)
			call mem_far
			ld (mem_dsta), de
			ld (mem_dstp), hl
			ld hl, (mem_a3)
			ld (mem_left), hl
mem_cp_lp:
			ld hl, (mem_left)
			ld a, h
			or l
			jr z, mem_cp_done
			ld de, NTC_BUFSIZE
			call mem_min
			ld de, (mem_srcp)
			ld a, d
			or e
			ld de, (mem_srca)
			call nz, mem_room
			ld de, (mem_dstp)
			ld a, d
			or e
			ld de, (mem_dsta)
			call nz, mem_room
			ld (mem_chunk), hl
			ld hl, (mem_srcp)
			ld a, h
			or l
			call nz, mem_cp_sel
			ld hl, (mem_srca)
			ld de, ntc_buf
			ld bc, (mem_chunk)
			ldir
			ld (mem_srca), hl
			ld hl, (mem_dstp)
			ld a, h
			or l
			call nz, mem_cp_sel
			ld hl, ntc_buf
			ld de, (mem_dsta)
			ld bc, (mem_chunk)
			ldir
			ld (mem_dsta), de
			ld hl, mem_srcp
			ld de, (mem_srca)
			call mem_cp_wrap
			ld (mem_srca), de
			ld hl, mem_dstp
			ld de, (mem_dsta)
			call mem_cp_wrap
			ld (mem_dsta), de
			ld hl, (mem_left)
			ld de, (mem_chunk)
			or a
			sbc hl, de
			ld (mem_left), hl
			jp mem_cp_lp
mem_cp_done:
			ld hl, (mem_keep)
			call mem_sel
			ld hl, 0
			ret
mem_cp_sel:
			call mem_chk			; a page past the last one: BadPage
			jp mem_sel
; HL = the smaller of HL and DE
mem_min:
			push hl
			or a
			sbc hl, de
			pop hl
			ret c
			ex de, hl
			ret
; DE = an address in the window: HL = no more than #8000 - DE
mem_room:
			push hl
			ld hl, #8000
			or a
			sbc hl, de
			ex de, hl
			pop hl
			jr mem_min
; HL = a page word, DE = the address: #8000 in a page -> #4000 of the next
mem_cp_wrap:
			ld a, (hl)
			inc hl
			or (hl)
			dec hl
			ret z
			ld a, d
			cp #80
			ret nz
			inc (hl)
			jr nz, mem_cw_hi
			inc hl
			inc (hl)
mem_cw_hi:
			ld d, #40
			ret

;## ntc_islots ntc_data @shared
; ------------------------------------------------------------
; ntc_islots - interrupt classes (Option Class Interrupt rate | Frame | Share n):
; up to 16 classes whose Tick Sub runs at the next safe point after it is due
; (normal mode). Slot n, 8 bytes at ntc_isl + n * 8:
;   +0 count (dw)  +2 reload (dw: interrupts between runs, 0 = every frame,
;   #8000 + weight = a shared class)  +4 running (db: Tick started, its return
;   stub clears it)  +5 due (db)  +6 Tick's call stub (dw)
; Fixed classes (a rate, Frame) are counted every interrupt. Shared classes take
; turns in the interrupts no fixed class fell due in: the current one is marked
; due on each such interrupt until it has had its weight of turns, then the
; next shared one. The start code fills the slots and puts ntc_isl_tick in
; ntc_irqv, which the platform's interrupt handler calls. The counts start a
; slot apart so classes of the same rate take turns.
; ------------------------------------------------------------
ntc_isln:		db 0			; slots in use
ntc_isldue:		db 0			; 1 = a slot may be due
ntc_islvs:		db 0			; vertical sync at the last interrupt
ntc_islfr:		db 0			; 1 = this interrupt is the frame's (sync just started)
ntc_islph:		db 0			; interrupts since the frame's (0-5)
ntc_islfx:		db 0			; 1 = a fixed class fell due in this interrupt
ntc_islsc:		db 0			; the shared class having its turns (slot number)
ntc_islsw:		db 0			; turns it has left
ntc_islshn:		db 0			; shared classes (0 = none)
ntc_isl:		ds 8 * NTC_ISLN	; a slot a class (NTC_ISLN: the program's interrupt classes, 16 at most)

; ntc_isl_tick - from the interrupt handler (call, real stack): count each
; slot, mark the ones due. Keeps BC, DE, IX, IY.
ntc_isl_tick:
			push bc
			push de
	IFDEF NTC_ISLC
			ld a, c					; zxn, msx, sc3000: the handler's frame flag in C (1: a frame's interrupt)
			and 1
			ld e, a
			ld d, a					; 1 = this interrupt is the frame's
	ELSE
			ld b, #F5				; PPI port B bit 0: vertical sync
			in a, (c)
			and 1
			ld e, a
			ld a, (ntc_islvs)
			cpl
			and e
			ld d, a					; 1 = the sync started since the last interrupt
	ENDIF
			ld a, e
			ld (ntc_islvs), a
			ld a, (ntc_islph)		; a frame is 6 interrupts: count them, so a frame is
			inc a					; still seen when this interrupt came in after the
			cp 6					; sync had ended (taken late: a long keyword); the
			jr c, ntc_it_ph			; sync puts the count back to 0
			xor a
ntc_it_ph:
			bit 0, d
			jr z, ntc_it_ph2
			xor a
ntc_it_ph2:
			ld (ntc_islph), a
			or a
			ld a, 0
			jr nz, ntc_it_fr
			inc a
ntc_it_fr:
			ld (ntc_islfr), a
			xor a
			ld (ntc_islfx), a
			ld a, (ntc_isln)
			or a
			jp z, ntc_it_end
			ld b, a
			ld hl, ntc_isl
ntc_it_lp:
			push hl
			inc hl
			inc hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			bit 7, d				; a shared class: the turns below mark it
			jr nz, ntc_it_nx
			ld a, d
			or e
			jr nz, ntc_it_rate
			ld a, (ntc_islfr)		; every frame: when the sync starts
			or a
			jr z, ntc_it_nx
			jr ntc_it_due
ntc_it_rate:
			ld e, (hl)
			inc hl
			ld d, (hl)
			dec de
			ld (hl), d
			dec hl
			ld (hl), e
			ld a, d
			or e
			jr nz, ntc_it_nx
			push hl					; due: count again from the reload
			inc hl
			inc hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			dec hl
ntc_it_due:
			push hl
			ld de, 5
			add hl, de
			ld (hl), 1
			pop hl
			ld a, 1
			ld (ntc_isldue), a
			ld (ntc_islfx), a
ntc_it_nx:
			ld de, 8
			add hl, de
			djnz ntc_it_lp
			; shared classes: an interrupt no fixed class used is a turn
			ld a, (ntc_islfx)
			or a
			jp nz, ntc_it_end
			ld a, (ntc_islshn)
			or a
			jp z, ntc_it_end
			ld a, (ntc_islsw)
			or a
			jr nz, ntc_it_take
			ld a, (ntc_islsc)		; its turns are used: the next shared class
ntc_it_find:
			inc a
			ld hl, ntc_isln
			cp (hl)
			jr c, ntc_it_fi2
			xor a
ntc_it_fi2:
			ld l, a
			ld h, 0
			add hl, hl
			add hl, hl
			add hl, hl
			ld de, ntc_isl + 2
			add hl, de
			ld e, (hl)				; E = the weight
			inc hl
			bit 7, (hl)
			jr z, ntc_it_find		; not shared (there is one: ntc_islshn)
			ld (ntc_islsc), a
			ld a, e
ntc_it_take:
			dec a
			ld (ntc_islsw), a
			ld a, (ntc_islsc)
			ld l, a
			ld h, 0
			add hl, hl
			add hl, hl
			add hl, hl
			ld de, ntc_isl + 5
			add hl, de
			ld (hl), 1				; due
			ld a, 1
			ld (ntc_isldue), a
ntc_it_end:
			pop de
			pop bc
			ret

;## kw_bssinit ntc_data ntc_plat_memtop ntc_plat_screen kw_stop @shared
;kw_bssinit, <start>, <size>  - the start of the main thread: the program's arrays live after
;  it (from ntc_end, not in its file). Check they fit under the platform's top (and 256 bytes
;  under the real stack when that is above them), then clear them. Too big: a message, the
;  program stops.
kw_bssinit:
			pop hl
			ld (ntc_bsa), hl
			pop bc
			ld (ntc_bsz), bc
			ld (ntc_bsp), sp
			ld sp, (ntc_csp)
			add hl, bc				; HL = their end
			ex de, hl
			call ntc_plat_memtop	; HL = the platform's top
			or a
			sbc hl, de
			jr c, ntc_bs_big
			ld hl, (ntc_csp)		; the real stack, when above them
			ld bc, (ntc_bsa)
			or a
			sbc hl, bc
			jr c, ntc_bs_ok
			jr z, ntc_bs_ok		; (the stack just under them: CP/M's ntc_cpmstack = their start)
			ld hl, (ntc_csp)
			ld bc, -256
			add hl, bc
			or a
			sbc hl, de
			jr c, ntc_bs_big
ntc_bs_ok:
			ld bc, (ntc_bsz)
			ld a, b
			or c
			jr z, ntc_bs_done
			ld hl, (ntc_bsa)
			ld (hl), 0
			dec bc
			ld a, b
			or c
			jr z, ntc_bs_done
			ld d, h
			ld e, l
			inc de
			ldir
ntc_bs_done:
			ld sp, (ntc_bsp)
			ret
ntc_bs_big:
			ld hl, ntc_bstxt
ntc_bs_pl:
			ld a, (hl)
			or a
			jr z, ntc_bs_stop
			inc hl
			ld (ntc_bsa), hl
			ld ix, ntc_bs_pn
			jp ntc_plat_putc
ntc_bs_pn:
			ld hl, (ntc_bsa)
			jr ntc_bs_pl
ntc_bs_stop:
			ld ix, kw_stop
			jp ntc_plat_newline
ntc_bsa:		dw 0
ntc_bsz:		dw 0
ntc_bsp:		dw 0
ntc_bstxt:		db "GURU 001", 0

;## ntc_nxt_bank ntc_mem @far
	IFDEF NTC_ZXN
; nxt_mem_probe - the 16K banks from ZXN_FIRSTBANK (2: page n is the Next's bank n, 20261116-6) up:
; which are there. Map each into the
; window, mark it, re-read; the contiguous run that still holds its marker is
; usable. Sets mem_banks (64K banks = usable 16K banks / 4). Called from mem_probe;
; leaves interrupts off (the boot re-enables, as the CPC path does).
; 20261111: the byte each marker goes over is kept (zxn_pr_sv) and put back afterwards,
; highest bank first - the banks hold things: Option Page ... Loaded pages (their code
; starts at #4000), a game's data put in banks by its own build, and on a 1MB Next the
; banks past 47 are aliases of real ones, so a marker there landed on a real bank's
; first byte (the program's own: RANAMAGE's main thread lost a word at #4000). Highest
; first, so an alias's real bank is put back last, with its own byte.
nxt_mem_probe:
			di
			ld c, ZXN_FIRSTBANK
			ld hl, zxn_pr_sv
zxn_pr_w:
			call zxn_pr_own			; (the program's own banks: there, and never marked - the
			jr z, zxn_pr_w2			; program's code is in them, this routine's included)
			call zxn_pr_map			; 16K bank C into #4000-#7FFF
			ld a, (MEM_WIN)
			ld (hl), a				; the byte there, kept
			ld a, c
			ld (MEM_WIN), a			; marker = the bank number
zxn_pr_w2:
			inc hl
			inc c
			ld a, c
			cp ZXN_FIRSTBANK + ZXN_MAXBANK
			jr nz, zxn_pr_w
			ld b, 0					; usable 16K banks
			ld c, ZXN_FIRSTBANK
zxn_pr_r:
			call zxn_pr_own
			jr z, zxn_pr_r2
			call zxn_pr_map
			ld a, (MEM_WIN)
			cp c					; still its own marker (real, not absent / aliased)?
			jr nz, zxn_pr_done
zxn_pr_r2:
			inc b
			inc c
			ld a, c
			cp ZXN_FIRSTBANK + ZXN_MAXBANK
			jr nz, zxn_pr_r
zxn_pr_done:
			push bc					; B = usable banks
			ld c, ZXN_FIRSTBANK + ZXN_MAXBANK - 1
			ld hl, zxn_pr_sv + ZXN_MAXBANK - 1
zxn_pr_rs:
			call zxn_pr_own
			jr z, zxn_pr_rs2
			call zxn_pr_map			; every bank's byte back, highest first
			ld a, (hl)
			ld (MEM_WIN), a
zxn_pr_rs2:
			dec hl
			ld a, c
			cp ZXN_FIRSTBANK
			jr z, zxn_pr_rsd
			dec c
			jr zxn_pr_rs
zxn_pr_rsd:
			pop bc
			ld c, 1					; the program's own window bank back
			call zxn_pr_map
			ld a, b
			ld (zxn_usable), a		; pages 2 .. usable + 1 are there
			add a, 3				; 64K banks = usable 16K banks / 4, rounded up: the pages of the last
			srl a					; one that are not there are marked taken (mem_tb_zx)
			srl a
			ld (mem_banks), a
			or a
			jr z, zxn_pr_nf
			ld hl, mem_found		; the banks found, 0, 1, 2 ... (contiguous on the Next)
			ld b, a
			ld e, 0
zxn_pr_fl:
			ld (hl), e
			inc hl
			inc e
			djnz zxn_pr_fl
zxn_pr_nf:
			ret
zxn_pr_sv:	ds ZXN_MAXBANK			; the probe's kept bytes (one a bank)
zxn_usable:	db 0					; the 16K banks found from ZXN_FIRSTBANK up
; zxn_pr_own - C = a 16K bank: Z when it is one of the program's own (0, 1, 2: #0000-#BFFF; 5:
; #C000-#FFFF). Keeps BC, DE, HL
zxn_pr_own:
			ld a, c
			cp 5
			ret z
			cp 3
			jr nc, zxn_pr_no		; 0, 1, 2: its own
			xor a
			ret
zxn_pr_no:
			or 1					; NZ
			ret
; zxn_pr_map - C = a 16K bank into #4000-#7FFF (MMU slots 2, 3 = NextReg #52, #53). Keeps C.
zxn_pr_map:
			push bc
			ld a, c
			add a, a				; first 8K page = bank * 2
			ld d, a
			ld bc, #243B
			ld a, #52
			out (c), a
			inc b
			out (c), d
			dec b
			ld a, #53
			out (c), a
			inc b
			inc d
			out (c), d
			pop bc
			ret

ZXN_SETB	equ 1					; B of a Next RAM setting (see the top)

; nxt_mem_jbc - E = a 64K bank (0-63) -> BC = its page 0's RAM setting (B = ZXN_SETB,
; C = E * 8 + 4: the four 16K parts step C, as the CPC's #C4, #C5, #C6, #C7 do). Called
; from mem_jbc (jp, so its ret returns to mem_jbc's caller). Keeps DE, HL.
nxt_mem_jbc:
			ld a, e
			add a, a
			add a, a
			add a, a				; E * 8
			add a, 4				; + 4: its page 0
			ld c, a
			ld b, ZXN_SETB
			ret

; nxt_mem_bank - BC = a RAM setting -> A = its 16K Next bank: B = #7F (main RAM's own,
; #7FC0) = bank 1 (the program's own window); else C = ordinal * 8 + 4 + page
; -> ZXN_FIRSTBANK + ordinal * 4 + page (the whole bank's "2" and the pages 0-3
; (#C0-#C3 on the CPC: main RAM's blocks) all give its page 0). Keeps BC, DE, HL.
nxt_mem_bank:
			ld a, b
			cp #7F
			jr nz, nxt_mb_pg
			ld a, 1
			ret
nxt_mb_pg:
			ld a, c
			and 7
			sub 4
			jr nc, nxt_mb_ok
			xor a					; 0-3: page 0
nxt_mb_ok:
			push de
			ld e, a
			ld a, c
			and #F8
			srl a					; ordinal * 4
			add a, e
			add a, ZXN_FIRSTBANK
			pop de
			ret

; nxt_win - BC = a RAM setting -> its 16K Next bank into the window #4000-#7FFF (MMU
; slots 2, 3): what out (c), c does with a setting on the CPC - for a program's own asm
; (CyborgOS's hypervisor) that switches the window itself, outside the Memory class
; (ntc_rampt is not touched, as the CPC's out doesn't). Keeps every register, as the out
; does (AF too). ntc_zxsel is kept for the interrupt handler's re-select. On the real
; stack only (call: never from the thread)
nxt_win:
			push af
			push bc
			push de
			call nxt_mem_bank		; A = the 16K Next bank
			add a, a				; its first 8K page
			ld d, a
			ld bc, #243B
			ld a, #52
			ld (ntc_zxsel), a
			out (c), a
			inc b
			out (c), d				; MMU slot 2 = the page
			dec b
			ld a, #53
			ld (ntc_zxsel), a
			out (c), a
			inc b
			inc d
			out (c), d				; MMU slot 3 = page + 1
			pop de
			pop bc
			pop af
			ret

; nxt_mem_se_out - BC = the RAM setting (B = ZXN_SETB, C = the bank's ordinal * 8 + 4 +
; page: nxt_mem_bank): the Next 16K bank into the window (slots 2, 3). B = #7F (page 1 /
; plain RAM) = the program's own window bank 1. Reached by jp from mem_se_out; exits
; through mem_se_end. Called on the real stack (mem_sel pushed there).
; ntc_zxsel is kept so an interrupt handler can re-assert the window.
nxt_mem_se_out:
			ld (ntc_rampt), bc
			call nxt_mem_bank			; A = the 16K Next bank (B = #7F: main RAM's own, bank 1)
			add a, a					; first 8K page = Next 16K bank * 2
			ld d, a
			ld bc, #243B
			ld a, #52
			ld (ntc_zxsel), a
			out (c), a
			inc b
			out (c), d
			dec b
			ld a, #53
			ld (ntc_zxsel), a
			out (c), a
			inc b
			inc d
			out (c), d
			jp mem_se_end
	ENDIF

; ============================================================
; ntc_lib_msx.asm - MSX-DOS 2 / Nextor platform banking (msxdos)
; (c) 2026 Cyborg Unicorn Pty Ltd - MIT License
; ------------------------------------------------------------
; The MSX versions of the banking primitives the CPC-modelled Memory
; manager (ntc_mem, in ntc_lib_cpc.asm) switches platform on, as the
; Next's are in ntc_lib_nxt.asm:
;   msx_mem_probe   - the mapper's segments (mem_probe's MSX branch)
;   msx_mem_jbc     - 64K bank -> its page 0's RAM setting (mem_jbc's)
;   msx_mem_se_out  - a RAM setting into the window #4000-#7FFF (mem_se_out's)
;   msx_win         - the same for a program's own asm (CyborgOS), as out (c), c
;   msx_mem_bank    - a RAM setting -> its segment
; The whole section is IFDEF NTC_MSXDOS: nothing on any other platform.
;
; The mapper's 16K segments come from MSX-DOS 2's mapper support (EXTBIO
; #FFCA, D = 4, E = 2: the jump table): ALL_SEG takes every free user segment
; of the primary mapper at the probe (MSX-DOS 2 frees them when the program
; ends), 4 a 64K "bank" in the order given (a bank's 4 needn't be next to each
; other: its segments are looked up, msx_segs). The window is page 1, changed
; with PUT_P1 so that MSX-DOS 2 knows what is in it (a BDOS call reading into
; the window reads into that segment). Main RAM's own page 1 (the setting
; #7FC0) is the segment the program started with (GET_P1).
;
; The RAM setting (BC) is shaped as the CPC's gate-array one, as on the Next,
; so that the CPC's setting arithmetic (a bank's "C2" setting = its page 0's
; and #F8 or 2; its page n in the window = and #F8 or 4 + n) works unchanged:
; B = MSX_SETB (1 - never 0, never #7F), C = the bank's ordinal * 8 + 4 + its
; page (0-3), or + 2 for the whole bank.
; ============================================================

;## ntc_msx_bank ntc_mem @far
	IFDEF NTC_MSXDOS
MSX_SETB	equ 1					; B of an MSX RAM setting (see the top)
MSX_ALL		equ 0					; the jump table: ALL_SEG
MSX_FRE		equ 3					; FRE_SEG
MSX_PUT1	equ 30					; PUT_P1
MSX_GET0	equ 27					; GET_P0 (then GET_P1 30 + 3 ...: every 6)
	IF MEM_BANKS > 31
MSX_MAXSEG	equ 31 * 4				; segments taken at most: 31 banks (a setting's C = ordinal * 8 + ...: 0-31)
	ELSE
MSX_MAXSEG	equ MEM_BANKS * 4
	ENDIF

msx_mtab:		dw 0					; MSX-DOS 2's mapper support jump table (0: none)
msx_tpa:		db 0, 0, 0, 0			; the program's own segments, pages 0-3 (GET_Pn)
msx_nseg:		db 0					; segments in msx_segs
msx_segs:		ds MEM_BANKS * 4 + 4	; the segments, 4 a bank

; msx_mc - call the mapper support routine at offset E (A, B its arguments), on
; the real stack. Keeps DE; the routine's A, B, flags back
msx_mc:
			push de
			ld hl, (msx_mtab)
			ld d, 0
			add hl, de
			pop de
			jp (hl)

; msx_mem_probe - the mapper support's table (no MSX-DOS 2 / Nextor: none, no
; pages), the program's own segments, then every free user segment of the
; primary mapper, 4 a bank (up to MEM_BANKS); a part bank's are given back.
; Sets mem_banks and mem_found. Called from mem_probe on the real stack
msx_mem_probe:
			ld a, (#FB20)			; HOKVLD: bit 0 = EXTBIO is there
			and 1
			ret z
			xor a
			ld de, #0402			; mapper support: the jump table
			call #FFCA				; EXTBIO: HL = the table, A = segments (0: no mapper support)
			di
			or a
			ret z
			ld a, h
			or l
			ret z
			ld (msx_mtab), hl
			ld e, MSX_GET0			; GET_P0 .. GET_P3: the program's own
			ld hl, msx_tpa
			ld b, 4
msx_pr_own:
			push bc
			push de
			push hl
			call msx_mc
			di
			pop hl
			pop de
			pop bc
			ld (hl), a
			inc hl
			ld a, e
			add a, 6
			ld e, a
			djnz msx_pr_own
			ld hl, msx_segs
msx_pr_all:
			ld a, (msx_nseg)
			cp MSX_MAXSEG
			jr nc, msx_pr_done
			push hl
			xor a					; a user segment
			ld b, a					; of the primary mapper
			ld e, MSX_ALL
			call msx_mc
			di
			pop hl
			jr c, msx_pr_done		; (none left)
			ld (hl), a
			inc hl
			ld a, (msx_nseg)
			inc a
			ld (msx_nseg), a
			jr msx_pr_all
msx_pr_done:
			ld a, (msx_nseg)		; a part bank's segments back
			and 3
			jr z, msx_pr_banks
			ld b, a
msx_pr_fre:
			dec hl
			push bc
			push hl
			ld a, (hl)
			ld b, 0
			ld e, MSX_FRE
			call msx_mc
			di
			pop hl
			pop bc
			ld a, (msx_nseg)
			dec a
			ld (msx_nseg), a
			djnz msx_pr_fre
msx_pr_banks:
			ld a, (msx_nseg)
			srl a
			srl a					; 64K banks
			ld (mem_banks), a
			or a
			ret z
			ld hl, mem_found		; the banks found: 0, 1, 2 ...
			ld b, a
			ld e, 0
msx_pr_fl:
			ld (hl), e
			inc hl
			inc e
			djnz msx_pr_fl
			ret

; msx_mem_jbc - E = a 64K bank (0-63) -> BC = its page 0's RAM setting (B = MSX_SETB,
; C = E * 8 + 4: the four 16K parts step C, as the CPC's #C4 - #C7 do). Keeps DE, HL.
msx_mem_jbc:
			ld a, e
			add a, a
			add a, a
			add a, a
			add a, 4
			ld c, a
			ld b, MSX_SETB
			ret

; msx_mem_bank - BC = a RAM setting -> A = its segment: B = #7F (main RAM's own,
; #7FC0) = the program's own page 1; else C = ordinal * 8 + 4 + page ->
; msx_segs(ordinal * 4 + page) (the whole bank's "2" and 0-3: its page 0).
; Keeps BC, DE, HL.
msx_mem_bank:
			ld a, b
			cp #7F
			jr nz, msx_mb_pg
			ld a, (msx_tpa + 1)
			ret
msx_mb_pg:
			push hl
			push de
			ld a, c
			and 7
			sub 4
			jr nc, msx_mb_ok
			xor a					; 0-3: page 0
msx_mb_ok:
			ld e, a
			ld a, c
			and #F8
			srl a					; ordinal * 4
			add a, e
			ld e, a
			ld d, 0
			ld hl, msx_segs
			add hl, de
			ld a, (hl)
			pop de
			pop hl
			ret

; msx_win - BC = a RAM setting -> its segment into the window #4000-#7FFF (PUT_P1):
; what out (c), c does with a setting on the CPC - for a program's own asm (CyborgOS)
; that switches the window itself, outside the Memory class (ntc_rampt is not
; touched, as the CPC's out doesn't). Keeps every register, as the out does (AF too;
; interrupts as they were). On the real stack only (call: never from the thread)
msx_win:
			push af
			push bc
			push de
			push hl
			call msx_mem_bank
			ld e, MSX_PUT1
			call msx_mc
			pop hl
			pop de
			pop bc
			pop af
			ret

; msx_mem_se_out - BC = the RAM setting: its segment into the window (PUT_P1). Reached
; by jp from mem_se_out; exits through mem_se_end. On the real stack (mem_sel pushed there)
msx_mem_se_out:
			ld (ntc_rampt), bc
			call msx_mem_bank
			ld e, MSX_PUT1
			call msx_mc
			jp mem_se_end
	ENDIF

; ============================================================
; ntc_lib_dot.asm - ZX Spectrum Next dot command (zxndotl) banking
; (c) 2026 Cyborg Unicorn Pty Ltd - MIT License
; ------------------------------------------------------------
; The Large Model dot command's versions of the banking primitives the
; CPC-modelled Memory manager (ntc_mem, in ntc_lib_cpc.asm) switches
; platform on, as the Next's NEX ones are in ntc_lib_nxt.asm and the MSX's
; in ntc_lib_msx.asm:
;   dot_mem_probe   - 8K pages from NextZXOS's allocator, 8 a 64K bank
;   dot_mem_jbc     - 64K bank -> its page 0's RAM setting
;   dot_mem_se_out  - a RAM setting into the window #4000-#7FFF (slots 2, 3)
;   dot_mem_bank    - a RAM setting -> its first 8K page's index in dotl_pages
;   dot_win         - the window switch for a program's own asm, as out (c), c
; The whole section is IFDEF NTC_ZXNDOTL: nothing on any other platform.
;
; The pages come from IDE_BANK (through M_P3DOS, on BASIC's side: dotl_page in
; the platform's entry code, which keeps them in dotl_pages and gives every one
; back at the end). The first 6 are the platform's (the window's two, the
; program's four); the Memory class's follow, 8 a 64K bank (4 x 16K, a 16K bank
; = two 8K pages, one after the other in dotl_pages - any page numbers, the
; allocator's choice). The window is slots 2 and 3 (NextRegs #52, #53). Main
; RAM's own page 1 (the setting #7FC0) is the window's own two pages.
;
; The RAM setting (BC) is shaped as the CPC's gate-array one, so that the CPC's
; setting arithmetic (a bank's "C2" setting = its page 0's and #F8 or 2; its
; page n in the window = and #F8 or 4 + n) works unchanged: B = DOT_SETB (1 -
; never 0, never #7F), C = the bank's ordinal * 8 + 4 + its page (0-3), or + 2
; for the whole bank.
; ============================================================

;## ntc_dot_bank ntc_mem @far
	IFDEF NTC_ZXNDOTL
DOT_SETB	equ 1					; B of a dot command's RAM setting (see the top)
	IF MEM_BANKS > 16
DOT_MAXBK	equ 16					; banks at most: dotl_pages holds 16 (1MB)
	ELSE
DOT_MAXBK	equ MEM_BANKS
	ENDIF
; dot_mem_probe - up to DOT_MAXBK banks of 8 pages from the allocator; a part bank's
; pages stay allocated (given back at the end with the rest: the allocator has no
; order to free them in). Sets mem_banks and mem_found. Called from mem_probe on the
; real stack
dot_mem_probe:
			xor a
			ld (dot_nbk), a
dot_pr_bank:
			ld a, (dot_nbk)
			cp DOT_MAXBK
			jr nc, dot_pr_done
			ld b, 8
dot_pr_pg:
			push bc
			call dotl_page			; one more into dotl_pages
			pop bc
			jr nc, dot_pr_done		; none left: this bank is not whole
			djnz dot_pr_pg
			ld a, (dot_nbk)
			inc a
			ld (dot_nbk), a
			jr dot_pr_bank
dot_pr_done:
			ld a, (dot_nbk)
			ld (mem_banks), a
			or a
			ret z
			ld hl, mem_found		; the banks found: 0, 1, 2 ...
			ld b, a
			ld e, 0
dot_pr_fl:
			ld (hl), e
			inc hl
			inc e
			djnz dot_pr_fl
			ret
dot_nbk:		db 0					; banks got

; dot_mem_jbc - E = a 64K bank (0-63) -> BC = its page 0's RAM setting (B = DOT_SETB,
; C = E * 8 + 4: the four 16K parts step C, as the CPC's #C4 - #C7 do). Keeps DE, HL.
dot_mem_jbc:
			ld a, e
			add a, a
			add a, a
			add a, a
			add a, 4
			ld c, a
			ld b, DOT_SETB
			ret

; dot_mem_bank - BC = a RAM setting -> HL = its two pages' place in dotl_pages: B = #7F
; (main RAM's own, #7FC0) = the window's own (dotl_pages + 0); else C = ordinal * 8 +
; 4 + page -> dotl_pages + 6 + (ordinal * 4 + page) * 2 (the whole bank's "2" and 0-3:
; its page 0). Keeps BC, DE.
dot_mem_bank:
			ld hl, dotl_pages
			ld a, b
			cp #7F
			ret z
			push de
			ld a, c
			and 7
			sub 4
			jr nc, dot_mb_ok
			xor a					; 0-3: page 0
dot_mb_ok:
			ld e, a
			ld a, c
			and #F8
			srl a					; ordinal * 4
			add a, e
			add a, a				; two pages a 16K bank
			add a, 6				; after the platform's 6
			ld e, a
			ld d, 0
			add hl, de
			pop de
			ret

; dot_mem_se_out - (mem_se_out's branch) BC = a RAM setting: its two pages into slots
; 2, 3 -> mem_se_end (which pops BC, DE, HL)
dot_mem_se_out:
			call dot_win
			jp mem_se_end

; dot_win - BC = a RAM setting -> its two pages into the window #4000-#7FFF (NextRegs
; #52, #53): what out (c), c does with a setting on the CPC - for a program's own asm
; that switches the window itself, outside the Memory class. Keeps every register, as
; the out does (AF too). On the real stack only (call: never from the thread)
dot_win:
			push af
			push bc
			push de
			push hl
			call dot_mem_bank		; HL -> the two pages
			ld d, (hl)
			inc hl
			ld e, (hl)
			ld bc, #243B
			ld a, #52
			out (c), a
			inc b
			out (c), d				; slot 2
			dec b
			ld a, #53
			out (c), a
			inc b
			out (c), e				; slot 3
			pop hl
			pop de
			pop bc
			pop af
			ret
	ENDIF

;## ntc_plat_fw ntc_plat_data ntc_data @shared
; ------------------------------------------------------------
; ntc_fwcall - IY = firmware address; A, BC, DE, HL go in and come
; back as the firmware leaves them (A also in ntc_fwa, carry kept).
; IX is kept. Interrupts are on during the call.
; ------------------------------------------------------------
ntc_fwcall:
			ld (ntc_hostix), ix
			ld (ntc_ip), sp
			ld sp, (ntc_csp)
			ei
			call ntc_fwjp
			di
			ld sp, (ntc_ip)
			ld (ntc_fwa), a
			ld ix, (ntc_hostix)
			jp (ix)
ntc_fwjp:
			jp (iy)

;## ntc_plat_screen ntc_plat_fw ntc_plat_data ntc_data
; ntc_plat_putc - A = character: TXT OUTPUT. The firmware wraps by itself after
; the last column, so only the column is counted here; a new line straight after
; that wrap is left out (it would leave an empty line)
ntc_plat_putc:
			ld iy, #BB5A			; TXT OUTPUT
			ld (ntc_pclink), ix
			ld ix, ntc_pc_back
			jp ntc_fwcall
ntc_pc_back:
			ld ix, (ntc_pclink)
			xor a
			ld (ntc_fwwrap), a
			ld a, (ntc_scols)
			ld b, a
			ld a, (ntc_curx)
			inc a
			ld (ntc_curx), a
			cp b
			jr nz, ntc_pc_done
			xor a				; the firmware wrapped to the next line
			ld (ntc_curx), a
			inc a
			ld (ntc_fwwrap), a
ntc_pc_done:
			jp (ix)

; ntc_plat_newline - CR LF (the firmware scrolls); nothing straight after a wrap
ntc_plat_newline:
			ld a, (ntc_fwwrap)
			or a
			jr z, ntc_nl_go
			xor a
			ld (ntc_fwwrap), a
			jp (ix)
ntc_nl_go:
			ld (ntc_pclink), ix
			ld a, 13
			ld iy, #BB5A
			ld ix, ntc_nl_lf
			jp ntc_fwcall
ntc_nl_lf:
			ld a, 10
			ld iy, #BB5A
			ld ix, ntc_nl_done
			jp ntc_fwcall
ntc_nl_done:
			xor a
			ld (ntc_curx), a
			ld a, (ntc_cury)
			inc a
			cp 25
			jr c, ntc_nl_row
			ld a, 24
ntc_nl_row:
			ld (ntc_cury), a
			ld ix, (ntc_pclink)
			jp (ix)

ntc_pclink:		dw 0

;## ntc_plat_mode @unit ntc_plat_screen ntc_plat_fw ntc_plat_data ntc_data
; ntc_plat_mode - A = mode 0-2 (3 = 2): SCR SET MODE (clears)
ntc_plat_mode:
			cp 3
			jr c, ntc_md_ok
			ld a, 2
ntc_md_ok:
			ld b, 20
			or a
			jr z, ntc_md_set
			ld b, 40
			cp 1
			jr z, ntc_md_set
			ld b, 80
ntc_md_set:
			ld (ntc_smode), a
			ld c, a
			ld a, b
			ld (ntc_scols), a
			xor a
			ld (ntc_fwwrap), a
			ld (ntc_curx), a
			ld (ntc_cury), a
			ld a, c
			ld iy, #BC0E			; SCR SET MODE
			jp ntc_fwcall

;## ntc_plat_key ntc_plat_fw ntc_data
; ntc_plat_scankey - A = key from the firmware's buffer, or 0
ntc_plat_scankey:
			ld (ntc_kslink), ix
			ld iy, #BB09			; KM READ CHAR
			ld ix, ntc_ks_back
			jp ntc_fwcall
ntc_ks_back:
			ld ix, (ntc_kslink)
			jr c, ntc_ks_got
			xor a
			jp (ix)
ntc_ks_got:
			ld a, (ntc_fwa)
			jp (ix)

; ntc_plat_getkey - wait for a key: KM WAIT CHAR
ntc_plat_getkey:
			ld iy, #BB06			; KM WAIT CHAR
			jp ntc_fwcall
ntc_kslink:		dw 0

;## ntc_plat_frame ntc_plat_fw
; ntc_plat_frame - MC WAIT FLYBACK
ntc_plat_frame:
			ld iy, #BD19
			jp ntc_fwcall

;## ntc_plat_ticks ntc_plat_fw
; ntc_plat_ticks - HL = the firmware's 1/300 s clock (KL TIME PLEASE, low word)
ntc_plat_ticks:
			ld iy, #BD0D
			jp ntc_fwcall

;## ntc_plat_exit ntc_plat_data ntc_plat_fw
ntc_plat_exit:
			ld bc, #7FC0		; RAM setting back to plain (a Memory page may be in #4000)
			out (c), c
			ld a, (ntc_irqset)	; the fast ticker out of the firmware's list
			or a
			jr z, ntc_ex_done
			xor a
			ld (ntc_irqset), a
			ld (ntc_irqix), ix
			ld hl, (ntc_fwblk)
			ld iy, #BCE6		; KL DEL FAST TICKER
			ld ix, ntc_ex_back
			jp ntc_fwcall
ntc_ex_back:
			ld ix, (ntc_irqix)
ntc_ex_done:
			jp (ix)

;## ntc_plat_irq ntc_plat_data ntc_plat_fw ntc_data @shared
; ------------------------------------------------------------
; ntc_plat_irqon - normal mode's interrupt work under the firmware: the
; firmware keeps its own interrupt handler (keys, sound, AMSDOS), and a fast
; ticker event (KL NEW FAST TICKER, 300 a second) calls ntc_fwevt, which
; marks an Interrupt hook / interrupt classes as due - they run at the next
; safe point, as on cpc. The event block must be in the central 32K (the
; firmware reads it with the lower ROM on): #A5F0, just under the firmware's
; RAM, so the top of free RAM becomes #A5F0.
; The class is asynchronous, NOT express: the firmware (6128 ROM, KL EVENT
; at #01E2) calls an express event straight from the interrupt with the lower
; ROM on and never looks at the far address, so a routine below #4000 (this
; program starts at #0040) would run ROM code there. A plain asynchronous
; event is run at the end of the interrupt through KL FAR ICALL, which uses
; the far address: ROM select #FF = both ROMs off.
; ------------------------------------------------------------
ntc_plat_irqon:
			ld (ntc_irqix), ix
			ld hl, (ntc_fwblk)
			ld (ntc_fwtop), hl
			ld b, #80				; asynchronous, far address (not express: see above)
			ld c, #FF				; ROM select: upper and lower ROM off
			ld de, ntc_fwevt
			ld iy, #BCE0			; KL NEW FAST TICKER
			ld ix, ntc_iq_on
			jp ntc_fwcall
ntc_iq_on:
			ld a, 1
			ld (ntc_irqset), a
			ld ix, (ntc_irqix)
			jp (ix)
; the event routine: at the end of an interrupt (interrupts may be on; the
; firmware never runs it twice at once); AF, BC, DE, HL free
ntc_fwevt:
			ld a, (ntc_hookon)		; an Interrupt hook: run it at the next safe point
			or a
			jr z, ntc_fe_nohook
			ld (ntc_hookpend), a
ntc_fe_nohook:
			ld hl, (ntc_irqv)		; interrupt classes: count them
			ld a, h
			or l
			ret z
			jp (hl)
			ASSERT ntc_free <= NTC_FWBLK, "Interrupt / interrupt classes on cpcfw: the program and its arrays must end below #A5F0 (the firmware event block)"

; ============================================================
; File system (FileSystem class) - Load / Save through the firmware's
; cassette calls (CAS IN / CAS OUT DIRECT). With AMSDOS present they
; go to the disc (the drive that is selected), else to tape, exactly
; as BASIC's LOAD / SAVE do - with the firmware's own messages
; ("Press PLAY then any key", disc errors and Retry / Cancel).
;
; RUN"NAME of a binary resets the firmware (MC BOOT PROGRAM), which
; drops the background ROMs - AMSDOS too - so the cassette calls go
; back to tape. Loaded from BASIC and CALLed (MEMORY &1FFF : LOAD"NAME"
; : CALL &2000, built at org #2000), AMSDOS keeps running. Option
; RomEnable starts the ROMs again in the start code. The first file
; call checks: CAS IN OPEN (#BC77) a far call (RST 3, #DF) = AMSDOS has
; the cassette calls. AMSDOS's RAM is about #A700-#ABFF: the program
; must end below #A600 (checked when assembling). Devices: AMSDOS's own
; commands |TAPE, |DISC, |A, |B (KL FIND COMMAND, then KL FAR PCALL).
; ============================================================
; The methods are keywords: arguments into fs_a1 .. fs_a3, the
; result's address into fs_res, then fs_go with HL = the routine.
; fs_go runs it on the real stack with interrupts on and stores its
; HL result; a routine that fails jumps to fs_err with HL = status.

;## ntc_plat_memtop ntc_plat_data
; ntc_plat_memtop - HL = the first byte the Memory class's Small heap must not
; use: #A600 (the firmware's and AMSDOS's RAM is above), #A5F0 when the fast
; ticker's event block is there (Interrupt, interrupt classes). Called on the
; real stack (call / ret).
ntc_plat_memtop:
			ld hl, (ntc_fwtop)
			ret

;## ntc_plat_rmr ntc_plat_data
; ntc_plat_rmr - A = the gate array's ROM / mode byte now: the firmware keeps
; it in C' (B' = #7F), so Memory's CallBank can turn both ROMs off and put
; them back. Keeps BC, DE, HL.
ntc_plat_rmr:
			exx
			ld a, c
			exx
			ret


; ============================================================
; sub usedriver (normal mode)
; ============================================================

p_hyp_usedriver:

			; Hyp.cls 64: dxb = b
			dw kw_vtov, var_hyp_usedriver_b, var_hyp_dxb

			; Hyp.cls 65: #asm
			dw asm_1_65_n
			dw p_hyp_usedriver_r

			; @endsafe

			; @safe

; ============================================================
; function claimpage (normal mode)
; ============================================================

p_hyp_claimpage:

			; Hyp.cls 75: #asm
			dw asm_1_75_n
			dw p_hyp_claimpage_r

			; @endsafe

			; @safe

			; @endsafe

			; @safe

			; @endsafe

			; @safe

			; @endsafe

			; @safe

; ============================================================
; sub con (normal mode)
; ============================================================

p_hyp_con:

			; Hyp.cls 292: #asm
			dw asm_1_292_n
			dw p_hyp_con_r

			; @endsafe

			; @safe

; ============================================================
; sub say (normal mode)
; ============================================================

p_hyp_say:

			; Hyp.cls 1422: #asm
			dw asm_1_1422_n
			dw p_hyp_say_r

			; @endsafe

			; @safe

; ============================================================
; function scr (normal mode)
; ============================================================

p_hyp_scr:

			; Hyp.cls 1514: #asm
			dw asm_1_1514_n
			dw p_hyp_scr_r

			; @endsafe

			; @safe

; ============================================================
; sub inks (normal mode)
; ============================================================

p_hyp_inks:

			; Hyp.cls 1618: #asm
			dw asm_1_1618_n
			dw p_hyp_inks_r

			; @endsafe

			; @safe

; ============================================================
; sub keyrep (normal mode)
; ============================================================

p_hyp_keyrep:

			; Hyp.cls 1659: #asm
			dw asm_1_1659_n
			dw p_hyp_keyrep_r

			; @endsafe

			; @safe

; ============================================================
; sub show (normal mode)
; ============================================================

p_hyp_show:

			; Hyp.cls 1699: Con pg, 0, -1, 1
			dw p_hyp_con_c, var_hyp_show_pg, lit_0, lit_m1, lit_1
			dw p_hyp_show_r

			; @endsafe

			; @safe

; ============================================================
; sub reply (normal mode)
; ============================================================

p_hyp_reply:

			; Hyp.cls 1705: ra = a : rhl = hl
			dw kw_vtov, var_hyp_reply_a, var_hyp_ra
			dw kw_vtov, var_hyp_reply_hl, var_hyp_rhl
			dw p_hyp_reply_r

			; @endsafe

			; @safe

; ============================================================
; function fn (normal mode)
; ============================================================

p_hyp_fn:

			; Hyp.cls 1709: Fn = rfn And 255
			dw kw_andvl, var_hyp_rfn, 255, var_hyp_fn_fn
			dw p_hyp_fn_r

			; @endsafe

			; @safe

; ============================================================
; function arg (normal mode)
; ============================================================

p_hyp_arg:

			; Hyp.cls 1713: Arg = rde
			dw kw_vtov, var_hyp_rde, var_hyp_arg_arg
			dw p_hyp_arg_r

			; @endsafe

			; @safe

; ============================================================
; function count (normal mode)
; ============================================================

p_hyp_count:

			; Hyp.cls 1718: Count = rcnt
			dw kw_vtov, var_hyp_rcnt, var_hyp_count_count
			dw p_hyp_count_r

			; @endsafe

			; @safe

; ============================================================
; function run (normal mode)
; ============================================================

p_hyp_run:

			; Hyp.cls 1723: #asm
			dw asm_1_1723_n
			dw p_hyp_run_r

			; @endsafe

			; @safe

			; @endsafe

			; @safe

; ============================================================
; sub vdu (normal mode)
; ============================================================

p_hyp_vdu:

			; Hyp.cls 2405: #asm
			dw asm_1_2405_n
			dw p_hyp_vdu_r

			; @endsafe

			; @safe

; ============================================================
; function filecall (normal mode)
; ============================================================

p_hyp_filecall:

			; Hyp.cls 2437: #asm
			dw asm_1_2437_n
			dw p_hyp_filecall_r

			; @endsafe

			; @safe

; ============================================================
; function fileowns (normal mode)
; ============================================================

p_hyp_fileowns:

			; Hyp.cls 4009: FileOwns = (fin = slot) Or (fout = slot)
ntc_rf31:
			dw kw_cpeqvv, var_hyp_fin, 0
			dw kw_ftov, tmp1
ntc_rf32:
			dw kw_cpeqvv, var_hyp_fout, 0
			dw kw_ftov, tmp2
			dw kw_orvv, tmp1, tmp2, var_hyp_fileowns_fileowns
			dw p_hyp_fileowns_r

			; @endsafe

			; @safe

; ============================================================
; sub fileshut (normal mode)
; ============================================================

p_hyp_fileshut:

			; Hyp.cls 4014: #asm
			dw asm_1_4014_n
			dw p_hyp_fileshut_r

			; @endsafe

			; @safe

			; @endsafe

			; @safe

; ============================================================
; sub svcvars (normal mode)
; ============================================================

p_hyp_svcvars:

			; Hyp.cls 4074: svst = vst : svsg = vsg : svns = vns : svfr = vfr : svdp = vdp
			dw kw_vtov, var_hyp_svcvars_vst, var_hyp_svst
			dw kw_vtov, var_hyp_svcvars_vsg, var_hyp_svsg
			dw kw_vtov, var_hyp_svcvars_vns, var_hyp_svns
			dw kw_vtov, var_hyp_svcvars_vfr, var_hyp_svfr
			dw kw_vtov, var_hyp_svcvars_vdp, var_hyp_svdp
			dw p_hyp_svcvars_r

			; @endsafe

			; @safe

; ============================================================
; sub bootdrive (normal mode)
; ============================================================

p_hyp_bootdrive:

			; Hyp.cls 4079: svbd = d : svdv = vdv                         ' (and the slots' drives, dv(): 20/7)
ntc_rf33:
			dw kw_vtov, 0, var_hyp_svbd
			dw kw_vtov, var_hyp_bootdrive_vdv, var_hyp_svdv
			dw p_hyp_bootdrive_r

			; @endsafe

			; @safe

; ============================================================
; function svc (normal mode)
; ============================================================

p_hyp_svc:

			; Hyp.cls 4086: #asm
			dw asm_1_4086_n
			dw p_hyp_svc_r

			; @endsafe

			; @safe

; ============================================================
; function drive (normal mode)
; ============================================================

p_hyp_drive:

			; Hyp.cls 6062: #asm
			dw asm_1_6062_n
			dw p_hyp_drive_r

			; @endsafe

			; @safe

fn_hyp_usepage:		; sub usepage (asm keyword), Hyp.cls line 55
            ld hl, (ntc_rampt)		; Hyp.cls 56
            ld (var_hyp_hps), hl		; Hyp.cls 57
			ret			; end of #asm

asm_1_65_n:		; #asm, Hyp.cls line 65 (normal)
            ld hl, (ntc_rampt)		; Hyp.cls 66
            ld (var_hyp_drs), hl		; Hyp.cls 67
			ret			; end of #asm

asm_1_75_n:		; #asm, Hyp.cls line 75 (normal)
            ld hl, (var_hyp_claimpage_page)		; Hyp.cls 76
            ld a, h		; Hyp.cls 77
            or l		; Hyp.cls 78
            jr z, asm_1_75_n_cp_no		; Hyp.cls 79
            ld de, (mem_count)		; Hyp.cls 80
            ex de, hl		; Hyp.cls 81
            or a		; Hyp.cls 82
            sbc hl, de              ; page - count: carry means page > count [83]
            jr c, asm_1_75_n_cp_no		; Hyp.cls 84
            ld hl, (var_hyp_claimpage_page)         ; the RAT byte: (mem_ttype) + page - 1 [85]
            ld de, (mem_ttype)		; Hyp.cls 86
            add hl, de		; Hyp.cls 87
            dec hl		; Hyp.cls 88
            ld a, (hl)		; Hyp.cls 89
            cp "-"                  ; free? [90]
            jr nz, asm_1_75_n_cp_no		; Hyp.cls 91
            ld (hl), "U"            ; TypeUser [92]
            ld hl, (var_hyp_claimpage_page)		; Hyp.cls 93
            jr asm_1_75_n_cp_done		; Hyp.cls 94
asm_1_75_n_cp_no:		; Hyp.cls 95
            ld hl, 0		; Hyp.cls 96
asm_1_75_n_cp_done:		; Hyp.cls 97
            ld (var_hyp_claimpage_claimpage), hl		; Hyp.cls 98
			ret			; end of #asm

fn_hyp_setting:		; function setting (asm keyword), Hyp.cls line 103
            ld de, (ntc_rampt)		; Hyp.cls 104
            ld a, e		; Hyp.cls 105
            and #F8		; Hyp.cls 106
            or 2		; Hyp.cls 107
            ld e, a		; Hyp.cls 108
            pop hl		; Hyp.cls 109
            ld (hl), e		; Hyp.cls 110
            inc hl		; Hyp.cls 111
            ld (hl), d		; Hyp.cls 112
			ret			; end of #asm

fn_hyp_farptr:		; function farptr (asm keyword), Hyp.cls line 119
            pop hl		; Hyp.cls 120
            ld c, (hl)		; Hyp.cls 121
            inc hl		; Hyp.cls 122
            ld b, (hl)              ; BC = page [123]
            pop hl		; Hyp.cls 124
            ld e, (hl)		; Hyp.cls 125
            inc hl		; Hyp.cls 126
            ld a, (hl)		; Hyp.cls 127
            and #3F		; Hyp.cls 128
            or #40		; Hyp.cls 129
            ld d, a                 ; DE = #4000 + the address's low 14 bits [130]
            pop hl		; Hyp.cls 131
            ld (hl), e		; Hyp.cls 132
            inc hl		; Hyp.cls 133
            ld (hl), d		; Hyp.cls 134
            inc hl		; Hyp.cls 135
            ld (hl), c		; Hyp.cls 136
            inc hl		; Hyp.cls 137
            ld (hl), b		; Hyp.cls 138
			ret			; end of #asm

fn_hyp_fontinit:		; sub fontinit (asm keyword), Hyp.cls line 172
            ld (var_hyp_hsp), sp		; Hyp.cls 173
            ld sp, (ntc_csp)		; Hyp.cls 174
            ld bc, (var_hyp_hps)		; Hyp.cls 175
            out (c), c		; Hyp.cls 176
            ld de, 32               ; D = 0: a table, E = its first character [177]
            ld hl, #4000 + 4096		; Hyp.cls 178
            call #BBAB              ; TXT SET M TABLE (the matrices from 32 on, copied there) [179]
            di		; Hyp.cls 180
            ld de, #FF00            ; D <> 0: no table of its own any more [181]
            call #BBAB		; Hyp.cls 182
            di		; Hyp.cls 183
            ld hl, #4000 + 4096  ; and main RAM's copy (hft): Say draws TOP from it - the [184]
            ld de, arr_hyp_hft            ; screen is at #4000, so no page can be in the window then [185]
            ld bc, 768              ; (32-127 only: the table the firmware filled goes on to 255) [186]
            ldir		; Hyp.cls 187
            ld bc, (ntc_rampt)		; Hyp.cls 188
            out (c), c		; Hyp.cls 189
            ld sp, (var_hyp_hsp)		; Hyp.cls 190
			ret			; end of #asm

asm_1_292_n:		; #asm, Hyp.cls line 292 (normal)
; CN_SB 1: the scrollback (Shift + Up / Down: 48 rows a slot, kept in a 16K page Main gives - #If
; SCROLLBACK in Main.bas, set the two together). Off for now: 526 bytes of main RAM (2026-10-16)
asm_1_292_n_CN_SB:      equ 0		; Hyp.cls 295
            ld (var_hyp_hsp), sp		; Hyp.cls 296
            ld sp, (ntc_csp)		; Hyp.cls 297
            ld bc, (var_hyp_con_pg)		; Hyp.cls 298
            out (c), c              ; the slot's page 3 at #4000: OBUF #7600, state #7682, page #7700 [299]
            IF asm_1_292_n_CN_SB		; Hyp.cls 300
            ld (asm_1_292_n_cn_pg), bc		; Hyp.cls 301
            ENDIF		; Hyp.cls 302
            xor a		; Hyp.cls 303
            ld (asm_1_292_n_cn_pv), a		; Hyp.cls 304
            ld a, (var_hyp_con_front)		; Hyp.cls 305
            ld (asm_1_292_n_cn_front), a		; Hyp.cls 306
            ld a, (#F687)           ; its columns and rows (MODE) [307]
            ld (asm_1_292_n_cn_c), a		; Hyp.cls 308
            ld a, (#F688)		; Hyp.cls 309
            ld (asm_1_292_n_cn_r), a		; Hyp.cls 310
            ld a, (var_hyp_ccu)           ; the cursor off first, whatever comes (it was on: cn_was) [311]
            ld (asm_1_292_n_cn_was), a		; Hyp.cls 312
            or a		; Hyp.cls 313
            call nz, asm_1_292_n_cn_cuxor		; Hyp.cls 314
            ld hl, (var_hyp_con_n)		; Hyp.cls 315
            bit 7, h		; Hyp.cls 316
            jp nz, asm_1_292_n_cn_neg		; Hyp.cls 317
            ld (asm_1_292_n_cn_left), hl		; Hyp.cls 318
            IF asm_1_292_n_CN_SB		; Hyp.cls 319
            ld a, (asm_1_292_n_cn_front)        ; in front and looking back (scrollback): the page again first [320]
            or a		; Hyp.cls 321
            jr z, asm_1_292_n_cn_live		; Hyp.cls 322
            ld a, (#FF26)		; Hyp.cls 323
            or a		; Hyp.cls 324
            jr z, asm_1_292_n_cn_live		; Hyp.cls 325
            xor a		; Hyp.cls 326
            ld (#FF26), a		; Hyp.cls 327
            call asm_1_292_n_cn_cls		; Hyp.cls 328
            call asm_1_292_n_cn_strip		; Hyp.cls 329
            call asm_1_292_n_cn_draw		; Hyp.cls 330
            ld hl, (asm_1_292_n_cn_left)		; Hyp.cls 331
asm_1_292_n_cn_live:		; Hyp.cls 332
            ENDIF		; Hyp.cls 333
            ld hl, (var_hyp_con_src)		; Hyp.cls 334
            ld a, h		; Hyp.cls 335
            or l		; Hyp.cls 336
            jr nz, asm_1_292_n_cn_src		; Hyp.cls 337
            ld hl, #F600            ; src 0: the characters the program collected (OBUF) [338]
asm_1_292_n_cn_src:		; Hyp.cls 339
            ld (asm_1_292_n_cn_ptr), hl		; Hyp.cls 340
asm_1_292_n_cn_lp:		; Hyp.cls 341
            ld hl, (asm_1_292_n_cn_left)		; Hyp.cls 342
            ld a, h		; Hyp.cls 343
            or l		; Hyp.cls 344
            jr z, asm_1_292_n_cn_done		; Hyp.cls 345
            dec hl		; Hyp.cls 346
            ld (asm_1_292_n_cn_left), hl		; Hyp.cls 347
            ld hl, (asm_1_292_n_cn_ptr)		; Hyp.cls 348
            ld a, (hl)		; Hyp.cls 349
            inc hl		; Hyp.cls 350
            ld (asm_1_292_n_cn_ptr), hl		; Hyp.cls 351
            call asm_1_292_n_cn_char		; Hyp.cls 352
            jr asm_1_292_n_cn_lp		; Hyp.cls 353
asm_1_292_n_cn_done:		; Hyp.cls 354
            ld bc, (ntc_rampt)      ; the window's page back [355]
            out (c), c		; Hyp.cls 356
            ld sp, (var_hyp_hsp)		; Hyp.cls 357
            jp asm_1_292_n_cn_end		; Hyp.cls 358

; n < 0: -1 the whole page to the screen (it was cleared: Show), not looking back any more; -2
; the scrollback (src: the key - #F4 Shift + Up a screen back, #F5 Shift + Down one on), drawn
asm_1_292_n_cn_neg:		; Hyp.cls 362
            ld a, l		; Hyp.cls 363
            cp #FD                  ; -3: the cursor flashes - on (it was off), an underline XORed [364]
            jr nz, asm_1_292_n_cn_neg1          ; where the next character goes; off (it was on: done above) [365]
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 366
            or a		; Hyp.cls 367
            jr z, asm_1_292_n_cn_done		; Hyp.cls 368
            ld a, (var_hyp_nta)           ; the network blink: advance it (0.5s) while there's traffic [369]
            or a		; Hyp.cls 370
            jr z, asm_1_292_n_cn_nt1		; Hyp.cls 371
            dec a		; Hyp.cls 372
            ld (var_hyp_nta), a		; Hyp.cls 373
            ld a, (var_hyp_ntb)		; Hyp.cls 374
            xor 1		; Hyp.cls 375
            ld (var_hyp_ntb), a		; Hyp.cls 376
asm_1_292_n_cn_nt1:		; Hyp.cls 377
            call asm_1_292_n_cn_net		; Hyp.cls 378
            ld a, (asm_1_292_n_cn_was)		; Hyp.cls 379
            or a		; Hyp.cls 380
            jr nz, asm_1_292_n_cn_done		; Hyp.cls 381
            ld a, (#F682)		; Hyp.cls 382
            ld d, a		; Hyp.cls 383
            ld a, (#F683)		; Hyp.cls 384
            ld e, a		; Hyp.cls 385
            call asm_1_292_n_cn_scr		; Hyp.cls 386
            ld a, h		; Hyp.cls 387
            add a, #38              ; (its cell's last pixel line) [388]
            ld h, a		; Hyp.cls 389
            ld (asm_1_292_n_cn_ca), hl		; Hyp.cls 390
            call asm_1_292_n_cn_cuxor		; Hyp.cls 391
            jr asm_1_292_n_cn_done		; Hyp.cls 392
asm_1_292_n_cn_neg1:		; Hyp.cls 393
            IF asm_1_292_n_CN_SB		; Hyp.cls 394
            inc hl		; Hyp.cls 395
            ld a, h		; Hyp.cls 396
            or l		; Hyp.cls 397
            jr nz, asm_1_292_n_cn_view		; Hyp.cls 398
            ld (#FF26), a		; Hyp.cls 399
            ENDIF		; Hyp.cls 400
asm_1_292_n_cn_show:		; Hyp.cls 401
            call asm_1_292_n_cn_strip		; Hyp.cls 402
            call asm_1_292_n_cn_draw		; Hyp.cls 403
            jr asm_1_292_n_cn_done		; Hyp.cls 404
            IF asm_1_292_n_CN_SB		; Hyp.cls 405
asm_1_292_n_cn_view:		; Hyp.cls 406
            ld a, (#FF21)           ; (no history page: nothing) [407]
            or a		; Hyp.cls 408
            jr z, asm_1_292_n_cn_done		; Hyp.cls 409
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 410
            dec a		; Hyp.cls 411
            ld b, a                 ; a screen: its rows - 1 [412]
            ld a, (var_hyp_con_src)		; Hyp.cls 413
            cp #F4		; Hyp.cls 414
            ld a, (#FF26)		; Hyp.cls 415
            jr nz, asm_1_292_n_cn_vw_dn		; Hyp.cls 416
            add a, b		; Hyp.cls 417
            ld hl, #FF25		; Hyp.cls 418
            cp (hl)		; Hyp.cls 419
            jr c, asm_1_292_n_cn_vw_set		; Hyp.cls 420
            ld a, (hl)              ; (not past the oldest row kept) [421]
            jr asm_1_292_n_cn_vw_set		; Hyp.cls 422
asm_1_292_n_cn_vw_dn:		; Hyp.cls 423
            sub b		; Hyp.cls 424
            jr nc, asm_1_292_n_cn_vw_set		; Hyp.cls 425
            xor a		; Hyp.cls 426
asm_1_292_n_cn_vw_set:		; Hyp.cls 427
            ld hl, #FF26		; Hyp.cls 428
            cp (hl)		; Hyp.cls 429
            jr z, asm_1_292_n_cn_done		; Hyp.cls 430
            ld (hl), a		; Hyp.cls 431
            call asm_1_292_n_cn_cls		; Hyp.cls 432
            jr asm_1_292_n_cn_show		; Hyp.cls 433

            ENDIF		; Hyp.cls 435

; the screen's rows: the page's - or, looking back (#FF26 rows), the history's first, then the
; page's. Row e shows line count + e - back of history + page (count the rows kept, #FF25)
asm_1_292_n_cn_draw:		; Hyp.cls 439
            ld e, 0		; Hyp.cls 440
            IF asm_1_292_n_CN_SB		; Hyp.cls 441
asm_1_292_n_cn_dr_row:		; Hyp.cls 442
            push de		; Hyp.cls 443
            ld a, (#FF25)		; Hyp.cls 444
            add a, e		; Hyp.cls 445
            ld hl, #FF26		; Hyp.cls 446
            sub (hl)                ; the line: count + e - back [447]
            ld hl, #FF25		; Hyp.cls 448
            sub (hl)		; Hyp.cls 449
            jr c, asm_1_292_n_cn_dr_h		; Hyp.cls 450
            call asm_1_292_n_cn_rowa            ; HL = row (line - count) of the page [451]
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 452
            jr asm_1_292_n_cn_dr_go		; Hyp.cls 453
asm_1_292_n_cn_dr_h:		; Hyp.cls 454
            add a, (hl)		; Hyp.cls 455
            call asm_1_292_n_cn_hget            ; HL = the history's row (copied in), 80 characters at most [456]
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 457
            cp asm_1_292_n_HW		; Hyp.cls 458
            jr c, asm_1_292_n_cn_dr_go		; Hyp.cls 459
            ld a, asm_1_292_n_HW		; Hyp.cls 460
asm_1_292_n_cn_dr_go:		; Hyp.cls 461
            ld b, a		; Hyp.cls 462
            pop de		; Hyp.cls 463
            push de		; Hyp.cls 464
            ld d, 0		; Hyp.cls 465
asm_1_292_n_cn_dr_col:		; Hyp.cls 466
            ld a, (hl)		; Hyp.cls 467
            inc hl		; Hyp.cls 468
            cp 33		; Hyp.cls 469
            jr c, asm_1_292_n_cn_dr_sk		; Hyp.cls 470
            push hl		; Hyp.cls 471
            push de		; Hyp.cls 472
            push bc		; Hyp.cls 473
            call asm_1_292_n_cn_glyph		; Hyp.cls 474
            pop bc		; Hyp.cls 475
            pop de		; Hyp.cls 476
            pop hl		; Hyp.cls 477
asm_1_292_n_cn_dr_sk:		; Hyp.cls 478
            inc d		; Hyp.cls 479
            djnz asm_1_292_n_cn_dr_col		; Hyp.cls 480
            pop de		; Hyp.cls 481
            inc e		; Hyp.cls 482
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 483
            dec a		; Hyp.cls 484
            cp e		; Hyp.cls 485
            jr nc, asm_1_292_n_cn_dr_row		; Hyp.cls 486
            ret		; Hyp.cls 487
            ELSE		; Hyp.cls 488
asm_1_292_n_cn_sh_row:                          ; (no scrollback: the page's rows as they are) [489]
            push de		; Hyp.cls 490
            ld a, e		; Hyp.cls 491
            call asm_1_292_n_cn_rowa            ; HL = row e of the page [492]
            pop de		; Hyp.cls 493
            ld d, 0		; Hyp.cls 494
asm_1_292_n_cn_sh_col:		; Hyp.cls 495
            ld a, (hl)		; Hyp.cls 496
            inc hl		; Hyp.cls 497
            cp 33		; Hyp.cls 498
            jr c, asm_1_292_n_cn_sh_skip		; Hyp.cls 499
            push hl		; Hyp.cls 500
            push de		; Hyp.cls 501
            call asm_1_292_n_cn_glyph		; Hyp.cls 502
            pop de		; Hyp.cls 503
            pop hl		; Hyp.cls 504
asm_1_292_n_cn_sh_skip:		; Hyp.cls 505
            inc d		; Hyp.cls 506
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 507
            dec a		; Hyp.cls 508
            cp d		; Hyp.cls 509
            jr nc, asm_1_292_n_cn_sh_col		; Hyp.cls 510
            inc e		; Hyp.cls 511
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 512
            dec a		; Hyp.cls 513
            cp e		; Hyp.cls 514
            jr nc, asm_1_292_n_cn_sh_row		; Hyp.cls 515
            ret		; Hyp.cls 516
            ENDIF		; Hyp.cls 517

            IF asm_1_292_n_CN_SB		; Hyp.cls 519
; the scrollback: each row that scrolls off the top of the page - its first HW characters - goes
; to the slot's history: HROWS rows (a ring) in a 16K page of its own that Main gave it (#FF20:
; its RAM setting, 0 none; #FF22 where in it; #FF24 the next row written, #FF25 how many, #FF26
; how far back the screen looks). Copied 8 bytes at a time through the stack - only the window
; changes, so no main RAM for a buffer
asm_1_292_n_HW:         equ 80		; Hyp.cls 525
asm_1_292_n_HROWS:      equ 48		; Hyp.cls 526
asm_1_292_n_cn_hput:                            ; HL = the row going (the page) [527]
            ld a, (#FF21)		; Hyp.cls 528
            or a		; Hyp.cls 529
            ret z		; Hyp.cls 530
            ld (asm_1_292_n_cn_hs), hl		; Hyp.cls 531
            ld hl, (asm_1_292_n_cn_pg)		; Hyp.cls 532
            ld (asm_1_292_n_cn_h1), hl		; Hyp.cls 533
            ld hl, (#FF20)		; Hyp.cls 534
            ld (asm_1_292_n_cn_h2), hl		; Hyp.cls 535
            ld a, (#FF24)		; Hyp.cls 536
            call asm_1_292_n_cn_haddr		; Hyp.cls 537
            ld (asm_1_292_n_cn_hd), hl		; Hyp.cls 538
            ld hl, #FF24            ; the next row on, one more kept [539]
            ld a, (hl)		; Hyp.cls 540
            inc a		; Hyp.cls 541
            cp asm_1_292_n_HROWS		; Hyp.cls 542
            jr c, asm_1_292_n_cn_hp_h		; Hyp.cls 543
            xor a		; Hyp.cls 544
asm_1_292_n_cn_hp_h:		; Hyp.cls 545
            ld (hl), a		; Hyp.cls 546
            inc hl		; Hyp.cls 547
            ld a, (hl)		; Hyp.cls 548
            cp asm_1_292_n_HROWS		; Hyp.cls 549
            jr nc, asm_1_292_n_cn_hcp		; Hyp.cls 550
            inc (hl)		; Hyp.cls 551
; cn_hcp: HW bytes from cn_hs in RAM setting cn_h1 to cn_hd in cn_h2, then the slot's page back
asm_1_292_n_cn_hcp:		; Hyp.cls 553
            ld a, asm_1_292_n_HW / 8		; Hyp.cls 554
asm_1_292_n_cn_hc_lp:		; Hyp.cls 555
            ld (asm_1_292_n_cn_hn), a		; Hyp.cls 556
            ld bc, (asm_1_292_n_cn_h1)		; Hyp.cls 557
            out (c), c		; Hyp.cls 558
            ld hl, (asm_1_292_n_cn_hs)		; Hyp.cls 559
            ld b, 4		; Hyp.cls 560
asm_1_292_n_cn_hc_in:		; Hyp.cls 561
            ld e, (hl)		; Hyp.cls 562
            inc hl		; Hyp.cls 563
            ld d, (hl)		; Hyp.cls 564
            inc hl		; Hyp.cls 565
            push de		; Hyp.cls 566
            djnz asm_1_292_n_cn_hc_in		; Hyp.cls 567
            ld (asm_1_292_n_cn_hs), hl		; Hyp.cls 568
            ld bc, (asm_1_292_n_cn_h2)		; Hyp.cls 569
            out (c), c		; Hyp.cls 570
            ld hl, (asm_1_292_n_cn_hd)		; Hyp.cls 571
            ld de, 8		; Hyp.cls 572
            add hl, de		; Hyp.cls 573
            ld (asm_1_292_n_cn_hd), hl		; Hyp.cls 574
            ld b, 4		; Hyp.cls 575
asm_1_292_n_cn_hc_out:		; Hyp.cls 576
            pop de		; Hyp.cls 577
            dec hl		; Hyp.cls 578
            ld (hl), d		; Hyp.cls 579
            dec hl		; Hyp.cls 580
            ld (hl), e		; Hyp.cls 581
            djnz asm_1_292_n_cn_hc_out		; Hyp.cls 582
            ld a, (asm_1_292_n_cn_hn)		; Hyp.cls 583
            dec a		; Hyp.cls 584
            jr nz, asm_1_292_n_cn_hc_lp		; Hyp.cls 585
            ld bc, (asm_1_292_n_cn_pg)		; Hyp.cls 586
            out (c), c		; Hyp.cls 587
            ret		; Hyp.cls 588
asm_1_292_n_cn_hget:                            ; A = a line of the history (0 the oldest kept): copied to [589]
            ld hl, #FF24            ; #FF30 in the slot's page (HL) [590]
            add a, (hl)		; Hyp.cls 591
            inc hl		; Hyp.cls 592
            sub (hl)		; Hyp.cls 593
            jr nc, asm_1_292_n_cn_hg_r		; Hyp.cls 594
            add a, asm_1_292_n_HROWS		; Hyp.cls 595
asm_1_292_n_cn_hg_r:		; Hyp.cls 596
            call asm_1_292_n_cn_haddr		; Hyp.cls 597
            ld (asm_1_292_n_cn_hs), hl		; Hyp.cls 598
            ld hl, (#FF20)		; Hyp.cls 599
            ld (asm_1_292_n_cn_h1), hl		; Hyp.cls 600
            ld hl, (asm_1_292_n_cn_pg)		; Hyp.cls 601
            ld (asm_1_292_n_cn_h2), hl		; Hyp.cls 602
            ld hl, #FF30		; Hyp.cls 603
            ld (asm_1_292_n_cn_hd), hl		; Hyp.cls 604
            call asm_1_292_n_cn_hcp		; Hyp.cls 605
            ld hl, #FF30		; Hyp.cls 606
            ret		; Hyp.cls 607
asm_1_292_n_cn_haddr:                           ; A = a history row: HL = its address in the history page [608]
            ld e, a		; Hyp.cls 609
            ld a, asm_1_292_n_HW		; Hyp.cls 610
            call asm_1_292_n_cn_mul		; Hyp.cls 611
            ld de, (#FF22)		; Hyp.cls 612
            add hl, de		; Hyp.cls 613
            ret		; Hyp.cls 614
; cn_cls: the screen cleared (written only: the Library: ROM build's keyword ROM may be over it)
asm_1_292_n_cn_cls:		; Hyp.cls 616
            ld hl, #4000		; Hyp.cls 617
            ld bc, #4000		; Hyp.cls 618
asm_1_292_n_cn_cl_lp:		; Hyp.cls 619
            ld (hl), 0		; Hyp.cls 620
            inc hl		; Hyp.cls 621
            dec bc		; Hyp.cls 622
            ld a, b		; Hyp.cls 623
            or c		; Hyp.cls 624
            jr nz, asm_1_292_n_cn_cl_lp		; Hyp.cls 625
            ret		; Hyp.cls 626
            ENDIF		; Hyp.cls 627

; cn_char: A = one character
asm_1_292_n_cn_char:		; Hyp.cls 630
            ld b, a		; Hyp.cls 631
            ld a, (#F685)           ; in an escape sequence? [632]
            or a		; Hyp.cls 633
            jr nz, asm_1_292_n_cn_esc0		; Hyp.cls 634
            ld a, b		; Hyp.cls 635
            cp 32		; Hyp.cls 636
            jp nc, asm_1_292_n_cn_print		; Hyp.cls 637
            ld hl, asm_1_292_n_cn_pv            ; a control code: the cursor may move (the pointers redone) [638]
            ld (hl), 0		; Hyp.cls 639
            cp 27		; Hyp.cls 640
            jr z, asm_1_292_n_cn_setesc		; Hyp.cls 641
            cp 13		; Hyp.cls 642
            jr z, asm_1_292_n_cn_cr		; Hyp.cls 643
            cp 10		; Hyp.cls 644
            jp z, asm_1_292_n_cn_nl		; Hyp.cls 645
            cp 9		; Hyp.cls 646
            jr z, asm_1_292_n_cn_tab		; Hyp.cls 647
            cp 8		; Hyp.cls 648
            ret nz                  ; other control codes: nothing [649]
            ld a, (#F682)           ; BS: back one (not past the start of the row) [650]
            or a		; Hyp.cls 651
            ret z		; Hyp.cls 652
            dec a		; Hyp.cls 653
            ld (#F682), a		; Hyp.cls 654
            ret		; Hyp.cls 655
asm_1_292_n_cn_tab:                             ; TAB: spaces to the next column of 8 [656]
            ld b, ' '		; Hyp.cls 657
            call asm_1_292_n_cn_print		; Hyp.cls 658
            ld a, (#F682)		; Hyp.cls 659
            and 7		; Hyp.cls 660
            jr nz, asm_1_292_n_cn_tab		; Hyp.cls 661
            ret		; Hyp.cls 662
asm_1_292_n_cn_setesc:		; Hyp.cls 663
            ld a, 1		; Hyp.cls 664
            ld (#F685), a		; Hyp.cls 665
            ret		; Hyp.cls 666
asm_1_292_n_cn_cr:		; Hyp.cls 667
            xor a		; Hyp.cls 668
            ld (#F682), a		; Hyp.cls 669
            ret		; Hyp.cls 670
asm_1_292_n_cn_esc0:		; Hyp.cls 671
            ld hl, asm_1_292_n_cn_pv		; Hyp.cls 672
            ld (hl), 0		; Hyp.cls 673
asm_1_292_n_cn_esc:		; Hyp.cls 674
            cp 1		; Hyp.cls 675
            jr nz, asm_1_292_n_cn_esc2		; Hyp.cls 676
            xor a                   ; ESC x [677]
            ld (#F685), a		; Hyp.cls 678
            ld a, b		; Hyp.cls 679
            cp 'E'		; Hyp.cls 680
            jp z, asm_1_292_n_cn_clear		; Hyp.cls 681
            cp 'H'		; Hyp.cls 682
            jr z, asm_1_292_n_cn_home		; Hyp.cls 683
            cp 'I'		; Hyp.cls 684
            jp z, asm_1_292_n_cn_rev		; Hyp.cls 685
            cp 'Y'		; Hyp.cls 686
            jr z, asm_1_292_n_cn_sety		; Hyp.cls 687
            cp 'A'		; Hyp.cls 688
            jr z, asm_1_292_n_cn_up		; Hyp.cls 689
            cp 'B'		; Hyp.cls 690
            jr z, asm_1_292_n_cn_down		; Hyp.cls 691
            cp 'C'		; Hyp.cls 692
            jr z, asm_1_292_n_cn_right		; Hyp.cls 693
            cp 'D'		; Hyp.cls 694
            jr z, asm_1_292_n_cn_lft		; Hyp.cls 695
            cp 'K'		; Hyp.cls 696
            jp z, asm_1_292_n_cn_eol		; Hyp.cls 697
            cp 'J'		; Hyp.cls 698
            jp z, asm_1_292_n_cn_eos		; Hyp.cls 699
            cp 'l'		; Hyp.cls 700
            jp z, asm_1_292_n_cn_eln		; Hyp.cls 701
            cp 'o'		; Hyp.cls 702
            jp z, asm_1_292_n_cn_sol		; Hyp.cls 703
            cp 'd'		; Hyp.cls 704
            jp z, asm_1_292_n_cn_sos		; Hyp.cls 705
            cp 'M'		; Hyp.cls 706
            jp z, asm_1_292_n_cn_dell		; Hyp.cls 707
            cp 'L'		; Hyp.cls 708
            jp z, asm_1_292_n_cn_insl		; Hyp.cls 709
            ret                     ; (the rest - e f j k p q ...: nothing) [710]
asm_1_292_n_cn_sety:		; Hyp.cls 711
            ld a, 2		; Hyp.cls 712
            ld (#F685), a		; Hyp.cls 713
            ret		; Hyp.cls 714
asm_1_292_n_cn_up:                              ; ESC A, B, C, D: up, down, right, left (not past the edge) [715]
            ld hl, #F683		; Hyp.cls 716
            jr asm_1_292_n_cn_dec		; Hyp.cls 717
asm_1_292_n_cn_lft:		; Hyp.cls 718
            ld hl, #F682		; Hyp.cls 719
asm_1_292_n_cn_dec:		; Hyp.cls 720
            ld a, (hl)		; Hyp.cls 721
            or a		; Hyp.cls 722
            ret z		; Hyp.cls 723
            dec (hl)		; Hyp.cls 724
            ret		; Hyp.cls 725
asm_1_292_n_cn_down:		; Hyp.cls 726
            ld de, #F683		; Hyp.cls 727
            ld hl, asm_1_292_n_cn_r		; Hyp.cls 728
            jr asm_1_292_n_cn_inc		; Hyp.cls 729
asm_1_292_n_cn_right:		; Hyp.cls 730
            ld de, #F682		; Hyp.cls 731
            ld hl, asm_1_292_n_cn_c		; Hyp.cls 732
asm_1_292_n_cn_inc:		; Hyp.cls 733
            ld a, (de)		; Hyp.cls 734
            inc a		; Hyp.cls 735
            cp (hl)		; Hyp.cls 736
            ret nc		; Hyp.cls 737
            ld (de), a		; Hyp.cls 738
            ret		; Hyp.cls 739
asm_1_292_n_cn_home:		; Hyp.cls 740
            xor a		; Hyp.cls 741
            ld (#F682), a		; Hyp.cls 742
            ld (#F683), a		; Hyp.cls 743
            ret		; Hyp.cls 744
asm_1_292_n_cn_esc2:		; Hyp.cls 745
            cp 2		; Hyp.cls 746
            jr nz, asm_1_292_n_cn_esc3		; Hyp.cls 747
            ld a, b                 ; ESC Y row [748]
            sub 32		; Hyp.cls 749
            ld (#F686), a		; Hyp.cls 750
            ld a, 3		; Hyp.cls 751
            ld (#F685), a		; Hyp.cls 752
            ret		; Hyp.cls 753
asm_1_292_n_cn_esc3:		; Hyp.cls 754
            xor a                   ; ESC Y row col [755]
            ld (#F685), a		; Hyp.cls 756
            ld a, b		; Hyp.cls 757
            sub 32		; Hyp.cls 758
            ld hl, asm_1_292_n_cn_c		; Hyp.cls 759
            cp (hl)		; Hyp.cls 760
            jr c, asm_1_292_n_cn_e3_col		; Hyp.cls 761
            xor a		; Hyp.cls 762
asm_1_292_n_cn_e3_col:		; Hyp.cls 763
            ld (#F682), a		; Hyp.cls 764
            ld a, (#F686)		; Hyp.cls 765
            ld hl, asm_1_292_n_cn_r		; Hyp.cls 766
            cp (hl)		; Hyp.cls 767
            jr c, asm_1_292_n_cn_e3_row		; Hyp.cls 768
            xor a		; Hyp.cls 769
asm_1_292_n_cn_e3_row:		; Hyp.cls 770
            ld (#F683), a		; Hyp.cls 771
            ret		; Hyp.cls 772

; a printable character (B): into the page, on the screen if in front, the column on. The page
; and screen pointers are worked out at the first character after the cursor moved (cn_pv 0),
; then just stepped on - a run of characters costs the 8 screen bytes each, not a sum each
asm_1_292_n_cn_print:		; Hyp.cls 777
            ld a, (asm_1_292_n_cn_pv)		; Hyp.cls 778
            or a		; Hyp.cls 779
            jr nz, asm_1_292_n_cn_pr_have		; Hyp.cls 780
            ld a, (#F683)		; Hyp.cls 781
            call asm_1_292_n_cn_rowa		; Hyp.cls 782
            ld a, (#F682)		; Hyp.cls 783
            ld e, a		; Hyp.cls 784
            ld d, 0		; Hyp.cls 785
            add hl, de		; Hyp.cls 786
            ld (asm_1_292_n_cn_pp), hl		; Hyp.cls 787
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 788
            or a		; Hyp.cls 789
            jr z, asm_1_292_n_cn_pr_set		; Hyp.cls 790
            ld a, (#F682)		; Hyp.cls 791
            ld d, a		; Hyp.cls 792
            ld a, (#F683)		; Hyp.cls 793
            ld e, a		; Hyp.cls 794
            push bc                 ; (B: the character) [795]
            call asm_1_292_n_cn_scr		; Hyp.cls 796
            pop bc		; Hyp.cls 797
            ld (asm_1_292_n_cn_sp), hl		; Hyp.cls 798
asm_1_292_n_cn_pr_set:		; Hyp.cls 799
            ld a, 1		; Hyp.cls 800
            ld (asm_1_292_n_cn_pv), a		; Hyp.cls 801
asm_1_292_n_cn_pr_have:		; Hyp.cls 802
            ld hl, (asm_1_292_n_cn_pp)          ; the page [803]
            ld (hl), b		; Hyp.cls 804
            inc hl		; Hyp.cls 805
            ld (asm_1_292_n_cn_pp), hl		; Hyp.cls 806
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 807
            or a		; Hyp.cls 808
            jr z, asm_1_292_n_cn_pr_adv		; Hyp.cls 809
            ld hl, (asm_1_292_n_cn_sp)          ; the screen [810]
            push hl		; Hyp.cls 811
            ld a, b		; Hyp.cls 812
            call asm_1_292_n_cn_glyph8		; Hyp.cls 813
            pop hl		; Hyp.cls 814
            call asm_1_292_n_cn_next		; Hyp.cls 815
            ld (asm_1_292_n_cn_sp), hl		; Hyp.cls 816
asm_1_292_n_cn_pr_adv:		; Hyp.cls 817
            ld hl, #F682		; Hyp.cls 818
            inc (hl)		; Hyp.cls 819
            ld a, (hl)		; Hyp.cls 820
            ld hl, asm_1_292_n_cn_c		; Hyp.cls 821
            cp (hl)		; Hyp.cls 822
            ret c		; Hyp.cls 823
            xor a                   ; past the last column: the next row [824]
            ld (#F682), a		; Hyp.cls 825
            ld (asm_1_292_n_cn_pv), a		; Hyp.cls 826
; a line feed: the next row, or the page (and the screen) scroll
asm_1_292_n_cn_nl:		; Hyp.cls 828
            ld a, (#F683)		; Hyp.cls 829
            inc a		; Hyp.cls 830
            ld hl, asm_1_292_n_cn_r		; Hyp.cls 831
            cp (hl)		; Hyp.cls 832
            jr nc, asm_1_292_n_cn_scroll		; Hyp.cls 833
            ld (#F683), a		; Hyp.cls 834
            ret		; Hyp.cls 835
asm_1_292_n_cn_scroll:		; Hyp.cls 836
            ld a, (#F684)           ; the ring's top row moves on (no copy) [837]
            inc a		; Hyp.cls 838
            cp (hl)		; Hyp.cls 839
            jr c, asm_1_292_n_cn_sc_top		; Hyp.cls 840
            xor a		; Hyp.cls 841
asm_1_292_n_cn_sc_top:		; Hyp.cls 842
            ld (#F684), a		; Hyp.cls 843
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 844
            dec a		; Hyp.cls 845
            call asm_1_292_n_cn_rowa            ; the new last row cleared (the old top row: kept first) [846]
            IF asm_1_292_n_CN_SB		; Hyp.cls 847
            push hl		; Hyp.cls 848
            call asm_1_292_n_cn_hput		; Hyp.cls 849
            pop hl		; Hyp.cls 850
            ENDIF		; Hyp.cls 851
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 852
            ld b, a		; Hyp.cls 853
asm_1_292_n_cn_sc_cl:		; Hyp.cls 854
            ld (hl), ' '		; Hyp.cls 855
            inc hl		; Hyp.cls 856
            djnz asm_1_292_n_cn_sc_cl		; Hyp.cls 857
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 858
            or a		; Hyp.cls 859
            ret z		; Hyp.cls 860
            ld hl, (var_hyp_sco)          ; the screen: its start a row on (R12, R13), the new last row [861]
            ld de, (var_hyp_scc)          ; cleared, the status strip again (it went off the top) [862]
            add hl, de		; Hyp.cls 863
            ld a, h		; Hyp.cls 864
            and #07		; Hyp.cls 865
            ld h, a		; Hyp.cls 866
            ld (var_hyp_sco), hl		; Hyp.cls 867
            call asm_1_292_n_cn_crtc		; Hyp.cls 868
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 869
            dec a		; Hyp.cls 870
            ld e, a		; Hyp.cls 871
asm_1_292_n_cn_sc_clr:                          ; E = a screen row: cleared, then the status strip again [872]
            ld d, 0		; Hyp.cls 873
            call asm_1_292_n_cn_scr		; Hyp.cls 874
            ld b, 8		; Hyp.cls 875
asm_1_292_n_cn_sc_ln:		; Hyp.cls 876
            push bc		; Hyp.cls 877
            push hl		; Hyp.cls 878
            ld a, (var_hyp_scc)		; Hyp.cls 879
            ld b, a		; Hyp.cls 880
asm_1_292_n_cn_sc_b:		; Hyp.cls 881
            ld (hl), 0		; Hyp.cls 882
            call asm_1_292_n_cn_next		; Hyp.cls 883
            djnz asm_1_292_n_cn_sc_b		; Hyp.cls 884
            pop hl		; Hyp.cls 885
            ld a, h		; Hyp.cls 886
            add a, 8		; Hyp.cls 887
            ld h, a		; Hyp.cls 888
            pop bc		; Hyp.cls 889
            djnz asm_1_292_n_cn_sc_ln		; Hyp.cls 890
            jp asm_1_292_n_cn_strip		; Hyp.cls 891

; ESC I (reverse line feed): the row before, or on the top row the page (and the screen) scroll
; back: the ring's top row a row back, the new top row cleared; on the screen its start a row
; back (R12, R13) and the new top row cleared - the line feed's scroll the other way
asm_1_292_n_cn_rev:		; Hyp.cls 896
            ld a, (#F683)		; Hyp.cls 897
            or a		; Hyp.cls 898
            jr z, asm_1_292_n_cn_rv_sc		; Hyp.cls 899
            dec a		; Hyp.cls 900
            ld (#F683), a		; Hyp.cls 901
            ret		; Hyp.cls 902
asm_1_292_n_cn_rv_sc:		; Hyp.cls 903
            ld a, (#F684)		; Hyp.cls 904
            or a		; Hyp.cls 905
            jr nz, asm_1_292_n_cn_rv_top		; Hyp.cls 906
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 907
asm_1_292_n_cn_rv_top:		; Hyp.cls 908
            dec a		; Hyp.cls 909
            ld (#F684), a		; Hyp.cls 910
            xor a		; Hyp.cls 911
            call asm_1_292_n_cn_rowa            ; (row 0 of the page now) [912]
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 913
            ld b, a		; Hyp.cls 914
asm_1_292_n_cn_rv_cl:		; Hyp.cls 915
            ld (hl), ' '		; Hyp.cls 916
            inc hl		; Hyp.cls 917
            djnz asm_1_292_n_cn_rv_cl		; Hyp.cls 918
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 919
            or a		; Hyp.cls 920
            ret z		; Hyp.cls 921
            ld hl, (var_hyp_sco)		; Hyp.cls 922
            ld de, (var_hyp_scc)		; Hyp.cls 923
            or a		; Hyp.cls 924
            sbc hl, de		; Hyp.cls 925
            ld a, h		; Hyp.cls 926
            and #07		; Hyp.cls 927
            ld h, a		; Hyp.cls 928
            ld (var_hyp_sco), hl		; Hyp.cls 929
            call asm_1_292_n_cn_crtc		; Hyp.cls 930
            ld e, 0		; Hyp.cls 931
            jp asm_1_292_n_cn_sc_clr		; Hyp.cls 932

; ESC K the row from the cursor on cleared, J the rest of the page too, l the whole row, o the
; row up to the cursor, d the page up to it; M the cursor's row deleted (those below up a row, a
; blank one at the end), L a blank one put in (those below down, the last gone) - the column 0.
; The page changed first, then its rows drawn again on the screen when in front
asm_1_292_n_cn_eol:		; Hyp.cls 938
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 939
            ld hl, #F682		; Hyp.cls 940
            sub (hl)		; Hyp.cls 941
            ld b, a		; Hyp.cls 942
            ld d, (hl)		; Hyp.cls 943
            ld a, (#F683)		; Hyp.cls 944
            ld e, a		; Hyp.cls 945
            jp asm_1_292_n_cn_wipen		; Hyp.cls 946
asm_1_292_n_cn_eos:		; Hyp.cls 947
            call asm_1_292_n_cn_eol		; Hyp.cls 948
            ld a, (#F683)		; Hyp.cls 949
asm_1_292_n_cn_eos_lp:		; Hyp.cls 950
            inc a		; Hyp.cls 951
            ld hl, asm_1_292_n_cn_r		; Hyp.cls 952
            cp (hl)		; Hyp.cls 953
            ret nc		; Hyp.cls 954
            push af		; Hyp.cls 955
            ld e, a		; Hyp.cls 956
            call asm_1_292_n_cn_wrow		; Hyp.cls 957
            pop af		; Hyp.cls 958
            jr asm_1_292_n_cn_eos_lp		; Hyp.cls 959
asm_1_292_n_cn_eln:		; Hyp.cls 960
            ld a, (#F683)		; Hyp.cls 961
            ld e, a		; Hyp.cls 962
            jp asm_1_292_n_cn_wrow		; Hyp.cls 963
asm_1_292_n_cn_sol:		; Hyp.cls 964
            ld a, (#F682)		; Hyp.cls 965
            inc a		; Hyp.cls 966
            ld b, a		; Hyp.cls 967
            ld d, 0		; Hyp.cls 968
            ld a, (#F683)		; Hyp.cls 969
            ld e, a		; Hyp.cls 970
            jp asm_1_292_n_cn_wipen		; Hyp.cls 971
asm_1_292_n_cn_sos:		; Hyp.cls 972
            call asm_1_292_n_cn_sol		; Hyp.cls 973
            ld a, (#F683)		; Hyp.cls 974
asm_1_292_n_cn_sos_lp:		; Hyp.cls 975
            or a		; Hyp.cls 976
            ret z		; Hyp.cls 977
            dec a		; Hyp.cls 978
            push af		; Hyp.cls 979
            ld e, a		; Hyp.cls 980
            call asm_1_292_n_cn_wrow		; Hyp.cls 981
            pop af		; Hyp.cls 982
            jr asm_1_292_n_cn_sos_lp		; Hyp.cls 983
asm_1_292_n_cn_dell:		; Hyp.cls 984
            xor a		; Hyp.cls 985
            ld (#F682), a		; Hyp.cls 986
            ld a, (#F683)		; Hyp.cls 987
            ld b, a                 ; B: the row filled from the one below [988]
asm_1_292_n_cn_dl_lp:		; Hyp.cls 989
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 990
            dec a		; Hyp.cls 991
            cp b		; Hyp.cls 992
            jr z, asm_1_292_n_cn_dl_end		; Hyp.cls 993
            ld c, b		; Hyp.cls 994
            inc c		; Hyp.cls 995
            ld a, b		; Hyp.cls 996
            push bc		; Hyp.cls 997
            call asm_1_292_n_cn_cpr		; Hyp.cls 998
            pop bc		; Hyp.cls 999
            inc b		; Hyp.cls 1000
            jr asm_1_292_n_cn_dl_lp		; Hyp.cls 1001
asm_1_292_n_cn_dl_end:		; Hyp.cls 1002
            ld e, b		; Hyp.cls 1003
            call asm_1_292_n_cn_wrow            ; the last row blank [1004]
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 1005
            dec a		; Hyp.cls 1006
            ld c, a		; Hyp.cls 1007
            ld a, (#F683)		; Hyp.cls 1008
            jr asm_1_292_n_cn_redr		; Hyp.cls 1009
asm_1_292_n_cn_insl:		; Hyp.cls 1010
            xor a		; Hyp.cls 1011
            ld (#F682), a		; Hyp.cls 1012
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 1013
            dec a		; Hyp.cls 1014
            ld b, a                 ; B: the row filled from the one above [1015]
asm_1_292_n_cn_il_lp:		; Hyp.cls 1016
            ld a, (#F683)		; Hyp.cls 1017
            cp b		; Hyp.cls 1018
            jr z, asm_1_292_n_cn_il_end		; Hyp.cls 1019
            ld c, b		; Hyp.cls 1020
            dec c		; Hyp.cls 1021
            ld a, b		; Hyp.cls 1022
            push bc		; Hyp.cls 1023
            call asm_1_292_n_cn_cpr		; Hyp.cls 1024
            pop bc		; Hyp.cls 1025
            dec b		; Hyp.cls 1026
            jr asm_1_292_n_cn_il_lp		; Hyp.cls 1027
asm_1_292_n_cn_il_end:		; Hyp.cls 1028
            ld e, b		; Hyp.cls 1029
            call asm_1_292_n_cn_wrow            ; the cursor's row blank [1030]
            ld a, (asm_1_292_n_cn_r)		; Hyp.cls 1031
            ld c, a		; Hyp.cls 1032
            ld a, (#F683)		; Hyp.cls 1033
            inc a		; Hyp.cls 1034
; cn_redr: rows A to C - 1 drawn again from the page
asm_1_292_n_cn_redr:		; Hyp.cls 1036
            cp c		; Hyp.cls 1037
            ret nc		; Hyp.cls 1038
            push af		; Hyp.cls 1039
            push bc		; Hyp.cls 1040
            ld e, a		; Hyp.cls 1041
            ld d, 0		; Hyp.cls 1042
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 1043
            ld b, a		; Hyp.cls 1044
            call asm_1_292_n_cn_drwn		; Hyp.cls 1045
            pop bc		; Hyp.cls 1046
            pop af		; Hyp.cls 1047
            inc a		; Hyp.cls 1048
            jr asm_1_292_n_cn_redr		; Hyp.cls 1049
; cn_cpr: the page's row C copied to its row A
asm_1_292_n_cn_cpr:		; Hyp.cls 1051
            push af		; Hyp.cls 1052
            ld a, c		; Hyp.cls 1053
            call asm_1_292_n_cn_rowa		; Hyp.cls 1054
            pop af		; Hyp.cls 1055
            push hl		; Hyp.cls 1056
            call asm_1_292_n_cn_rowa		; Hyp.cls 1057
            ex de, hl		; Hyp.cls 1058
            pop hl		; Hyp.cls 1059
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 1060
            ld c, a		; Hyp.cls 1061
            ld b, 0		; Hyp.cls 1062
            ldir		; Hyp.cls 1063
            ret		; Hyp.cls 1064
; cn_wrow: row E blank; cn_wipen: B characters of row E from column D blank (B > 0) - in the page,
; then drawn (cn_drwn: B characters of row E from column D, from the page, when in front)
asm_1_292_n_cn_wrow:		; Hyp.cls 1067
            ld d, 0		; Hyp.cls 1068
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 1069
            ld b, a		; Hyp.cls 1070
asm_1_292_n_cn_wipen:		; Hyp.cls 1071
            push de		; Hyp.cls 1072
            push bc		; Hyp.cls 1073
            ld a, e		; Hyp.cls 1074
            call asm_1_292_n_cn_rowa		; Hyp.cls 1075
            pop bc		; Hyp.cls 1076
            pop de		; Hyp.cls 1077
            push bc		; Hyp.cls 1078
            ld a, l		; Hyp.cls 1079
            add a, d		; Hyp.cls 1080
            ld l, a		; Hyp.cls 1081
            jr nc, asm_1_292_n_cn_wn_lp		; Hyp.cls 1082
            inc h		; Hyp.cls 1083
asm_1_292_n_cn_wn_lp:		; Hyp.cls 1084
            ld (hl), ' '		; Hyp.cls 1085
            inc hl		; Hyp.cls 1086
            djnz asm_1_292_n_cn_wn_lp		; Hyp.cls 1087
            pop bc		; Hyp.cls 1088
asm_1_292_n_cn_drwn:		; Hyp.cls 1089
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 1090
            or a		; Hyp.cls 1091
            ret z		; Hyp.cls 1092
            push de		; Hyp.cls 1093
            push bc		; Hyp.cls 1094
            ld a, e		; Hyp.cls 1095
            call asm_1_292_n_cn_rowa		; Hyp.cls 1096
            pop bc		; Hyp.cls 1097
            pop de		; Hyp.cls 1098
            ld a, l		; Hyp.cls 1099
            add a, d		; Hyp.cls 1100
            ld l, a		; Hyp.cls 1101
            jr nc, asm_1_292_n_cn_dw_p		; Hyp.cls 1102
            inc h		; Hyp.cls 1103
asm_1_292_n_cn_dw_p:                            ; the screen address worked out once, then stepped on (as [1104]
            push hl                 ; cn_print: a sum each character was a fifth of the time [1105]
            push bc                 ; a screen of text took - ESC K's) [1106]
            call asm_1_292_n_cn_scr		; Hyp.cls 1107
            pop bc		; Hyp.cls 1108
            pop de                  ; DE: the page's characters, HL the screen [1109]
asm_1_292_n_cn_dw_lp:		; Hyp.cls 1110
            ld a, (de)		; Hyp.cls 1111
            inc de		; Hyp.cls 1112
            push hl		; Hyp.cls 1113
            push de		; Hyp.cls 1114
            push bc		; Hyp.cls 1115
            call asm_1_292_n_cn_glyph8		; Hyp.cls 1116
            pop bc		; Hyp.cls 1117
            pop de		; Hyp.cls 1118
            pop hl		; Hyp.cls 1119
            call asm_1_292_n_cn_next		; Hyp.cls 1120
            djnz asm_1_292_n_cn_dw_lp		; Hyp.cls 1121
            ret		; Hyp.cls 1122

; ESC E: the page cleared, column, row and ring back to 0; the screen too if in front (written,
; not copied: the Library: ROM build may have the keyword ROM over it for reads)
asm_1_292_n_cn_clear:		; Hyp.cls 1126
            ld hl, #F700		; Hyp.cls 1127
            ld de, #F701		; Hyp.cls 1128
            ld (hl), ' '		; Hyp.cls 1129
            ld bc, 2047		; Hyp.cls 1130
            ldir		; Hyp.cls 1131
            xor a		; Hyp.cls 1132
            ld (#F682), a		; Hyp.cls 1133
            ld (#F683), a		; Hyp.cls 1134
            ld (#F684), a		; Hyp.cls 1135
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 1136
            or a		; Hyp.cls 1137
            ret z		; Hyp.cls 1138
            ld hl, 0		; Hyp.cls 1139
            ld (var_hyp_sco), hl		; Hyp.cls 1140
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1141]
            call asm_1_292_n_cn_crtc		; Hyp.cls 1142
            xor a		; Hyp.cls 1143
            ld hl, #4000		; Hyp.cls 1144
            ld c, #40		; Hyp.cls 1145
asm_1_292_n_cn_cl_l:		; Hyp.cls 1146
            ld b, 0		; Hyp.cls 1147
asm_1_292_n_cn_cl_b:		; Hyp.cls 1148
            ld (hl), a		; Hyp.cls 1149
            inc hl		; Hyp.cls 1150
            djnz asm_1_292_n_cn_cl_b		; Hyp.cls 1151
            dec c		; Hyp.cls 1152
            jr nz, asm_1_292_n_cn_cl_l		; Hyp.cls 1153
; cn_strip: MODE S (the screen wider than the console): the status strip's 4 characters (#F68A)
; at the top of the columns right of the console
asm_1_292_n_cn_strip:		; Hyp.cls 1156
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 1157
            or a		; Hyp.cls 1158
            ret z		; Hyp.cls 1159
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 1160
            ld d, a		; Hyp.cls 1161
            ld a, (var_hyp_scc)		; Hyp.cls 1162
            cp d		; Hyp.cls 1163
            ret z		; Hyp.cls 1164
            ret c		; Hyp.cls 1165
            ld e, 0		; Hyp.cls 1166
            ld hl, #F68A		; Hyp.cls 1167
            ld b, 4		; Hyp.cls 1168
asm_1_292_n_cn_st_lp:		; Hyp.cls 1169
            ld a, (hl)		; Hyp.cls 1170
            push hl		; Hyp.cls 1171
            push de		; Hyp.cls 1172
            push bc		; Hyp.cls 1173
            call asm_1_292_n_cn_glyph		; Hyp.cls 1174
            pop bc		; Hyp.cls 1175
            pop de		; Hyp.cls 1176
            pop hl		; Hyp.cls 1177
            inc hl		; Hyp.cls 1178
            inc d		; Hyp.cls 1179
            djnz asm_1_292_n_cn_st_lp		; Hyp.cls 1180
            jp asm_1_292_n_cn_net                       ; then the network indicator, two rows down [1181]

; cn_net: the network indicator - the status strip's row 2 (row 1 left blank under [1]). 'N' when
; the network's up and idle; it blinks N / blank while there's traffic (nta, counted down by the
; 0.5s cursor-flash tick); '-' when the network's off. The cell is system-wide (not a slot's), so
; its state is in class vars (ntu / nta / ntb), reachable from the NET service's block too
asm_1_292_n_cn_net:		; Hyp.cls 1187
            ld a, (asm_1_292_n_cn_front)		; Hyp.cls 1188
            or a		; Hyp.cls 1189
            ret z		; Hyp.cls 1190
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 1191
            ld d, a		; Hyp.cls 1192
            ld a, (var_hyp_scc)		; Hyp.cls 1193
            cp d		; Hyp.cls 1194
            ret z		; Hyp.cls 1195
            ret c		; Hyp.cls 1196
            ld a, (var_hyp_ntu)		; Hyp.cls 1197
            or a		; Hyp.cls 1198
            jr z, asm_1_292_n_cn_net_off                ; the network's off: '-' [1199]
            ld a, (var_hyp_nta)                   ; up: steady 'N', or blank on the odd blink while busy [1200]
            or a		; Hyp.cls 1201
            ld a, 78		; Hyp.cls 1202
            jr z, asm_1_292_n_cn_net_put		; Hyp.cls 1203
            ld a, (var_hyp_ntb)		; Hyp.cls 1204
            and 1		; Hyp.cls 1205
            ld a, 78		; Hyp.cls 1206
            jr z, asm_1_292_n_cn_net_put		; Hyp.cls 1207
            ld a, 32		; Hyp.cls 1208
            jr asm_1_292_n_cn_net_put		; Hyp.cls 1209
asm_1_292_n_cn_net_off:		; Hyp.cls 1210
            ld a, 45		; Hyp.cls 1211
asm_1_292_n_cn_net_put:		; Hyp.cls 1212
            ld (asm_1_292_n_cn_nbuf + 1), a		; Hyp.cls 1213
            ld hl, asm_1_292_n_cn_nbuf		; Hyp.cls 1214
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 1215
            ld d, a                         ; the first strip column [1216]
            ld e, 2                         ; row 2 (row 1 blank, under [1] at row 0) [1217]
            ld b, 4		; Hyp.cls 1218
asm_1_292_n_cn_net_lp:		; Hyp.cls 1219
            ld a, (hl)		; Hyp.cls 1220
            push hl		; Hyp.cls 1221
            push de		; Hyp.cls 1222
            push bc		; Hyp.cls 1223
            call asm_1_292_n_cn_glyph		; Hyp.cls 1224
            pop bc		; Hyp.cls 1225
            pop de		; Hyp.cls 1226
            pop hl		; Hyp.cls 1227
            inc hl		; Hyp.cls 1228
            inc d		; Hyp.cls 1229
            djnz asm_1_292_n_cn_net_lp		; Hyp.cls 1230
            ret		; Hyp.cls 1231
asm_1_292_n_cn_nbuf:    db 91, 78, 93, 32               ; "[N] "; +1 is overwritten with N / - / blank [1232]

; cn_crtc: the screen's start (sco, bytes) to the CRTC: R12 = #30 + its words' high 2 bits, R13
; the low 8 (#C000, MA10 / MA11 clear: kept within 2K, never the carry into the next 16K)
asm_1_292_n_cn_crtc:		; Hyp.cls 1236
            ld hl, (var_hyp_sco)		; Hyp.cls 1237
            srl h		; Hyp.cls 1238
            rr l		; Hyp.cls 1239
            ld a, h		; Hyp.cls 1240
            and 3		; Hyp.cls 1241
            or #10		; Hyp.cls 1242
            ld bc, #BC0C		; Hyp.cls 1243
            out (c), c		; Hyp.cls 1244
            inc b		; Hyp.cls 1245
            out (c), a		; Hyp.cls 1246
            ld bc, #BC0D		; Hyp.cls 1247
            out (c), c		; Hyp.cls 1248
            inc b		; Hyp.cls 1249
            out (c), l		; Hyp.cls 1250
            ret		; Hyp.cls 1251

; cn_rowa: A = row of the screen -> HL = its row in the page ring (#7700 + ((top + A) mod rows)
; * columns)
asm_1_292_n_cn_rowa:		; Hyp.cls 1255
            ld hl, #F684		; Hyp.cls 1256
            add a, (hl)		; Hyp.cls 1257
            ld hl, asm_1_292_n_cn_r		; Hyp.cls 1258
            cp (hl)		; Hyp.cls 1259
            jr c, asm_1_292_n_cn_ra_in		; Hyp.cls 1260
            sub (hl)		; Hyp.cls 1261
asm_1_292_n_cn_ra_in:		; Hyp.cls 1262
            ld e, a		; Hyp.cls 1263
            ld a, (asm_1_292_n_cn_c)		; Hyp.cls 1264
            call asm_1_292_n_cn_mul		; Hyp.cls 1265
            ld de, #F700		; Hyp.cls 1266
            add hl, de		; Hyp.cls 1267
            ret		; Hyp.cls 1268

; cn_mul: HL = A * E (BC kept; D = 0 after)
asm_1_292_n_cn_mul:		; Hyp.cls 1271
            push bc		; Hyp.cls 1272
            ld hl, 0		; Hyp.cls 1273
            ld d, 0		; Hyp.cls 1274
            ld b, 8		; Hyp.cls 1275
asm_1_292_n_cn_mu_lp:		; Hyp.cls 1276
            add hl, hl		; Hyp.cls 1277
            rlca		; Hyp.cls 1278
            jr nc, asm_1_292_n_cn_mu_n		; Hyp.cls 1279
            add hl, de		; Hyp.cls 1280
asm_1_292_n_cn_mu_n:		; Hyp.cls 1281
            djnz asm_1_292_n_cn_mu_lp		; Hyp.cls 1282
            pop bc		; Hyp.cls 1283
            ret		; Hyp.cls 1284

; cn_next: HL = the next screen byte: + 1 within its 2K line block (BC kept)
asm_1_292_n_cn_next:		; Hyp.cls 1287
            inc l		; Hyp.cls 1288
            ret nz		; Hyp.cls 1289
            ld a, h		; Hyp.cls 1290
            inc a		; Hyp.cls 1291
            and #07		; Hyp.cls 1292
            push bc		; Hyp.cls 1293
            ld c, a		; Hyp.cls 1294
            ld a, h		; Hyp.cls 1295
            and #F8		; Hyp.cls 1296
            or c		; Hyp.cls 1297
            ld h, a		; Hyp.cls 1298
            pop bc		; Hyp.cls 1299
            ret		; Hyp.cls 1300

; cn_glyph: A = character, D = column, E = row: drawn (cn_show)
asm_1_292_n_cn_glyph:		; Hyp.cls 1303
            push af		; Hyp.cls 1304
            call asm_1_292_n_cn_scr		; Hyp.cls 1305
            pop af		; Hyp.cls 1306
; cn_glyph8: A = character, HL = its screen address: its 8 bytes into screen memory (mode 2, pen
; 1 on paper 0), one per pixel line (#800 apart; unrolled)
asm_1_292_n_cn_glyph8:		; Hyp.cls 1309
            sub 32		; Hyp.cls 1310
            cp 96		; Hyp.cls 1311
            jr c, asm_1_292_n_cn_gl_ok		; Hyp.cls 1312
            ld a, '?' - 32		; Hyp.cls 1313
asm_1_292_n_cn_gl_ok:		; Hyp.cls 1314
            push hl		; Hyp.cls 1315
            ld l, a		; Hyp.cls 1316
            ld h, 0		; Hyp.cls 1317
            add hl, hl		; Hyp.cls 1318
            add hl, hl		; Hyp.cls 1319
            add hl, hl		; Hyp.cls 1320
            ld de, 62208   ; (the bank's page 3 in the window: FONT - #C000 + #4000) [1321]
            add hl, de		; Hyp.cls 1322
            ex de, hl               ; DE = its matrix [1323]
            pop hl		; Hyp.cls 1324
            ld a, (de)		; Hyp.cls 1325
            ld (hl), a		; Hyp.cls 1326
            inc de		; Hyp.cls 1327
            ld a, h		; Hyp.cls 1328
            add a, 8		; Hyp.cls 1329
            ld h, a		; Hyp.cls 1330
            ld a, (de)		; Hyp.cls 1331
            ld (hl), a		; Hyp.cls 1332
            inc de		; Hyp.cls 1333
            ld a, h		; Hyp.cls 1334
            add a, 8		; Hyp.cls 1335
            ld h, a		; Hyp.cls 1336
            ld a, (de)		; Hyp.cls 1337
            ld (hl), a		; Hyp.cls 1338
            inc de		; Hyp.cls 1339
            ld a, h		; Hyp.cls 1340
            add a, 8		; Hyp.cls 1341
            ld h, a		; Hyp.cls 1342
            ld a, (de)		; Hyp.cls 1343
            ld (hl), a		; Hyp.cls 1344
            inc de		; Hyp.cls 1345
            ld a, h		; Hyp.cls 1346
            add a, 8		; Hyp.cls 1347
            ld h, a		; Hyp.cls 1348
            ld a, (de)		; Hyp.cls 1349
            ld (hl), a		; Hyp.cls 1350
            inc de		; Hyp.cls 1351
            ld a, h		; Hyp.cls 1352
            add a, 8		; Hyp.cls 1353
            ld h, a		; Hyp.cls 1354
            ld a, (de)		; Hyp.cls 1355
            ld (hl), a		; Hyp.cls 1356
            inc de		; Hyp.cls 1357
            ld a, h		; Hyp.cls 1358
            add a, 8		; Hyp.cls 1359
            ld h, a		; Hyp.cls 1360
            ld a, (de)		; Hyp.cls 1361
            ld (hl), a		; Hyp.cls 1362
            inc de		; Hyp.cls 1363
            ld a, h		; Hyp.cls 1364
            add a, 8		; Hyp.cls 1365
            ld h, a		; Hyp.cls 1366
            ld a, (de)		; Hyp.cls 1367
            ld (hl), a		; Hyp.cls 1368
            ret		; Hyp.cls 1369
; cn_scr: D = column, E = row -> HL = the screen address: the screen's start (sco) + row *
; columns (scc) + column, within each 2K line block, at #C000
asm_1_292_n_cn_scr:		; Hyp.cls 1372
            push de		; Hyp.cls 1373
            ld a, (var_hyp_scc)		; Hyp.cls 1374
            call asm_1_292_n_cn_mul		; Hyp.cls 1375
            pop de		; Hyp.cls 1376
            ld c, d		; Hyp.cls 1377
            ld b, 0		; Hyp.cls 1378
            add hl, bc		; Hyp.cls 1379
            ld bc, (var_hyp_sco)		; Hyp.cls 1380
            add hl, bc		; Hyp.cls 1381
            ld a, h		; Hyp.cls 1382
            and #07		; Hyp.cls 1383
            or #40		; Hyp.cls 1384
            ld h, a		; Hyp.cls 1385
            ret		; Hyp.cls 1386
asm_1_292_n_cn_cuxor:                           ; the cursor's underline XORed at cn_ca, on <-> off [1387]
            ld hl, (asm_1_292_n_cn_ca)		; Hyp.cls 1388
            ld a, (hl)		; Hyp.cls 1389
            cpl		; Hyp.cls 1390
            ld (hl), a		; Hyp.cls 1391
            ld a, (var_hyp_ccu)		; Hyp.cls 1392
            xor 1		; Hyp.cls 1393
            ld (var_hyp_ccu), a		; Hyp.cls 1394
            ret		; Hyp.cls 1395
asm_1_292_n_cn_was:     db 0		; Hyp.cls 1396
asm_1_292_n_cn_ca:      dw 0		; Hyp.cls 1397
asm_1_292_n_cn_front:   db 0		; Hyp.cls 1398
asm_1_292_n_cn_c:       db 80                   ; the slot's columns, rows [1399]
asm_1_292_n_cn_r:       db 25		; Hyp.cls 1400
asm_1_292_n_cn_pv:      db 0                    ; cn_pp / cn_sp valid (0: the cursor moved) [1401]
asm_1_292_n_cn_pp:      dw 0                    ; the page byte for the next character [1402]
asm_1_292_n_cn_sp:      dw 0                    ; its screen address [1403]
asm_1_292_n_cn_left:    dw 0		; Hyp.cls 1404
asm_1_292_n_cn_ptr:     dw 0		; Hyp.cls 1405
            IF asm_1_292_n_CN_SB		; Hyp.cls 1406
asm_1_292_n_cn_pg:      dw 0                    ; the slot's page 3 setting (pg) [1407]
asm_1_292_n_cn_h1:      dw 0                    ; cn_hcp: from (its setting, address), to, 8-byte runs left [1408]
asm_1_292_n_cn_hs:      dw 0		; Hyp.cls 1409
asm_1_292_n_cn_h2:      dw 0		; Hyp.cls 1410
asm_1_292_n_cn_hd:      dw 0		; Hyp.cls 1411
asm_1_292_n_cn_hn:      db 0		; Hyp.cls 1412
            ENDIF		; Hyp.cls 1413
asm_1_292_n_cn_end:		; Hyp.cls 1414
			ret			; end of #asm

asm_1_1422_n:		; #asm, Hyp.cls line 1422 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 1423
            ld sp, (ntc_csp)		; Hyp.cls 1424
            ld hl, (var_hyp_sco)          ; the screen's start (TOP is shown in MODE 2: 80 columns) [1425]
            ld (asm_1_1422_n_sy_off), hl		; Hyp.cls 1426
            ld hl, (var_hyp_say_p)		; Hyp.cls 1427
            ld a, (var_hyp_say_n)		; Hyp.cls 1428
            ld b, a		; Hyp.cls 1429
            ld a, (var_hyp_say_col)		; Hyp.cls 1430
            ld d, a		; Hyp.cls 1431
            ld a, (var_hyp_say_row)		; Hyp.cls 1432
            ld e, a		; Hyp.cls 1433
            inc b		; Hyp.cls 1434
asm_1_1422_n_sy_lp:		; Hyp.cls 1435
            dec b		; Hyp.cls 1436
            jr z, asm_1_1422_n_sy_done		; Hyp.cls 1437
            ld a, d		; Hyp.cls 1438
            cp 80		; Hyp.cls 1439
            jr nc, asm_1_1422_n_sy_done		; Hyp.cls 1440
            ld a, (hl)		; Hyp.cls 1441
            inc hl		; Hyp.cls 1442
            push hl		; Hyp.cls 1443
            push bc		; Hyp.cls 1444
            push de		; Hyp.cls 1445
            sub 32                  ; the character's matrix [1446]
            cp 96		; Hyp.cls 1447
            jr c, asm_1_1422_n_sy_ok		; Hyp.cls 1448
            ld a, '?' - 32		; Hyp.cls 1449
asm_1_1422_n_sy_ok:		; Hyp.cls 1450
            ld l, a		; Hyp.cls 1451
            ld h, 0		; Hyp.cls 1452
            add hl, hl		; Hyp.cls 1453
            add hl, hl		; Hyp.cls 1454
            add hl, hl		; Hyp.cls 1455
            ld bc, arr_hyp_hft            ; (main RAM's copy: the screen is at #4000, where the window is) [1456]
            add hl, bc		; Hyp.cls 1457
            push hl		; Hyp.cls 1458
            ld l, e                 ; its screen address: start + row * 80 + column, in 2K [1459]
            ld h, 0		; Hyp.cls 1460
            add hl, hl		; Hyp.cls 1461
            add hl, hl		; Hyp.cls 1462
            add hl, hl		; Hyp.cls 1463
            add hl, hl		; Hyp.cls 1464
            push hl		; Hyp.cls 1465
            add hl, hl		; Hyp.cls 1466
            add hl, hl		; Hyp.cls 1467
            pop bc		; Hyp.cls 1468
            add hl, bc		; Hyp.cls 1469
            ld c, d		; Hyp.cls 1470
            ld b, 0		; Hyp.cls 1471
            add hl, bc		; Hyp.cls 1472
            ld bc, (asm_1_1422_n_sy_off)		; Hyp.cls 1473
            add hl, bc		; Hyp.cls 1474
            ld a, h		; Hyp.cls 1475
            and #07		; Hyp.cls 1476
            or #40		; Hyp.cls 1477
            ld h, a		; Hyp.cls 1478
            pop de		; Hyp.cls 1479
            ld b, 8		; Hyp.cls 1480
asm_1_1422_n_sy_ln:		; Hyp.cls 1481
            ld a, (de)		; Hyp.cls 1482
            ld (hl), a		; Hyp.cls 1483
            inc de		; Hyp.cls 1484
            ld a, h		; Hyp.cls 1485
            add a, 8		; Hyp.cls 1486
            ld h, a		; Hyp.cls 1487
            djnz asm_1_1422_n_sy_ln		; Hyp.cls 1488
            pop de		; Hyp.cls 1489
            pop bc		; Hyp.cls 1490
            pop hl		; Hyp.cls 1491
            inc d		; Hyp.cls 1492
            jr asm_1_1422_n_sy_lp		; Hyp.cls 1493
asm_1_1422_n_sy_done:		; Hyp.cls 1494
            ld bc, (ntc_rampt)		; Hyp.cls 1495
            out (c), c		; Hyp.cls 1496
            ld sp, (var_hyp_hsp)		; Hyp.cls 1497
            jr asm_1_1422_n_sy_end		; Hyp.cls 1498
asm_1_1422_n_sy_off:     dw 0		; Hyp.cls 1499
asm_1_1422_n_sy_end:		; Hyp.cls 1500
			ret			; end of #asm

asm_1_1514_n:		; #asm, Hyp.cls line 1514 (normal)
            ld (var_hyp_hsp), sp          ; (the real stack: SP is the thread) [1515]
            ld sp, (ntc_csp)		; Hyp.cls 1516
            xor a		; Hyp.cls 1517
            ld (var_hyp_ccu), a           ; (the screen cleared: no cursor on it) [1518]
            ld a, (var_hyp_scr_m)		; Hyp.cls 1519
            cp 6		; Hyp.cls 1520
            jr c, asm_1_1514_n_sm_ok		; Hyp.cls 1521
            xor a		; Hyp.cls 1522
asm_1_1514_n_sm_ok:		; Hyp.cls 1523
            ld l, a                 ; the mode's row of the table (6 bytes) [1524]
            add a, a		; Hyp.cls 1525
            add a, l		; Hyp.cls 1526
            add a, a		; Hyp.cls 1527
            ld e, a		; Hyp.cls 1528
            ld d, 0		; Hyp.cls 1529
            ld hl, asm_1_1514_n_sm_tab		; Hyp.cls 1530
            add hl, de		; Hyp.cls 1531
            ld a, (var_hyp_scr_k)		; Hyp.cls 1532
            or a		; Hyp.cls 1533
            jr z, asm_1_1514_n_sm_cols		; Hyp.cls 1534
            dec a		; Hyp.cls 1535
            jr z, asm_1_1514_n_sm_rows		; Hyp.cls 1536
            push hl                 ; 2: the screen [1537]
            ld e, (hl)              ; its columns [1538]
            ld d, 0		; Hyp.cls 1539
            ld (var_hyp_scc), de		; Hyp.cls 1540
            srl e		; Hyp.cls 1541
            ld (var_hyp_scw), de		; Hyp.cls 1542
            ld hl, 0		; Hyp.cls 1543
            ld (var_hyp_sco), hl		; Hyp.cls 1544
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1545]
            pop hl		; Hyp.cls 1546
            inc hl		; Hyp.cls 1547
            inc hl                  ; R1, R2, R6, R7 [1548]
            di		; Hyp.cls 1549
            ld d, 1		; Hyp.cls 1550
            call asm_1_1514_n_sm_crtc		; Hyp.cls 1551
            ld d, 2		; Hyp.cls 1552
            call asm_1_1514_n_sm_crtc		; Hyp.cls 1553
            ld d, 6		; Hyp.cls 1554
            call asm_1_1514_n_sm_crtc		; Hyp.cls 1555
            ld d, 7		; Hyp.cls 1556
            call asm_1_1514_n_sm_crtc		; Hyp.cls 1557
            ld hl, asm_1_1514_n_sm_start         ; R12, R13: #4000 [1558]
            ld d, 12		; Hyp.cls 1559
            call asm_1_1514_n_sm_crtc		; Hyp.cls 1560
            ld d, 13		; Hyp.cls 1561
            call asm_1_1514_n_sm_crtc		; Hyp.cls 1562
            xor a                   ; cleared (written, not copied: the Library: ROM build may [1563]
            ld hl, #4000            ; have the keyword ROM over it for reads) [1564]
            ld c, #40		; Hyp.cls 1565
asm_1_1514_n_sm_cl:		; Hyp.cls 1566
            ld b, 0		; Hyp.cls 1567
asm_1_1514_n_sm_cl1:		; Hyp.cls 1568
            ld (hl), a		; Hyp.cls 1569
            inc hl		; Hyp.cls 1570
            djnz asm_1_1514_n_sm_cl1		; Hyp.cls 1571
            dec c		; Hyp.cls 1572
            jr nz, asm_1_1514_n_sm_cl		; Hyp.cls 1573
            ld hl, 0		; Hyp.cls 1574
            jr asm_1_1514_n_sm_res		; Hyp.cls 1575
asm_1_1514_n_sm_cols:		; Hyp.cls 1576
            ld a, (hl)              ; the console's: the screen's, less the status strip's 4 (S) [1577]
            inc hl		; Hyp.cls 1578
            sub (hl)		; Hyp.cls 1579
            jr asm_1_1514_n_sm_a		; Hyp.cls 1580
asm_1_1514_n_sm_rows:		; Hyp.cls 1581
            inc hl		; Hyp.cls 1582
            inc hl		; Hyp.cls 1583
            inc hl		; Hyp.cls 1584
            inc hl		; Hyp.cls 1585
            ld a, (hl)		; Hyp.cls 1586
asm_1_1514_n_sm_a:		; Hyp.cls 1587
            ld l, a		; Hyp.cls 1588
            ld h, 0		; Hyp.cls 1589
asm_1_1514_n_sm_res:		; Hyp.cls 1590
            ld (var_hyp_scr_scr), hl		; Hyp.cls 1591
            ld sp, (var_hyp_hsp)		; Hyp.cls 1592
            ret                     ; (on with the thread) [1593]
asm_1_1514_n_sm_crtc:                            ; CRTC register D = (HL), HL on [1594]
            ld bc, #BC00		; Hyp.cls 1595
            out (c), d		; Hyp.cls 1596
            ld b, #BD		; Hyp.cls 1597
            ld a, (hl)		; Hyp.cls 1598
            out (c), a		; Hyp.cls 1599
            inc hl		; Hyp.cls 1600
            ret		; Hyp.cls 1601
asm_1_1514_n_sm_start:   db #10, 0		; Hyp.cls 1602
; columns, the status strip's, R1 (words a row), R2 (horizontal sync), R6 (rows), R7 (vertical sync)
asm_1_1514_n_sm_tab:     db 80, 0, 40, 46, 25, 30		; Hyp.cls 1604
            db 84, 4, 42, 47, 24, 30		; Hyp.cls 1605
            db 88, 0, 44, 48, 23, 29		; Hyp.cls 1606
            db 96, 0, 48, 50, 21, 28		; Hyp.cls 1607
            db 64, 0, 32, 42, 32, 34		; Hyp.cls 1608
            db 84, 0, 42, 47, 24, 30		; Hyp.cls 1609
			ret			; end of #asm

asm_1_1618_n:		; #asm, Hyp.cls line 1618 (normal)
    IFNDEF NTC_ZXN		; Hyp.cls 1619
            ld (var_hyp_hsp), sp		; Hyp.cls 1620
            ld sp, (ntc_csp)		; Hyp.cls 1621
            ld a, (var_hyp_inks_p)		; Hyp.cls 1622
            or a		; Hyp.cls 1623
            jr nz, asm_1_1618_n_ik_p		; Hyp.cls 1624
            ld a, 2                 ; (blue + 1) [1625]
asm_1_1618_n_ik_p:       dec a		; Hyp.cls 1626
            ld b, a		; Hyp.cls 1627
            ld c, a		; Hyp.cls 1628
            xor a                   ; ink 0 [1629]
            call #BC32              ; SCR SET INK [1630]
            di		; Hyp.cls 1631
            ld a, (var_hyp_inks_q)		; Hyp.cls 1632
            or a		; Hyp.cls 1633
            jr nz, asm_1_1618_n_ik_q		; Hyp.cls 1634
            ld a, 25                ; (bright yellow + 1) [1635]
asm_1_1618_n_ik_q:       dec a		; Hyp.cls 1636
            ld b, a		; Hyp.cls 1637
            ld c, a		; Hyp.cls 1638
            ld a, 1                 ; ink 1 [1639]
            call #BC32		; Hyp.cls 1640
            di		; Hyp.cls 1641
            ld a, (var_hyp_inks_b)		; Hyp.cls 1642
            or a		; Hyp.cls 1643
            jr nz, asm_1_1618_n_ik_b		; Hyp.cls 1644
            ld a, 2		; Hyp.cls 1645
asm_1_1618_n_ik_b:       dec a		; Hyp.cls 1646
            ld b, a		; Hyp.cls 1647
            ld c, a		; Hyp.cls 1648
            call #BC38              ; SCR SET BORDER [1649]
            di		; Hyp.cls 1650
            ld sp, (var_hyp_hsp)		; Hyp.cls 1651
    ENDIF		; Hyp.cls 1652
			ret			; end of #asm

asm_1_1659_n:		; #asm, Hyp.cls line 1659 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 1660
            ld sp, (ntc_csp)		; Hyp.cls 1661
            call #BB42              ; KM GET DELAY: H the start delay, L the repeat [1662]
            di		; Hyp.cls 1663
            ld a, h		; Hyp.cls 1664
            call asm_1_1659_n_kr_mul		; Hyp.cls 1665
            ld h, a		; Hyp.cls 1666
            ld a, l		; Hyp.cls 1667
            call asm_1_1659_n_kr_mul		; Hyp.cls 1668
            ld l, a		; Hyp.cls 1669
            call #BB3F              ; KM SET DELAY [1670]
            di		; Hyp.cls 1671
            ld sp, (var_hyp_hsp)		; Hyp.cls 1672
            jr asm_1_1659_n_kr_end		; Hyp.cls 1673
asm_1_1659_n_kr_mul:                             ; A = A x f, 255 at most (0: 256 to the firmware - kept) [1674]
            or a		; Hyp.cls 1675
            ret z		; Hyp.cls 1676
            push hl		; Hyp.cls 1677
            ld e, a		; Hyp.cls 1678
            ld d, 0		; Hyp.cls 1679
            ld hl, 0		; Hyp.cls 1680
            ld a, (var_hyp_keyrep_f)		; Hyp.cls 1681
            ld b, a		; Hyp.cls 1682
asm_1_1659_n_kr_lp:		; Hyp.cls 1683
            add hl, de		; Hyp.cls 1684
            djnz asm_1_1659_n_kr_lp		; Hyp.cls 1685
            ld a, h		; Hyp.cls 1686
            or a		; Hyp.cls 1687
            ld a, l		; Hyp.cls 1688
            pop hl		; Hyp.cls 1689
            ret z		; Hyp.cls 1690
            ld a, 255		; Hyp.cls 1691
            ret		; Hyp.cls 1692
asm_1_1659_n_kr_end:		; Hyp.cls 1693
			ret			; end of #asm

asm_1_1723_n:		; #asm, Hyp.cls line 1723 (normal)
            ld (var_hyp_sps), sp		; Hyp.cls 1724
            ld sp, (ntc_csp)		; Hyp.cls 1725
            call #B903              ; KL U ROM DISABLE: the task's top 16K, not a ROM (Library: [1726]
            di                      ; ROM has the keyword ROM on), while it runs [1727]
            ld (var_hyp_rrom), a		; Hyp.cls 1728
            ld a, 6		; Hyp.cls 1729
            ld (var_hyp_slc), a		; Hyp.cls 1730
            ld a, 1                 ; from BASIC: it has taken the characters (Collected) [1731]
            ld (var_hyp_rclr), a		; Hyp.cls 1732
asm_1_1723_n_rn_again:		; Hyp.cls 1733
            push ix                 ; IX, IY and [1734]
            push iy		; Hyp.cls 1735
            db #08                  ; ex af, af': the alternate registers kept - the [1736]
            exx                     ; firmware's (BC' = its ROM / mode setting); a task [1737]
            push af                 ; may use them [1738]
            push bc		; Hyp.cls 1739
            push de		; Hyp.cls 1740
            push hl		; Hyp.cls 1741
            exx		; Hyp.cls 1742
            db #08		; Hyp.cls 1743
            ld hl, asm_1_1723_n_rn_back		; Hyp.cls 1744
            push hl                 ; where main RAM carries on [1745]
            ld (ntc_bk_sp), sp		; Hyp.cls 1746
            ld a, (var_hyp_rclr)		; Hyp.cls 1747
            ld e, a                 ; E = 1: the bank empties its characters out (BASIC has them) [1748]
            ld a, (var_hyp_ra)		; Hyp.cls 1749
            ld hl, (var_hyp_rhl)		; Hyp.cls 1750
            ld bc, (var_hyp_run_setting)		; Hyp.cls 1751
            jp ntc_bk_out           ; out (c), c: the task's bank; its #0046 lands it [1752]
asm_1_1723_n_rn_back:		; Hyp.cls 1753
            ld (var_hyp_rcnt), ix         ; the characters it collected (the stubs put them in IX) [1754]
            db #08                  ; ex af, af' [1755]
            exx		; Hyp.cls 1756
            pop hl                  ; the alternate registers back [1757]
            pop de		; Hyp.cls 1758
            pop bc		; Hyp.cls 1759
            pop af		; Hyp.cls 1760
            exx		; Hyp.cls 1761
            db #08		; Hyp.cls 1762
            pop iy		; Hyp.cls 1763
            pop ix		; Hyp.cls 1764
            push af                 ; carry: a BDOS call (A = C, DE = DE) [1765]
            push bc		; Hyp.cls 1766
            ld bc, (ntc_rampt)      ; the window's page back [1767]
            out (c), c		; Hyp.cls 1768
            pop bc		; Hyp.cls 1769
            pop af		; Hyp.cls 1770
            jr c, asm_1_1723_n_rn_far		; Hyp.cls 1771
            rst #38                 ; an interrupt stopped the task: the firmware's handler [1772]
            di		; Hyp.cls 1773
            ld hl, var_hyp_slc            ; a time slice is SLICE interrupts: until it is used up the [1774]
            dec (hl)                ; task carries on straight away (no trip through BASIC) [1775]
            jr z, asm_1_1723_n_rn_int		; Hyp.cls 1776
            ld a, (ntc_isldue)      ; ... unless an interrupt class (the system keys) is due [1777]
            or a		; Hyp.cls 1778
            jr nz, asm_1_1723_n_rn_int		; Hyp.cls 1779
            xor a                   ; its characters stay in its bank (and the count goes on) [1780]
            ld (var_hyp_rclr), a		; Hyp.cls 1781
            jp asm_1_1723_n_rn_again		; Hyp.cls 1782
asm_1_1723_n_rn_int:		; Hyp.cls 1783
            ld hl, 0		; Hyp.cls 1784
            jr asm_1_1723_n_rn_end		; Hyp.cls 1785
asm_1_1723_n_rn_far:		; Hyp.cls 1786
            ld (var_hyp_rfn), a		; Hyp.cls 1787
            ld (var_hyp_rde), de		; Hyp.cls 1788
            ld hl, 1		; Hyp.cls 1789
asm_1_1723_n_rn_end:		; Hyp.cls 1790
            ld (var_hyp_run_run), hl		; Hyp.cls 1791
            ld a, (var_hyp_rrom)		; Hyp.cls 1792
            call #B90C              ; KL ROM RESTORE [1793]
            di		; Hyp.cls 1794
            ld sp, (var_hyp_sps)		; Hyp.cls 1795

			ret			; end of #asm

fn_hyp_info:		; function info (asm keyword), Hyp.cls line 1805
            pop hl		; Hyp.cls 1806
            ld a, (hl)		; Hyp.cls 1807
            ld hl, fn_hyp_info_hi_p0		; Hyp.cls 1808
            or a		; Hyp.cls 1809
            jr z, fn_hyp_info_in_e		; Hyp.cls 1810
            ld hl, fn_hyp_info_hi_p0e - fn_hyp_info_hi_p0		; Hyp.cls 1811
            dec a		; Hyp.cls 1812
            jr z, fn_hyp_info_in_e		; Hyp.cls 1813
            ld hl, fn_hyp_info_sb_img		; Hyp.cls 1814
            dec a		; Hyp.cls 1815
            jr z, fn_hyp_info_in_e		; Hyp.cls 1816
            ld hl, fn_hyp_info_sb_end - fn_hyp_info_sb_start		; Hyp.cls 1817
            dec a		; Hyp.cls 1818
            jr z, fn_hyp_info_in_e		; Hyp.cls 1819
            ld hl, fn_hyp_info_sb_init		; Hyp.cls 1820
            dec a		; Hyp.cls 1821
            jr z, fn_hyp_info_in_e		; Hyp.cls 1822
            ld hl, fn_hyp_info_sb_rest                      ; 5: an interrupt frame's resume point (SlotFrame) [1823]
            dec a		; Hyp.cls 1824
            jr z, fn_hyp_info_in_e		; Hyp.cls 1825
            ld hl, fn_hyp_info_sb_far                       ; 6: a call frame's [1826]
fn_hyp_info_in_e:		; Hyp.cls 1827
            ex de, hl		; Hyp.cls 1828
            pop hl		; Hyp.cls 1829
            ld (hl), e		; Hyp.cls 1830
            inc hl		; Hyp.cls 1831
            ld (hl), d		; Hyp.cls 1832
            ret		; Hyp.cls 1833

			ret			; end of #asm

asm_1_2405_n:		; #asm, Hyp.cls line 2405 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 2406
            ld sp, (ntc_csp)		; Hyp.cls 2407
            ld a, (var_hyp_vdu_on)		; Hyp.cls 2408
            or a		; Hyp.cls 2409
            jr z, asm_1_2405_n_vd_off		; Hyp.cls 2410
            call #BB54              ; TXT VDU ENABLE [2411]
            jr asm_1_2405_n_vd_done		; Hyp.cls 2412
asm_1_2405_n_vd_off:		; Hyp.cls 2413
            call #BB57              ; TXT VDU DISABLE [2414]
asm_1_2405_n_vd_done:		; Hyp.cls 2415
            di		; Hyp.cls 2416
            ld sp, (var_hyp_hsp)		; Hyp.cls 2417
			ret			; end of #asm

asm_1_2437_n:		; #asm, Hyp.cls line 2437 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 2438
            ld sp, (ntc_csp)		; Hyp.cls 2439
            ld (asm_1_2437_n_fl_ix), ix		; Hyp.cls 2440
            ld (asm_1_2437_n_fl_iy), iy		; Hyp.cls 2441
            ld a, 255		; Hyp.cls 2442
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 2443
            ld a, (var_hyp_filecall_slot)		; Hyp.cls 2444
            ld (asm_1_2437_n_fl_slot), a		; Hyp.cls 2445
            ld a, (var_hyp_filecall_f)		; Hyp.cls 2446
            cp 99		; Hyp.cls 2447
            jp z, asm_1_2437_n_fl_inst		; Hyp.cls 2448
            IF NTC_ROMLIB = 0		; Hyp.cls 2449
; the RAM discs' driver (RAMDISC.CYB's, in a page of its own at #4000) sees the call first:
; carry - it was one of its drives' (HL the answer), else on to the disc ROM. It gets IX = the
; call (f, fcb, slot, setting, dma, drive, buf; 100-105: drive = the hypervisor's drive), at
; #4003 a jump to fl_dx (its copies: it runs in the window, so can't switch it itself), at
; #4006 its page's RAM setting
            ASSERT var_hyp_filecall_buf - var_hyp_filecall_f = 12, "FileCall's parameters, one after another"		; Hyp.cls 2455
            ld a, (var_hyp_drs + 1)		; Hyp.cls 2456
            or a		; Hyp.cls 2457
            jr z, asm_1_2437_n_fl_nodrv		; Hyp.cls 2458
            di		; Hyp.cls 2459
            ld a, (var_hyp_filecall_f)		; Hyp.cls 2460
            cp 100		; Hyp.cls 2461
            jr c, asm_1_2437_n_fl_dr_go		; Hyp.cls 2462
            cp 106		; Hyp.cls 2463
            jr nc, asm_1_2437_n_fl_dr_go		; Hyp.cls 2464
            ld hl, (var_hyp_hdr)		; Hyp.cls 2465
            ld (var_hyp_filecall_drive), hl		; Hyp.cls 2466
asm_1_2437_n_fl_dr_go:		; Hyp.cls 2467
            ld bc, (var_hyp_drs)		; Hyp.cls 2468
            out (c), c		; Hyp.cls 2469
            ld hl, asm_1_2437_n_fl_dx		; Hyp.cls 2470
            ld (#4004), hl		; Hyp.cls 2471
            ld hl, (var_hyp_drs)		; Hyp.cls 2472
            ld (#4006), hl		; Hyp.cls 2473
            ld ix, var_hyp_filecall_f		; Hyp.cls 2474
            call #4000		; Hyp.cls 2475
            jr nc, asm_1_2437_n_fl_nodrv		; Hyp.cls 2476
            ld (asm_1_2437_n_fl_res16), hl		; Hyp.cls 2477
            ld a, 1		; Hyp.cls 2478
            ld (asm_1_2437_n_fl_r16), a		; Hyp.cls 2479
            jp asm_1_2437_n_fl_done		; Hyp.cls 2480
; fl_dx - A bytes (1-128) from HL to DE through dxb: IX = HL's RAM setting, IY = DE's (0:
; main RAM, no switch); the driver's page back in the window after. HL, DE on past them
asm_1_2437_n_fl_dx:		; Hyp.cls 2483
            ld (asm_1_2437_n_fl_dxn), a		; Hyp.cls 2484
            push de		; Hyp.cls 2485
            ld de, (var_hyp_dxb)		; Hyp.cls 2486
            push ix		; Hyp.cls 2487
            pop bc		; Hyp.cls 2488
            inc b		; Hyp.cls 2489
            dec b		; Hyp.cls 2490
            jr z, asm_1_2437_n_fl_dx1		; Hyp.cls 2491
            out (c), c		; Hyp.cls 2492
asm_1_2437_n_fl_dx1:		; Hyp.cls 2493
            ld c, a		; Hyp.cls 2494
            ld b, 0		; Hyp.cls 2495
            ldir		; Hyp.cls 2496
            pop de		; Hyp.cls 2497
            push hl		; Hyp.cls 2498
            push iy		; Hyp.cls 2499
            pop bc		; Hyp.cls 2500
            inc b		; Hyp.cls 2501
            dec b		; Hyp.cls 2502
            jr z, asm_1_2437_n_fl_dx2		; Hyp.cls 2503
            out (c), c		; Hyp.cls 2504
asm_1_2437_n_fl_dx2:		; Hyp.cls 2505
            ld hl, (var_hyp_dxb)		; Hyp.cls 2506
            ld a, (asm_1_2437_n_fl_dxn)		; Hyp.cls 2507
            ld c, a		; Hyp.cls 2508
            ld b, 0		; Hyp.cls 2509
            ldir		; Hyp.cls 2510
            pop hl		; Hyp.cls 2511
            ld bc, (var_hyp_drs)		; Hyp.cls 2512
            out (c), c		; Hyp.cls 2513
            ret		; Hyp.cls 2514
asm_1_2437_n_fl_dxn:     db 0		; Hyp.cls 2515
asm_1_2437_n_fl_nodrv:		; Hyp.cls 2516
            ENDIF		; Hyp.cls 2517
            di		; Hyp.cls 2518
            ld bc, (var_hyp_hps)          ; the rest runs in the hypervisor's page (window data from [2519]
            out (c), c              ; #5300: fp_go) [2520]
            call asm_1_2437_n_fp_go		; Hyp.cls 2521
            jp asm_1_2437_n_fl_done		; Hyp.cls 2522
; 99: the window data (#5300 to fp_end: the bank image, the page code) copied from main RAM's
; own #4000-#7FFF (where the file put it) into the hypervisor's page, through buf; once, at the
; start, before anything else uses main RAM's #4000-#7FFF
asm_1_2437_n_fl_inst:		; Hyp.cls 2526
            ld hl, #5300		; Hyp.cls 2527
asm_1_2437_n_fl_in_lp:		; Hyp.cls 2528
            push hl		; Hyp.cls 2529
            ld bc, #7FC0            ; main RAM's own [2530]
            out (c), c		; Hyp.cls 2531
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 2532
            ld bc, 128		; Hyp.cls 2533
            ldir		; Hyp.cls 2534
            ld bc, (var_hyp_hps)		; Hyp.cls 2535
            out (c), c		; Hyp.cls 2536
            pop de		; Hyp.cls 2537
            push de		; Hyp.cls 2538
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 2539
            ld bc, 128		; Hyp.cls 2540
            ldir		; Hyp.cls 2541
            pop hl		; Hyp.cls 2542
            ld bc, 128		; Hyp.cls 2543
            add hl, bc		; Hyp.cls 2544
            ld de, asm_1_2437_n_fp_end		; Hyp.cls 2545
            or a		; Hyp.cls 2546
            sbc hl, de		; Hyp.cls 2547
            add hl, de		; Hyp.cls 2548
            jr c, asm_1_2437_n_fl_in_lp		; Hyp.cls 2549
            xor a		; Hyp.cls 2550
            ld (asm_1_2437_n_fl_res), a		; Hyp.cls 2551
            jp asm_1_2437_n_fl_done		; Hyp.cls 2552
; ---- what the page code can't do itself (it runs in the window): switch the window to a slot's
; page and back. Each puts the hypervisor's page back in the window
asm_1_2437_n_fl_sel:                             ; the slot's page holding HL in the window: HL = there [2555]
            push de		; Hyp.cls 2556
            ld a, h		; Hyp.cls 2557
            rlca		; Hyp.cls 2558
            rlca		; Hyp.cls 2559
            and 3		; Hyp.cls 2560
            add a, 4		; Hyp.cls 2561
            ld e, a		; Hyp.cls 2562
            ld bc, (var_hyp_filecall_setting)		; Hyp.cls 2563
            ld a, c		; Hyp.cls 2564
            and #F8		; Hyp.cls 2565
            or e		; Hyp.cls 2566
            ld c, a		; Hyp.cls 2567
            out (c), c		; Hyp.cls 2568
            ld a, h		; Hyp.cls 2569
            and #3F		; Hyp.cls 2570
            or #40		; Hyp.cls 2571
            ld h, a		; Hyp.cls 2572
            pop de		; Hyp.cls 2573
            ret		; Hyp.cls 2574
asm_1_2437_n_fl_peek:                            ; A = the slot's byte at HL (BC, DE, HL kept) [2575]
            push bc		; Hyp.cls 2576
            push hl		; Hyp.cls 2577
            call asm_1_2437_n_fl_sel		; Hyp.cls 2578
            ld a, (hl)		; Hyp.cls 2579
asm_1_2437_n_fl_pk_back:		; Hyp.cls 2580
            ld bc, (var_hyp_hps)		; Hyp.cls 2581
            out (c), c		; Hyp.cls 2582
            pop hl		; Hyp.cls 2583
            pop bc		; Hyp.cls 2584
            ret		; Hyp.cls 2585
asm_1_2437_n_fl_poke:                            ; the slot's byte at HL = A (BC, DE, HL kept) [2586]
            push bc		; Hyp.cls 2587
            push hl		; Hyp.cls 2588
            push af		; Hyp.cls 2589
            call asm_1_2437_n_fl_sel		; Hyp.cls 2590
            pop af		; Hyp.cls 2591
            ld (hl), a		; Hyp.cls 2592
            jr asm_1_2437_n_fl_pk_back		; Hyp.cls 2593
asm_1_2437_n_fl_toslot:                          ; BC bytes from DE (main RAM) to the slot's HL (all in one of [2594]
            push bc                 ; its pages: fl_fits) [2595]
            call asm_1_2437_n_fl_sel		; Hyp.cls 2596
            pop bc		; Hyp.cls 2597
            ex de, hl		; Hyp.cls 2598
            ldir		; Hyp.cls 2599
            jr asm_1_2437_n_fl_blk_back		; Hyp.cls 2600
asm_1_2437_n_fl_fromslot:                        ; BC bytes from the slot's HL (in one page) to DE (main RAM) [2601]
            push bc		; Hyp.cls 2602
            call asm_1_2437_n_fl_sel		; Hyp.cls 2603
            pop bc		; Hyp.cls 2604
            ldir		; Hyp.cls 2605
asm_1_2437_n_fl_blk_back:		; Hyp.cls 2606
            ld bc, (var_hyp_hps)		; Hyp.cls 2607
            out (c), c		; Hyp.cls 2608
            ret		; Hyp.cls 2609
asm_1_2437_n_fl_done:		; Hyp.cls 2610
            di		; Hyp.cls 2611
            ld bc, (ntc_rampt)      ; the page that was in the window back [2612]
            out (c), c		; Hyp.cls 2613
            ld a, (asm_1_2437_n_fl_res)		; Hyp.cls 2614
            ld l, a		; Hyp.cls 2615
            ld h, 0		; Hyp.cls 2616
            ld a, (asm_1_2437_n_fl_r16)		; Hyp.cls 2617
            or a		; Hyp.cls 2618
            jr z, asm_1_2437_n_fl_d8		; Hyp.cls 2619
            ld hl, (asm_1_2437_n_fl_res16)		; Hyp.cls 2620
            xor a		; Hyp.cls 2621
            ld (asm_1_2437_n_fl_r16), a		; Hyp.cls 2622
asm_1_2437_n_fl_d8:		; Hyp.cls 2623
            ld (var_hyp_filecall_filecall), hl		; Hyp.cls 2624
            ld ix, (asm_1_2437_n_fl_ix)		; Hyp.cls 2625
            ld iy, (asm_1_2437_n_fl_iy)		; Hyp.cls 2626
            ld sp, (var_hyp_hsp)		; Hyp.cls 2627
            jp asm_1_2437_n_fl_exit		; Hyp.cls 2628
asm_1_2437_n_fl_ix:      dw 0		; Hyp.cls 2629
asm_1_2437_n_fl_iy:      dw 0		; Hyp.cls 2630
asm_1_2437_n_fl_res:     db 0		; Hyp.cls 2631
asm_1_2437_n_fl_r16:     db 0                    ; 1: the result is fl_res16 [2632]
asm_1_2437_n_fl_res16:   dw 0		; Hyp.cls 2633
asm_1_2437_n_fl_slot:    db 0		; Hyp.cls 2634
; (main RAM: the page code calls them - no room left in the page)
asm_1_2437_n_fl_isin:                            ; Z: the file being read is this slot's, this FCB [2636]
            ld a, (var_hyp_fin)		; Hyp.cls 2637
            ld hl, asm_1_2437_n_fl_infcb		; Hyp.cls 2638
            jr asm_1_2437_n_fl_is		; Hyp.cls 2639
asm_1_2437_n_fl_isout:		; Hyp.cls 2640
            ld a, (var_hyp_fout)		; Hyp.cls 2641
            ld hl, asm_1_2437_n_fl_outfcb		; Hyp.cls 2642
asm_1_2437_n_fl_is:                              ; (its FCB: the one it was opened with - or, the first [2643]
            ld b, a                 ; call after with another, that one: a program's own copy [2644]
            ld a, (asm_1_2437_n_fl_slot)         ; of it, BBC BASIC's channels) [2645]
            cp b		; Hyp.cls 2646
            ret nz		; Hyp.cls 2647
            ld e, (hl)		; Hyp.cls 2648
            inc hl		; Hyp.cls 2649
            ld d, (hl)		; Hyp.cls 2650
            inc hl		; Hyp.cls 2651
            push hl		; Hyp.cls 2652
            call asm_1_2437_n_fl_cmpf		; Hyp.cls 2653
            pop de		; Hyp.cls 2654
            ret z		; Hyp.cls 2655
            ld a, (de)              ; (the open's FCB still: this one from now on - unless it [2656]
            xor 1                   ; is the other file's: a program reading the record it [2657]
            ret nz                  ; writes, through that file's FCB) [2658]
            push de		; Hyp.cls 2659
            ld a, (var_hyp_fin)		; Hyp.cls 2660
            ld de, (asm_1_2437_n_fl_infcb)		; Hyp.cls 2661
            call asm_1_2437_n_fl_oth		; Hyp.cls 2662
            jr z, asm_1_2437_n_fl_is_no		; Hyp.cls 2663
            ld a, (var_hyp_fout)		; Hyp.cls 2664
            ld de, (asm_1_2437_n_fl_outfcb)		; Hyp.cls 2665
            call asm_1_2437_n_fl_oth		; Hyp.cls 2666
asm_1_2437_n_fl_is_no:		; Hyp.cls 2667
            pop de		; Hyp.cls 2668
            jr nz, asm_1_2437_n_fl_is_re		; Hyp.cls 2669
            inc a                   ; (NZ: not this one) [2670]
            ret		; Hyp.cls 2671
asm_1_2437_n_fl_is_re:		; Hyp.cls 2672
            xor a		; Hyp.cls 2673
            ld (de), a		; Hyp.cls 2674
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 2675
            ex de, hl		; Hyp.cls 2676
            dec hl		; Hyp.cls 2677
            ld (hl), d		; Hyp.cls 2678
            dec hl		; Hyp.cls 2679
            ld (hl), e		; Hyp.cls 2680
            ret		; Hyp.cls 2681
asm_1_2437_n_fl_oth:                             ; Z: the slot's file (A: fin / fout), its FCB DE the call's [2682]
            ld b, a		; Hyp.cls 2683
            ld a, (asm_1_2437_n_fl_slot)		; Hyp.cls 2684
            cp b		; Hyp.cls 2685
            ret nz		; Hyp.cls 2686
asm_1_2437_n_fl_cmpf:                            ; Z: the call's FCB is DE [2687]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 2688
            or a		; Hyp.cls 2689
            sbc hl, de		; Hyp.cls 2690
            ret		; Hyp.cls 2691
asm_1_2437_n_fl_exit:		; Hyp.cls 4002
			ret			; end of #asm

asm_1_4014_n:		; #asm, Hyp.cls line 4014 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 4015
            ld sp, (ntc_csp)		; Hyp.cls 4016
            ld bc, (var_hyp_hps)          ; (the buffers: the hypervisor's page) [4017]
            out (c), c		; Hyp.cls 4018
            ld a, (var_hyp_fileshut_slot)		; Hyp.cls 4019
            ld b, a		; Hyp.cls 4020
            ld a, (var_hyp_fin)		; Hyp.cls 4021
            cp b		; Hyp.cls 4022
            jr nz, asm_1_4014_n_fs_out		; Hyp.cls 4023
            xor a		; Hyp.cls 4024
            ld (var_hyp_fin), a		; Hyp.cls 4025
            push bc		; Hyp.cls 4026
            call #BC7A              ; CAS IN CLOSE [4027]
            di		; Hyp.cls 4028
            pop bc		; Hyp.cls 4029
asm_1_4014_n_fs_out:		; Hyp.cls 4030
            ld a, (var_hyp_fout)		; Hyp.cls 4031
            cp b		; Hyp.cls 4032
            jr nz, asm_1_4014_n_fs_done		; Hyp.cls 4033
            xor a		; Hyp.cls 4034
            ld (var_hyp_fout), a		; Hyp.cls 4035
            call #BC8F              ; CAS OUT CLOSE [4036]
            di		; Hyp.cls 4037
asm_1_4014_n_fs_done:		; Hyp.cls 4038
            ld bc, (ntc_rampt)		; Hyp.cls 4039
            out (c), c		; Hyp.cls 4040
            ld sp, (var_hyp_hsp)		; Hyp.cls 4041
			ret			; end of #asm

fn_hyp_usesvc:		; sub usesvc (asm keyword), Hyp.cls line 4067
            ld hl, (ntc_rampt)		; Hyp.cls 4068
            ld (var_hyp_svp), hl		; Hyp.cls 4069
			ret			; end of #asm

asm_1_4086_n:		; #asm, Hyp.cls line 4086 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 4087
            ld sp, (ntc_csp)		; Hyp.cls 4088
            ld (asm_1_4086_n_sv_ix), ix		; Hyp.cls 4089
            ld (asm_1_4086_n_sv_iy), iy		; Hyp.cls 4090
            di		; Hyp.cls 4091
            ld a, (var_hyp_svc_t)		; Hyp.cls 4092
            or a		; Hyp.cls 4093
            jr z, asm_1_4086_n_sv_inst		; Hyp.cls 4094
            ld bc, (var_hyp_svp)		; Hyp.cls 4095
            out (c), c		; Hyp.cls 4096
            call asm_1_4086_n_sv_go              ; (in the service page) A = the answer [4097]
asm_1_4086_n_sv_back:		; Hyp.cls 4098
            di		; Hyp.cls 4099
            ld l, a		; Hyp.cls 4100
            ld h, 0		; Hyp.cls 4101
            ld (var_hyp_svc_svc), hl		; Hyp.cls 4102
            ld bc, (ntc_rampt)      ; the page that was in the window back [4103]
            out (c), c		; Hyp.cls 4104
            ld ix, (asm_1_4086_n_sv_ix)		; Hyp.cls 4105
            ld iy, (asm_1_4086_n_sv_iy)		; Hyp.cls 4106
            ld sp, (var_hyp_hsp)		; Hyp.cls 4107
            jp asm_1_4086_n_sv_exit		; Hyp.cls 4108
asm_1_4086_n_sv_inst:		; Hyp.cls 4109
            ld hl, #6000		; Hyp.cls 4110
asm_1_4086_n_sv_in_lp:		; Hyp.cls 4111
            push hl		; Hyp.cls 4112
            ld bc, #7FC0            ; main RAM's own [4113]
            out (c), c		; Hyp.cls 4114
            ld de, (var_hyp_svc_buf)		; Hyp.cls 4115
            ld bc, 128		; Hyp.cls 4116
            ldir		; Hyp.cls 4117
            ld bc, (var_hyp_svp)		; Hyp.cls 4118
            out (c), c		; Hyp.cls 4119
            pop de		; Hyp.cls 4120
            push de		; Hyp.cls 4121
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 4122
            ld bc, 128		; Hyp.cls 4123
            ldir		; Hyp.cls 4124
            pop hl		; Hyp.cls 4125
            ld bc, 128		; Hyp.cls 4126
            add hl, bc		; Hyp.cls 4127
            ld de, asm_1_4086_n_sv_end		; Hyp.cls 4128
            or a		; Hyp.cls 4129
            sbc hl, de		; Hyp.cls 4130
            add hl, de		; Hyp.cls 4131
            jr c, asm_1_4086_n_sv_in_lp		; Hyp.cls 4132
            xor a		; Hyp.cls 4133
            jr asm_1_4086_n_sv_back		; Hyp.cls 4134
asm_1_4086_n_sv_ix:      dw 0		; Hyp.cls 4135
asm_1_4086_n_sv_iy:      dw 0		; Hyp.cls 4136
; sv_dx - A bytes (1-128) from HL to DE through buf: IX = HL's RAM setting, IY = DE's (0: none -
; main RAM outside the window); the service page back in the window after. HL, DE on past them
asm_1_4086_n_sv_dx:		; Hyp.cls 4139
            ld (asm_1_4086_n_sv_dxn), a		; Hyp.cls 4140
            push de		; Hyp.cls 4141
            ld de, (var_hyp_svc_buf)		; Hyp.cls 4142
            push ix		; Hyp.cls 4143
            pop bc		; Hyp.cls 4144
            inc b		; Hyp.cls 4145
            dec b		; Hyp.cls 4146
            jr z, asm_1_4086_n_sv_dx1		; Hyp.cls 4147
            out (c), c		; Hyp.cls 4148
asm_1_4086_n_sv_dx1:		; Hyp.cls 4149
            ld c, a		; Hyp.cls 4150
            ld b, 0		; Hyp.cls 4151
            ldir		; Hyp.cls 4152
            pop de		; Hyp.cls 4153
            push hl		; Hyp.cls 4154
            push iy		; Hyp.cls 4155
            pop bc		; Hyp.cls 4156
            inc b		; Hyp.cls 4157
            dec b		; Hyp.cls 4158
            jr z, asm_1_4086_n_sv_dx2		; Hyp.cls 4159
            out (c), c		; Hyp.cls 4160
asm_1_4086_n_sv_dx2:		; Hyp.cls 4161
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 4162
            ld a, (asm_1_4086_n_sv_dxn)		; Hyp.cls 4163
            ld c, a		; Hyp.cls 4164
            ld b, 0		; Hyp.cls 4165
            ldir		; Hyp.cls 4166
            pop hl		; Hyp.cls 4167
            ld bc, (var_hyp_svp)		; Hyp.cls 4168
            out (c), c		; Hyp.cls 4169
            ret		; Hyp.cls 4170
asm_1_4086_n_sv_dxn:     db 0		; Hyp.cls 4171
asm_1_4086_n_pt_xor:                             ; the checkerboard XORed at pox, poy - in main RAM (the service [4172]
                                    ; page calls it: the screen is at #4000, where its page is)
            ld bc, (ntc_rampt)      ; main RAM in the window: the screen [4174]
            out (c), c		; Hyp.cls 4175
            ld a, (var_hyp_poy)		; Hyp.cls 4176
            ld e, a		; Hyp.cls 4177
            ld d, 0		; Hyp.cls 4178
            ld hl, 0		; Hyp.cls 4179
            ld a, (var_hyp_scc)		; Hyp.cls 4180
            ld b, 8		; Hyp.cls 4181
asm_1_4086_n_pt_mul:		; Hyp.cls 4182
            add hl, hl		; Hyp.cls 4183
            rlca		; Hyp.cls 4184
            jr nc, asm_1_4086_n_pt_mn		; Hyp.cls 4185
            add hl, de		; Hyp.cls 4186
asm_1_4086_n_pt_mn:		; Hyp.cls 4187
            djnz asm_1_4086_n_pt_mul		; Hyp.cls 4188
            ld a, (var_hyp_pox)		; Hyp.cls 4189
            ld e, a		; Hyp.cls 4190
            add hl, de		; Hyp.cls 4191
            ld de, (var_hyp_sco)		; Hyp.cls 4192
            add hl, de		; Hyp.cls 4193
            ld a, h		; Hyp.cls 4194
            and #07		; Hyp.cls 4195
            or #40		; Hyp.cls 4196
            ld h, a		; Hyp.cls 4197
            ld b, 4		; Hyp.cls 4198
asm_1_4086_n_pt_ln:		; Hyp.cls 4199
            ld a, (hl)		; Hyp.cls 4200
            xor #AA		; Hyp.cls 4201
            ld (hl), a		; Hyp.cls 4202
            ld a, h		; Hyp.cls 4203
            add a, 8		; Hyp.cls 4204
            ld h, a		; Hyp.cls 4205
            ld a, (hl)		; Hyp.cls 4206
            xor #55		; Hyp.cls 4207
            ld (hl), a		; Hyp.cls 4208
            ld a, h		; Hyp.cls 4209
            add a, 8		; Hyp.cls 4210
            ld h, a		; Hyp.cls 4211
            djnz asm_1_4086_n_pt_ln		; Hyp.cls 4212
            ld bc, (var_hyp_svp)          ; the service page back [4213]
            out (c), c		; Hyp.cls 4214
            ret		; Hyp.cls 4215
asm_1_4086_n_sv_exit:		; Hyp.cls 6050
			ret			; end of #asm

asm_1_6062_n:		; #asm, Hyp.cls line 6062 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 6063
            ld sp, (ntc_csp)		; Hyp.cls 6064
            ld (asm_1_6062_n_dv_ix), ix		; Hyp.cls 6065
            ld (asm_1_6062_n_dv_iy), iy		; Hyp.cls 6066
            ld hl, 0		; Hyp.cls 6067
            ld (var_hyp_drive_drive), hl		; Hyp.cls 6068
            ld hl, (var_hyp_drive_letter)		; Hyp.cls 6069
            ld (var_hyp_hdr), hl		; Hyp.cls 6070
            IF NTC_ROMLIB = 0		; Hyp.cls 6071
            ld a, (var_hyp_drs + 1)		; Hyp.cls 6072
            or a		; Hyp.cls 6073
            jr z, asm_1_6062_n_dv_rsx		; Hyp.cls 6074
            ld (asm_1_6062_n_dv_blk + 2), hl		; Hyp.cls 6075
            di		; Hyp.cls 6076
            ld bc, (var_hyp_drs)		; Hyp.cls 6077
            out (c), c		; Hyp.cls 6078
            ld ix, asm_1_6062_n_dv_blk		; Hyp.cls 6079
            call #4000		; Hyp.cls 6080
            ld bc, (ntc_rampt)		; Hyp.cls 6081
            out (c), c		; Hyp.cls 6082
            jr nc, asm_1_6062_n_dv_rsx		; Hyp.cls 6083
            ld hl, -1		; Hyp.cls 6084
            ld (var_hyp_drive_drive), hl		; Hyp.cls 6085
            jr asm_1_6062_n_dv_done		; Hyp.cls 6086
asm_1_6062_n_dv_blk:     dw 114, 0, 0, 0, 0, 0, 0		; Hyp.cls 6087
            ENDIF		; Hyp.cls 6088
asm_1_6062_n_dv_rsx:		; Hyp.cls 6089
            ld a, (var_hyp_drive_letter)		; Hyp.cls 6090
            or #80                  ; a one letter command name: its last letter + #80 [6091]
            ld (asm_1_6062_n_dv_nm), a		; Hyp.cls 6092
            ld hl, asm_1_6062_n_dv_nm		; Hyp.cls 6093
            call #BCD4              ; KL FIND COMMAND: carry = found, C = its ROM, HL = its address [6094]
            di		; Hyp.cls 6095
            jr nc, asm_1_6062_n_dv_done		; Hyp.cls 6096
            xor a                   ; no parameters [6097]
            call #001B              ; KL FAR PCALL [6098]
            di		; Hyp.cls 6099
            ld hl, -1		; Hyp.cls 6100
            ld (var_hyp_drive_drive), hl		; Hyp.cls 6101
            jr asm_1_6062_n_dv_done		; Hyp.cls 6102
asm_1_6062_n_dv_nm:      db 0		; Hyp.cls 6103
asm_1_6062_n_dv_ix:      dw 0		; Hyp.cls 6104
asm_1_6062_n_dv_iy:      dw 0		; Hyp.cls 6105
asm_1_6062_n_dv_done:		; Hyp.cls 6106
            ld ix, (asm_1_6062_n_dv_ix)		; Hyp.cls 6107
            ld iy, (asm_1_6062_n_dv_iy)		; Hyp.cls 6108
            ld sp, (var_hyp_hsp)		; Hyp.cls 6109
			ret			; end of #asm

			ASSERT $ <= #4000, "Option HighCode: the start code, the library's code and the Option Place classes must fit below #4000"
; ---- the rest of the code: below #4000 as far as it goes, then #C000-#FFFF (in the file round the
;      window data, at the same offsets), then from #8000 with the data
ntc_hph		defl 0			; where the code goes now: 0 below #4000, 1 #C000 up to the window data, 2 after it, 3 from #8000
			IF (ntc_hph == 0) && ($ + (ntc_hg0_e - ntc_hg0) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg0_e - ntc_hg0) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg0_e - ntc_hg0) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg0:
; ============================================================
; Main Thread
; ============================================================

main_thread:
			dw kw_bssinit, ntc_bss, ntc_bss_size		; the arrays: do they fit, clear them

			; Main.bas 99: Hyp.Vdu 0                         ' the firmware's text off (TXT VDU DISABLE): AMSDOS says "NAME.CYB not
			dw p_hyp_vdu_c, lit_0

			; Main.bas 101: Poke &HBE78, &HFF                 ' AMSDOS's disc error messages off: with AMSDOS in (UniDOS's DFA:/DFB:)
			dw kw_ltolptr8, 255, -16776

			; Main.bas 104: k = Memory.Banks()
			dw fn_memory_banks, var_k

			; Main.bas 105: If k < 4 Then Mode 2 : Hyp.Vdu 1 : Print "CyborgOS needs 320K (a 256K expansion) or more" : End
			dw kw_scpltvl, var_k, 4
			dw kw_goto_iffalse_n, if1_1
			dw kw_model, 2
			dw p_hyp_vdu_c, lit_1
			dw kw_printstrvar, str0
			dw kw_printnl
			dw kw_printnl0
			dw kw_printstrvar, str1
			dw kw_waitkey
			dw kw_stop
if1_1:

			; Main.bas 106: ns = k \ 2                                      ' half the banks are slots (the first bank never:
			dw kw_divvl, var_k, 2, var_ns

			; Main.bas 107: If ns > MAXS Then ns = MAXS                     ' its pages are the hypervisor's)
			dw kw_scpgtvl, var_ns, 20
			dw kw_goto_iffalse_n, if2_1
			dw kw_ltov, 20, var_ns
if2_1:

			; Main.bas 108: Hot.Slots ns                                    ' (more than 10: Control + a number twice is 11-20)
			dw p_hot_slots_c, var_ns

			; Main.bas 112: i = Memory.AllocPage(Memory.TypeUser)           ' (page 1)
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 113: hp = Memory.AllocPage(Memory.TypeUser)          ' bank 1's page 0 (C4): the disc buffers ...
			dw fn_memory_allocpage, lit_85, var_hp

			; Main.bas 114: Memory.SelectPage hp
			dw fn_memory_selectpage, var_hp, var_memory_selectpage_selectpage

			; Main.bas 115: Hyp.UsePage                                     ' (its RAM setting, for Hyp.FileCall)
			dw fn_hyp_usepage

			; Main.bas 116: Hyp.FontInit                                    ' (the font into it, at #5000)
			dw fn_hyp_fontinit

			; Main.bas 119: i = Memory.AllocPage(Memory.TypeUser)           ' bank 1's page 1 (C5): the services (Hyp.Svc: BDOS
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 120: Memory.SelectPage i                             ' 131 ops 10-15), out of main RAM
			dw fn_memory_selectpage, var_i, var_memory_selectpage_selectpage

			; Main.bas 121: Hyp.UseSvc
			dw fn_hyp_usesvc

			; Main.bas 122: Hyp.SvcVars VarPtr(st), VarPtr(sg), VarPtr(ns), VarPtr(front), VarPtr(dp)
			dw p_hyp_svcvars_c, vp_arr_st, vp_arr_sg, vp_var_ns, vp_var_front, vp_var_dp

			; Main.bas 124: i = Hyp.FileCall(99, 0, 0, 0, 0, 0, VarPtr(rb))  ' (the bank image and FileCall's page code into it,
			dw p_hyp_filecall_c, lit_99, lit_0, lit_0, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 129: i = Hyp.Svc(0, 0, 0, VarPtr(rb))                ' (the services' code into the service page: #6000 on)
			dw p_hyp_svc_c, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_i

			; Main.bas 131: Mode 2                                          ' (the screen is main RAM's #4000-#7FFF: cleared only now,
			dw kw_model, 2

			; Main.bas 133: For i = 1 To ns
			dw kw_ltov, 1, var_i
			dw kw_vtov, var_ns, for3_l
			dw kw_forupv_n, var_i, for3_l, for3_e
for3_t:

			; Main.bas 134: bk(i) = Memory.AllocBank()
			dw fn_memory_allocbank, var_memory_allocbank_allocbank
			dw kw_aset, arr_bk, var_i, var_memory_allocbank_allocbank

			; Main.bas 135: Memory.SelectPage Memory.BankPage(bk(i), 0)
			dw kw_aget, arr_bk, var_i, tmp0
			dw p_memory_bankpage_c, tmp0, lit_0
			dw kw_vtov, var_memory_bankpage_bankpage, tmp0
			dw fn_memory_selectpage, tmp0, var_memory_selectpage_selectpage

			; Main.bas 136: sg(i) = Hyp.Setting()
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_aset, arr_sg, var_i, var_hyp_setting_setting

			; Main.bas 137: wp(i) = (sg(i) And &HFFF8) Or 1                ' its page 3 (#C000-#FFFF: OBUF, the console) at #C000 (layout 1: the screen at #4000 stays)
			dw kw_aget, arr_sg, var_i, tmp1
			dw kw_andvl, tmp1, -8, tmp1
			dw kw_orvl, tmp1, 1, tmp1
			dw kw_aset, arr_wp, var_i, tmp1

			; Main.bas 139: wk(i) = -1
			dw kw_asetl, arr_wk, var_i, -1

			; Main.bas 145: Next
			dw kw_next1v_n, var_i, for3_l, for3_t
for3_e:

			; Main.bas 148: ob = Space$(82)
			dw kw_strspace, var_ob, lit_82

			; Main.bas 149: front = 1
			dw kw_ltov, 1, var_front

			; Main.bas 150: OpenSlot 1
			dw p_openslot_c, lit_1

			; Main.bas 153: a = ""
			dw kw_strcpy, var_a, str2

			; Main.bas 154: If Peek(&HBE80) = 67 And Peek(&HBE81) = 89 And Peek(&HBE82) = 66 And Peek(&HBE83) = 32 Then
			dw kw_lptrtov8, -16768, tmp0
			dw kw_cpeqvl, tmp0, 67
			dw kw_ftov, tmp0
			dw kw_lptrtov8, -16767, tmp1
			dw kw_cpeqvl, tmp1, 89
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_lptrtov8, -16766, tmp1
			dw kw_cpeqvl, tmp1, 66
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_lptrtov8, -16765, tmp1
			dw kw_cpeqvl, tmp1, 32
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if4_1

			; Main.bas 155: i = &HBE84
			dw kw_ltov, -16764, var_i

			; Main.bas 156: Do While Peek(i) <> 0 And i < &HBEC0
do5_t:
			dw kw_vptrtov8, var_i, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_i, -16704
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do5_e

			; Main.bas 157: a = a + Chr$(Peek(i))
			dw kw_vptrtov8, var_i, tmp1
			dw kw_strchr, stmp1, tmp1
			dw kw_strcat, var_a, stmp1

			; Main.bas 158: i = i + 1
			dw kw_inc, var_i

			; Main.bas 159: Loop
			dw do5_t_go
do5_e:

			; Main.bas 160: a = UCase$(a)
			dw kw_strucase, stmp0, var_a
			dw kw_strcpy, var_a, stmp0

			; Main.bas 161: End If
if4_1:

			; Main.bas 162: i = InStr(a, " KEYREP ")
			dw kw_strinstr, lit_1, var_a, str3, var_i

			; Main.bas 163: If i > 0 Then
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if6_1

			; Main.bas 164: k = Val(Mid$(a, i + 8))
			dw kw_addl, var_i, 8, tmp1
			dw kw_strmid, stmp0, var_a, tmp1, lit_255
			dw kw_strval, stmp0, var_k

			; Main.bas 165: If k > 1 Then Hyp.KeyRep k : Hot.Speed k             ' (the double tap's time too: real time, not ticks)
			dw kw_scpgtvl, var_k, 1
			dw kw_goto_iffalse_n, if7_1
			dw p_hyp_keyrep_c, var_k
			dw p_hot_speed_c, var_k
if7_1:

			; Main.bas 166: End If
if6_1:

			; Main.bas 169: bd = 65                                         ' the boot drive: "CYB d" (A without it)
			dw kw_ltov, 65, var_bd

			; Main.bas 170: If a <> "" Then bd = Asc(a)
			dw kw_strcmpne, var_a, str2
			dw kw_goto_iffalse_n, if8_1
			dw kw_strasc, var_a, var_bd
if8_1:

			; Main.bas 171: Hyp.BootDrive bd, VarPtr(dv)                    ' (the services' 20/6 and 20/7: CD's checks)
			dw p_hyp_bootdrive_c, var_bd, vp_arr_dv

			; Main.bas 172: If ProbeDiscs() = 0 And Memory.Banks() >= 8 Then ' no RAM discs survived a reset: make Z from the disc - only
			dw p_probediscs_c
			dw kw_vtov, var_probediscs_probediscs, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_ftov, tmp0
			dw fn_memory_banks, var_memory_banks_banks
			dw kw_vtov, var_memory_banks_banks, tmp1
			dw kw_scpgevl, tmp1, 8
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if9_1

			; Main.bas 175: a = "RAMDISC" : b = "Z SYSTEM " + Chr$(bd)    ' the system drive Z: the files CYBORGOS.Z names copied
			dw kw_strcpy, var_a, str4
			dw kw_strchr, stmp1, var_bd
			dw kw_strcpy, var_b, str5
			dw kw_strcat, var_b, stmp1

			; Main.bas 176: StartTask 1, 1                                ' to a RAM disc; the command line waits for it (WAIT)
			dw p_starttask_c, lit_1, lit_1

			; Main.bas 177: If st(1) = 2 Then wt = 1
			dw kw_cpeqvl, arr_st+2, 2
			dw kw_goto_iffalse_n, if10_1
			dw kw_ltov, 1, var_wt
if10_1:

			; Main.bas 178: End If
if9_1:

			; Main.bas 190: Do
do11_t:

			; Main.bas 191: hk = Hot.Take()
			dw p_hot_take_c
			dw kw_vtov, var_hot_take_take, var_hk

			; Main.bas 192: If hk = Hot.TOPKEY Then
			dw kw_cpeqvl, var_hk, 99
			dw kw_goto_iffalse_n, if12_1

			; Main.bas 193: If front = 0 Then ToFront back Else ShowTop      ' Control + ESC: TOP, and again: back
			dw kw_cpeqvl, var_front, 0
			dw kw_goto_iffalse_n, if13_1
			dw p_tofront_c, var_back
			dw if12_e_go
if13_1:
			dw p_showtop_c
if13_e:

			; Main.bas 194: ElseIf hk > 0 And hk <= ns Then
			dw if12_e_go
if12_1:
			dw kw_scpgtvl, var_hk, 0
			dw kw_ftov, tmp0
			dw kw_scplevv, var_hk, var_ns
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if12_2

			; Main.bas 195: ToFront hk
			dw p_tofront_c, var_hk

			; Main.bas 196: End If
if12_2:
if12_e:

			; Main.bas 197: If pk <> 0 And wt = 0 Then                    ' (a key left by a program: after WAIT's prompt)
			dw kw_cpnevl, var_pk, 0
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_wt, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if14_1

			; Main.bas 198: k = pk : pk = 0
			dw kw_vtov, var_pk, var_k
			dw kw_ztov, var_pk

			; Main.bas 199: KeyIn k
			dw p_keyin_c, var_k

			; Main.bas 200: ElseIf wt = 0 Then
			dw if14_e_go
if14_1:
			dw kw_cpeqvl, var_wt, 0
			dw kw_goto_iffalse_n, if14_2

			; Main.bas 202: If front = 0 Or st(front) <> 2 Or kq(front) = 0 Then
			dw kw_cpeqvl, var_front, 0
			dw kw_ftov, tmp0
			dw kw_aget, arr_st, var_front, tmp1
			dw kw_cpnevl, tmp1, 2
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_aget, arr_kq, var_front, tmp1
			dw kw_cpeqvl, tmp1, 0
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if14_e

			; Main.bas 203: k = Inkey
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, var_k

			; Main.bas 204: If k <> 0 And (Hot.Control() = 0 Or (k < 32 And Hot.Held() = 0)) Then KeyIn k   ' (Control + a letter: the program's)
			dw kw_cpnevl, var_k, 0
			dw kw_ftov, tmp0
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, tmp1
			dw kw_cpeqvl, tmp1, 0
			dw kw_ftov, tmp1
			dw kw_scpltvl, var_k, 32
			dw kw_ftov, tmp2
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, tmp3
			dw kw_cpeqvl, tmp3, 0
			dw kw_ftov, tmp3
			dw kw_andvv, tmp2, tmp3, tmp2
			dw kw_orvv, tmp1, tmp2, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if14_e
			dw p_keyin_c, var_k
if16_1:

			; Main.bas 205: End If
if15_1:

			; Main.bas 206: ElseIf Running() = 0 Then
			dw if14_e_go
if14_2:
			dw p_running_c
			dw kw_vtov, var_running_running, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if14_3

			; Main.bas 207: Prompt wt : wt = 0          ' WAIT: nothing runs any more
			dw p_prompt_c, var_wt
			dw kw_ztov, var_wt

			; Main.bas 208: End If
if14_3:
if14_e:

			; Main.bas 209: If Ticks - td >= 300 Then Roll
			dw kw_ticks, tmp0
			dw kw_subvv, tmp0, var_td, tmp0
			dw kw_scpgevl, tmp0, 300
			dw kw_goto_iffalse_n, if17_1
			dw p_roll_c
if17_1:

			; Main.bas 210: If front <> 0 Then
			dw kw_cpnevl, var_front, 0
			dw kw_goto_iffalse_n, if18_1

			; Main.bas 211: If Ticks - tc >= 150 Then                    ' the cursor flashes (0.5 s) - not for a slot with its
			dw kw_ticks, tmp0
			dw kw_subvv, tmp0, var_tc, tmp0
			dw kw_scpgevl, tmp0, 150
			dw kw_goto_iffalse_n, if19_1

			; Main.bas 212: tc = Ticks                                 ' own colours (GUI: the screen is its picture)
			dw kw_ticks, tmp0
			dw kw_vtov, tmp0, var_tc

			; Main.bas 213: If Memory.ReadByte(Far(front, Hyp.CINK)) = 0 Then Hyp.Con wp(front), 0, -3, 1
			dw p_far_c, var_front, lit_m2331
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if20_1
			dw kw_aget, arr_wp, var_front, tmp0
			dw p_hyp_con_c, tmp0, lit_0, lit_m3, lit_1
if20_1:

			; Main.bas 214: End If
if19_1:

			; Main.bas 215: End If
if18_1:

			; Main.bas 216: RunNext
			dw p_runnext_c

			; Main.bas 217: Loop Until quit
			dw kw_goto_ifzero_n, var_quit, do11_t
do11_e:

			; Main.bas 218: i = Hyp.Scr(0, 2)                 ' the CRTC as the firmware has it (80 x 25)
			dw p_hyp_scr_c, lit_0, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_i

			; Main.bas 219: Hyp.Vdu 1
			dw p_hyp_vdu_c, lit_1

			; Main.bas 220: Mode 1
			dw kw_model, 1

			; Main.bas 221: Print "CyborgOS ended, "; runs; " programs ran"
			dw kw_printstrvar, str6
			dw kw_printint, var_runs
			dw kw_printstrvar, str7
			dw kw_printnl

			; Main.bas 222: End
			dw kw_printnl0
			dw kw_printstrvar, str1
			dw kw_waitkey
			dw kw_stop

ntc_hg0_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg1_e - ntc_hg1) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg1_e - ntc_hg1) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg1_e - ntc_hg1) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg1:
; ============================================================
; function running (normal mode)
; ============================================================

p_running:

			; Main.bas 226: Dim j As Integer

			; Main.bas 227: For j = 1 To ns
			dw kw_ltov, 1, var_running_j
			dw kw_vtov, var_ns, for21_l
			dw kw_forupv_n, var_running_j, for21_l, for21_e
for21_t:

			; Main.bas 228: If st(j) = 2 And pz(j) = 0 Then Running = Running + 1
			dw kw_aget, arr_st, var_running_j, tmp0
			dw kw_cpeqvl, tmp0, 2
			dw kw_ftov, tmp0
			dw kw_aget, arr_pz, var_running_j, tmp1
			dw kw_cpeqvl, tmp1, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if22_1
			dw kw_inc, var_running_running
if22_1:

			; Main.bas 229: Next
			dw kw_next1v_n, var_running_j, for21_l, for21_t
for21_e:
			dw p_running_r

ntc_hg1_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg2_e - ntc_hg2) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg2_e - ntc_hg2) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg2_e - ntc_hg2) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg2:
; ============================================================
; function ready (normal mode)
; ============================================================

p_ready:

			; Main.bas 235: Ready = 0
			dw kw_ztov, var_ready_ready

			; Main.bas 236: If t < 1 Then Exit Function
			dw kw_scpltvl, var_ready_t, 1
			dw kw_goto_iffalse_n, if23_1
			dw p_ready_r
if23_1:

			; Main.bas 237: If st(t) <> 2 Or pz(t) Then Exit Function      ' (paused: passed over)
			dw kw_aget, arr_st, var_ready_t, tmp0
			dw kw_cpnevl, tmp0, 2
			dw kw_ftov, tmp0
			dw kw_aget, arr_pz, var_ready_t, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if24_1
			dw p_ready_r
if24_1:

			; Main.bas 238: If wk(t) = Ticks And kq(t) = 0 Then Exit Function
			dw kw_aget, arr_wk, var_ready_t, tmp0
			dw kw_ticks, tmp1
			dw kw_cpeqvv, tmp0, tmp1
			dw kw_ftov, tmp0
			dw kw_aget, arr_kq, var_ready_t, tmp1
			dw kw_cpeqvl, tmp1, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if25_1
			dw p_ready_r
if25_1:

			; Main.bas 239: Ready = -1
			dw kw_ltov, -1, var_ready_ready
			dw p_ready_r

ntc_hg2_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg3_e - ntc_hg3) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg3_e - ntc_hg3) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg3_e - ntc_hg3) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg3:
; ============================================================
; sub runnext (normal mode)
; ============================================================

p_runnext:

			; Main.bas 244: Dim n As Integer, t As Integer, r As Integer, c As Integer, q As Integer

			; Main.bas 245: fr = Not fr
			dw kw_notv, var_fr, var_fr

			; Main.bas 246: If fr Then
			dw kw_goto_ifzero_n, var_fr, if26_1

			; Main.bas 247: If Ready(front) Then t = front
			dw p_ready_c, var_front
			dw kw_goto_ifzero_n, var_ready_ready, if27_1
			dw kw_vtov, var_front, var_runnext_t
if27_1:

			; Main.bas 248: End If
if26_1:

			; Main.bas 249: If t = 0 Then
			dw kw_cpeqvl, var_runnext_t, 0
			dw kw_goto_iffalse_n, if28_1

			; Main.bas 250: For n = 1 To ns
			dw kw_ltov, 1, var_runnext_n
			dw kw_vtov, var_ns, for29_l
			dw kw_forupv_n, var_runnext_n, for29_l, for29_e
for29_t:

			; Main.bas 251: cur = cur + 1
			dw kw_inc, var_cur

			; Main.bas 252: If cur > ns Then cur = 1
			dw kw_scpgtvv, var_cur, var_ns
			dw kw_goto_iffalse_n, if30_1
			dw kw_ltov, 1, var_cur
if30_1:

			; Main.bas 253: If cur <> front Then
			dw kw_cpnevv, var_cur, var_front
			dw kw_goto_iffalse_n, if31_1

			; Main.bas 254: If Ready(cur) Then t = cur : Exit For
			dw p_ready_c, var_cur
			dw kw_goto_ifzero_n, var_ready_ready, if32_1
			dw kw_vtov, var_cur, var_runnext_t
			dw for29_e_go
if32_1:

			; Main.bas 255: End If
if31_1:

			; Main.bas 256: Next
			dw kw_next1v_n, var_runnext_n, for29_l, for29_t
for29_e:

			; Main.bas 257: End If
if28_1:

			; Main.bas 258: If t = 0 Then
			dw kw_cpeqvl, var_runnext_t, 0
			dw kw_goto_iffalse_n, if33_1

			; Main.bas 259: If Ready(front) Then t = front
			dw p_ready_c, var_front
			dw kw_goto_ifzero_n, var_ready_ready, if34_1
			dw kw_vtov, var_front, var_runnext_t
if34_1:

			; Main.bas 260: End If
if33_1:

			; Main.bas 261: If t = 0 Then
			dw kw_cpeqvl, var_runnext_t, 0
			dw kw_goto_iffalse_n, if35_1

			; Main.bas 262: If Running() = 0 Then Frame     ' nothing to run: wait a frame (a program waiting for a
			dw p_running_c
			dw kw_vtov, var_running_running, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if36_1
			dw kw_frame
if36_1:

			; Main.bas 263: Exit Sub                        ' key looks again when the clock moves on)
			dw p_runnext_r

			; Main.bas 264: End If
if35_1:

			; Main.bas 265: n = 0
			dw kw_ztov, var_runnext_n

			; Main.bas 266: Do
do37_t:

			; Main.bas 267: Hyp.Reply ra(t), ra(t)
			dw kw_aget, arr_ra, var_runnext_t, tmp0
			dw kw_aget, arr_ra, var_runnext_t, tmp1
			dw p_hyp_reply_c, tmp0, tmp1

			; Main.bas 268: r = Hyp.Run(sg(t))
			dw kw_aget, arr_sg, var_runnext_t, tmp0
			dw p_hyp_run_c, tmp0
			dw kw_vtov, var_hyp_run_run, var_runnext_r

			; Main.bas 269: tn(t) = tn(t) + 1
			dw kw_aget, arr_tn, var_runnext_t, tmp1
			dw kw_inc, tmp1
			dw kw_aset, arr_tn, var_runnext_t, tmp1

			; Main.bas 270: If kq(t) <> 0 Then
			dw kw_aget, arr_kq, var_runnext_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if38_1

			; Main.bas 271: If Memory.ReadByte(Far(t, Hyp.KEY)) = 0 Then kq(t) = 0     ' the program took its key
			dw p_far_c, var_runnext_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if39_1
			dw kw_asetl, arr_kq, var_runnext_t, 0
if39_1:

			; Main.bas 272: End If
if38_1:

			; Main.bas 273: c = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, var_runnext_c

			; Main.bas 274: If c > 0 Then Collected t, c
			dw kw_scpgtvl, var_runnext_c, 0
			dw kw_goto_iffalse_n, if40_1
			dw p_collected_c, var_runnext_t, var_runnext_c
if40_1:

			; Main.bas 275: If r = 0 Then
			dw kw_cpeqvl, var_runnext_r, 0
			dw kw_goto_iffalse_n, if41_1

			; Main.bas 279: q = q + 1
			dw kw_inc, var_runnext_q

			; Main.bas 280: If q >= TURNS Then Exit Do
			dw kw_scpgevl, var_runnext_q, 3
			dw kw_goto_iffalse_n, do37_t
			dw do37_e_go
if42_1:

			; Main.bas 281: ElseIf r <> 1 Then
			dw do37_t_go
if41_1:
			dw kw_cpnevl, var_runnext_r, 1
			dw kw_goto_iffalse_n, if41_2

			; Main.bas 282: Exit Do
			dw do37_e_go

			; Main.bas 283: Else
if41_2:

			; Main.bas 284: c = Hyp.Fn()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_runnext_c

			; Main.bas 285: Bdos t
			dw p_bdos_c, var_runnext_t

			; Main.bas 290: n = n + 1
			dw kw_inc, var_runnext_n

			; Main.bas 291: If c = 131 Or c = 128 Then c = 13
			dw kw_cpeqvl, var_runnext_c, 131
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_runnext_c, 128
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if43_1
			dw kw_ltov, 13, var_runnext_c
if43_1:

			; Main.bas 292: If c < 13 Or c > 36 Or n >= 32 Or st(t) <> 2 Or wk(t) <> -1 Then Exit Do   ' (asleep: a port's wait)
			dw kw_scpltvl, var_runnext_c, 13
			dw kw_ftov, tmp0
			dw kw_scpgtvl, var_runnext_c, 36
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_scpgevl, var_runnext_n, 32
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_aget, arr_st, var_runnext_t, tmp1
			dw kw_cpnevl, tmp1, 2
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_aget, arr_wk, var_runnext_t, tmp1
			dw kw_cpnevl, tmp1, -1
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do37_t
			dw do37_e_go
if44_1:

			; Main.bas 293: End If
if41_e:

			; Main.bas 294: Loop
			dw do37_t_go
do37_e:
			dw p_runnext_r

ntc_hg3_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg4_e - ntc_hg4) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg4_e - ntc_hg4) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg4_e - ntc_hg4) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg4:
; ============================================================
; sub bdos (normal mode)
; ============================================================

p_bdos:

			; Main.bas 299: Dim f As Integer, e As Integer, a As Integer

			; Main.bas 300: f = Hyp.Fn() : e = Hyp.Arg() And 255 : a = 0
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_bdos_f
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, tmp0
			dw kw_andvl, tmp0, 255, var_bdos_e
			dw kw_ztov, var_bdos_a

			; Main.bas 301: nb(t) = nb(t) + 1
			dw kw_aget, arr_nb, var_bdos_t, tmp1
			dw kw_inc, tmp1
			dw kw_aset, arr_nb, var_bdos_t, tmp1

			; Main.bas 302: wk(t) = -1
			dw kw_asetl, arr_wk, var_bdos_t, -1

			; Main.bas 303: If f = 40 Then f = 34           ' write random with zero fill: as 34
			dw kw_cpeqvl, var_bdos_f, 40
			dw kw_goto_iffalse_n, if45_1
			dw kw_ltov, 34, var_bdos_f
if45_1:

			; Main.bas 304: Select Case f
			dw kw_vtov, var_bdos_f, var_bdos___sel46

			; Main.bas 305: Case 0
			dw kw_cpeqvl, var_bdos___sel46, 0
			dw kw_goto_iffalse_n, sel46_1
sel46_b1:

			; Main.bas 306: EndTask t
			dw p_endtask_c, var_bdos_t

			; Main.bas 307: Exit Sub
			dw p_bdos_r

			; Main.bas 328: Case 12
sel46_1:
			dw kw_cpeqvl, var_bdos___sel46, 12
			dw kw_goto_iffalse_n, sel46_2
sel46_b2:

			; Main.bas 329: a = &H22                    ' CP/M 2.2
			dw kw_ltov, 34, var_bdos_a

			; Main.bas 330: Case 13, 32                   ' reset the discs; user number: nothing to do here
			dw sel46_e_go
sel46_2:
			dw kw_cpeqvl, var_bdos___sel46, 13
			dw kw_goto_iftrue_n, sel46_b3
			dw kw_cpeqvl, var_bdos___sel46, 32
			dw kw_goto_iffalse_n, sel46_3
sel46_b3:

			; Main.bas 331: a = 0
			dw kw_ztov, var_bdos_a

			; Main.bas 332: Case 14                       ' select a disc: the slot's drive (as CD)
			dw sel46_e_go
sel46_3:
			dw kw_cpeqvl, var_bdos___sel46, 14
			dw kw_goto_iffalse_n, sel46_4
sel46_b4:

			; Main.bas 335: dv(t) = 65 + e
			dw kw_addl, var_bdos_e, 65, tmp1
			dw kw_aset, arr_dv, var_bdos_t, tmp1

			; Main.bas 337: Case 25
			dw sel46_e_go
sel46_4:
			dw kw_cpeqvl, var_bdos___sel46, 25
			dw kw_goto_iffalse_n, sel46_5
sel46_b5:

			; Main.bas 341: If dv(t) = 0 Then a = 0 Else a = dv(t) - 65
			dw kw_aget, arr_dv, var_bdos_t, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if47_1
			dw kw_ztov, var_bdos_a
			dw sel46_e_go
if47_1:
			dw kw_aget, arr_dv, var_bdos_t, tmp0
			dw kw_addl, tmp0, -65, var_bdos_a
if47_e:

			; Main.bas 343: Case 26                       ' the DMA address (CP/M's record buffer)
			dw sel46_e_go
sel46_5:
			dw kw_cpeqvl, var_bdos___sel46, 26
			dw kw_goto_iffalse_n, sel46_6
sel46_b6:

			; Main.bas 344: dm(t) = Hyp.Arg()
			dw p_hyp_arg_c
			dw kw_aset, arr_dm, var_bdos_t, var_hyp_arg_arg

			; Main.bas 345: Case 24                       ' the login vector: the slot's drive
			dw sel46_e_go
sel46_6:
			dw kw_cpeqvl, var_bdos___sel46, 24
			dw kw_goto_iffalse_n, sel46_7
sel46_b7:

			; Main.bas 349: a = 1                       ' (a bit a drive: A 1, B 2, C 4 - A to H: the low byte)
			dw kw_ltov, 1, var_bdos_a

			; Main.bas 350: If dv(t) <> 0 Then
			dw kw_aget, arr_dv, var_bdos_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel46_e

			; Main.bas 351: For e = 1 To (dv(t) - 65) And 7
			dw kw_ltov, 1, var_bdos_e
			dw kw_aget, arr_dv, var_bdos_t, tmp0
			dw kw_addl, tmp0, -65, tmp0
			dw kw_andvl, tmp0, 7, for49_l
			dw kw_forupv_n, var_bdos_e, for49_l, sel46_e
for49_t:

			; Main.bas 352: a = a * 2
			dw kw_2x, var_bdos_a, var_bdos_a

			; Main.bas 353: Next
			dw kw_next1v_n, var_bdos_e, for49_l, for49_t
for49_e:

			; Main.bas 354: End If
if48_1:

			; Main.bas 356: Case 15 To 36                 ' files: Hyp.FileCall
			dw sel46_e_go
sel46_7:
			dw kw_scpltvl, var_bdos___sel46, 15
			dw kw_goto_iftrue_n, sel46_8
			dw kw_scplevl, var_bdos___sel46, 36
			dw kw_goto_iffalse_n, sel46_8
sel46_b8:

			; Main.bas 360: a = Hyp.FileCall(f, Hyp.Arg(), t, sg(t), dm(t), dv(t), VarPtr(rb))
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, tmp1
			dw kw_aget, arr_sg, var_bdos_t, tmp3
			dw kw_aget, arr_dm, var_bdos_t, tmp4
			dw kw_aget, arr_dv, var_bdos_t, tmp5
			dw p_hyp_filecall_c, var_bdos_f, tmp1, var_bdos_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_bdos_a

			; Main.bas 364: Case 130                      ' RAMDISC.CYB: the RAM discs' driver
			dw sel46_e_go
sel46_8:
			dw kw_cpeqvl, var_bdos___sel46, 130
			dw kw_goto_iffalse_n, sel46_9
sel46_b9:

			; Main.bas 365: a = RamDisc(t, Hyp.Arg())
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, tmp1
			dw p_ramdisc_c, var_bdos_t, tmp1
			dw kw_vtov, var_ramdisc_ramdisc, var_bdos_a

			; Main.bas 367: Case 131                      ' CyborgOS's own commands (PS, KILL, MEM ...)
			dw sel46_e_go
sel46_9:
			dw kw_cpeqvl, var_bdos___sel46, 131
			dw kw_goto_iffalse_n, sel46_10
sel46_b10:

			; Main.bas 368: a = Sys(t, Hyp.Arg())
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, tmp1
			dw p_sys_c, var_bdos_t, tmp1
			dw kw_vtov, var_sys_sys, var_bdos_a

			; Main.bas 369: Case 128
			dw sel46_e_go
sel46_10:
			dw kw_cpeqvl, var_bdos___sel46, 128
			dw kw_goto_iffalse_n, sel46_11
sel46_b11:

			; Main.bas 371: Case 129                      ' the stub's key wait (BDOS 1, 10, BIOS CONIN): sleep till a key
			dw sel46_e_go
sel46_11:
			dw kw_cpeqvl, var_bdos___sel46, 129
			dw kw_goto_iffalse_n, sel46_12
sel46_b12:

			; Main.bas 372: If kq(t) = 0 Then wk(t) = Ticks
			dw kw_aget, arr_kq, var_bdos_t, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, sel46_e
			dw kw_ticks, tmp1
			dw kw_aset, arr_wk, var_bdos_t, tmp1
if50_1:

			; Main.bas 373: Case Else
			dw sel46_e_go
sel46_12:

			; Main.bas 374: a = 255
			dw kw_ltov, 255, var_bdos_a

			; Main.bas 375: End Select
sel46_e:

			; Main.bas 376: ra(t) = a
			dw kw_aset, arr_ra, var_bdos_t, var_bdos_a
			dw p_bdos_r

ntc_hg4_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg5_e - ntc_hg5) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg5_e - ntc_hg5) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg5_e - ntc_hg5) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg5:
; ============================================================
; function ramdisc (normal mode)
; ============================================================

p_ramdisc:

			; Main.bas 386: Dim g As Integer, o As Integer, f As Long

			; Main.bas 387: o = Memory.ReadByte(Far(t, p))
			dw p_far_c, var_ramdisc_t, var_ramdisc_p
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_ramdisc_o

			; Main.bas 388: If dp = 0 Then
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if51_1

			; Main.bas 389: RamDisc = 255
			dw kw_ltov, 255, var_ramdisc_ramdisc

			; Main.bas 390: If o = 3 Then Exit Function                              ' (the list: none)
			dw kw_cpeqvl, var_ramdisc_o, 3
			dw kw_goto_iffalse_n, if52_1
			dw p_ramdisc_r
if52_1:

			; Main.bas 391: dp = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_dp

			; Main.bas 392: If dp = 0 Then RamDisc = 2 : Exit Function
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if53_1
			dw kw_ltov, 2, var_ramdisc_ramdisc
			dw p_ramdisc_r
if53_1:

			; Main.bas 393: f = Far(t, Memory.ReadWord(Far(t, p + 2)))                 ' (Far's FarPtr: one result for all calls)
			dw kw_addl, var_ramdisc_p, 2, tmp2
			dw p_far_c, var_ramdisc_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_far_c, var_ramdisc_t, tmp1
			dw kw_l_mov, var_far_far, var_ramdisc_f

			; Main.bas 394: Memory.Copy f, Hyp.FarPtr(dp, 0), Memory.ReadWord(Far(t, p + 4))
			dw fn_hyp_farptr, var_dp, lit_0, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw kw_addl, var_ramdisc_p, 4, tmp3
			dw p_far_c, var_ramdisc_t, tmp3
			dw kw_l_mov, var_far_far, ltmp2
			dw fn_memory_readword, ltmp2, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp2
			dw fn_memory_copy, var_ramdisc_f, ltmp1, tmp2, var_memory_copy_copy

			; Main.bas 395: g = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_ramdisc_g

			; Main.bas 396: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 397: g = Hyp.FileCall(110, 0, 0, 0, 0, 0, 0)                    ' (its tables cleared)
			dw p_hyp_filecall_c, lit_110, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_g

			; Main.bas 398: End If
if51_1:

			; Main.bas 399: g = 0
			dw kw_ztov, var_ramdisc_g

			; Main.bas 400: If o = 2 Then
			dw kw_cpeqvl, var_ramdisc_o, 2
			dw kw_goto_iffalse_n, if54_1

			; Main.bas 401: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_ramdisc_g

			; Main.bas 402: RamDisc = 2
			dw kw_ltov, 2, var_ramdisc_ramdisc

			; Main.bas 403: If g = 0 Then Exit Function
			dw kw_cpeqvl, var_ramdisc_g, 0
			dw kw_goto_iffalse_n, if55_1
			dw p_ramdisc_r
if55_1:

			; Main.bas 404: RamDisc = Memory.SelectPage(g)
			dw fn_memory_selectpage, var_ramdisc_g, var_ramdisc_ramdisc

			; Main.bas 405: End If
if54_1:

			; Main.bas 406: RamDisc = Hyp.FileCall(116, p, t, sg(t), g, Hyp.Setting(), 0)
			dw kw_aget, arr_sg, var_ramdisc_t, tmp3
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_vtov, var_hyp_setting_setting, tmp5
			dw p_hyp_filecall_c, lit_116, var_ramdisc_p, var_ramdisc_t, tmp3, var_ramdisc_g, tmp5, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_ramdisc

			; Main.bas 407: If RamDisc < 0 Then RamDisc = Memory.FreePage(RamDisc And &H7FFF) : RamDisc = 0   ' (a page back: + #8000)
			dw kw_scpltvl, var_ramdisc_ramdisc, 0
			dw kw_goto_iffalse_n, if56_1
			dw kw_andvl, var_ramdisc_ramdisc, 32767, tmp0
			dw fn_memory_freepage, tmp0, var_ramdisc_ramdisc
			dw kw_ztov, var_ramdisc_ramdisc
if56_1:

			; Main.bas 408: If g <> 0 And RamDisc <> 0 Then RamDisc = Memory.FreePage(g) : RamDisc = 2
			dw kw_cpnevl, var_ramdisc_g, 0
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_ramdisc_ramdisc, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if57_1
			dw fn_memory_freepage, var_ramdisc_g, var_ramdisc_ramdisc
			dw kw_ltov, 2, var_ramdisc_ramdisc
if57_1:
			dw p_ramdisc_r

ntc_hg5_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg6_e - ntc_hg6) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg6_e - ntc_hg6) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg6_e - ntc_hg6) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg6:
; ============================================================
; function storesize (normal mode)
; ============================================================

p_storesize:

			; Main.bas 419: Dim n As Integer, j As Integer, g As Integer

			; Main.bas 420: n = (kb + 15) \ 16
			dw kw_addl, var_storesize_kb, 15, tmp0
			dw kw_divvl, tmp0, 16, var_storesize_n

			; Main.bas 421: If kb < 0 Or n > 32 Then n = 32
			dw kw_scpltvl, var_storesize_kb, 0
			dw kw_ftov, tmp0
			dw kw_scpgtvl, var_storesize_n, 32
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if58_1
			dw kw_ltov, 32, var_storesize_n
if58_1:

			; Main.bas 422: For j = 0 To 31
			dw kw_ztov, var_storesize_j
for59_t:

			; Main.bas 423: g = Memory.ReadByte(Far(t, STORE + j))
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf1:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_storesize_g

			; Main.bas 424: If j < n And g = 0 Then
			dw kw_scpltvv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if60_1

			; Main.bas 425: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_storesize_g

			; Main.bas 426: If g = 0 Then StoreSize = 2 : Exit Function
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_goto_iffalse_n, if61_1
			dw kw_ltov, 2, var_storesize_storesize
			dw p_storesize_r
if61_1:

			; Main.bas 427: Memory.WriteByte Far(t, STORE + j), g
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf2:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_storesize_g

			; Main.bas 428: ElseIf j >= n And g <> 0 Then
			dw if60_e_go
if60_1:
			dw kw_scpgevv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if60_2

			; Main.bas 429: g = Memory.FreePage(g)
			dw fn_memory_freepage, var_storesize_g, var_memory_freepage_freepage
			dw kw_vtov, var_memory_freepage_freepage, var_storesize_g

			; Main.bas 430: Memory.WriteByte Far(t, STORE + j), 0
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf3:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 431: End If
if60_2:
if60_e:

			; Main.bas 432: Next
			dw kw_next1l_n, var_storesize_j, 31, for59_t
for59_e:
			dw p_storesize_r

ntc_hg6_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg7_e - ntc_hg7) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg7_e - ntc_hg7) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg7_e - ntc_hg7) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg7:
; ============================================================
; function probediscs (normal mode)
; ============================================================

p_probediscs:

			; Main.bas 441: Dim p As Integer, su As Integer, j As Integer, a As Integer, pg As Integer, r As Integer

			; Main.bas 442: ProbeDiscs = 0
			dw kw_ztov, var_probediscs_probediscs

			; Main.bas 443: For p = 2 To Memory.Pages()
			dw kw_ltov, 2, var_probediscs_p
			dw fn_memory_pages, for62_l
			dw kw_forupv_n, var_probediscs_p, for62_l, for62_e
for62_t:

			; Main.bas 444: If Memory.PageType(p) = Memory.TypeFree Then
			dw fn_memory_pagetype, var_probediscs_p, var_memory_pagetype_pagetype
			dw kw_vtov, var_memory_pagetype_pagetype, tmp0
			dw kw_cpeqvl, tmp0, 45
			dw kw_goto_iffalse_n, if63_1

			; Main.bas 445: r = Memory.SelectPage(p)
			dw fn_memory_selectpage, var_probediscs_p, var_probediscs_r

			; Main.bas 446: If Peek(&H7F00) = 67 And Peek(&H7F01) = 89 And Peek(&H7F02) = 66 And Peek(&H7F03) = 68 And Peek(&H7F04) = &H5A And Peek(&H7F05) = &HCB Then
			dw kw_lptrtov8, 32512, tmp0
			dw kw_cpeqvl, tmp0, 67
			dw kw_ftov, tmp0
			dw kw_lptrtov8, 32513, tmp1
			dw kw_cpeqvl, tmp1, 89
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_lptrtov8, 32514, tmp1
			dw kw_cpeqvl, tmp1, 66
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_lptrtov8, 32515, tmp1
			dw kw_cpeqvl, tmp1, 68
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_lptrtov8, 32516, tmp1
			dw kw_cpeqvl, tmp1, 90
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_lptrtov8, 32517, tmp1
			dw kw_cpeqvl, tmp1, 203
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if64_1

			; Main.bas 447: su = 0
			dw kw_ztov, var_probediscs_su

			; Main.bas 448: For j = &H5400 To &H59FF
			dw kw_ltov, 21504, var_probediscs_j
for65_t:

			; Main.bas 449: su = (su + Peek(j)) And &HFFFF
			dw kw_vptrtov8, var_probediscs_j, tmp1
			dw kw_add, var_probediscs_su, tmp1, tmp0
			dw kw_vtov, tmp0, var_probediscs_su

			; Main.bas 450: Next
			dw kw_next1l_n, var_probediscs_j, 23039, for65_t
for65_e:

			; Main.bas 451: If su = Peek(&H7F06) + Peek(&H7F07) * 256 Then
			dw kw_lptrtov8, 32518, tmp1
			dw kw_lptrtov8, 32519, tmp2
			dw kw_mulvl, tmp2, 256, tmp2
			dw kw_add, tmp1, tmp2, tmp1
			dw kw_cpeqvv, var_probediscs_su, tmp1
			dw kw_goto_iffalse_n, if66_1

			; Main.bas 452: dp = Hyp.ClaimPage(p)
			dw p_hyp_claimpage_c, var_probediscs_p
			dw kw_vtov, var_hyp_claimpage_claimpage, var_dp

			; Main.bas 453: For j = 0 To 255                       ' the pages D_POOL lists (owner <> 0) back too
			dw kw_ztov, var_probediscs_j
for67_t:

			; Main.bas 454: a = &H5400 + j * 6
			dw kw_mulvl, var_probediscs_j, 6, tmp1
			dw kw_addl, tmp1, 21504, var_probediscs_a

			; Main.bas 455: If Peek(a) <> 0 Then
			dw kw_vptrtov8, var_probediscs_a, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if68_1

			; Main.bas 456: pg = Peek(a + 2) + Peek(a + 3) * 256
			dw kw_addl, var_probediscs_a, 2, tmp0
			dw kw_vptrtov8, tmp0, tmp0
			dw kw_addl, var_probediscs_a, 3, tmp1
			dw kw_vptrtov8, tmp1, tmp1
			dw kw_mulvl, tmp1, 256, tmp1
			dw kw_add, tmp0, tmp1, var_probediscs_pg

			; Main.bas 457: r = Hyp.ClaimPage(pg)
			dw p_hyp_claimpage_c, var_probediscs_pg
			dw kw_vtov, var_hyp_claimpage_claimpage, var_probediscs_r

			; Main.bas 458: End If
if68_1:

			; Main.bas 459: Next
			dw kw_next1l_n, var_probediscs_j, 255, for67_t
for67_e:

			; Main.bas 460: r = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_probediscs_r

			; Main.bas 461: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 462: ProbeDiscs = -1
			dw kw_ltov, -1, var_probediscs_probediscs

			; Main.bas 463: Exit Function
			dw p_probediscs_r

			; Main.bas 464: End If
if66_1:

			; Main.bas 465: End If
if64_1:

			; Main.bas 466: End If
if63_1:

			; Main.bas 467: Next
			dw kw_next1v_n, var_probediscs_p, for62_l, for62_t
for62_e:
			dw p_probediscs_r

ntc_hg7_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg8_e - ntc_hg8) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg8_e - ntc_hg8) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg8_e - ntc_hg8) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg8:
; ============================================================
; sub storefree (normal mode)
; ============================================================

p_storefree:

			; Main.bas 473: Dim r As Integer

			; Main.bas 474: r = StoreSize(t, 0)
ntc_rf4:
			dw p_storesize_c, 0, lit_0
			dw kw_vtov, var_storesize_storesize, var_storefree_r
			dw p_storefree_r

ntc_hg8_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg9_e - ntc_hg9) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg9_e - ntc_hg9) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg9_e - ntc_hg9) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg9:
; ============================================================
; function sys (normal mode)
; ============================================================

p_sys:

			; Main.bas 488: Dim o As Integer, s As Integer, d As Integer

			; Main.bas 489: o = Memory.ReadByte(Far(t, p)) : s = Memory.ReadByte(Far(t, p + 1))
			dw p_far_c, var_sys_t, var_sys_p
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_sys_o
			dw kw_addl, var_sys_p, 1, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_sys_s

			; Main.bas 490: If o = 4 Then
			dw kw_cpeqvl, var_sys_o, 4
			dw kw_goto_iffalse_n, if69_1

			; Main.bas 491: If Running() > 1 Then wt = t
			dw p_running_c
			dw kw_vtov, var_running_running, tmp0
			dw kw_scpgtvl, tmp0, 1
			dw kw_goto_iffalse_n, if70_1
			dw kw_vtov, var_sys_t, var_wt
if70_1:

			; Main.bas 492: Exit Function
			dw p_sys_r

			; Main.bas 493: ElseIf o = 6 Then
if69_1:
			dw kw_cpeqvl, var_sys_o, 6
			dw kw_goto_iffalse_n, if69_2

			; Main.bas 494: txs = t
			dw kw_vtov, var_sys_t, var_txs

			; Main.bas 495: TopLines front, 0
			dw p_toplines_c, var_front, lit_0

			; Main.bas 496: Exit Function
			dw p_sys_r

			; Main.bas 497: ElseIf o = 9 Then                               ' MODE: s 0-4 this slot's mode (its console
if69_2:
			dw kw_cpeqvl, var_sys_o, 9
			dw kw_goto_iffalse_n, if69_3

			; Main.bas 498: If s = 255 Then Sys = Memory.ReadByte(Far(t, Hyp.CMODE)) : Exit Function   ' cleared), 255: which
			dw kw_cpeqvl, var_sys_s, 255
			dw kw_goto_iffalse_n, if71_1
			dw p_far_c, var_sys_t, lit_m2423
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_sys_sys
			dw p_sys_r
if71_1:

			; Main.bas 499: If s > 5 Then Sys = 255 : Exit Function                                     ' it is
			dw kw_scpgtvl, var_sys_s, 5
			dw kw_goto_iffalse_n, if72_1
			dw kw_ltov, 255, var_sys_sys
			dw p_sys_r
if72_1:

			; Main.bas 500: SetMode t, s
			dw p_setmode_c, var_sys_t, var_sys_s

			; Main.bas 501: Exit Function
			dw p_sys_r

			; Main.bas 504: ElseIf o = 42 Then                              ' the stubs' frame resume points (SlotFrame)
if69_3:
			dw kw_cpeqvl, var_sys_o, 42
			dw kw_goto_iffalse_n, if69_4

			; Main.bas 505: Memory.WriteWord Far(t, p + 2), Hyp.Info(5)
			dw kw_addl, var_sys_p, 2, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_5, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 506: Memory.WriteWord Far(t, p + 4), Hyp.Info(6)
			dw kw_addl, var_sys_p, 4, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_6, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 507: Sys = 0
			dw kw_ztov, var_sys_sys

			; Main.bas 508: Exit Function
			dw p_sys_r

			; Main.bas 509: ElseIf o = 10 Or o = 11 Or o >= 13 Then         ' memory, the pointer, the store's blocks, tables,
if69_4:
			dw kw_cpeqvl, var_sys_o, 10
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_sys_o, 11
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_scpgevl, var_sys_o, 13
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if69_5

			; Main.bas 510: Sys = Hyp.Svc(t, p, sg(t), VarPtr(rb))       ' the claims (16-19), the network, the ports
			dw kw_aget, arr_sg, var_sys_t, tmp2
			dw p_hyp_svc_c, var_sys_t, var_sys_p, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_sys_sys

			; Main.bas 511: If Sys = 1 And o >= 30 Then wk(t) = Ticks    ' (28-33): in the service page. A port's "not yet":
			dw kw_cpeqvl, var_sys_sys, 1
			dw kw_ftov, tmp0
			dw kw_scpgevl, var_sys_o, 30
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if73_1
			dw kw_ticks, tmp1
			dw kw_aset, arr_wk, var_sys_t, tmp1
if73_1:

			; Main.bas 512: Exit Function                                ' the slot sleeps a tick, as for a key
			dw p_sys_r

			; Main.bas 513: ElseIf o = 12 Then                              ' the slot's store: Word(2) K (16K pages, 512K at most)
if69_5:
			dw kw_cpeqvl, var_sys_o, 12
			dw kw_goto_iffalse_n, if69_6

			; Main.bas 514: Sys = StoreSize(t, Memory.ReadWord(Far(t, p + 2)))
			dw kw_addl, var_sys_p, 2, tmp2
			dw p_far_c, var_sys_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_storesize_c, var_sys_t, tmp1
			dw kw_vtov, var_storesize_storesize, var_sys_sys

			; Main.bas 515: Exit Function
			dw p_sys_r

			; Main.bas 519: ElseIf o = 7 Then
if69_6:
			dw kw_cpeqvl, var_sys_o, 7
			dw kw_goto_iffalse_n, if69_7

			; Main.bas 520: Memory.WriteByte Far(t, p + 1), 2             ' (the host: 2 the CPC's C0 build - MEM's map)
			dw kw_addl, var_sys_p, 1, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_2

			; Main.bas 521: Memory.WriteWord Far(t, p + 2), Memory.TableEnd()
			dw kw_addl, var_sys_p, 2, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_tableend, var_memory_tableend_tableend
			dw kw_vtov, var_memory_tableend_tableend, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 522: Memory.WriteWord Far(t, p + 4), Memory.Top()
			dw kw_addl, var_sys_p, 4, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_top, var_memory_top_top
			dw kw_vtov, var_memory_top_top, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 523: Memory.WriteWord Far(t, p + 6), Memory.Pages()
			dw kw_addl, var_sys_p, 6, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_pages, var_memory_pages_pages
			dw kw_vtov, var_memory_pages_pages, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 524: Totals
			dw p_totals_c

			; Main.bas 525: PutEn t, p + 8
			dw kw_addl, var_sys_p, 8, tmp1
			dw p_puten_c, var_sys_t, tmp1

			; Main.bas 526: Memory.WriteWord Far(t, p + 60), Memory.PagesCut()   ' (pages left unmapped: no room for their tables - MEM)
			dw kw_addl, var_sys_p, 60, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw p_memory_pagescut_c
			dw kw_vtov, var_memory_pagescut_pagescut, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 527: Exit Function
			dw p_sys_r

			; Main.bas 528: ElseIf o = 8 Then
if69_7:
			dw kw_cpeqvl, var_sys_o, 8
			dw kw_goto_iffalse_n, if69_8

			; Main.bas 529: en = Memory.Map(Memory.ReadWord(Far(t, p + 2)), 32)
			dw kw_addl, var_sys_p, 2, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readword, ltmp0, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp0
			dw fn_memory_map, tmp0, lit_32, var_memory_map_map
			dw kw_strcpy, var_en, var_memory_map_map

			; Main.bas 530: PutEn t, p + 4
			dw kw_addl, var_sys_p, 4, tmp1
			dw p_puten_c, var_sys_t, tmp1

			; Main.bas 531: Exit Function
			dw p_sys_r

			; Main.bas 533: End If
if69_8:
if69_e:

			; Main.bas 534: If o = 2 And s = 0 Then s = t
			dw kw_cpeqvl, var_sys_o, 2
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_sys_s, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if74_1
			dw kw_vtov, var_sys_t, var_sys_s
if74_1:

			; Main.bas 535: Sys = 255
			dw kw_ltov, 255, var_sys_sys

			; Main.bas 536: If s < 1 Or s > ns Then Exit Function
			dw kw_scpltvl, var_sys_s, 1
			dw kw_ftov, tmp0
			dw kw_scpgtvv, var_sys_s, var_ns
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if75_1
			dw p_sys_r
if75_1:

			; Main.bas 537: Sys = 0
			dw kw_ztov, var_sys_sys

			; Main.bas 538: If o = 0 Then
			dw kw_cpeqvl, var_sys_o, 0
			dw kw_goto_iffalse_n, if76_1

			; Main.bas 539: Memory.WriteByte Far(t, p + 2), IIf(pz(s), 3, st(s))
			dw kw_addl, var_sys_p, 2, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_pz, var_sys_s, tmp1
			dw kw_aget, arr_st, var_sys_s, tmp3
			dw kw_goto_ifzero_n, tmp1, ch77_0
			dw kw_ltov, 3, tmp1
			dw ch77_e_go
ch77_0:
			dw kw_vtov, tmp3, tmp1
			dw ch77_e_go
ch77_1:
			dw kw_ztov, tmp1
ch77_e:
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 540: Memory.WriteByte Far(t, p + 3), IIf(s = front, 1, 0)
			dw kw_addl, var_sys_p, 3, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_cpeqvv, var_sys_s, var_front
			dw kw_ftov, tmp1
			dw kw_goto_ifzero_n, tmp1, ch78_0
			dw kw_ltov, 1, tmp1
			dw ch78_e_go
ch78_0:
			dw kw_ztov, tmp1
			dw ch78_e_go
ch78_1:
			dw kw_ztov, tmp1
ch78_e:
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 541: en = ""
			dw kw_strcpy, var_en, str2

			; Main.bas 542: If st(s) = 2 Then GetNm s
			dw kw_aget, arr_st, var_sys_s, tmp0
			dw kw_cpeqvl, tmp0, 2
			dw kw_goto_iffalse_n, if79_1
			dw p_getnm_c, var_sys_s
if79_1:

			; Main.bas 543: PutEn t, p + 4
			dw kw_addl, var_sys_p, 4, tmp1
			dw p_puten_c, var_sys_t, tmp1

			; Main.bas 544: ElseIf o = 1 Then
			dw if76_e_go
if76_1:
			dw kw_cpeqvl, var_sys_o, 1
			dw kw_goto_iffalse_n, if76_2

			; Main.bas 545: If st(s) = 2 Then EndTask s Else Sys = 1
			dw kw_aget, arr_st, var_sys_s, tmp0
			dw kw_cpeqvl, tmp0, 2
			dw kw_goto_iffalse_n, if80_1
			dw p_endtask_c, var_sys_s
			dw if76_e_go
if80_1:
			dw kw_ltov, 1, var_sys_sys
if80_e:

			; Main.bas 546: ElseIf o = 2 Then
			dw if76_e_go
if76_2:
			dw kw_cpeqvl, var_sys_o, 2
			dw kw_goto_iffalse_n, if76_3

			; Main.bas 547: ResetSlot s
			dw p_resetslot_c, var_sys_s

			; Main.bas 548: If s = t Then Prompt t                       ' (RESET of its own slot: the program gone)
			dw kw_cpeqvv, var_sys_s, var_sys_t
			dw kw_goto_iffalse_n, if76_e
			dw p_prompt_c, var_sys_t
if81_1:

			; Main.bas 549: ElseIf o = 3 Then
			dw if76_e_go
if76_3:
			dw kw_cpeqvl, var_sys_o, 3
			dw kw_goto_iffalse_n, if76_4

			; Main.bas 550: ToFront s
			dw p_tofront_c, var_sys_s

			; Main.bas 551: ElseIf o = 5 Then                               ' PAUSE / UNPAUSE / DUMP / REVIVE (Byte(2): 1 paused,
			dw if76_e_go
if76_4:
			dw kw_cpeqvl, var_sys_o, 5
			dw kw_goto_iffalse_n, if76_5

			; Main.bas 552: o = Memory.ReadByte(Far(t, p + 2))            ' 0 going on, 2 its state, 3 DUMP's 12 bytes at Word(4),
			dw kw_addl, var_sys_p, 2, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_sys_o

			; Main.bas 553: d = Memory.ReadWord(Far(t, p + 4))            ' 4 REVIVE begins, 5 REVIVE done - as KERNEL.bas's)
			dw kw_addl, var_sys_p, 4, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readword, ltmp0, var_sys_d

			; Main.bas 554: If o = 2 Then
			dw kw_cpeqvl, var_sys_o, 2
			dw kw_goto_iffalse_n, if82_1

			; Main.bas 555: Sys = IIf(pz(s), 3, st(s))
			dw kw_aget, arr_pz, var_sys_s, tmp0
			dw kw_aget, arr_st, var_sys_s, tmp2
			dw kw_goto_ifzero_n, tmp0, ch83_0
			dw kw_ltov, 3, var_sys_sys
			dw if82_e_go
ch83_0:
			dw kw_vtov, tmp2, var_sys_sys
			dw if82_e_go
ch83_1:
			dw kw_ztov, var_sys_sys
ch83_e:

			; Main.bas 556: ElseIf o = 1 And st(s) = 2 And pz(s) = 0 And s <> t Then
			dw if82_e_go
if82_1:
			dw kw_cpeqvl, var_sys_o, 1
			dw kw_ftov, tmp0
			dw kw_aget, arr_st, var_sys_s, tmp1
			dw kw_cpeqvl, tmp1, 2
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_aget, arr_pz, var_sys_s, tmp1
			dw kw_cpeqvl, tmp1, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_cpnevv, var_sys_s, var_sys_t
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if82_2

			; Main.bas 557: pz(s) = 1
			dw kw_asetl, arr_pz, var_sys_s, 1

			; Main.bas 558: ElseIf o = 0 And pz(s) Then
			dw if82_e_go
if82_2:
			dw kw_cpeqvl, var_sys_o, 0
			dw kw_ftov, tmp0
			dw kw_aget, arr_pz, var_sys_s, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if82_3

			; Main.bas 559: pz(s) = 0 : wk(s) = -1
			dw kw_asetl, arr_pz, var_sys_s, 0
			dw kw_asetl, arr_wk, var_sys_s, -1

			; Main.bas 560: ElseIf o = 3 Then
			dw if82_e_go
if82_3:
			dw kw_cpeqvl, var_sys_o, 3
			dw kw_goto_iffalse_n, if82_4

			; Main.bas 561: Memory.WriteByte Far(t, d), IIf(pz(s), 3, st(s)) : Memory.WriteByte Far(t, d + 1), kq(s)
			dw p_far_c, var_sys_t, var_sys_d
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_pz, var_sys_s, tmp1
			dw kw_aget, arr_st, var_sys_s, tmp3
			dw kw_goto_ifzero_n, tmp1, ch84_0
			dw kw_ltov, 3, tmp1
			dw ch84_e_go
ch84_0:
			dw kw_vtov, tmp3, tmp1
			dw ch84_e_go
ch84_1:
			dw kw_ztov, tmp1
ch84_e:
			dw fn_memory_writebyte, ltmp0, tmp1
			dw kw_addl, var_sys_d, 1, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_kq, var_sys_s, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 562: Memory.WriteWord Far(t, d + 2), ra(s) : Memory.WriteByte Far(t, d + 4), IIf(dv(s), dv(s), bd)
			dw kw_addl, var_sys_d, 2, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_ra, var_sys_s, tmp1
			dw fn_memory_writeword, ltmp0, tmp1
			dw kw_addl, var_sys_d, 4, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_dv, var_sys_s, tmp1
			dw kw_aget, arr_dv, var_sys_s, tmp2
			dw kw_goto_ifzero_n, tmp1, ch85_0
			dw kw_vtov, tmp2, tmp1
			dw ch85_e_go
ch85_0:
			dw kw_vtov, var_bd, tmp1
			dw ch85_e_go
ch85_1:
			dw kw_ztov, tmp1
ch85_e:
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 563: Memory.WriteByte Far(t, d + 5), IIf(Hyp.FileOwns(s), 1, 0) : Memory.WriteWord Far(t, d + 6), dm(s)
			dw kw_addl, var_sys_d, 5, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw p_hyp_fileowns_c, var_sys_s
			dw kw_vtov, var_hyp_fileowns_fileowns, tmp1
			dw kw_goto_ifzero_n, tmp1, ch86_0
			dw kw_ltov, 1, tmp1
			dw ch86_e_go
ch86_0:
			dw kw_ztov, tmp1
			dw ch86_e_go
ch86_1:
			dw kw_ztov, tmp1
ch86_e:
			dw fn_memory_writebyte, ltmp0, tmp1
			dw kw_addl, var_sys_d, 6, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_dm, var_sys_s, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 564: Memory.WriteWord Far(t, d + 8), BankStamp() : Memory.WriteWord Far(t, d + 10), 0
			dw kw_addl, var_sys_d, 8, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw p_bankstamp_c
			dw kw_vtov, var_bankstamp_bankstamp, tmp1
			dw fn_memory_writeword, ltmp0, tmp1
			dw kw_addl, var_sys_d, 10, tmp1
			dw p_far_c, var_sys_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_0

			; Main.bas 565: ElseIf o = 4 And st(s) < 2 And s <> t Then
			dw if82_e_go
if82_4:
			dw kw_cpeqvl, var_sys_o, 4
			dw kw_ftov, tmp0
			dw kw_aget, arr_st, var_sys_s, tmp1
			dw kw_scpltvl, tmp1, 2
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_cpnevv, var_sys_s, var_sys_t
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if82_5

			; Main.bas 566: FilesShut s
			dw p_filesshut_c, var_sys_s

			; Main.bas 567: For o = 0 To 7
			dw kw_ztov, var_sys_o
for87_t:

			; Main.bas 568: rk(s * 8 + o) = Memory.ReadByte(Far(s, &HFF20 + o))
			dw kw_mulvl, var_sys_s, 8, tmp0
			dw kw_add, tmp0, var_sys_o, tmp0
			dw kw_addl, var_sys_o, -224, tmp2
			dw p_far_c, var_sys_s, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_aset8, arr_rk, tmp0, var_memory_readbyte_readbyte

			; Main.bas 569: Next
			dw kw_next1l_n, var_sys_o, 7, for87_t
for87_e:

			; Main.bas 570: st(s) = 2 : pz(s) = 1 : kq(s) = 0 : wk(s) = -1 : ra(s) = 0
			dw kw_asetl, arr_st, var_sys_s, 2
			dw kw_asetl, arr_pz, var_sys_s, 1
			dw kw_asetl, arr_kq, var_sys_s, 0
			dw kw_asetl, arr_wk, var_sys_s, -1
			dw kw_asetl, arr_ra, var_sys_s, 0

			; Main.bas 571: ElseIf o = 5 And pz(s) Then
			dw if82_e_go
if82_5:
			dw kw_cpeqvl, var_sys_o, 5
			dw kw_ftov, tmp0
			dw kw_aget, arr_pz, var_sys_s, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if82_6

			; Main.bas 572: For o = 0 To 7
			dw kw_ztov, var_sys_o
for88_t:

			; Main.bas 573: Memory.WriteByte Far(s, &HFF20 + o), rk(s * 8 + o)
			dw kw_addl, var_sys_o, -224, tmp1
			dw p_far_c, var_sys_s, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_mulvl, var_sys_s, 8, tmp1
			dw kw_add, tmp1, var_sys_o, tmp1
			dw kw_aget8, arr_rk, tmp1, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 574: Next
			dw kw_next1l_n, var_sys_o, 7, for88_t
for88_e:

			; Main.bas 577: For o = 0 To 31                             ' (no store)
			dw kw_ztov, var_sys_o
for89_t:

			; Main.bas 578: Memory.WriteByte Far(s, STORE + o), 0
			dw kw_addl, var_sys_o, -256, tmp1
			dw p_far_c, var_sys_s, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 579: Next
			dw kw_next1l_n, var_sys_o, 31, for89_t
for89_e:

			; Main.bas 581: kq(s) = Memory.ReadByte(Far(t, d + 1)) : ra(s) = Memory.ReadWord(Far(t, d + 2))
			dw kw_addl, var_sys_d, 1, tmp2
			dw p_far_c, var_sys_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_aset, arr_kq, var_sys_s, var_memory_readbyte_readbyte
			dw kw_addl, var_sys_d, 2, tmp2
			dw p_far_c, var_sys_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_aset, arr_ra, var_sys_s, var_memory_readword_readword

			; Main.bas 582: dv(s) = Memory.ReadByte(Far(t, d + 4)) : dm(s) = Memory.ReadWord(Far(t, d + 6)) : wk(s) = -1
			dw kw_addl, var_sys_d, 4, tmp2
			dw p_far_c, var_sys_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_aset, arr_dv, var_sys_s, var_memory_readbyte_readbyte
			dw kw_addl, var_sys_d, 6, tmp2
			dw p_far_c, var_sys_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_aset, arr_dm, var_sys_s, var_memory_readword_readword
			dw kw_asetl, arr_wk, var_sys_s, -1

			; Main.bas 583: If s = front Then ToFront s
			dw kw_cpeqvv, var_sys_s, var_front
			dw kw_goto_iffalse_n, if82_e
			dw p_tofront_c, var_sys_s
if90_1:

			; Main.bas 584: Else
			dw if82_e_go
if82_6:

			; Main.bas 585: Sys = 1
			dw kw_ltov, 1, var_sys_sys

			; Main.bas 586: End If
if82_e:

			; Main.bas 587: End If
if76_5:
if76_e:
			dw p_sys_r

ntc_hg9_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg10_e - ntc_hg10) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg10_e - ntc_hg10) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg10_e - ntc_hg10) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg10:
; ============================================================
; function bankstamp (normal mode)
; ============================================================

p_bankstamp:

			; Main.bas 593: Dim p As Integer, n As Integer, i As Integer, k As Integer

			; Main.bas 594: BankStamp = 5381
			dw kw_ltov, 5381, var_bankstamp_bankstamp

			; Main.bas 595: For k = 0 To 2 Step 2
			dw kw_ztov, var_bankstamp_k
for91_t:

			; Main.bas 596: p = Hyp.Info(k) : n = Hyp.Info(k + 1)
			dw fn_hyp_info, var_bankstamp_k, var_bankstamp_p
			dw kw_addl, var_bankstamp_k, 1, tmp1
			dw fn_hyp_info, tmp1, var_bankstamp_n

			; Main.bas 597: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for92_l
			dw kw_forupv_n, var_bankstamp_i, for92_l, for92_e
for92_t:

			; Main.bas 598: BankStamp = (BankStamp * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_bankstamp, 33, tmp1
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp3
			dw fn_hyp_farptr, var_hp, tmp3, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp2
			dw fn_memory_readbyte, ltmp2, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp2
			dw kw_xorvv, tmp1, tmp2, var_bankstamp_bankstamp

			; Main.bas 599: Next
			dw kw_next1v_n, var_bankstamp_i, for92_l, for92_t
for92_e:

			; Main.bas 600: Next
			dw kw_nextupl_n, var_bankstamp_k, 2, 2, for91_t
for91_e:
			dw p_bankstamp_r

ntc_hg10_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg11_e - ntc_hg11) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg11_e - ntc_hg11) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg11_e - ntc_hg11) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg11:
; ============================================================
; sub puten (normal mode)
; ============================================================

p_puten:

			; Main.bas 605: If Len(en) > 51 Then en = Left$(en, 51)        ' (CybSys's block is 64 bytes, the text at 4 or 8 in it, op 7's
			dw kw_strlen, var_en, tmp0
			dw kw_scpgtvl, tmp0, 51
			dw kw_goto_iffalse_n, if93_1
			dw kw_strleft, stmp0, var_en, lit_51
			dw kw_strcpy, var_en, stmp0
if93_1:

			; Main.bas 607: Memory.WriteByte Far(t, a), Len(en)
ntc_rf5:
			dw p_far_c, 0, var_puten_a
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_strlen, var_en, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 608: Memory.Copy NearP(VarPtr(en)), Far(t, a + 1), Len(en)
			dw p_nearp_c, vp_var_en
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw kw_addl, var_puten_a, 1, tmp2
ntc_rf6:
			dw p_far_c, 0, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw kw_strlen, var_en, tmp2
			dw fn_memory_copy, ltmp0, ltmp1, tmp2, var_memory_copy_copy
			dw p_puten_r

ntc_hg11_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg12_e - ntc_hg12) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg12_e - ntc_hg12) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg12_e - ntc_hg12) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg12:
; ============================================================
; function hopen (normal mode)
; ============================================================

p_hopen:

			; Main.bas 614: HOpen = (Hyp.FileCall(100, VarPtr(dn), 0, 0, Len(dn), 0, 0) = 0)
			dw kw_strlen, var_dn, tmp4
			dw p_hyp_filecall_c, lit_100, vp_var_dn, lit_0, lit_0, tmp4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_ftov, var_hopen_hopen
			dw p_hopen_r

ntc_hg12_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg13_e - ntc_hg13) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg13_e - ntc_hg13) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg13_e - ntc_hg13) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg13:
; ============================================================
; sub hclose (normal mode)
; ============================================================

p_hclose:

			; Main.bas 620: Dim r As Integer

			; Main.bas 621: r = Hyp.FileCall(102, 0, 0, 0, 0, 0, 0)
			dw p_hyp_filecall_c, lit_102, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_hclose_r
			dw p_hclose_r

ntc_hg13_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg14_e - ntc_hg14) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg14_e - ntc_hg14) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg14_e - ntc_hg14) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg14:
; ============================================================
; sub filesshut (normal mode)
; ============================================================

p_filesshut:

			; Main.bas 626: Dim r As Integer

			; Main.bas 627: Hyp.FileShut t
ntc_rf7:
			dw p_hyp_fileshut_c, 0

			; Main.bas 630: r = Hyp.Svc(t, 0, 0, VarPtr(rb))               ' its claims freed (the service page)
ntc_rf8:
			dw p_hyp_svc_c, 0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_filesshut_r
			dw p_filesshut_r

ntc_hg14_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg15_e - ntc_hg15) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg15_e - ntc_hg15) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg15_e - ntc_hg15) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg15:
; ============================================================
; sub collected (normal mode)
; ============================================================

p_collected:

			; Main.bas 640: nc(t) = nc(t) + n
			dw kw_aget, arr_nc, var_collected_t, tmp1
ntc_rf9:
			dw kw_add, tmp1, 0, tmp1
			dw kw_aset, arr_nc, var_collected_t, tmp1

			; Main.bas 641: Hyp.Con wp(t), 0, n, IIf(t = front, 1, 0)       ' straight from the bank: no copy to main RAM
			dw kw_aget, arr_wp, var_collected_t, tmp0
			dw kw_cpeqvv, var_collected_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch94_0
			dw kw_ltov, 1, tmp3
			dw ch94_e_go
ch94_0:
			dw kw_ztov, tmp3
			dw ch94_e_go
ch94_1:
			dw kw_ztov, tmp3
ch94_e:
ntc_rf10:
			dw p_hyp_con_c, tmp0, lit_0, 0, tmp3
			dw p_collected_r

ntc_hg15_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg16_e - ntc_hg16) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg16_e - ntc_hg16) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg16_e - ntc_hg16) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg16:
; ============================================================
; sub puts (normal mode)
; ============================================================

p_puts:

			; Main.bas 646: Hyp.Con wp(t), VarPtr(s), Len(s), IIf(t = front, 1, 0)
ntc_rf11:
			dw kw_aget, arr_wp, 0, tmp0
			dw kw_strlen, var_puts_s, tmp2
ntc_rf12:
			dw kw_cpeqvv, 0, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch95_0
			dw kw_ltov, 1, tmp3
			dw ch95_e_go
ch95_0:
			dw kw_ztov, tmp3
			dw ch95_e_go
ch95_1:
			dw kw_ztov, tmp3
ch95_e:
			dw p_hyp_con_c, tmp0, vp_var_puts_s, tmp2, tmp3
			dw p_puts_r

ntc_hg16_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg17_e - ntc_hg17) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg17_e - ntc_hg17) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg17_e - ntc_hg17) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg17:
; ============================================================
; sub putln (normal mode)
; ============================================================

p_putln:

			; Main.bas 650: PutS t, s + Chr$(13) + Chr$(10)
			dw kw_strcpy, stmp1, var_putln_s
			dw kw_strcat, stmp1, str8
			dw kw_strcat, stmp1, str9
ntc_rf13:
			dw p_puts_c, 0, stmp1
			dw p_putln_r

ntc_hg17_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg18_e - ntc_hg18) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg18_e - ntc_hg18) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg18_e - ntc_hg18) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg18:
; ============================================================
; sub putc (normal mode)
; ============================================================

p_putc:

			; Main.bas 655: Hyp.Con wp(t), VarPtr(c), 1, IIf(t = front, 1, 0)   ' (the Integer's low byte is the character)
ntc_rf14:
			dw kw_aget, arr_wp, 0, tmp0
ntc_rf15:
			dw kw_cpeqvv, 0, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch96_0
			dw kw_ltov, 1, tmp3
			dw ch96_e_go
ch96_0:
			dw kw_ztov, tmp3
			dw ch96_e_go
ch96_1:
			dw kw_ztov, tmp3
ch96_e:
			dw p_hyp_con_c, tmp0, vp_var_putc_c, lit_1, tmp3
			dw p_putc_r

ntc_hg18_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg19_e - ntc_hg19) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg19_e - ntc_hg19) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg19_e - ntc_hg19) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg19:
; ============================================================
; function nearp (normal mode)
; ============================================================

p_nearp:

			; Main.bas 678: NearP = CLng(p)
			dw kw_l_itol, var_nearp_p, var_nearp_nearp

			; Main.bas 679: If p < 0 Then NearP = NearP + 65536
			dw kw_scpltvl, var_nearp_p, 0
			dw kw_goto_iffalse_n, if97_1
			dw kw_l_add, var_nearp_nearp, llit_65536, var_nearp_nearp
if97_1:
			dw p_nearp_r

ntc_hg19_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg20_e - ntc_hg20) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg20_e - ntc_hg20) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg20_e - ntc_hg20) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg20:
; ============================================================
; function far (normal mode)
; ============================================================

p_far:

			; Main.bas 684: Far = Hyp.FarPtr(Memory.BankPage(bk(t), ((a And &HC000) \ 16384) And 3), a)
			dw kw_aget, arr_bk, var_far_t, tmp2
			dw kw_andvl, var_far_a, -16384, tmp3
			dw kw_divvl, tmp3, 16384, tmp3
			dw kw_andvl, tmp3, 3, tmp3
			dw p_memory_bankpage_c, tmp2, tmp3
			dw kw_vtov, var_memory_bankpage_bankpage, tmp2
			dw fn_hyp_farptr, tmp2, var_far_a, var_far_far
			dw p_far_r

ntc_hg20_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg21_e - ntc_hg21) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg21_e - ntc_hg21) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg21_e - ntc_hg21) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg21:
; ============================================================
; sub clst (normal mode)
; ============================================================

p_clst:

			; Main.bas 689: PutS t, Chr$(27) + "E"
			dw kw_strcpy, stmp1, str10
			dw kw_strcat, stmp1, str11
ntc_rf16:
			dw p_puts_c, 0, stmp1
			dw p_clst_r

ntc_hg21_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg22_e - ntc_hg22) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg22_e - ntc_hg22) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg22_e - ntc_hg22) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg22:
; ============================================================
; sub tofront (normal mode)
; ============================================================

p_tofront:

			; Main.bas 694: Dim r As Integer

			; Main.bas 695: front = t
			dw kw_vtov, var_tofront_t, var_front

			; Main.bas 696: If st(t) = 0 Then OpenSlot t : Exit Sub
			dw kw_aget, arr_st, var_tofront_t, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if98_1
			dw p_openslot_c, var_tofront_t
			dw p_tofront_r
if98_1:

			; Main.bas 697: r = Hyp.Scr(Memory.ReadByte(Far(t, Hyp.CMODE)), 2)   ' the screen in its mode (cleared)
			dw p_far_c, var_tofront_t, lit_m2423
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp0
			dw p_hyp_scr_c, tmp0, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_tofront_r

			; Main.bas 698: Hyp.Show wp(t)
			dw kw_aget, arr_wp, var_tofront_t, tmp0
			dw p_hyp_show_c, tmp0

			; Main.bas 699: Inks t                                         ' (its own colours, if it set any: GUI's greens)
			dw p_inks_c, var_tofront_t
			dw p_tofront_r

ntc_hg22_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg23_e - ntc_hg23) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg23_e - ntc_hg23) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg23_e - ntc_hg23) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg23:
; ============================================================
; sub inks (normal mode)
; ============================================================

p_inks:

			; Main.bas 704: If t = 0 Then Hyp.Inks 0, 0, 0 : Exit Sub
			dw kw_cpeqvl, var_inks_t, 0
			dw kw_goto_iffalse_n, if99_1
			dw p_hyp_inks_c, lit_0, lit_0, lit_0
			dw p_inks_r
if99_1:

			; Main.bas 705: Hyp.Inks Memory.ReadByte(Far(t, Hyp.CINK)), Memory.ReadByte(Far(t, Hyp.CINK + 1)), Memory.ReadByte(Far(t, Hyp.CINK + 2))
			dw p_far_c, var_inks_t, lit_m2331
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp0
			dw p_far_c, var_inks_t, lit_m2330
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw p_far_c, var_inks_t, lit_m2329
			dw kw_l_mov, var_far_far, ltmp2
			dw fn_memory_readbyte, ltmp2, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp2
			dw p_hyp_inks_c, tmp0, tmp1, tmp2
			dw p_inks_r

ntc_hg23_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg24_e - ntc_hg24) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg24_e - ntc_hg24) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg24_e - ntc_hg24) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg24:
; ============================================================
; sub setmode (normal mode)
; ============================================================

p_setmode:

			; Main.bas 712: Dim r As Integer

			; Main.bas 713: Memory.WriteByte Far(t, Hyp.CCOLS), Hyp.Scr(m, 0)
			dw p_far_c, var_setmode_t, lit_m2425
			dw kw_l_mov, var_far_far, ltmp0
			dw p_hyp_scr_c, var_setmode_m, lit_0
			dw kw_vtov, var_hyp_scr_scr, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 714: Memory.WriteByte Far(t, Hyp.CROWS), Hyp.Scr(m, 1)
			dw p_far_c, var_setmode_t, lit_m2424
			dw kw_l_mov, var_far_far, ltmp0
			dw p_hyp_scr_c, var_setmode_m, lit_1
			dw kw_vtov, var_hyp_scr_scr, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 715: Memory.WriteByte Far(t, Hyp.CMODE), m
			dw p_far_c, var_setmode_t, lit_m2423
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_setmode_m

			; Main.bas 716: en = Left$("[" + N(t) + "]   ", 4)
			dw p_n_c, var_setmode_t
			dw kw_strcpy, stmp1, var_n_n
			dw kw_strcpy, stmp0, str12
			dw kw_strcat, stmp0, stmp1
			dw kw_strcat, stmp0, str13
			dw kw_strleft, stmp0, stmp0, lit_4
			dw kw_strcpy, var_en, stmp0

			; Main.bas 717: Memory.Copy NearP(VarPtr(en)), Far(t, Hyp.CSTRIP), 4
			dw p_nearp_c, vp_var_en
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw p_far_c, var_setmode_t, lit_m2422
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_4, var_memory_copy_copy

			; Main.bas 718: If t = front Then r = Hyp.Scr(m, 2)
			dw kw_cpeqvv, var_setmode_t, var_front
			dw kw_goto_iffalse_n, if100_1
			dw p_hyp_scr_c, var_setmode_m, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_setmode_r
if100_1:

			; Main.bas 719: If t = front Then Inks t
			dw kw_cpeqvv, var_setmode_t, var_front
			dw kw_goto_iffalse_n, if101_1
			dw p_inks_c, var_setmode_t
if101_1:

			; Main.bas 720: ClsT t
			dw p_clst_c, var_setmode_t
			dw p_setmode_r

ntc_hg24_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg25_e - ntc_hg25) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg25_e - ntc_hg25) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg25_e - ntc_hg25) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg25:
; ============================================================
; sub showtop (normal mode)
; ============================================================

p_showtop:

			; Main.bas 883: Dim j As Integer

			; Main.bas 884: If front <> 0 Then back = front
			dw kw_cpnevl, var_front, 0
			dw kw_goto_iffalse_n, if102_1
			dw kw_vtov, var_front, var_back
if102_1:

			; Main.bas 885: front = 0
			dw kw_ztov, var_front

			; Main.bas 886: j = Hyp.Scr(0, 2)               ' TOP in MODE 2 (80 x 25), the screen cleared
			dw p_hyp_scr_c, lit_0, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_showtop_j

			; Main.bas 887: Inks 0                          ' (the console's colours)
			dw p_inks_c, lit_0

			; Main.bas 888: txs = 0
			dw kw_ztov, var_txs

			; Main.bas 889: TopLines back, 1
			dw p_toplines_c, var_back, lit_1
			dw p_showtop_r

ntc_hg25_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg26_e - ntc_hg26) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg26_e - ntc_hg26) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg26_e - ntc_hg26) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg26:
; ============================================================
; sub toplines (normal mode)
; ============================================================

p_toplines:

			; Main.bas 895: Dim j As Integer, s As String Max 14

			; Main.bas 896: txn = 0
			dw kw_ztov, var_txn

			; Main.bas 897: TopAdd "CyborgOS TOP"
			dw p_topadd_c, str14

			; Main.bas 898: If keys Then TopAdd "Control + ESC: back, " + SK() + ": that slot" Else TopAdd ""   ' (25 rows: 20 slots)
ntc_rf17:
			dw kw_goto_ifzero_n, 0, if103_1
			dw p_sk_c
			dw kw_strcpy, stmp1, var_sk_sk
			dw kw_strcpy, stmp0, str15
			dw kw_strcat, stmp0, stmp1
			dw kw_strcat, stmp0, str16
			dw p_topadd_c, stmp0
			dw if103_e_go
if103_1:
			dw p_topadd_c, str2
if103_e:

			; Main.bas 899: TopAdd "SLOT  STATE          PROGRAM         TURNS/S   BDOS/S  CHARS/S   (last second)"
			dw p_topadd_c, str17

			; Main.bas 900: For j = 1 To ns
			dw kw_ltov, 1, var_toplines_j
			dw kw_vtov, var_ns, for104_l
			dw kw_forupv_n, var_toplines_j, for104_l, for104_e
for104_t:

			; Main.bas 901: If st(j) = 0 Then
			dw kw_aget, arr_st, var_toplines_j, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if105_1

			; Main.bas 902: s = "-"
			dw kw_strcpy, var_toplines_s, str18

			; Main.bas 903: ElseIf st(j) = 1 Then
			dw if105_e_go
if105_1:
			dw kw_aget, arr_st, var_toplines_j, tmp0
			dw kw_cpeqvl, tmp0, 1
			dw kw_goto_iffalse_n, if105_2

			; Main.bas 904: s = "command line"
			dw kw_strcpy, var_toplines_s, str19

			; Main.bas 905: ElseIf pz(j) Then
			dw if105_e_go
if105_2:
			dw kw_aget, arr_pz, var_toplines_j, tmp0
			dw kw_goto_ifzero_n, tmp0, if105_3

			; Main.bas 906: s = "paused"
			dw kw_strcpy, var_toplines_s, str20

			; Main.bas 907: ElseIf wk(j) >= 0 Then
			dw if105_e_go
if105_3:
			dw kw_aget, arr_wk, var_toplines_j, tmp0
			dw kw_scpgevl, tmp0, 0
			dw kw_goto_iffalse_n, if105_4

			; Main.bas 908: s = "waiting (key)"
			dw kw_strcpy, var_toplines_s, str21

			; Main.bas 909: Else
			dw if105_e_go
if105_4:

			; Main.bas 910: s = "running"
			dw kw_strcpy, var_toplines_s, str22

			; Main.bas 911: End If
if105_e:

			; Main.bas 912: en = ""
			dw kw_strcpy, var_en, str2

			; Main.bas 913: If st(j) = 2 Then GetNm j
			dw kw_aget, arr_st, var_toplines_j, tmp0
			dw kw_cpeqvl, tmp0, 2
			dw kw_goto_iffalse_n, if106_1
			dw p_getnm_c, var_toplines_j
if106_1:

			; Main.bas 914: TopAdd " " + Right$(" " + N(j), 2) + IIf(j = mark, "*", " ") + "  " + Left$(s + Space$(15), 15) + Left$(en + Space$(13), 13) + Pad(Rate(lt(j), ld)) + Pad(Rate(lb(j), ld)) + Pad(Rate(lc(j), ld))
			dw p_n_c, var_toplines_j
			dw kw_strcpy, stmp2, var_n_n
			dw kw_strcpy, stmp1, str23
			dw kw_strcat, stmp1, stmp2
			dw kw_strright, stmp1, stmp1, lit_2
			dw kw_strcpy, stmp0, str23
			dw kw_strcat, stmp0, stmp1
ntc_rf18:
			dw kw_cpeqvv, var_toplines_j, 0
			dw kw_ftov, tmp1
			dw kw_goto_ifzero_n, tmp1, ch107_0
			dw kw_strcpy, stmp1, str24
			dw ch107_e_go
ch107_0:
			dw kw_strcpy, stmp1, str23
			dw ch107_e_go
ch107_1:
			dw kw_strcpy, stmp1, str2
ch107_e:
			dw kw_strcat, stmp0, stmp1
			dw kw_strcat, stmp0, str25
			dw kw_strspace, stmp2, lit_15
			dw kw_strcpy, stmp1, var_toplines_s
			dw kw_strcat, stmp1, stmp2
			dw kw_strleft, stmp1, stmp1, lit_15
			dw kw_strcat, stmp0, stmp1
			dw kw_strspace, stmp2, lit_13
			dw kw_strcpy, stmp1, var_en
			dw kw_strcat, stmp1, stmp2
			dw kw_strleft, stmp1, stmp1, lit_13
			dw kw_strcat, stmp0, stmp1
			dw kw_aget, arr_lt, var_toplines_j, tmp1
			dw p_rate_c, tmp1, var_ld
			dw kw_vtov, var_rate_rate, tmp1
			dw p_pad_c, tmp1
			dw kw_strcpy, stmp1, var_pad_pad
			dw kw_strcat, stmp0, stmp1
			dw kw_aget, arr_lb, var_toplines_j, tmp1
			dw p_rate_c, tmp1, var_ld
			dw kw_vtov, var_rate_rate, tmp1
			dw p_pad_c, tmp1
			dw kw_strcpy, stmp1, var_pad_pad
			dw kw_strcat, stmp0, stmp1
			dw kw_aget, arr_lc, var_toplines_j, tmp1
			dw p_rate_c, tmp1, var_ld
			dw kw_vtov, var_rate_rate, tmp1
			dw p_pad_c, tmp1
			dw kw_strcpy, stmp1, var_pad_pad
			dw kw_strcat, stmp0, stmp1
			dw p_topadd_c, stmp0

			; Main.bas 915: Next
			dw kw_next1v_n, var_toplines_j, for104_l, for104_t
for104_e:

			; Main.bas 916: TopAdd ""
			dw p_topadd_c, str2

			; Main.bas 917: Totals
			dw p_totals_c

			; Main.bas 918: TopAdd en
			dw p_topadd_c, var_en
			dw p_toplines_r

ntc_hg26_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg27_e - ntc_hg27) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg27_e - ntc_hg27) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg27_e - ntc_hg27) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg27:
; ============================================================
; sub totals (normal mode)
; ============================================================

p_totals:

			; Main.bas 923: en = "Total memory: " + N(Memory.RamSize()) + " KB   Free memory: " + N(Memory.FreePages() * 16) + " KB"
			dw fn_memory_ramsize, var_memory_ramsize_ramsize
			dw kw_vtov, var_memory_ramsize_ramsize, tmp1
			dw p_n_c, tmp1
			dw kw_strcpy, stmp1, var_n_n
			dw kw_strcpy, stmp0, str26
			dw kw_strcat, stmp0, stmp1
			dw kw_strcat, stmp0, str27
			dw fn_memory_freepages, var_memory_freepages_freepages
			dw kw_vtov, var_memory_freepages_freepages, tmp1
			dw kw_mulvl, tmp1, 16, tmp1
			dw p_n_c, tmp1
			dw kw_strcpy, stmp1, var_n_n
			dw kw_strcat, stmp0, stmp1
			dw kw_strcpy, var_en, stmp0
			dw kw_strcat, var_en, str28
			dw p_totals_r

ntc_hg27_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg28_e - ntc_hg28) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg28_e - ntc_hg28) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg28_e - ntc_hg28) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg28:
; ============================================================
; sub topadd (normal mode)
; ============================================================

p_topadd:

			; Main.bas 931: If txs = 0 Then
			dw kw_cpeqvl, var_txs, 0
			dw kw_goto_iffalse_n, if108_1

			; Main.bas 932: Hyp.Say VarPtr(s), Len(s), 0, txn          ' straight into screen memory (Print took ~0.7 s)
			dw kw_strlen, var_topadd_s, tmp1
			dw p_hyp_say_c, vp_var_topadd_s, tmp1, lit_0, var_txn

			; Main.bas 933: Else
			dw if108_e_go
if108_1:

			; Main.bas 934: PutLn txs, s
			dw p_putln_c, var_txs, var_topadd_s

			; Main.bas 935: End If
if108_e:

			; Main.bas 936: txn = txn + 1
			dw kw_inc, var_txn
			dw p_topadd_r

ntc_hg28_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg29_e - ntc_hg29) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg29_e - ntc_hg29) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg29_e - ntc_hg29) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg29:
; ============================================================
; sub roll (normal mode)
; ============================================================

p_roll:

			; Main.bas 941: Dim j As Integer

			; Main.bas 942: ld = Ticks - td
			dw kw_ticks, tmp0
			dw kw_subvv, tmp0, var_td, var_ld

			; Main.bas 943: td = Ticks
			dw kw_ticks, tmp0
			dw kw_vtov, tmp0, var_td

			; Main.bas 944: For j = 1 To ns
			dw kw_ltov, 1, var_roll_j
			dw kw_vtov, var_ns, for109_l
			dw kw_forupv_n, var_roll_j, for109_l, for109_e
for109_t:

			; Main.bas 945: lt(j) = tn(j) : lb(j) = nb(j) : lc(j) = nc(j)
			dw kw_aget, arr_tn, var_roll_j, tmp1
			dw kw_aset, arr_lt, var_roll_j, tmp1
			dw kw_aget, arr_nb, var_roll_j, tmp1
			dw kw_aset, arr_lb, var_roll_j, tmp1
			dw kw_aget, arr_nc, var_roll_j, tmp1
			dw kw_aset, arr_lc, var_roll_j, tmp1

			; Main.bas 946: tn(j) = 0 : nb(j) = 0 : nc(j) = 0
			dw kw_asetl, arr_tn, var_roll_j, 0
			dw kw_asetl, arr_nb, var_roll_j, 0
			dw kw_asetl, arr_nc, var_roll_j, 0

			; Main.bas 947: Next
			dw kw_next1v_n, var_roll_j, for109_l, for109_t
for109_e:
			dw p_roll_r

ntc_hg29_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg30_e - ntc_hg30) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg30_e - ntc_hg30) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg30_e - ntc_hg30) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg30:
; ============================================================
; function pad (normal mode)
; ============================================================

p_pad:

			; Main.bas 952: Pad = Right$(Space$(9) + N(v), 9)
			dw kw_strspace, stmp1, lit_9
			dw p_n_c, var_pad_v
			dw kw_strcpy, stmp2, var_n_n
			dw kw_strcat, stmp1, stmp2
			dw kw_strright, var_pad_pad, stmp1, lit_9
			dw p_pad_r

ntc_hg30_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg31_e - ntc_hg31) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg31_e - ntc_hg31) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg31_e - ntc_hg31) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg31:
; ============================================================
; function rate (normal mode)
; ============================================================

p_rate:

			; Main.bas 957: If n > 1000 Then Rate = n \ (d \ 300 + 1) Else Rate = n * 30 \ (d \ 10 + 1)
			dw kw_scpgtvl, var_rate_n, 1000
			dw kw_goto_iffalse_n, if110_1
ntc_rf19:
			dw kw_divvl, 0, 300, tmp2
			dw kw_inc, tmp2
			dw kw_divvv, var_rate_n, tmp2, var_rate_rate
			dw if110_e_go
if110_1:
			dw kw_mulvl, var_rate_n, 30, tmp1
ntc_rf20:
			dw kw_divvl, 0, 10, tmp2
			dw kw_inc, tmp2
			dw kw_divvv, tmp1, tmp2, var_rate_rate
if110_e:
			dw p_rate_r

ntc_hg31_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg32_e - ntc_hg32) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg32_e - ntc_hg32) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg32_e - ntc_hg32) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg32:
; ============================================================
; sub install (normal mode)
; ============================================================

p_install:

			; Main.bas 964: Dim p As Integer, n As Integer

			; Main.bas 965: p = Hyp.Info(0) : n = Hyp.Info(1)             ' (one Info result each: it is one variable)
			dw fn_hyp_info, lit_0, var_install_p
			dw fn_hyp_info, lit_1, var_install_n

			; Main.bas 966: Memory.Copy Hyp.FarPtr(hp, p), Far(t, 0), n   ' (from the hypervisor's page)
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_0
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 967: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_install_p
			dw fn_hyp_info, lit_3, var_install_n

			; Main.bas 968: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.STUB), n
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m4352
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 969: Memory.Copy Hyp.FarPtr(hp, Hyp.HFONT), Far(t, Hyp.FONT), 768   ' the font (Con draws from it)
			dw fn_hyp_farptr, var_hp, lit_4096, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m3328
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_768, var_memory_copy_copy

			; Main.bas 970: Memory.WriteByte Far(t, Hyp.OBUF + 128), 0      ' no characters collected
			dw p_far_c, var_install_t, lit_m2432
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 971: Memory.WriteByte Far(t, Hyp.KEY), 0             ' no key waiting
			dw p_far_c, var_install_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 972: kq(t) = 0
			dw kw_asetl, arr_kq, var_install_t, 0

			; Main.bas 975: For n = 0 To 31                                 ' no store yet
			dw kw_ztov, var_install_n
for111_t:

			; Main.bas 976: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_install_n, -256, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 977: Next
			dw kw_next1l_n, var_install_n, 31, for111_t
for111_e:
			dw p_install_r

ntc_hg32_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg33_e - ntc_hg33) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg33_e - ntc_hg33) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg33_e - ntc_hg33) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg33:
; ============================================================
; sub resetslot (normal mode)
; ============================================================

p_resetslot:

			; Main.bas 984: FilesShut s
			dw p_filesshut_c, var_resetslot_s

			; Main.bas 987: If st(s) = 2 Then StoreFree s
			dw kw_aget, arr_st, var_resetslot_s, tmp0
			dw kw_cpeqvl, tmp0, 2
			dw kw_goto_iffalse_n, if112_1
			dw p_storefree_c, var_resetslot_s
if112_1:

			; Main.bas 989: st(s) = 0 : pz(s) = 0
			dw kw_asetl, arr_st, var_resetslot_s, 0
			dw kw_asetl, arr_pz, var_resetslot_s, 0

			; Main.bas 992: dv(s) = 0
			dw kw_asetl, arr_dv, var_resetslot_s, 0

			; Main.bas 994: kq(s) = 0
			dw kw_asetl, arr_kq, var_resetslot_s, 0

			; Main.bas 995: wk(s) = -1
			dw kw_asetl, arr_wk, var_resetslot_s, -1

			; Main.bas 996: tn(s) = 0 : nb(s) = 0 : nc(s) = 0
			dw kw_asetl, arr_tn, var_resetslot_s, 0
			dw kw_asetl, arr_nb, var_resetslot_s, 0
			dw kw_asetl, arr_nc, var_resetslot_s, 0

			; Main.bas 997: lt(s) = 0 : lb(s) = 0 : lc(s) = 0
			dw kw_asetl, arr_lt, var_resetslot_s, 0
			dw kw_asetl, arr_lb, var_resetslot_s, 0
			dw kw_asetl, arr_lc, var_resetslot_s, 0

			; Main.bas 998: If s = front Then
			dw kw_cpeqvv, var_resetslot_s, var_front
			dw kw_goto_iffalse_n, if113_1

			; Main.bas 999: Install s
			dw p_install_c, var_resetslot_s

			; Main.bas 1000: st(s) = 1
			dw kw_asetl, arr_st, var_resetslot_s, 1

			; Main.bas 1001: SetMode s, 1
			dw p_setmode_c, var_resetslot_s, lit_1

			; Main.bas 1002: PutLn s, "CyborgOS slot " + N(s) + " of " + N(ns) + " - " + SK() + ", Control + ESC TOP, HELP"
			dw p_n_c, var_resetslot_s
			dw kw_strcpy, stmp2, var_n_n
			dw kw_strcpy, stmp1, str29
			dw kw_strcat, stmp1, stmp2
			dw kw_strcat, stmp1, str30
			dw p_n_c, var_ns
			dw kw_strcpy, stmp2, var_n_n
			dw kw_strcat, stmp1, stmp2
			dw kw_strcat, stmp1, str31
			dw p_sk_c
			dw kw_strcpy, stmp2, var_sk_sk
			dw kw_strcat, stmp1, stmp2
			dw kw_strcat, stmp1, str32
			dw p_putln_c, var_resetslot_s, stmp1

			; Main.bas 1003: PutLn s, ""                   ' a blank line under the title
			dw p_putln_c, var_resetslot_s, str2

			; Main.bas 1004: End If                          ' (the prompt: the command line puts it after the command)
if113_1:
			dw p_resetslot_r

ntc_hg33_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg34_e - ntc_hg34) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg34_e - ntc_hg34) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg34_e - ntc_hg34) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg34:
; ============================================================
; sub openslot (normal mode)
; ============================================================

p_openslot:

			; Main.bas 1008: Install t
			dw p_install_c, var_openslot_t

			; Main.bas 1009: st(t) = 1
			dw kw_asetl, arr_st, var_openslot_t, 1

			; Main.bas 1010: SetMode t, 1                    ' MODE S: 80 x 24 and the status strip
			dw p_setmode_c, var_openslot_t, lit_1

			; Main.bas 1011: PutLn t, "CyborgOS slot " + N(t) + " of " + N(ns) + " - " + SK() + ", Control + ESC TOP, HELP"
			dw p_n_c, var_openslot_t
			dw kw_strcpy, stmp2, var_n_n
			dw kw_strcpy, stmp1, str29
			dw kw_strcat, stmp1, stmp2
			dw kw_strcat, stmp1, str30
			dw p_n_c, var_ns
			dw kw_strcpy, stmp2, var_n_n
			dw kw_strcat, stmp1, stmp2
			dw kw_strcat, stmp1, str31
			dw p_sk_c
			dw kw_strcpy, stmp2, var_sk_sk
			dw kw_strcat, stmp1, stmp2
			dw kw_strcat, stmp1, str32
			dw p_putln_c, var_openslot_t, stmp1

			; Main.bas 1012: PutLn t, ""                     ' a blank line under the title
			dw p_putln_c, var_openslot_t, str2

			; Main.bas 1013: Prompt t
			dw p_prompt_c, var_openslot_t
			dw p_openslot_r

ntc_hg34_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg35_e - ntc_hg35) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg35_e - ntc_hg35) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg35_e - ntc_hg35) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg35:
; ============================================================
; function sk (normal mode)
; ============================================================

p_sk:

			; Main.bas 1018: If ns <= 9 Then
			dw kw_scplevl, var_ns, 9
			dw kw_goto_iffalse_n, if114_1

			; Main.bas 1019: SK = "Control + 1-" + N(ns)
			dw p_n_c, var_ns
			dw kw_strcpy, stmp3, var_n_n
			dw kw_strcpy, var_sk_sk, str33
			dw kw_strcat, var_sk_sk, stmp3

			; Main.bas 1020: ElseIf ns = 10 Then
			dw if114_e_go
if114_1:
			dw kw_cpeqvl, var_ns, 10
			dw kw_goto_iffalse_n, if114_2

			; Main.bas 1021: SK = "Control + 1-9, 0"
			dw kw_strcpy, var_sk_sk, str34

			; Main.bas 1022: Else
			dw if114_e_go
if114_2:

			; Main.bas 1023: SK = "Control + 1-9, 0 (twice 11-" + N(ns) + ")"
			dw p_n_c, var_ns
			dw kw_strcpy, stmp3, var_n_n
			dw kw_strcpy, stmp2, str35
			dw kw_strcat, stmp2, stmp3
			dw kw_strcpy, var_sk_sk, stmp2
			dw kw_strcat, var_sk_sk, str36

			; Main.bas 1024: End If
if114_e:
			dw p_sk_r

ntc_hg35_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg36_e - ntc_hg36) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg36_e - ntc_hg36) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg36_e - ntc_hg36) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg36:
; ============================================================
; sub getnm (normal mode)
; ============================================================

p_getnm:

			; Main.bas 1031: Dim n As Integer

			; Main.bas 1032: n = Memory.ReadByte(Far(t, NMLEN))
ntc_rf21:
			dw p_far_c, 0, lit_m2344
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_getnm_n

			; Main.bas 1033: en = Space$(12)
			dw kw_strspace, stmp0, lit_12
			dw kw_strcpy, var_en, stmp0

			; Main.bas 1034: Memory.Copy Far(t, NMBUF), NearP(VarPtr(en)), n
ntc_rf22:
			dw p_far_c, 0, lit_m2343
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_var_en
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_getnm_n, var_memory_copy_copy

			; Main.bas 1035: en = Left$(en, n)
			dw kw_strleft, stmp0, var_en, var_getnm_n
			dw kw_strcpy, var_en, stmp0
			dw p_getnm_r

ntc_hg36_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg37_e - ntc_hg37) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg37_e - ntc_hg37) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg37_e - ntc_hg37) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg37:
; ============================================================
; function n (normal mode)
; ============================================================

p_n:

			; Main.bas 1039: N = Trim$(Str$(v))
			dw kw_strstr, stmp3, var_n_v
			dw kw_strtrim, var_n_n, stmp3
			dw p_n_r

ntc_hg37_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg38_e - ntc_hg38) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg38_e - ntc_hg38) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg38_e - ntc_hg38) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg38:
; ============================================================
; sub prompt (normal mode)
; ============================================================

p_prompt:

			; Main.bas 1043: Memory.WriteByte Far(t, LNLEN), 0                ' an empty command line
ntc_rf23:
			dw p_far_c, 0, lit_m2417
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 1044: PutS t, N(t) + "> "
ntc_rf24:
			dw p_n_c, 0
			dw kw_strcpy, stmp1, var_n_n
			dw kw_strcat, stmp1, str37
ntc_rf25:
			dw p_puts_c, 0, stmp1
			dw p_prompt_r

ntc_hg38_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg39_e - ntc_hg39) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg39_e - ntc_hg39) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg39_e - ntc_hg39) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg39:
; ============================================================
; sub keyin (normal mode)
; ============================================================

p_keyin:

			; Main.bas 1049: Dim t As Integer, n As Integer

			; Main.bas 1050: If front = 0 Then
			dw kw_cpeqvl, var_front, 0
			dw kw_goto_iffalse_n, if115_1

			; Main.bas 1051: Exit Sub                      ' TOP stays until Control + ESC or Control + a slot
			dw p_keyin_r

			; Main.bas 1052: End If
if115_1:

			; Main.bas 1053: t = front
			dw kw_vtov, var_front, var_keyin_t

			; Main.bas 1057: If st(t) = 2 Then
			dw kw_aget, arr_st, var_keyin_t, tmp0
			dw kw_cpeqvl, tmp0, 2
			dw kw_goto_iffalse_n, if116_1

			; Main.bas 1058: If k = &HFC Then k = 27                       ' (ESC: the firmware's #FC - CP/M's #1B, as Amstrad's CP/M)
			dw kw_cpeqvl, var_keyin_k, 252
			dw kw_goto_iffalse_n, if117_1
			dw kw_ltov, 27, var_keyin_k
if117_1:

			; Main.bas 1059: kq(t) = k                                     ' the key into its bank: its BDOS answers from it
			dw kw_aset, arr_kq, var_keyin_t, var_keyin_k

			; Main.bas 1060: Memory.WriteByte Far(t, Hyp.KEY), k
			dw p_far_c, var_keyin_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_keyin_k

			; Main.bas 1061: Exit Sub
			dw p_keyin_r

			; Main.bas 1062: End If
if116_1:

			; Main.bas 1063: n = Memory.ReadByte(Far(t, LNLEN))             ' the command line so far (in the slot's bank)
			dw p_far_c, var_keyin_t, lit_m2417
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_keyin_n

			; Main.bas 1064: If k = 13 Then
			dw kw_cpeqvl, var_keyin_k, 13
			dw kw_goto_iffalse_n, if118_1

			; Main.bas 1065: PutLn t, ""
			dw p_putln_c, var_keyin_t, str2

			; Main.bas 1066: Command t
			dw p_command_c, var_keyin_t

			; Main.bas 1067: If st(t) = 1 And wt = 0 And front = t Then Prompt t
			dw kw_aget, arr_st, var_keyin_t, tmp0
			dw kw_cpeqvl, tmp0, 1
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_wt, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_cpeqvv, var_front, var_keyin_t
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if118_e
			dw p_prompt_c, var_keyin_t
if119_1:

			; Main.bas 1068: ElseIf k = 127 Or k = 8 Then
			dw if118_e_go
if118_1:
			dw kw_cpeqvl, var_keyin_k, 127
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_keyin_k, 8
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if118_2

			; Main.bas 1069: If n > 0 Then
			dw kw_scpgtvl, var_keyin_n, 0
			dw kw_goto_iffalse_n, if118_e

			; Main.bas 1070: Memory.WriteByte Far(t, LNLEN), n - 1
			dw p_far_c, var_keyin_t, lit_m2417
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_addl, var_keyin_n, -1, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 1071: PutC t, 8 : PutC t, 32 : PutC t, 8
			dw p_putc_c, var_keyin_t, lit_8
			dw p_putc_c, var_keyin_t, lit_32
			dw p_putc_c, var_keyin_t, lit_8

			; Main.bas 1072: End If
if120_1:

			; Main.bas 1073: ElseIf k >= 32 And k < 127 And n < 70 Then
			dw if118_e_go
if118_2:
			dw kw_scpgevl, var_keyin_k, 32
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_keyin_k, 127
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_scpltvl, var_keyin_n, 70
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if118_3

			; Main.bas 1074: Memory.WriteByte Far(t, LNBUF + n), k
			dw kw_addl, var_keyin_n, -2416, tmp1
			dw p_far_c, var_keyin_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_keyin_k

			; Main.bas 1075: Memory.WriteByte Far(t, LNLEN), n + 1
			dw p_far_c, var_keyin_t, lit_m2417
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_addl, var_keyin_n, 1, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 1076: PutC t, k
			dw p_putc_c, var_keyin_t, var_keyin_k

			; Main.bas 1077: End If
if118_3:
if118_e:
			dw p_keyin_r

ntc_hg39_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg40_e - ntc_hg40) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg40_e - ntc_hg40) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg40_e - ntc_hg40) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg40:
; ============================================================
; sub command (normal mode)
; ============================================================

p_command:

			; Main.bas 1081: Dim c As String Max 72, p As Integer, s As Integer

			; Main.bas 1082: p = Memory.ReadByte(Far(t, LNLEN))              ' the command line, from the slot's bank
			dw p_far_c, var_command_t, lit_m2417
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_command_p

			; Main.bas 1083: Memory.Copy Far(t, LNBUF), NearP(VarPtr(ob)), p
			dw p_far_c, var_command_t, lit_m2416
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_var_ob
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_command_p, var_memory_copy_copy

			; Main.bas 1084: c = UCase$(Trim$(Left$(ob, p)))
			dw kw_strleft, stmp0, var_ob, var_command_p
			dw kw_strtrim, stmp0, stmp0
			dw kw_strucase, stmp0, stmp0
			dw kw_strcpy, var_command_c, stmp0

			; Main.bas 1085: a = "" : b = ""
			dw kw_strcpy, var_a, str2
			dw kw_strcpy, var_b, str2

			; Main.bas 1086: p = InStr(c, " ")
			dw kw_strinstr, lit_1, var_command_c, str23, var_command_p

			; Main.bas 1087: If p > 0 Then
			dw kw_scpgtvl, var_command_p, 0
			dw kw_goto_iffalse_n, if121_1

			; Main.bas 1088: a = Trim$(Mid$(c, p + 1))
			dw kw_addl, var_command_p, 1, tmp1
			dw kw_strmid, stmp0, var_command_c, tmp1, lit_255
			dw kw_strtrim, stmp0, stmp0
			dw kw_strcpy, var_a, stmp0

			; Main.bas 1089: c = Left$(c, p - 1)
			dw kw_addl, var_command_p, -1, tmp1
			dw kw_strleft, stmp0, var_command_c, tmp1
			dw kw_strcpy, var_command_c, stmp0

			; Main.bas 1090: End If
if121_1:

			; Main.bas 1091: p = InStr(a, " ")
			dw kw_strinstr, lit_1, var_a, str23, var_command_p

			; Main.bas 1092: If p > 0 Then
			dw kw_scpgtvl, var_command_p, 0
			dw kw_goto_iffalse_n, if122_1

			; Main.bas 1093: b = Trim$(Mid$(a, p + 1))
			dw kw_addl, var_command_p, 1, tmp1
			dw kw_strmid, stmp0, var_a, tmp1, lit_255
			dw kw_strtrim, stmp0, stmp0
			dw kw_strcpy, var_b, stmp0

			; Main.bas 1094: a = Left$(a, p - 1)
			dw kw_addl, var_command_p, -1, tmp1
			dw kw_strleft, stmp0, var_a, tmp1
			dw kw_strcpy, var_a, stmp0

			; Main.bas 1095: End If
if122_1:

			; Main.bas 1096: If Right$(c, 1) = ":" And a = "" Then a = c : c = "CV"   ' B: or IDE: alone: CV B:, CV IDE: (CV.CYB)
			dw kw_strright, stmp0, var_command_c, lit_1
			dw kw_strcmpeq, stmp0, str38
			dw kw_ftov, tmp0
			dw kw_strcmpeq, var_a, str2
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if123_1
			dw kw_strcpy, var_a, var_command_c
			dw kw_strcpy, var_command_c, str39
if123_1:

			; Main.bas 1097: Select Case c
			dw kw_strcpy, var_command___sel124, var_command_c

			; Main.bas 1098: Case ""
			dw kw_strcmpeq, var_command___sel124, str2
			dw kw_goto_iffalse_n, sel124_1
sel124_b1:

			; Main.bas 1099: Case "CLS"
			dw sel124_e_go
sel124_1:
			dw kw_strcmpeq, var_command___sel124, str40
			dw kw_goto_iffalse_n, sel124_2
sel124_b2:

			; Main.bas 1100: ClsT t
			dw p_clst_c, var_command_t

			; Main.bas 1101: Case "RUN"                                 ' RUN [slot] name [tail]: the program on the disc even
			dw sel124_e_go
sel124_2:
			dw kw_strcmpeq, var_command___sel124, str41
			dw kw_goto_iffalse_n, sel124_3
sel124_b3:

			; Main.bas 1102: s = t                                    ' when a command has its name; with a slot: in that one
			dw kw_vtov, var_command_t, var_command_s

			; Main.bas 1103: If a <> "" And N(Val(a)) = a Then
			dw kw_strcmpne, var_a, str2
			dw kw_ftov, tmp0
			dw kw_strval, var_a, tmp1
			dw p_n_c, tmp1
			dw kw_strcpy, stmp1, var_n_n
			dw kw_strcmpeq, stmp1, var_a
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if125_1

			; Main.bas 1104: s = Val(a) : a = b : b = ""
			dw kw_strval, var_a, var_command_s
			dw kw_strcpy, var_a, var_b
			dw kw_strcpy, var_b, str2

			; Main.bas 1105: p = InStr(a, " ")
			dw kw_strinstr, lit_1, var_a, str23, var_command_p

			; Main.bas 1106: If p > 0 Then b = Trim$(Mid$(a, p + 1)) : a = Left$(a, p - 1)
			dw kw_scpgtvl, var_command_p, 0
			dw kw_goto_iffalse_n, if126_1
			dw kw_addl, var_command_p, 1, tmp1
			dw kw_strmid, stmp0, var_a, tmp1, lit_255
			dw kw_strtrim, stmp0, stmp0
			dw kw_strcpy, var_b, stmp0
			dw kw_addl, var_command_p, -1, tmp1
			dw kw_strleft, stmp0, var_a, tmp1
			dw kw_strcpy, var_a, stmp0
if126_1:

			; Main.bas 1107: End If
if125_1:

			; Main.bas 1108: If s < 1 Or s > ns Then PutLn t, "no slot" + Str$(s) : Exit Sub
			dw kw_scpltvl, var_command_s, 1
			dw kw_ftov, tmp0
			dw kw_scpgtvv, var_command_s, var_ns
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if127_1
			dw kw_strstr, stmp2, var_command_s
			dw kw_strcpy, stmp1, str42
			dw kw_strcat, stmp1, stmp2
			dw p_putln_c, var_command_t, stmp1
			dw p_command_r
if127_1:

			; Main.bas 1109: If st(s) = 2 Then PutLn t, "slot" + Str$(s) + " is busy" : Exit Sub
			dw kw_aget, arr_st, var_command_s, tmp0
			dw kw_cpeqvl, tmp0, 2
			dw kw_goto_iffalse_n, if128_1
			dw kw_strstr, stmp2, var_command_s
			dw kw_strcpy, stmp1, str43
			dw kw_strcat, stmp1, stmp2
			dw kw_strcat, stmp1, str44
			dw p_putln_c, var_command_t, stmp1
			dw p_command_r
if128_1:

			; Main.bas 1110: StartTask t, s
			dw p_starttask_c, var_command_t, var_command_s

			; Main.bas 1111: Case "QUIT"
			dw sel124_e_go
sel124_3:
			dw kw_strcmpeq, var_command___sel124, str45
			dw kw_goto_iffalse_n, sel124_4
sel124_b4:

			; Main.bas 1112: quit = -1
			dw kw_ltov, -1, var_quit

			; Main.bas 1113: Case Else                                  ' the rest are programs (the system drive Z's, else
			dw sel124_e_go
sel124_4:

			; Main.bas 1114: b = Trim$(a + " " + b)                   ' the slot's drive, else A): PS, MEM, CD, DIR ... and
			dw kw_strcpy, stmp0, var_a
			dw kw_strcat, stmp0, str23
			dw kw_strcat, stmp0, var_b
			dw kw_strtrim, stmp0, stmp0
			dw kw_strcpy, var_b, stmp0

			; Main.bas 1115: a = c                                    ' any other, the rest of the line their tail
			dw kw_strcpy, var_a, var_command_c

			; Main.bas 1116: bare = -1
			dw kw_ltov, -1, var_bare

			; Main.bas 1117: StartTask t, t
			dw p_starttask_c, var_command_t, var_command_t

			; Main.bas 1118: bare = 0
			dw kw_ztov, var_bare

			; Main.bas 1119: End Select
sel124_e:
			dw p_command_r

ntc_hg40_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg41_e - ntc_hg41) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg41_e - ntc_hg41) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg41_e - ntc_hg41) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg41:
; ============================================================
; sub starttask (normal mode)
; ============================================================

p_starttask:

			; Main.bas 1127: Dim h As Integer, n As Integer, rest As Integer, com As Integer, w As String Max 72, d As Integer

			; Main.bas 1128: If a = "" Then PutLn t, "RUN what?" : Exit Sub
			dw kw_strcmpeq, var_a, str2
			dw kw_goto_iffalse_n, if129_1
			dw p_putln_c, var_starttask_t, str46
			dw p_starttask_r
if129_1:

			; Main.bas 1129: w = a
			dw kw_strcpy, var_starttask_w, var_a

			; Main.bas 1130: d = 0                                          ' the drive looked on: Z (-1, the system drive: the
			dw kw_ztov, var_starttask_d

			; Main.bas 1133: d = -1
			dw kw_ltov, -1, var_starttask_d

			; Main.bas 1135: Do
do130_t:

			; Main.bas 1138: If d = -1 Then
			dw kw_cpeqvl, var_starttask_d, -1
			dw kw_goto_iffalse_n, if131_1

			; Main.bas 1139: If Hyp.Drive(90) = 0 Then d = 0            ' (no system drive)
			dw p_hyp_drive_c, lit_90
			dw kw_vtov, var_hyp_drive_drive, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if132_1
			dw kw_ztov, var_starttask_d
if132_1:

			; Main.bas 1140: End If
if131_1:

			; Main.bas 1141: If d = 0 Then OwnDrive t
			dw kw_cpeqvl, var_starttask_d, 0
			dw kw_goto_iffalse_n, if133_1
			dw p_owndrive_c, var_starttask_t
if133_1:

			; Main.bas 1142: If d = 1 Then n = Hyp.Drive(bd)
			dw kw_cpeqvl, var_starttask_d, 1
			dw kw_goto_iffalse_n, if134_1
			dw p_hyp_drive_c, var_bd
			dw kw_vtov, var_hyp_drive_drive, var_starttask_n
if134_1:

			; Main.bas 1144: a = w : h = 0 : com = 0
			dw kw_strcpy, var_a, var_starttask_w
			dw kw_ztov, var_starttask_h
			dw kw_ztov, var_starttask_com

			; Main.bas 1145: If InStr(a, ".") = 0 Then
			dw kw_strinstr, lit_1, var_a, str47, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if135_1

			; Main.bas 1146: dn = a + ".CYB"
			dw kw_strcpy, var_dn, var_a
			dw kw_strcat, var_dn, str48

			; Main.bas 1147: h = HOpen()
			dw p_hopen_c
			dw kw_vtov, var_hopen_hopen, var_starttask_h

			; Main.bas 1148: If h Then a = dn Else com = -1
			dw kw_goto_ifzero_n, var_starttask_h, if136_1
			dw kw_strcpy, var_a, var_dn
			dw if135_e_go
if136_1:
			dw kw_ltov, -1, var_starttask_com
if136_e:

			; Main.bas 1149: ElseIf Right$(a, 4) = ".COM" Then
			dw if135_e_go
if135_1:
			dw kw_strright, stmp0, var_a, lit_4
			dw kw_strcmpeq, stmp0, str49
			dw kw_goto_iffalse_n, if135_2

			; Main.bas 1150: com = -1
			dw kw_ltov, -1, var_starttask_com

			; Main.bas 1151: Else
			dw if135_e_go
if135_2:

			; Main.bas 1152: dn = a
			dw kw_strcpy, var_dn, var_a

			; Main.bas 1153: h = HOpen()
			dw p_hopen_c
			dw kw_vtov, var_hopen_hopen, var_starttask_h

			; Main.bas 1154: End If
if135_e:

			; Main.bas 1155: rest = &HEE00                                ' #0100 to the stub (#EF00)
			dw kw_ltov, -4608, var_starttask_rest

			; Main.bas 1156: If com Then dn = a : h = HOpen()             ' (a .COM: UniDOS, a RAM disc read it to its end)
			dw kw_goto_ifzero_n, var_starttask_com, if137_1
			dw kw_strcpy, var_dn, var_a
			dw p_hopen_c
			dw kw_vtov, var_hopen_hopen, var_starttask_h
if137_1:

			; Main.bas 1157: If h Then Exit Do
			dw kw_goto_ifzero_n, var_starttask_h, if138_1
			dw do130_e_go
if138_1:

			; Main.bas 1161: If d = 1 Or (d = 0 And dv(t) = bd) Then Exit Do   ' not on Z nor the slot's drive: the boot drive
			dw kw_cpeqvl, var_starttask_d, 1
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_starttask_d, 0
			dw kw_ftov, tmp1
			dw kw_aget, arr_dv, var_starttask_t, tmp2
			dw kw_cpeqvv, tmp2, var_bd
			dw kw_ftov, tmp2
			dw kw_andvv, tmp1, tmp2, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if139_1
			dw do130_e_go
if139_1:

			; Main.bas 1162: d = d + 1
			dw kw_inc, var_starttask_d

			; Main.bas 1164: Loop
			dw do130_t_go
do130_e:

			; Main.bas 1165: If h = 0 Then
			dw kw_cpeqvl, var_starttask_h, 0
			dw kw_goto_iffalse_n, if140_1

			; Main.bas 1166: a = w
			dw kw_strcpy, var_a, var_starttask_w

			; Main.bas 1169: OwnDrive t
			dw p_owndrive_c, var_starttask_t

			; Main.bas 1171: NotFound t
			dw p_notfound_c, var_starttask_t

			; Main.bas 1172: Exit Sub
			dw p_starttask_r

			; Main.bas 1173: End If
if140_1:

			; Main.bas 1174: If st(s) = 0 Then OpenSlot s
			dw kw_aget, arr_st, var_starttask_s, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if141_1
			dw p_openslot_c, var_starttask_s
if141_1:

			; Main.bas 1175: If s <> t Then PutLn s, "RUN " + a
			dw kw_cpnevv, var_starttask_s, var_starttask_t
			dw kw_goto_iffalse_n, if142_1
			dw kw_strcpy, stmp1, str50
			dw kw_strcat, stmp1, var_a
			dw p_putln_c, var_starttask_s, stmp1
if142_1:

			; Main.bas 1176: Install s
			dw p_install_c, var_starttask_s

			; Main.bas 1177: n = Hyp.FileCall(103, rest, s, sg(s), &H100, 0, VarPtr(rb))  ' at #0100, rest bytes at most
			dw kw_aget, arr_sg, var_starttask_s, tmp3
			dw p_hyp_filecall_c, lit_103, var_starttask_rest, var_starttask_s, tmp3, lit_256, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_starttask_n

			; Main.bas 1178: HClose
			dw p_hclose_c

			; Main.bas 1181: If d <> 0 Then OwnDrive t                      ' (loaded from Z or A: the slot's drive again)
			dw kw_cpnevl, var_starttask_d, 0
			dw kw_goto_iffalse_n, if143_1
			dw p_owndrive_c, var_starttask_t
if143_1:

			; Main.bas 1186: Memory.WriteWord Far(s, &HF2FC), Hyp.Info(4)
			dw p_far_c, var_starttask_s, lit_m3332
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_4, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 1187: Memory.WriteWord Far(s, &HF2FE), 0
			dw p_far_c, var_starttask_s, lit_m3330
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_0

			; Main.bas 1188: Memory.WriteWord Far(s, &HFFFE), &HF2FC
			dw p_far_c, var_starttask_s, lit_m2
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_m3332

			; Main.bas 1190: If b = "" Then
			dw kw_strcmpeq, var_b, str2
			dw kw_goto_iffalse_n, if144_1

			; Main.bas 1191: Memory.WriteByte Far(s, &H80), 0
			dw p_far_c, var_starttask_s, lit_128
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 1192: Else
			dw if144_e_go
if144_1:

			; Main.bas 1193: b = " " + b
			dw kw_strcpy, stmp0, str23
			dw kw_strcat, stmp0, var_b
			dw kw_strcpy, var_b, stmp0

			; Main.bas 1194: Memory.Copy NearP(VarPtr(b)), Far(s, &H81), Len(b)
			dw p_nearp_c, vp_var_b
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw p_far_c, var_starttask_s, lit_129
			dw kw_l_mov, var_far_far, ltmp1
			dw kw_strlen, var_b, tmp2
			dw fn_memory_copy, ltmp0, ltmp1, tmp2, var_memory_copy_copy

			; Main.bas 1195: Memory.WriteByte Far(s, &H80), Len(b)
			dw p_far_c, var_starttask_s, lit_128
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_strlen, var_b, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 1196: Memory.WriteByte Far(s, &H81 + Len(b)), 0
			dw kw_strlen, var_b, tmp2
			dw kw_addl, tmp2, 129, tmp1
			dw p_far_c, var_starttask_s, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 1197: End If
if144_e:

			; Main.bas 1198: Memory.WriteByte Far(s, NMLEN), Len(a)
			dw p_far_c, var_starttask_s, lit_m2344
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_strlen, var_a, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 1199: Memory.Copy NearP(VarPtr(a)), Far(s, NMBUF), Len(a)
			dw p_nearp_c, vp_var_a
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw p_far_c, var_starttask_s, lit_m2343
			dw kw_l_mov, var_far_far, ltmp1
			dw kw_strlen, var_a, tmp2
			dw fn_memory_copy, ltmp0, ltmp1, tmp2, var_memory_copy_copy

			; Main.bas 1200: kq(s) = 0
			dw kw_asetl, arr_kq, var_starttask_s, 0

			; Main.bas 1201: Memory.WriteByte Far(s, &HF685), 0             ' no escape sequence rest half done
			dw p_far_c, var_starttask_s, lit_m2427
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 1202: wk(s) = -1
			dw kw_asetl, arr_wk, var_starttask_s, -1

			; Main.bas 1203: dm(s) = &H80                                   ' CP/M's record buffer to start with
			dw kw_asetl, arr_dm, var_starttask_s, 128

			; Main.bas 1204: st(s) = 2
			dw kw_asetl, arr_st, var_starttask_s, 2

			; Main.bas 1205: If s <> t Then PutLn t, a + " runs in slot" + Str$(s)
			dw kw_cpnevv, var_starttask_s, var_starttask_t
			dw kw_goto_iffalse_n, if145_1
			dw kw_strcpy, stmp1, var_a
			dw kw_strcat, stmp1, str51
			dw kw_strstr, stmp2, var_starttask_s
			dw kw_strcat, stmp1, stmp2
			dw p_putln_c, var_starttask_t, stmp1
if145_1:
			dw p_starttask_r

ntc_hg41_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg42_e - ntc_hg42) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg42_e - ntc_hg42) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg42_e - ntc_hg42) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg42:
; ============================================================
; sub notfound (normal mode)
; ============================================================

p_notfound:

			; Main.bas 1209: If bare Then PutLn t, "? " + a + " (HELP)" Else PutLn t, a + ": not found"
			dw kw_goto_ifzero_n, var_bare, if146_1
			dw kw_strcpy, stmp1, str52
			dw kw_strcat, stmp1, var_a
			dw kw_strcat, stmp1, str53
ntc_rf26:
			dw p_putln_c, 0, stmp1
			dw if146_e_go
if146_1:
			dw kw_strcpy, stmp1, var_a
			dw kw_strcat, stmp1, str54
ntc_rf27:
			dw p_putln_c, 0, stmp1
if146_e:
			dw p_notfound_r

ntc_hg42_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg43_e - ntc_hg43) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg43_e - ntc_hg43) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg43_e - ntc_hg43) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg43:
; ============================================================
; sub owndrive (normal mode)
; ============================================================

p_owndrive:

			; Main.bas 1216: Dim r As Integer

			; Main.bas 1217: If dv(t) = 0 Then dv(t) = bd
ntc_rf28:
			dw kw_aget, arr_dv, 0, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if147_1
ntc_rf29:
			dw kw_aset, arr_dv, 0, var_bd
if147_1:

			; Main.bas 1218: r = Hyp.Drive(dv(t))
ntc_rf30:
			dw kw_aget, arr_dv, 0, tmp0
			dw p_hyp_drive_c, tmp0
			dw kw_vtov, var_hyp_drive_drive, var_owndrive_r
			dw p_owndrive_r

ntc_hg43_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg44_e - ntc_hg44) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg44_e - ntc_hg44) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg44_e - ntc_hg44) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg44:
; ============================================================
; sub endtask (normal mode)
; ============================================================

p_endtask:

			; Main.bas 1223: Dim c As Integer

			; Main.bas 1224: FilesShut t
			dw p_filesshut_c, var_endtask_t

			; Main.bas 1227: StoreFree t
			dw p_storefree_c, var_endtask_t

			; Main.bas 1229: st(t) = 1 : pz(t) = 0
			dw kw_asetl, arr_st, var_endtask_t, 1
			dw kw_asetl, arr_pz, var_endtask_t, 0

			; Main.bas 1230: runs = runs + 1
			dw kw_inc, var_runs

			; Main.bas 1231: Memory.WriteWord Far(t, Hyp.CINK), 0           ' its own colours gone with it
			dw p_far_c, var_endtask_t, lit_m2331
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_0

			; Main.bas 1232: Memory.WriteByte Far(t, Hyp.CINK + 2), 0
			dw p_far_c, var_endtask_t, lit_m2329
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 1233: If t = front Then Inks t
			dw kw_cpeqvv, var_endtask_t, var_front
			dw kw_goto_iffalse_n, if148_1
			dw p_inks_c, var_endtask_t
if148_1:

			; Main.bas 1234: PutLn t, ""
			dw p_putln_c, var_endtask_t, str2

			; Main.bas 1235: GetNm t
			dw p_getnm_c, var_endtask_t

			; Main.bas 1236: PutLn t, "[" + en + " ended]"
			dw kw_strcpy, stmp1, str12
			dw kw_strcat, stmp1, var_en
			dw kw_strcat, stmp1, str55
			dw p_putln_c, var_endtask_t, stmp1

			; Main.bas 1237: If wt <> t Then Prompt t                       ' (WAIT: the prompt when nothing runs)
			dw kw_cpnevv, var_wt, var_endtask_t
			dw kw_goto_iffalse_n, if149_1
			dw p_prompt_c, var_endtask_t
if149_1:

			; Main.bas 1238: c = kq(t) : kq(t) = 0
			dw kw_aget, arr_kq, var_endtask_t, var_endtask_c
			dw kw_asetl, arr_kq, var_endtask_t, 0

			; Main.bas 1239: If c <> 0 And t = front Then pk = c    ' a key typed for it after its last look: the command line's
			dw kw_cpnevl, var_endtask_c, 0
			dw kw_ftov, tmp0
			dw kw_cpeqvv, var_endtask_t, var_front
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if150_1
			dw kw_vtov, var_endtask_c, var_pk
if150_1:
			dw p_endtask_r

			; @safe

			; @endsafe

			; @safe

ntc_hg44_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg45_e - ntc_hg45) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg45_e - ntc_hg45) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg45_e - ntc_hg45) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg45:
; ============================================================
; sub speed (normal mode)
; ============================================================

p_hot_speed:

			; Hot.cls 20: If f < 1 Then f = 1
			dw kw_scpltvl, var_hot_speed_f, 1
			dw kw_goto_iffalse_n, if151_1
			dw kw_ltov, 1, var_hot_speed_f
if151_1:

			; Hot.cls 21: If f > 40 Then f = 40
			dw kw_scpgtvl, var_hot_speed_f, 40
			dw kw_goto_iffalse_n, if152_1
			dw kw_ltov, 40, var_hot_speed_f
if152_1:

			; Hot.cls 22: dbl = DOUBLE * f
			dw kw_mulvl, var_hot_speed_f, 15, var_hot_dbl
			dw p_hot_speed_r

			; @endsafe

			; @safe

ntc_hg45_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg46_e - ntc_hg46) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg46_e - ntc_hg46) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg46_e - ntc_hg46) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg46:
; ============================================================
; sub slots (normal mode)
; ============================================================

p_hot_slots:

			; Hot.cls 26: ns = n
ntc_rf34:
			dw kw_vtov, 0, var_hot_ns
			dw p_hot_slots_r

			; @endsafe

			; @safe

ntc_hg46_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg47_e - ntc_hg47) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg47_e - ntc_hg47) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg47_e - ntc_hg47) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg47:
; ============================================================
; sub tick (normal mode)
; ============================================================

p_hot_tick:

			; Hot.cls 30: Dim k As Integer

			; Hot.cls 31: ctl = Keys.Down(Keys.KeyControl)
			dw fn_keys_down, lit_23, var_hot_ctl

			; Hot.cls 32: If ctl Then
			dw kw_goto_ifzero_n, var_hot_ctl, if153_1

			; Hot.cls 33: If Keys.Down(64) Then k = 1
			dw fn_keys_down, lit_64, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if154_1
			dw kw_ltov, 1, var_hot_tick_k
if154_1:

			; Hot.cls 34: If Keys.Down(65) Then k = 2
			dw fn_keys_down, lit_65, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if155_1
			dw kw_ltov, 2, var_hot_tick_k
if155_1:

			; Hot.cls 35: If Keys.Down(57) Then k = 3
			dw fn_keys_down, lit_57, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if156_1
			dw kw_ltov, 3, var_hot_tick_k
if156_1:

			; Hot.cls 36: If Keys.Down(56) Then k = 4
			dw fn_keys_down, lit_56, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if157_1
			dw kw_ltov, 4, var_hot_tick_k
if157_1:

			; Hot.cls 37: If Keys.Down(49) Then k = 5
			dw fn_keys_down, lit_49, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if158_1
			dw kw_ltov, 5, var_hot_tick_k
if158_1:

			; Hot.cls 38: If Keys.Down(48) Then k = 6
			dw fn_keys_down, lit_48, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if159_1
			dw kw_ltov, 6, var_hot_tick_k
if159_1:

			; Hot.cls 39: If Keys.Down(41) Then k = 7
			dw fn_keys_down, lit_41, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if160_1
			dw kw_ltov, 7, var_hot_tick_k
if160_1:

			; Hot.cls 40: If Keys.Down(40) Then k = 8
			dw fn_keys_down, lit_40, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if161_1
			dw kw_ltov, 8, var_hot_tick_k
if161_1:

			; Hot.cls 41: If Keys.Down(33) Then k = 9
			dw fn_keys_down, lit_33, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if162_1
			dw kw_ltov, 9, var_hot_tick_k
if162_1:

			; Hot.cls 42: If Keys.Down(32) Then k = 10
			dw fn_keys_down, lit_32, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if163_1
			dw kw_ltov, 10, var_hot_tick_k
if163_1:

			; Hot.cls 43: If Keys.Down(Keys.KeyEsc) Then k = TOPKEY
			dw fn_keys_down, lit_66, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if164_1
			dw kw_ltov, 99, var_hot_tick_k
if164_1:

			; Hot.cls 44: End If
if153_1:

			; Hot.cls 45: If k <> 0 And k <> last Then
			dw kw_cpnevl, var_hot_tick_k, 0
			dw kw_ftov, tmp6
			dw kw_cpnevv, var_hot_tick_k, var_hot_last
			dw kw_ftov, tmp7
			dw kw_andvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if165_1

			; Hot.cls 46: If k = TOPKEY Or ns <= 10 Then
			dw kw_cpeqvl, var_hot_tick_k, 99
			dw kw_ftov, tmp6
			dw kw_scplevl, var_hot_ns, 10
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if166_1

			; Hot.cls 47: If one <> 0 Then one = 0
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if167_1
			dw kw_ztov, var_hot_one
if167_1:

			; Hot.cls 48: pend = k                          ' at once (no double taps to wait for)
			dw kw_vtov, var_hot_tick_k, var_hot_pend

			; Hot.cls 49: ElseIf one = k Then
			dw if166_e_go
if166_1:
			dw kw_cpeqvv, var_hot_one, var_hot_tick_k
			dw kw_goto_iffalse_n, if166_2

			; Hot.cls 50: one = 0
			dw kw_ztov, var_hot_one

			; Hot.cls 51: If k + 10 <= ns Then pend = k + 10 Else pend = k  ' the second press: slot 11-20
			dw kw_addl, var_hot_tick_k, 10, tmp6
			dw kw_scplevv, tmp6, var_hot_ns
			dw kw_goto_iffalse_n, if168_1
			dw kw_addl, var_hot_tick_k, 10, var_hot_pend
			dw if166_e_go
if168_1:
			dw kw_vtov, var_hot_tick_k, var_hot_pend
if168_e:

			; Hot.cls 52: Else
			dw if166_e_go
if166_2:

			; Hot.cls 53: If one <> 0 Then pend = one       ' another number: the waiting one counts now
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if169_1
			dw kw_vtov, var_hot_one, var_hot_pend
if169_1:

			; Hot.cls 54: one = k : age = 0
			dw kw_vtov, var_hot_tick_k, var_hot_one
			dw kw_ztov, var_hot_age

			; Hot.cls 55: End If
if166_e:

			; Hot.cls 56: End If
if165_1:

			; Hot.cls 57: If one <> 0 Then
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if170_1

			; Hot.cls 58: age = age + 1
			dw kw_inc, var_hot_age

			; Hot.cls 59: If dbl = 0 Then dbl = DOUBLE
			dw kw_cpeqvl, var_hot_dbl, 0
			dw kw_goto_iffalse_n, if171_1
			dw kw_ltov, 15, var_hot_dbl
if171_1:

			; Hot.cls 60: If age > dbl Or ctl = 0 Then pend = one : one = 0       ' no second press (or Control let go)
			dw kw_scpgtvv, var_hot_age, var_hot_dbl
			dw kw_ftov, tmp6
			dw kw_cpeqvl, var_hot_ctl, 0
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if172_1
			dw kw_vtov, var_hot_one, var_hot_pend
			dw kw_ztov, var_hot_one
if172_1:

			; Hot.cls 61: End If
if170_1:

			; Hot.cls 62: last = k
			dw kw_vtov, var_hot_tick_k, var_hot_last
			dw p_hot_tick_r

			; @endsafe

			; @safe

ntc_hg47_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg48_e - ntc_hg48) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg48_e - ntc_hg48) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg48_e - ntc_hg48) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg48:
; ============================================================
; function take (normal mode)
; ============================================================

p_hot_take:

			; Hot.cls 66: Take = pend
			dw kw_vtov, var_hot_pend, var_hot_take_take

			; Hot.cls 67: pend = 0
			dw kw_ztov, var_hot_pend
			dw p_hot_take_r

			; @endsafe

			; @safe

ntc_hg48_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg49_e - ntc_hg49) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg49_e - ntc_hg49) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg49_e - ntc_hg49) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg49:
; ============================================================
; function control (normal mode)
; ============================================================

p_hot_control:

			; Hot.cls 72: Control = ctl
			dw kw_vtov, var_hot_ctl, var_hot_control_control
			dw p_hot_control_r

			; @endsafe

			; @safe

ntc_hg49_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg50_e - ntc_hg50) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg50_e - ntc_hg50) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg50_e - ntc_hg50) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg50:
; ============================================================
; function held (normal mode)
; ============================================================

p_hot_held:

			; Hot.cls 78: Held = last
			dw kw_vtov, var_hot_last, var_hot_held_held
			dw p_hot_held_r

			; @endsafe

ntc_hg50_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg51_e - ntc_hg51) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg51_e - ntc_hg51) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg51_e - ntc_hg51) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg51:
; ============================================================
; function pagescut (normal mode)
; ============================================================

p_memory_pagescut:

			; Memory.cls 103: Dim k As Integer

			; Memory.cls 104: k = RamSize()
			dw fn_memory_ramsize, var_memory_pagescut_k

			; Memory.cls 105: If k = 0 Then
			dw kw_cpeqvl, var_memory_pagescut_k, 0
			dw kw_goto_iffalse_n, if203_1

			; Memory.cls 106: PagesCut = 0
			dw kw_ztov, var_memory_pagescut_pagescut

			; Memory.cls 107: Else
			dw if203_e_go
if203_1:

			; Memory.cls 108: PagesCut = (k \ 64 - 1) * 4 + 1 - Pages()
			dw kw_divvl, var_memory_pagescut_k, 64, tmp1
			dw kw_dec, tmp1
			dw kw_4x, tmp1, tmp1
			dw kw_inc, tmp1
			dw fn_memory_pages, var_memory_pages_pages
			dw kw_vtov, var_memory_pages_pages, tmp2
			dw kw_subvv, tmp1, tmp2, var_memory_pagescut_pagescut

			; Memory.cls 109: End If
if203_e:
			dw p_memory_pagescut_r

ntc_hg51_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg52_e - ntc_hg52) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg52_e - ntc_hg52) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg52_e - ntc_hg52) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg52:
; ============================================================
; function bankpage (normal mode)
; ============================================================

p_memory_bankpage:

			; Memory.cls 466: BankPage = 4 * bank - 2 + n
			dw kw_4x, var_memory_bankpage_bank, tmp2
			dw kw_addl, tmp2, -2, tmp2
			dw kw_add, tmp2, var_memory_bankpage_n, var_memory_bankpage_bankpage
			dw p_memory_bankpage_r

; ============================================================
; Jump stubs (code, ROMable)
;   label_go: GOTO label
;   label_gs: GOSUB label, return point -> label_rs (RAM)
;   label_rt: RETURN from label
;   p_name_c: call a procedure, p_name_r: end of it
;   turbo mode ends with ret, normal mode with jp ntc_xn
; ============================================================

do5_t_go:			ld sp, do5_t
			jp ntc_xn
if12_e_go:			ld sp, if12_e
			jp ntc_xn
if14_e_go:			ld sp, if14_e
			jp ntc_xn
for29_e_go:			ld sp, for29_e
			jp ntc_xn
do37_e_go:			ld sp, do37_e
			jp ntc_xn
do37_t_go:			ld sp, do37_t
			jp ntc_xn
sel46_e_go:			ld sp, sel46_e
			jp ntc_xn
if60_e_go:			ld sp, if60_e
			jp ntc_xn
ch77_e_go:			ld sp, ch77_e
			jp ntc_xn
ch78_e_go:			ld sp, ch78_e
			jp ntc_xn
if76_e_go:			ld sp, if76_e
			jp ntc_xn
if82_e_go:			ld sp, if82_e
			jp ntc_xn
ch84_e_go:			ld sp, ch84_e
			jp ntc_xn
ch85_e_go:			ld sp, ch85_e
			jp ntc_xn
ch86_e_go:			ld sp, ch86_e
			jp ntc_xn
ch94_e_go:			ld sp, ch94_e
			jp ntc_xn
ch95_e_go:			ld sp, ch95_e
			jp ntc_xn
ch96_e_go:			ld sp, ch96_e
			jp ntc_xn
if103_e_go:			ld sp, if103_e
			jp ntc_xn
if105_e_go:			ld sp, if105_e
			jp ntc_xn
ch107_e_go:			ld sp, ch107_e
			jp ntc_xn
if108_e_go:			ld sp, if108_e
			jp ntc_xn
if110_e_go:			ld sp, if110_e
			jp ntc_xn
if114_e_go:			ld sp, if114_e
			jp ntc_xn
if118_e_go:			ld sp, if118_e
			jp ntc_xn
sel124_e_go:			ld sp, sel124_e
			jp ntc_xn
if135_e_go:			ld sp, if135_e
			jp ntc_xn
do130_e_go:			ld sp, do130_e
			jp ntc_xn
do130_t_go:			ld sp, do130_t
			jp ntc_xn
if144_e_go:			ld sp, if144_e
			jp ntc_xn
if146_e_go:			ld sp, if146_e
			jp ntc_xn
if166_e_go:			ld sp, if166_e
			jp ntc_xn
if203_e_go:			ld sp, if203_e
			jp ntc_xn

p_running_c:		; call running (normal)
			ld hl, 0
			ld (var_running_running), hl
			ld (var_running_j), hl
			ld (p_running_rs), sp
			ld sp, p_running
			jp ntc_xn
p_running_r:		; end of running
			ld sp, (p_running_rs)
			jp ntc_xn
p_ready_c:		; call ready (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_ready_t), de
			ld hl, 0
			ld (var_ready_ready), hl
			ld (p_ready_rs), sp
			ld sp, p_ready
			jp ntc_xn
p_ready_r:		; end of ready
			ld sp, (p_ready_rs)
			jp ntc_xn
p_runnext_c:		; call runnext (normal)
			ld hl, 0
			ld (var_runnext_n), hl
			ld (var_runnext_t), hl
			ld (var_runnext_r), hl
			ld (var_runnext_c), hl
			ld (var_runnext_q), hl
			ld (p_runnext_rs), sp
			ld sp, p_runnext
			jp ntc_xn
p_runnext_r:		; end of runnext
			ld sp, (p_runnext_rs)
			jp ntc_xn
p_bdos_c:		; call bdos (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_bdos_t), de
			ld hl, 0
			ld (var_bdos_f), hl
			ld (var_bdos_e), hl
			ld (var_bdos_a), hl
			ld (p_bdos_rs), sp
			ld sp, p_bdos
			jp ntc_xn
p_bdos_r:		; end of bdos
			ld sp, (p_bdos_rs)
			jp ntc_xn
p_ramdisc_c:		; call ramdisc (normal)
			pop hl			; t
			ld de, var_ramdisc_t		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; p
			ldi
			ldi
			ld hl, 0
			ld (var_ramdisc_ramdisc), hl
			ld (var_ramdisc_g), hl
			ld (var_ramdisc_o), hl
			ld (var_ramdisc_f), hl
			ld (var_ramdisc_f+2), hl
			ld (p_ramdisc_rs), sp
			ld sp, p_ramdisc
			jp ntc_xn
p_ramdisc_r:		; end of ramdisc
			ld sp, (p_ramdisc_rs)
			jp ntc_xn
p_storesize_c:		; call storesize (normal)
			pop hl			; t
			ld (ntc_rf1 + 2), hl		; (by reference: var_storesize_t)
			ld (ntc_rf2 + 2), hl		; (by reference: var_storesize_t)
			ld (ntc_rf3 + 2), hl		; (by reference: var_storesize_t)
			pop hl			; kb
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_storesize_kb), de
			ld hl, 0
			ld (var_storesize_storesize), hl
			ld (var_storesize_n), hl
			ld (var_storesize_j), hl
			ld (var_storesize_g), hl
			ld (p_storesize_rs), sp
			ld sp, p_storesize
			jp ntc_xn
p_storesize_r:		; end of storesize
			ld sp, (p_storesize_rs)
			jp ntc_xn
p_probediscs_c:		; call probediscs (normal)
			ld hl, 0
			ld (var_probediscs_probediscs), hl
			ld (var_probediscs_p), hl
			ld (var_probediscs_su), hl
			ld (var_probediscs_j), hl
			ld (var_probediscs_a), hl
			ld (var_probediscs_pg), hl
			ld (var_probediscs_r), hl
			ld (p_probediscs_rs), sp
			ld sp, p_probediscs
			jp ntc_xn
p_probediscs_r:		; end of probediscs
			ld sp, (p_probediscs_rs)
			jp ntc_xn
p_storefree_c:		; call storefree (normal)
			pop hl			; t
			ld (ntc_rf4 + 2), hl		; (by reference: var_storefree_t)
			ld hl, 0
			ld (var_storefree_r), hl
			ld (p_storefree_rs), sp
			ld sp, p_storefree
			jp ntc_xn
p_storefree_r:		; end of storefree
			ld sp, (p_storefree_rs)
			jp ntc_xn
p_sys_c:		; call sys (normal)
			pop hl			; t
			ld de, var_sys_t		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; p
			ldi
			ldi
			ld hl, 0
			ld (var_sys_sys), hl
			ld (var_sys_o), hl
			ld (var_sys_s), hl
			ld (var_sys_d), hl
			ld (p_sys_rs), sp
			ld sp, p_sys
			jp ntc_xn
p_sys_r:		; end of sys
			ld sp, (p_sys_rs)
			jp ntc_xn
p_bankstamp_c:		; call bankstamp (normal)
			ld hl, 0
			ld (var_bankstamp_bankstamp), hl
			ld (var_bankstamp_p), hl
			ld (var_bankstamp_n), hl
			ld (var_bankstamp_i), hl
			ld (var_bankstamp_k), hl
			ld (p_bankstamp_rs), sp
			ld sp, p_bankstamp
			jp ntc_xn
p_bankstamp_r:		; end of bankstamp
			ld sp, (p_bankstamp_rs)
			jp ntc_xn
p_puten_c:		; call puten (normal)
			pop hl			; t
			ld (ntc_rf5 + 2), hl		; (by reference: var_puten_t)
			ld (ntc_rf6 + 2), hl		; (by reference: var_puten_t)
			pop hl			; a
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_puten_a), de
			ld (p_puten_rs), sp
			ld sp, p_puten
			jp ntc_xn
p_puten_r:		; end of puten
			ld sp, (p_puten_rs)
			jp ntc_xn
p_hopen_c:		; call hopen (normal)
			ld hl, 0
			ld (var_hopen_hopen), hl
			ld (p_hopen_rs), sp
			ld sp, p_hopen
			jp ntc_xn
p_hopen_r:		; end of hopen
			ld sp, (p_hopen_rs)
			jp ntc_xn
p_hclose_c:		; call hclose (normal)
			ld hl, 0
			ld (var_hclose_r), hl
			ld (p_hclose_rs), sp
			ld sp, p_hclose
			jp ntc_xn
p_hclose_r:		; end of hclose
			ld sp, (p_hclose_rs)
			jp ntc_xn
p_filesshut_c:		; call filesshut (normal)
			pop hl			; t
			ld (ntc_rf7 + 2), hl		; (by reference: var_filesshut_t)
			ld (ntc_rf8 + 2), hl		; (by reference: var_filesshut_t)
			ld hl, 0
			ld (var_filesshut_r), hl
			ld (p_filesshut_rs), sp
			ld sp, p_filesshut
			jp ntc_xn
p_filesshut_r:		; end of filesshut
			ld sp, (p_filesshut_rs)
			jp ntc_xn
p_collected_c:		; call collected (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_collected_t), de
			pop hl			; n
			ld (ntc_rf9 + 4), hl		; (by reference: var_collected_n)
			ld (ntc_rf10 + 6), hl		; (by reference: var_collected_n)
			ld (p_collected_rs), sp
			ld sp, p_collected
			jp ntc_xn
p_collected_r:		; end of collected
			ld sp, (p_collected_rs)
			jp ntc_xn
p_puts_c:		; call puts (normal)
			pop hl			; t
			ld (ntc_rf11 + 4), hl		; (by reference: var_puts_t)
			ld (ntc_rf12 + 2), hl		; (by reference: var_puts_t)
			pop hl			; s
			ld de, var_puts_s
			ld b, 82
p_puts_si1:
			ld a, (hl)
			ld (de), a
			or a
			jr z, p_puts_si1_e
			inc hl
			inc de
			djnz p_puts_si1
			xor a
			ld (de), a
p_puts_si1_e:
			ld (p_puts_rs), sp
			ld sp, p_puts
			jp ntc_xn
p_puts_r:		; end of puts
			ld sp, (p_puts_rs)
			jp ntc_xn
p_putln_c:		; call putln (normal)
			pop hl			; t
			ld (ntc_rf13 + 2), hl		; (by reference: var_putln_t)
			pop hl			; s
			ld de, var_putln_s
			ld b, 82
p_putln_si1:
			ld a, (hl)
			ld (de), a
			or a
			jr z, p_putln_si1_e
			inc hl
			inc de
			djnz p_putln_si1
			xor a
			ld (de), a
p_putln_si1_e:
			ld (p_putln_rs), sp
			ld sp, p_putln
			jp ntc_xn
p_putln_r:		; end of putln
			ld sp, (p_putln_rs)
			jp ntc_xn
p_putc_c:		; call putc (normal)
			pop hl			; t
			ld (ntc_rf14 + 4), hl		; (by reference: var_putc_t)
			ld (ntc_rf15 + 2), hl		; (by reference: var_putc_t)
			pop hl			; c
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_putc_c), de
			ld (p_putc_rs), sp
			ld sp, p_putc
			jp ntc_xn
p_putc_r:		; end of putc
			ld sp, (p_putc_rs)
			jp ntc_xn
p_nearp_c:		; call nearp (normal)
			pop hl			; p
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_nearp_p), de
			ld hl, 0
			ld (var_nearp_nearp), hl
			ld (var_nearp_nearp+2), hl
			ld (p_nearp_rs), sp
			ld sp, p_nearp
			jp ntc_xn
p_nearp_r:		; end of nearp
			ld sp, (p_nearp_rs)
			jp ntc_xn
p_far_c:		; call far (normal)
			pop hl			; t
			ld de, var_far_t		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; a
			ldi
			ldi
			ld hl, 0
			ld (var_far_far), hl
			ld (var_far_far+2), hl
			ld (p_far_rs), sp
			ld sp, p_far
			jp ntc_xn
p_far_r:		; end of far
			ld sp, (p_far_rs)
			jp ntc_xn
p_clst_c:		; call clst (normal)
			pop hl			; t
			ld (ntc_rf16 + 2), hl		; (by reference: var_clst_t)
			ld (p_clst_rs), sp
			ld sp, p_clst
			jp ntc_xn
p_clst_r:		; end of clst
			ld sp, (p_clst_rs)
			jp ntc_xn
p_tofront_c:		; call tofront (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_tofront_t), de
			ld hl, 0
			ld (var_tofront_r), hl
			ld (p_tofront_rs), sp
			ld sp, p_tofront
			jp ntc_xn
p_tofront_r:		; end of tofront
			ld sp, (p_tofront_rs)
			jp ntc_xn
p_inks_c:		; call inks (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_inks_t), de
			ld (p_inks_rs), sp
			ld sp, p_inks
			jp ntc_xn
p_inks_r:		; end of inks
			ld sp, (p_inks_rs)
			jp ntc_xn
p_setmode_c:		; call setmode (normal)
			pop hl			; t
			ld de, var_setmode_t		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; m
			ldi
			ldi
			ld hl, 0
			ld (var_setmode_r), hl
			ld (p_setmode_rs), sp
			ld sp, p_setmode
			jp ntc_xn
p_setmode_r:		; end of setmode
			ld sp, (p_setmode_rs)
			jp ntc_xn
p_showtop_c:		; call showtop (normal)
			ld hl, 0
			ld (var_showtop_j), hl
			ld (p_showtop_rs), sp
			ld sp, p_showtop
			jp ntc_xn
p_showtop_r:		; end of showtop
			ld sp, (p_showtop_rs)
			jp ntc_xn
p_toplines_c:		; call toplines (normal)
			pop hl			; mark
			ld (ntc_rf18 + 4), hl		; (by reference: var_toplines_mark)
			pop hl			; keys
			ld (ntc_rf17 + 2), hl		; (by reference: var_toplines_keys)
			ld hl, 0
			ld (var_toplines_j), hl
			xor a
			ld (var_toplines_s), a
			ld (p_toplines_rs), sp
			ld sp, p_toplines
			jp ntc_xn
p_toplines_r:		; end of toplines
			ld sp, (p_toplines_rs)
			jp ntc_xn
p_totals_c:		; call totals (normal)
			ld (p_totals_rs), sp
			ld sp, p_totals
			jp ntc_xn
p_totals_r:		; end of totals
			ld sp, (p_totals_rs)
			jp ntc_xn
p_topadd_c:		; call topadd (normal)
			pop hl			; s
			ld de, var_topadd_s
			ld b, 82
p_topadd_si0:
			ld a, (hl)
			ld (de), a
			or a
			jr z, p_topadd_si0_e
			inc hl
			inc de
			djnz p_topadd_si0
			xor a
			ld (de), a
p_topadd_si0_e:
			ld (p_topadd_rs), sp
			ld sp, p_topadd
			jp ntc_xn
p_topadd_r:		; end of topadd
			ld sp, (p_topadd_rs)
			jp ntc_xn
p_roll_c:		; call roll (normal)
			ld hl, 0
			ld (var_roll_j), hl
			ld (p_roll_rs), sp
			ld sp, p_roll
			jp ntc_xn
p_roll_r:		; end of roll
			ld sp, (p_roll_rs)
			jp ntc_xn
p_pad_c:		; call pad (normal)
			pop hl			; v
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_pad_v), de
			xor a
			ld (var_pad_pad), a
			ld (p_pad_rs), sp
			ld sp, p_pad
			jp ntc_xn
p_pad_r:		; end of pad
			ld sp, (p_pad_rs)
			jp ntc_xn
p_rate_c:		; call rate (normal)
			pop hl			; n
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_rate_n), de
			pop hl			; d
			ld (ntc_rf19 + 2), hl		; (by reference: var_rate_d)
			ld (ntc_rf20 + 2), hl		; (by reference: var_rate_d)
			ld hl, 0
			ld (var_rate_rate), hl
			ld (p_rate_rs), sp
			ld sp, p_rate
			jp ntc_xn
p_rate_r:		; end of rate
			ld sp, (p_rate_rs)
			jp ntc_xn
p_install_c:		; call install (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_install_t), de
			ld hl, 0
			ld (var_install_p), hl
			ld (var_install_n), hl
			ld (p_install_rs), sp
			ld sp, p_install
			jp ntc_xn
p_install_r:		; end of install
			ld sp, (p_install_rs)
			jp ntc_xn
p_resetslot_c:		; call resetslot (normal)
			pop hl			; s
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_resetslot_s), de
			ld (p_resetslot_rs), sp
			ld sp, p_resetslot
			jp ntc_xn
p_resetslot_r:		; end of resetslot
			ld sp, (p_resetslot_rs)
			jp ntc_xn
p_openslot_c:		; call openslot (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_openslot_t), de
			ld (p_openslot_rs), sp
			ld sp, p_openslot
			jp ntc_xn
p_openslot_r:		; end of openslot
			ld sp, (p_openslot_rs)
			jp ntc_xn
p_sk_c:		; call sk (normal)
			xor a
			ld (var_sk_sk), a
			ld (p_sk_rs), sp
			ld sp, p_sk
			jp ntc_xn
p_sk_r:		; end of sk
			ld sp, (p_sk_rs)
			jp ntc_xn
p_getnm_c:		; call getnm (normal)
			pop hl			; t
			ld (ntc_rf21 + 2), hl		; (by reference: var_getnm_t)
			ld (ntc_rf22 + 2), hl		; (by reference: var_getnm_t)
			ld hl, 0
			ld (var_getnm_n), hl
			ld (p_getnm_rs), sp
			ld sp, p_getnm
			jp ntc_xn
p_getnm_r:		; end of getnm
			ld sp, (p_getnm_rs)
			jp ntc_xn
p_n_c:		; call n (normal)
			pop hl			; v
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_n_v), de
			xor a
			ld (var_n_n), a
			ld (p_n_rs), sp
			ld sp, p_n
			jp ntc_xn
p_n_r:		; end of n
			ld sp, (p_n_rs)
			jp ntc_xn
p_prompt_c:		; call prompt (normal)
			pop hl			; t
			ld (ntc_rf23 + 2), hl		; (by reference: var_prompt_t)
			ld (ntc_rf24 + 2), hl		; (by reference: var_prompt_t)
			ld (ntc_rf25 + 2), hl		; (by reference: var_prompt_t)
			ld (p_prompt_rs), sp
			ld sp, p_prompt
			jp ntc_xn
p_prompt_r:		; end of prompt
			ld sp, (p_prompt_rs)
			jp ntc_xn
p_keyin_c:		; call keyin (normal)
			pop hl			; k
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_keyin_k), de
			ld hl, 0
			ld (var_keyin_t), hl
			ld (var_keyin_n), hl
			ld (p_keyin_rs), sp
			ld sp, p_keyin
			jp ntc_xn
p_keyin_r:		; end of keyin
			ld sp, (p_keyin_rs)
			jp ntc_xn
p_command_c:		; call command (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_command_t), de
			xor a
			ld (var_command_c), a
			ld hl, 0
			ld (var_command_p), hl
			ld (var_command_s), hl
			ld (p_command_rs), sp
			ld sp, p_command
			jp ntc_xn
p_command_r:		; end of command
			ld sp, (p_command_rs)
			jp ntc_xn
p_starttask_c:		; call starttask (normal)
			pop hl			; t
			ld de, var_starttask_t		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; s
			ldi
			ldi
			ld hl, 0
			ld (var_starttask_h), hl
			ld (var_starttask_n), hl
			ld (var_starttask_rest), hl
			ld (var_starttask_com), hl
			xor a
			ld (var_starttask_w), a
			ld (var_starttask_d), hl
			ld (p_starttask_rs), sp
			ld sp, p_starttask
			jp ntc_xn
p_starttask_r:		; end of starttask
			ld sp, (p_starttask_rs)
			jp ntc_xn
p_notfound_c:		; call notfound (normal)
			pop hl			; t
			ld (ntc_rf26 + 2), hl		; (by reference: var_notfound_t)
			ld (ntc_rf27 + 2), hl		; (by reference: var_notfound_t)
			ld (p_notfound_rs), sp
			ld sp, p_notfound
			jp ntc_xn
p_notfound_r:		; end of notfound
			ld sp, (p_notfound_rs)
			jp ntc_xn
p_owndrive_c:		; call owndrive (normal)
			pop hl			; t
			ld (ntc_rf28 + 4), hl		; (by reference: var_owndrive_t)
			ld (ntc_rf29 + 4), hl		; (by reference: var_owndrive_t)
			ld (ntc_rf30 + 4), hl		; (by reference: var_owndrive_t)
			ld hl, 0
			ld (var_owndrive_r), hl
			ld (p_owndrive_rs), sp
			ld sp, p_owndrive
			jp ntc_xn
p_owndrive_r:		; end of owndrive
			ld sp, (p_owndrive_rs)
			jp ntc_xn
p_endtask_c:		; call endtask (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_endtask_t), de
			ld hl, 0
			ld (var_endtask_c), hl
			ld (p_endtask_rs), sp
			ld sp, p_endtask
			jp ntc_xn
p_endtask_r:		; end of endtask
			ld sp, (p_endtask_rs)
			jp ntc_xn
p_hyp_usedriver_c:		; call usedriver (normal)
			pop hl			; b
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_usedriver_b), de
			ld (p_hyp_usedriver_rs), sp
			ld sp, p_hyp_usedriver
			jp ntc_xn
p_hyp_usedriver_r:		; end of usedriver
			ld sp, (p_hyp_usedriver_rs)
			jp ntc_xn
p_hyp_claimpage_c:		; call claimpage (normal)
			pop hl			; page
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_claimpage_page), de
			ld hl, 0
			ld (var_hyp_claimpage_claimpage), hl
			ld (p_hyp_claimpage_rs), sp
			ld sp, p_hyp_claimpage
			jp ntc_xn
p_hyp_claimpage_r:		; end of claimpage
			ld sp, (p_hyp_claimpage_rs)
			jp ntc_xn
p_hyp_con_c:		; call con (normal)
			pop hl			; pg
			ld de, var_hyp_con_pg		; (the block of 4 parameters)
			ldi
			ldi
			pop hl			; src
			ldi
			ldi
			pop hl			; n
			ldi
			ldi
			pop hl			; front
			ldi
			ldi
			ld (p_hyp_con_rs), sp
			ld sp, p_hyp_con
			jp ntc_xn
p_hyp_con_r:		; end of con
			ld sp, (p_hyp_con_rs)
			jp ntc_xn
p_hyp_say_c:		; call say (normal)
			pop hl			; p
			ld de, var_hyp_say_p		; (the block of 4 parameters)
			ldi
			ldi
			pop hl			; n
			ldi
			ldi
			pop hl			; col
			ldi
			ldi
			pop hl			; row
			ldi
			ldi
			ld (p_hyp_say_rs), sp
			ld sp, p_hyp_say
			jp ntc_xn
p_hyp_say_r:		; end of say
			ld sp, (p_hyp_say_rs)
			jp ntc_xn
p_hyp_scr_c:		; call scr (normal)
			pop hl			; m
			ld de, var_hyp_scr_m		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; k
			ldi
			ldi
			ld hl, 0
			ld (var_hyp_scr_scr), hl
			ld (p_hyp_scr_rs), sp
			ld sp, p_hyp_scr
			jp ntc_xn
p_hyp_scr_r:		; end of scr
			ld sp, (p_hyp_scr_rs)
			jp ntc_xn
p_hyp_inks_c:		; call inks (normal)
			pop hl			; p
			ld de, var_hyp_inks_p		; (the block of 3 parameters)
			ldi
			ldi
			pop hl			; q
			ldi
			ldi
			pop hl			; b
			ldi
			ldi
			ld (p_hyp_inks_rs), sp
			ld sp, p_hyp_inks
			jp ntc_xn
p_hyp_inks_r:		; end of inks
			ld sp, (p_hyp_inks_rs)
			jp ntc_xn
p_hyp_keyrep_c:		; call keyrep (normal)
			pop hl			; f
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_keyrep_f), de
			ld (p_hyp_keyrep_rs), sp
			ld sp, p_hyp_keyrep
			jp ntc_xn
p_hyp_keyrep_r:		; end of keyrep
			ld sp, (p_hyp_keyrep_rs)
			jp ntc_xn
p_hyp_show_c:		; call show (normal)
			pop hl			; pg
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_show_pg), de
			ld (p_hyp_show_rs), sp
			ld sp, p_hyp_show
			jp ntc_xn
p_hyp_show_r:		; end of show
			ld sp, (p_hyp_show_rs)
			jp ntc_xn
p_hyp_reply_c:		; call reply (normal)
			pop hl			; a
			ld de, var_hyp_reply_a		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; hl
			ldi
			ldi
			ld (p_hyp_reply_rs), sp
			ld sp, p_hyp_reply
			jp ntc_xn
p_hyp_reply_r:		; end of reply
			ld sp, (p_hyp_reply_rs)
			jp ntc_xn
p_hyp_fn_c:		; call fn (normal)
			ld hl, 0
			ld (var_hyp_fn_fn), hl
			ld (p_hyp_fn_rs), sp
			ld sp, p_hyp_fn
			jp ntc_xn
p_hyp_fn_r:		; end of fn
			ld sp, (p_hyp_fn_rs)
			jp ntc_xn
p_hyp_arg_c:		; call arg (normal)
			ld hl, 0
			ld (var_hyp_arg_arg), hl
			ld (p_hyp_arg_rs), sp
			ld sp, p_hyp_arg
			jp ntc_xn
p_hyp_arg_r:		; end of arg
			ld sp, (p_hyp_arg_rs)
			jp ntc_xn
p_hyp_count_c:		; call count (normal)
			ld hl, 0
			ld (var_hyp_count_count), hl
			ld (p_hyp_count_rs), sp
			ld sp, p_hyp_count
			jp ntc_xn
p_hyp_count_r:		; end of count
			ld sp, (p_hyp_count_rs)
			jp ntc_xn
p_hyp_run_c:		; call run (normal)
			pop hl			; setting
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_run_setting), de
			ld hl, 0
			ld (var_hyp_run_run), hl
			ld (p_hyp_run_rs), sp
			ld sp, p_hyp_run
			jp ntc_xn
p_hyp_run_r:		; end of run
			ld sp, (p_hyp_run_rs)
			jp ntc_xn
p_hyp_vdu_c:		; call vdu (normal)
			pop hl			; on
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_vdu_on), de
			ld (p_hyp_vdu_rs), sp
			ld sp, p_hyp_vdu
			jp ntc_xn
p_hyp_vdu_r:		; end of vdu
			ld sp, (p_hyp_vdu_rs)
			jp ntc_xn
p_hyp_filecall_c:		; call filecall (normal)
			pop hl			; f
			ld de, var_hyp_filecall_f		; (the block of 7 parameters)
			ldi
			ldi
			pop hl			; fcb
			ldi
			ldi
			pop hl			; slot
			ldi
			ldi
			pop hl			; setting
			ldi
			ldi
			pop hl			; dma
			ldi
			ldi
			pop hl			; drive
			ldi
			ldi
			pop hl			; buf
			ldi
			ldi
			ld hl, 0
			ld (var_hyp_filecall_filecall), hl
			ld (p_hyp_filecall_rs), sp
			ld sp, p_hyp_filecall
			jp ntc_xn
p_hyp_filecall_r:		; end of filecall
			ld sp, (p_hyp_filecall_rs)
			jp ntc_xn
p_hyp_fileowns_c:		; call fileowns (normal)
			pop hl			; slot
			ld (ntc_rf31 + 4), hl		; (by reference: var_hyp_fileowns_slot)
			ld (ntc_rf32 + 4), hl		; (by reference: var_hyp_fileowns_slot)
			ld hl, 0
			ld (var_hyp_fileowns_fileowns), hl
			ld (p_hyp_fileowns_rs), sp
			ld sp, p_hyp_fileowns
			jp ntc_xn
p_hyp_fileowns_r:		; end of fileowns
			ld sp, (p_hyp_fileowns_rs)
			jp ntc_xn
p_hyp_fileshut_c:		; call fileshut (normal)
			pop hl			; slot
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_fileshut_slot), de
			ld (p_hyp_fileshut_rs), sp
			ld sp, p_hyp_fileshut
			jp ntc_xn
p_hyp_fileshut_r:		; end of fileshut
			ld sp, (p_hyp_fileshut_rs)
			jp ntc_xn
p_hyp_svcvars_c:		; call svcvars (normal)
			pop hl			; vst
			ld de, var_hyp_svcvars_vst		; (the block of 5 parameters)
			ldi
			ldi
			pop hl			; vsg
			ldi
			ldi
			pop hl			; vns
			ldi
			ldi
			pop hl			; vfr
			ldi
			ldi
			pop hl			; vdp
			ldi
			ldi
			ld (p_hyp_svcvars_rs), sp
			ld sp, p_hyp_svcvars
			jp ntc_xn
p_hyp_svcvars_r:		; end of svcvars
			ld sp, (p_hyp_svcvars_rs)
			jp ntc_xn
p_hyp_bootdrive_c:		; call bootdrive (normal)
			pop hl			; d
			ld (ntc_rf33 + 2), hl		; (by reference: var_hyp_bootdrive_d)
			pop hl			; vdv
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_bootdrive_vdv), de
			ld (p_hyp_bootdrive_rs), sp
			ld sp, p_hyp_bootdrive
			jp ntc_xn
p_hyp_bootdrive_r:		; end of bootdrive
			ld sp, (p_hyp_bootdrive_rs)
			jp ntc_xn
p_hyp_svc_c:		; call svc (normal)
			pop hl			; t
			ld de, var_hyp_svc_t		; (the block of 4 parameters)
			ldi
			ldi
			pop hl			; p
			ldi
			ldi
			pop hl			; setting
			ldi
			ldi
			pop hl			; buf
			ldi
			ldi
			ld hl, 0
			ld (var_hyp_svc_svc), hl
			ld (p_hyp_svc_rs), sp
			ld sp, p_hyp_svc
			jp ntc_xn
p_hyp_svc_r:		; end of svc
			ld sp, (p_hyp_svc_rs)
			jp ntc_xn
p_hyp_drive_c:		; call drive (normal)
			pop hl			; letter
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_drive_letter), de
			ld hl, 0
			ld (var_hyp_drive_drive), hl
			ld (p_hyp_drive_rs), sp
			ld sp, p_hyp_drive
			jp ntc_xn
p_hyp_drive_r:		; end of drive
			ld sp, (p_hyp_drive_rs)
			jp ntc_xn
p_hot_speed_c:		; call speed (normal)
			pop hl			; f
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hot_speed_f), de
			ld (p_hot_speed_rs), sp
			ld sp, p_hot_speed
			jp ntc_xn
p_hot_speed_r:		; end of speed
			ld sp, (p_hot_speed_rs)
			jp ntc_xn
p_hot_slots_c:		; call slots (normal)
			pop hl			; n
			ld (ntc_rf34 + 2), hl		; (by reference: var_hot_slots_n)
			ld (p_hot_slots_rs), sp
			ld sp, p_hot_slots
			jp ntc_xn
p_hot_slots_r:		; end of slots
			ld sp, (p_hot_slots_rs)
			jp ntc_xn
p_hot_tick_c:		; call tick (normal)
			ld hl, 0
			ld (var_hot_tick_k), hl
			ld (p_hot_tick_rs), sp
			ld sp, p_hot_tick
			jp ntc_xn
p_hot_tick_r:		; end of tick
			xor a			; Tick done: it may run again
			ld (ntc_isl + 4), a
			ld sp, (p_hot_tick_rs)
			jp ntc_xn
p_hot_take_c:		; call take (normal)
			ld hl, 0
			ld (var_hot_take_take), hl
			ld (p_hot_take_rs), sp
			ld sp, p_hot_take
			jp ntc_xn
p_hot_take_r:		; end of take
			ld sp, (p_hot_take_rs)
			jp ntc_xn
p_hot_control_c:		; call control (normal)
			ld hl, 0
			ld (var_hot_control_control), hl
			ld (p_hot_control_rs), sp
			ld sp, p_hot_control
			jp ntc_xn
p_hot_control_r:		; end of control
			ld sp, (p_hot_control_rs)
			jp ntc_xn
p_hot_held_c:		; call held (normal)
			ld hl, 0
			ld (var_hot_held_held), hl
			ld (p_hot_held_rs), sp
			ld sp, p_hot_held
			jp ntc_xn
p_hot_held_r:		; end of held
			ld sp, (p_hot_held_rs)
			jp ntc_xn
p_memory_pagescut_c:		; call pagescut (normal)
			ld hl, 0
			ld (var_memory_pagescut_pagescut), hl
			ld (var_memory_pagescut_k), hl
			ld (p_memory_pagescut_rs), sp
			ld sp, p_memory_pagescut
			jp ntc_xn
p_memory_pagescut_r:		; end of pagescut
			ld sp, (p_memory_pagescut_rs)
			jp ntc_xn
p_memory_bankpage_c:		; call bankpage (normal)
			pop hl			; bank
			ld de, var_memory_bankpage_bank		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; n
			ldi
			ldi
			ld hl, 0
			ld (var_memory_bankpage_bankpage), hl
			ld (p_memory_bankpage_rs), sp
			ld sp, p_memory_bankpage
			jp ntc_xn
p_memory_bankpage_r:		; end of bankpage
			ld sp, (p_memory_bankpage_rs)
			jp ntc_xn

ntc_hg52_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg53_e - ntc_hg53) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg53_e - ntc_hg53) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg53_e - ntc_hg53) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg53:
; ============================================================
; Inline assembly (#asm ... #endasm)
; ============================================================

ntc_hg53_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg54_e - ntc_hg54) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg54_e - ntc_hg54) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg54_e - ntc_hg54) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg54:
fn_keys_down:		; function down (asm keyword), Keys.cls line 44
            pop hl		; Keys.cls 45
            ld e, (hl)		; Keys.cls 46
            inc hl		; Keys.cls 47
            ld d, (hl)		; Keys.cls 48
            ex de, hl		; Keys.cls 49
            jp ntc_kdown		; Keys.cls 50
			ret			; end of #asm

ntc_hg54_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg55_e - ntc_hg55) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg55_e - ntc_hg55) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg55_e - ntc_hg55) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg55:
fn_memory_pages:		; function pages (asm keyword), Memory.cls line 70
            pop hl		; Memory.cls 71
            ld (mem_res), hl		; Memory.cls 72
            ld hl, mem_pages		; Memory.cls 73
            jp mem_go		; Memory.cls 74
			ret			; end of #asm

ntc_hg55_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg56_e - ntc_hg56) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg56_e - ntc_hg56) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg56_e - ntc_hg56) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg56:
fn_memory_freepages:		; function freepages (asm keyword), Memory.cls line 80
            pop hl		; Memory.cls 81
            ld (mem_res), hl		; Memory.cls 82
            ld hl, mem_freepages		; Memory.cls 83
            jp mem_go		; Memory.cls 84
			ret			; end of #asm

ntc_hg56_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg57_e - ntc_hg57) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg57_e - ntc_hg57) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg57_e - ntc_hg57) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg57:
fn_memory_ramsize:		; function ramsize (asm keyword), Memory.cls line 90
            pop hl		; Memory.cls 91
            ld (mem_res), hl		; Memory.cls 92
            ld hl, mem_ramsize		; Memory.cls 93
            jp mem_go		; Memory.cls 94
			ret			; end of #asm

ntc_hg57_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg58_e - ntc_hg58) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg58_e - ntc_hg58) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg58_e - ntc_hg58) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg58:
fn_memory_pagetype:		; function pagetype (asm keyword), Memory.cls line 124
            pop hl		; Memory.cls 125
            ld e, (hl)		; Memory.cls 126
            inc hl		; Memory.cls 127
            ld d, (hl)		; Memory.cls 128
            ld (mem_a1), de		; Memory.cls 129
            pop hl		; Memory.cls 130
            ld (mem_res), hl		; Memory.cls 131
            ld hl, mem_pagetype		; Memory.cls 132
            jp mem_go		; Memory.cls 133
			ret			; end of #asm

ntc_hg58_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg59_e - ntc_hg59) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg59_e - ntc_hg59) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg59_e - ntc_hg59) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg59:
fn_memory_tableend:		; function tableend (asm keyword), Memory.cls line 160
            pop hl		; Memory.cls 161
            ld (mem_res), hl		; Memory.cls 162
            ld hl, mem_tableend		; Memory.cls 163
            jp mem_go		; Memory.cls 164
			ret			; end of #asm

ntc_hg59_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg60_e - ntc_hg60) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg60_e - ntc_hg60) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg60_e - ntc_hg60) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg60:
fn_memory_top:		; function top (asm keyword), Memory.cls line 190
            pop hl		; Memory.cls 191
            ld (mem_res), hl		; Memory.cls 192
            ld hl, mem_top		; Memory.cls 193
            jp mem_go		; Memory.cls 194
			ret			; end of #asm

ntc_hg60_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg61_e - ntc_hg61) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg61_e - ntc_hg61) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg61_e - ntc_hg61) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg61:
fn_memory_map:		; function map (asm keyword), Memory.cls line 210
            pop hl		; Memory.cls 211
            ld e, (hl)		; Memory.cls 212
            inc hl		; Memory.cls 213
            ld d, (hl)		; Memory.cls 214
            ld (mem_a1), de		; Memory.cls 215
            pop hl		; Memory.cls 216
            ld e, (hl)		; Memory.cls 217
            inc hl		; Memory.cls 218
            ld d, (hl)		; Memory.cls 219
            ld (mem_a2), de		; Memory.cls 220
            pop hl		; Memory.cls 221
            ld (mem_res), hl		; Memory.cls 222
            ld hl, mem_map		; Memory.cls 223
            jp mem_go0		; Memory.cls 224
			ret			; end of #asm

ntc_hg61_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg62_e - ntc_hg62) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg62_e - ntc_hg62) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg62_e - ntc_hg62) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg62:
fn_memory_allocpage:		; function allocpage (asm keyword), Memory.cls line 233
            pop hl		; Memory.cls 234
            ld e, (hl)		; Memory.cls 235
            inc hl		; Memory.cls 236
            ld d, (hl)		; Memory.cls 237
            ld (mem_a1), de		; Memory.cls 238
            pop hl		; Memory.cls 239
            ld (mem_res), hl		; Memory.cls 240
            ld hl, mem_allocpage		; Memory.cls 241
            jp mem_go		; Memory.cls 242
			ret			; end of #asm

ntc_hg62_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg63_e - ntc_hg63) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg63_e - ntc_hg63) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg63_e - ntc_hg63) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg63:
fn_memory_freepage:		; function freepage (asm keyword), Memory.cls line 249
            pop hl		; Memory.cls 250
            ld e, (hl)		; Memory.cls 251
            inc hl		; Memory.cls 252
            ld d, (hl)		; Memory.cls 253
            ld (mem_a1), de		; Memory.cls 254
            pop hl		; Memory.cls 255
            ld (mem_res), hl		; Memory.cls 256
            ld hl, mem_freepage		; Memory.cls 257
            jp mem_go		; Memory.cls 258
			ret			; end of #asm

ntc_hg63_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg64_e - ntc_hg64) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg64_e - ntc_hg64) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg64_e - ntc_hg64) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg64:
fn_memory_selectpage:		; function selectpage (asm keyword), Memory.cls line 264
            pop hl		; Memory.cls 265
            ld e, (hl)		; Memory.cls 266
            inc hl		; Memory.cls 267
            ld d, (hl)		; Memory.cls 268
            ld (mem_a1), de		; Memory.cls 269
            pop hl		; Memory.cls 270
            ld (mem_res), hl		; Memory.cls 271
            ld hl, mem_selpage		; Memory.cls 272
            jp mem_go		; Memory.cls 273
			ret			; end of #asm

ntc_hg64_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg65_e - ntc_hg65) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg65_e - ntc_hg65) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg65_e - ntc_hg65) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg65:
fn_memory_readbyte:		; function readbyte (asm keyword), Memory.cls line 354
            pop hl		; Memory.cls 355
            ld (mem_a1), hl		; Memory.cls 356
            pop hl		; Memory.cls 357
            ld (mem_res), hl		; Memory.cls 358
            ld hl, mem_readbyte		; Memory.cls 359
            jp mem_go		; Memory.cls 360
			ret			; end of #asm

ntc_hg65_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg66_e - ntc_hg66) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg66_e - ntc_hg66) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg66_e - ntc_hg66) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg66:
fn_memory_readword:		; function readword (asm keyword), Memory.cls line 365
            pop hl		; Memory.cls 366
            ld (mem_a1), hl		; Memory.cls 367
            pop hl		; Memory.cls 368
            ld (mem_res), hl		; Memory.cls 369
            ld hl, mem_readword		; Memory.cls 370
            jp mem_go		; Memory.cls 371
			ret			; end of #asm

ntc_hg66_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg67_e - ntc_hg67) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg67_e - ntc_hg67) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg67_e - ntc_hg67) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg67:
fn_memory_writebyte:		; sub writebyte (asm keyword), Memory.cls line 376
            pop hl		; Memory.cls 377
            ld (mem_a1), hl		; Memory.cls 378
            pop hl		; Memory.cls 379
            ld e, (hl)		; Memory.cls 380
            inc hl		; Memory.cls 381
            ld d, (hl)		; Memory.cls 382
            ld (mem_a2), de		; Memory.cls 383
            ld hl, mem_writebyte		; Memory.cls 384
            jp mem_go0		; Memory.cls 385
			ret			; end of #asm

ntc_hg67_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg68_e - ntc_hg68) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg68_e - ntc_hg68) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg68_e - ntc_hg68) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg68:
fn_memory_writeword:		; sub writeword (asm keyword), Memory.cls line 390
            pop hl		; Memory.cls 391
            ld (mem_a1), hl		; Memory.cls 392
            pop hl		; Memory.cls 393
            ld e, (hl)		; Memory.cls 394
            inc hl		; Memory.cls 395
            ld d, (hl)		; Memory.cls 396
            ld (mem_a2), de		; Memory.cls 397
            ld hl, mem_writeword		; Memory.cls 398
            jp mem_go0		; Memory.cls 399
			ret			; end of #asm

ntc_hg68_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg69_e - ntc_hg69) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg69_e - ntc_hg69) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg69_e - ntc_hg69) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg69:
fn_memory_copy:		; function copy (asm keyword), Memory.cls line 407
            pop hl		; Memory.cls 408
            ld (mem_a1), hl		; Memory.cls 409
            pop hl		; Memory.cls 410
            ld (mem_a2), hl		; Memory.cls 411
            pop hl		; Memory.cls 412
            ld e, (hl)		; Memory.cls 413
            inc hl		; Memory.cls 414
            ld d, (hl)		; Memory.cls 415
            ld (mem_a3), de		; Memory.cls 416
            pop hl		; Memory.cls 417
            ld (mem_res), hl		; Memory.cls 418
            ld hl, mem_copy		; Memory.cls 419
            jp mem_go		; Memory.cls 420
			ret			; end of #asm

ntc_hg69_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg70_e - ntc_hg70) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg70_e - ntc_hg70) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg70_e - ntc_hg70) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg70:
fn_memory_banks:		; function banks (asm keyword), Memory.cls line 428
            pop hl		; Memory.cls 429
            ld (mem_res), hl		; Memory.cls 430
            ld hl, mem_bankcount		; Memory.cls 431
            jp mem_go		; Memory.cls 432
			ret			; end of #asm

ntc_hg70_e:
			IF (ntc_hph == 0) && ($ + (ntc_hg71_e - ntc_hg71) > #4000)	; fwdref-ok
			ds #4000 - $
			DISP #C000
ntc_hph		defl 1
			ENDIF
			IF (ntc_hph == 1) && ($ + (ntc_hg71_e - ntc_hg71) > #D300)	; fwdref-ok
			ENT
			ntc_windata
			DISP $ + #8000
ntc_hph		defl 2
			ENDIF
			IF (ntc_hph == 2) && ($ + (ntc_hg71_e - ntc_hg71) > #10000)	; fwdref-ok
			ENT
			ds #8000 - $
ntc_hph		defl 3
			ENDIF
ntc_hg71:
fn_memory_allocbank:		; function allocbank (asm keyword), Memory.cls line 438
            pop hl		; Memory.cls 439
            ld (mem_res), hl		; Memory.cls 440
            ld hl, mem_allocbank		; Memory.cls 441
            jp mem_go		; Memory.cls 442
			ret			; end of #asm


ntc_hg71_e:
			IF ntc_hph == 0
			IF $ < #4000
			ds #4000 - $
			ENDIF
			ntc_windata
			ELSEIF ntc_hph == 1
			ENT
			ntc_windata
			ELSEIF ntc_hph == 2
			ENT
			ENDIF
			ASSERT $ <= #8000 || ntc_hph == 3, "Option HighCode: the window data and the code for #C000 must fit in the file's #4000-#7FFF"
			IF $ < #8000
			ds #8000 - $
			ENDIF
ntc_hiph	equ ntc_hph		; (where the code ended: 3 = it reached the data from #8000)
; ---- from #8000: the variables, strings and the library's data
; ============================================================
; Variables
; ============================================================

var_k:			dw 0
var_ns:			dw 0
var_i:			dw 0
var_hp:			dw 0
var_memory_selectpage_selectpage:			dw 0
var_front:			dw 0
var_dp:			dw 0
var_hyp_filecall_filecall:			dw 0
var_hyp_svc_svc:			dw 0
for3_l:			dw 0
var_memory_allocbank_allocbank:			dw 0
var_memory_bankpage_bankpage:			dw 0
var_hyp_setting_setting:			dw 0
			db 82			; capacity
var_ob:			ds 83
			db 72			; capacity
var_a:			ds 73
var_bd:			dw 0
var_probediscs_probediscs:			dw 0
var_memory_banks_banks:			dw 0
			db 72			; capacity
var_b:			ds 73
var_wt:			dw 0
var_hk:			dw 0
var_hot_take_take:			dw 0
var_back:			dw 0
var_pk:			dw 0
var_hot_control_control:			dw 0
var_hot_held_held:			dw 0
var_running_running:			dw 0
var_td:			dw 0
var_tc:			dw 0
var_far_far:			dw 0, 0
var_memory_readbyte_readbyte:			dw 0
var_quit:			dw 0
var_hyp_scr_scr:			dw 0
var_runs:			dw 0
p_running_rs:			dw 0
var_running_j:			dw 0
for21_l:			dw 0
p_ready_rs:			dw 0
var_ready_t:			dw 0
var_ready_ready:			dw 0
p_runnext_rs:			dw 0
var_runnext_n:			dw 0
var_runnext_t:			dw 0
var_runnext_r:			dw 0
var_runnext_c:			dw 0
var_runnext_q:			dw 0
var_fr:			dw 0
for29_l:			dw 0
var_cur:			dw 0
var_hyp_run_run:			dw 0
var_hyp_count_count:			dw 0
var_hyp_fn_fn:			dw 0
p_bdos_rs:			dw 0
var_bdos_t:			dw 0
var_bdos_f:			dw 0
var_bdos_e:			dw 0
var_bdos_a:			dw 0
var_hyp_arg_arg:			dw 0
var_bdos___sel46:			dw 0
for49_l:			dw 0
var_ramdisc_ramdisc:			dw 0
var_sys_sys:			dw 0
p_ramdisc_rs:			dw 0
var_ramdisc_t:			dw 0, 0		; parameters, one block
var_ramdisc_g:			dw 0
var_ramdisc_o:			dw 0
var_ramdisc_f:			dw 0, 0
var_memory_readword_readword:			dw 0
var_hyp_farptr_farptr:			dw 0, 0
var_memory_copy_copy:			dw 0
p_storesize_rs:			dw 0
var_storesize_kb:			dw 0
var_storesize_storesize:			dw 0
var_storesize_n:			dw 0
var_storesize_j:			dw 0
var_storesize_g:			dw 0
var_memory_freepage_freepage:			dw 0
p_probediscs_rs:			dw 0
var_probediscs_p:			dw 0
var_probediscs_su:			dw 0
var_probediscs_j:			dw 0
var_probediscs_a:			dw 0
var_probediscs_pg:			dw 0
var_probediscs_r:			dw 0
for62_l:			dw 0
var_memory_pagetype_pagetype:			dw 0
var_hyp_claimpage_claimpage:			dw 0
p_storefree_rs:			dw 0
var_storefree_r:			dw 0
p_sys_rs:			dw 0
var_sys_t:			dw 0, 0		; parameters, one block
var_sys_o:			dw 0
var_sys_s:			dw 0
var_sys_d:			dw 0
var_txs:			dw 0
var_hyp_info_info:			dw 0
var_memory_tableend_tableend:			dw 0
var_memory_top_top:			dw 0
var_memory_pages_pages:			dw 0
var_memory_pagescut_pagescut:			dw 0
			db 60			; capacity
var_en:			ds 61
			db 82			; capacity
var_memory_map_map:			ds 83
var_hyp_fileowns_fileowns:			dw 0
var_bankstamp_bankstamp:			dw 0
p_bankstamp_rs:			dw 0
var_bankstamp_p:			dw 0
var_bankstamp_n:			dw 0
var_bankstamp_i:			dw 0
var_bankstamp_k:			dw 0
for92_l:			dw 0
p_puten_rs:			dw 0
var_puten_a:			dw 0
var_nearp_nearp:			dw 0, 0
p_hopen_rs:			dw 0
var_hopen_hopen:			dw 0
			db 16			; capacity
var_dn:			ds 17
p_hclose_rs:			dw 0
var_hclose_r:			dw 0
p_filesshut_rs:			dw 0
var_filesshut_r:			dw 0
p_collected_rs:			dw 0
var_collected_t:			dw 0
p_puts_rs:			dw 0
			db 82			; capacity
var_puts_s:			ds 83
p_putln_rs:			dw 0
			db 82			; capacity
var_putln_s:			ds 83
p_putc_rs:			dw 0
var_putc_c:			dw 0
p_nearp_rs:			dw 0
var_nearp_p:			dw 0
p_far_rs:			dw 0
var_far_t:			dw 0, 0		; parameters, one block
p_clst_rs:			dw 0
p_tofront_rs:			dw 0
var_tofront_t:			dw 0
var_tofront_r:			dw 0
p_inks_rs:			dw 0
var_inks_t:			dw 0
p_setmode_rs:			dw 0
var_setmode_t:			dw 0, 0		; parameters, one block
var_setmode_r:			dw 0
			db 82			; capacity
var_n_n:			ds 83
p_showtop_rs:			dw 0
var_showtop_j:			dw 0
p_toplines_rs:			dw 0
var_toplines_j:			dw 0
			db 14			; capacity
var_toplines_s:			ds 15
var_txn:			dw 0
			db 82			; capacity
var_sk_sk:			ds 83
for104_l:			dw 0
var_ld:			dw 0
var_rate_rate:			dw 0
			db 82			; capacity
var_pad_pad:			ds 83
p_totals_rs:			dw 0
var_memory_ramsize_ramsize:			dw 0
var_memory_freepages_freepages:			dw 0
p_topadd_rs:			dw 0
			db 82			; capacity
var_topadd_s:			ds 83
p_roll_rs:			dw 0
var_roll_j:			dw 0
for109_l:			dw 0
p_pad_rs:			dw 0
var_pad_v:			dw 0
p_rate_rs:			dw 0
var_rate_n:			dw 0
p_install_rs:			dw 0
var_install_t:			dw 0
var_install_p:			dw 0
var_install_n:			dw 0
p_resetslot_rs:			dw 0
var_resetslot_s:			dw 0
p_openslot_rs:			dw 0
var_openslot_t:			dw 0
p_sk_rs:			dw 0
p_getnm_rs:			dw 0
var_getnm_n:			dw 0
p_n_rs:			dw 0
var_n_v:			dw 0
p_prompt_rs:			dw 0
p_keyin_rs:			dw 0
var_keyin_k:			dw 0
var_keyin_t:			dw 0
var_keyin_n:			dw 0
p_command_rs:			dw 0
var_command_t:			dw 0
			db 72			; capacity
var_command_c:			ds 73
var_command_p:			dw 0
var_command_s:			dw 0
			db 82			; capacity
var_command___sel124:			ds 83
var_bare:			dw 0
p_starttask_rs:			dw 0
var_starttask_t:			dw 0, 0		; parameters, one block
var_starttask_h:			dw 0
var_starttask_n:			dw 0
var_starttask_rest:			dw 0
var_starttask_com:			dw 0
			db 72			; capacity
var_starttask_w:			ds 73
var_starttask_d:			dw 0
var_hyp_drive_drive:			dw 0
p_notfound_rs:			dw 0
p_owndrive_rs:			dw 0
var_owndrive_r:			dw 0
p_endtask_rs:			dw 0
var_endtask_t:			dw 0
var_endtask_c:			dw 0
var_hyp_hps:			dw 0
p_hyp_usedriver_rs:			dw 0
var_hyp_usedriver_b:			dw 0
var_hyp_dxb:			dw 0
var_hyp_drs:			dw 0
p_hyp_claimpage_rs:			dw 0
var_hyp_claimpage_page:			dw 0
var_hyp_hsp:			dw 0
p_hyp_con_rs:			dw 0
var_hyp_con_pg:			dw 0, 0, 0, 0		; parameters, one block
var_hyp_ccu:			dw 0
var_hyp_nta:			dw 0
var_hyp_ntb:			dw 0
var_hyp_sco:			dw 0
var_hyp_scc:			dw 0
var_hyp_pon:			dw 0
var_hyp_ntu:			dw 0
p_hyp_say_rs:			dw 0
var_hyp_say_p:			dw 0, 0, 0, 0		; parameters, one block
p_hyp_scr_rs:			dw 0
var_hyp_scr_m:			dw 0, 0		; parameters, one block
var_hyp_scw:			dw 0
p_hyp_inks_rs:			dw 0
var_hyp_inks_p:			dw 0, 0, 0		; parameters, one block
p_hyp_keyrep_rs:			dw 0
var_hyp_keyrep_f:			dw 0
p_hyp_show_rs:			dw 0
var_hyp_show_pg:			dw 0
p_hyp_reply_rs:			dw 0
var_hyp_reply_a:			dw 0, 0		; parameters, one block
var_hyp_ra:			dw 0
var_hyp_rhl:			dw 0
p_hyp_fn_rs:			dw 0
var_hyp_rfn:			dw 0
p_hyp_arg_rs:			dw 0
var_hyp_rde:			dw 0
p_hyp_count_rs:			dw 0
var_hyp_rcnt:			dw 0
p_hyp_run_rs:			dw 0
var_hyp_run_setting:			dw 0
var_hyp_sps:			dw 0
var_hyp_rrom:			dw 0
var_hyp_slc:			dw 0
var_hyp_rclr:			dw 0
p_hyp_vdu_rs:			dw 0
var_hyp_vdu_on:			dw 0
p_hyp_filecall_rs:			dw 0
var_hyp_filecall_f:			dw 0, 0, 0, 0, 0, 0, 0		; parameters, one block
var_hyp_hdr:			dw 0
var_hyp_fin:			dw 0
var_hyp_fout:			dw 0
var_hyp_svbd:			dw 0
p_hyp_fileowns_rs:			dw 0
p_hyp_fileshut_rs:			dw 0
var_hyp_fileshut_slot:			dw 0
var_hyp_svp:			dw 0
p_hyp_svcvars_rs:			dw 0
var_hyp_svcvars_vst:			dw 0, 0, 0, 0, 0		; parameters, one block
var_hyp_svst:			dw 0
var_hyp_svsg:			dw 0
var_hyp_svns:			dw 0
var_hyp_svfr:			dw 0
var_hyp_svdp:			dw 0
p_hyp_bootdrive_rs:			dw 0
var_hyp_bootdrive_vdv:			dw 0
var_hyp_svdv:			dw 0
p_hyp_svc_rs:			dw 0
var_hyp_svc_t:			dw 0, 0, 0, 0		; parameters, one block
var_hyp_poy:			dw 0
var_hyp_pox:			dw 0
p_hyp_drive_rs:			dw 0
var_hyp_drive_letter:			dw 0
p_hot_speed_rs:			dw 0
var_hot_speed_f:			dw 0
var_hot_dbl:			dw 0
p_hot_slots_rs:			dw 0
var_hot_ns:			dw 0
p_hot_tick_rs:			dw 0
var_hot_tick_k:			dw 0
var_hot_ctl:			dw 0
var_keys_down_down:			dw 0
var_hot_last:			dw 0
var_hot_one:			dw 0
var_hot_pend:			dw 0
var_hot_age:			dw 0
p_hot_take_rs:			dw 0
p_hot_control_rs:			dw 0
p_hot_held_rs:			dw 0
p_memory_pagescut_rs:			dw 0
var_memory_pagescut_k:			dw 0
p_memory_bankpage_rs:			dw 0
var_memory_bankpage_bank:			dw 0, 0		; parameters, one block
tmp0:			dw 0
tmp1:			dw 0
tmp2:			dw 0
tmp3:			dw 0
tmp4:			dw 0
tmp5:			dw 0
tmp6:			dw 0
tmp7:			dw 0
			db 82			; capacity
stmp0:			ds 83
			db 82			; capacity
stmp1:			ds 83
			db 82			; capacity
stmp2:			ds 83
			db 82			; capacity
stmp3:			ds 83
ltmp0:			dw 0, 0
ltmp1:			dw 0, 0
ltmp2:			dw 0, 0

; numbers passed by address (read only)
lit_0:			dw 0
lit_1:			dw 1
lit_85:			dw 85
vp_arr_st:			dw arr_st
vp_arr_sg:			dw arr_sg
vp_var_ns:			dw var_ns
vp_var_front:			dw var_front
vp_var_dp:			dw var_dp
vp_arr_rb:			dw arr_rb
lit_99:			dw 99
lit_82:			dw 82
lit_255:			dw 255
vp_arr_dv:			dw arr_dv
lit_m2331:			dw -2331
lit_m3:			dw -3
lit_2:			dw 2
lit_m2431:			dw -2431
lit_110:			dw 110
lit_116:			dw 116
lit_m2423:			dw -2423
lit_5:			dw 5
lit_6:			dw 6
lit_32:			dw 32
lit_51:			dw 51
vp_var_en:			dw var_en
vp_var_dn:			dw var_dn
lit_100:			dw 100
lit_101:			dw 101
lit_102:			dw 102
vp_var_puts_s:			dw var_puts_s
vp_var_putc_c:			dw var_putc_c
llit_65536:			dw 0, 1
lit_m2330:			dw -2330
lit_m2329:			dw -2329
lit_m2425:			dw -2425
lit_m2424:			dw -2424
lit_4:			dw 4
lit_m2422:			dw -2422
lit_15:			dw 15
lit_13:			dw 13
vp_var_topadd_s:			dw var_topadd_s
lit_9:			dw 9
lit_3:			dw 3
lit_m4352:			dw -4352
lit_4096:			dw 4096
lit_m3328:			dw -3328
lit_768:			dw 768
lit_m2432:			dw -2432
lit_m2344:			dw -2344
lit_12:			dw 12
lit_m2343:			dw -2343
lit_m2417:			dw -2417
lit_8:			dw 8
lit_m2416:			dw -2416
vp_var_ob:			dw var_ob
lit_90:			dw 90
lit_103:			dw 103
lit_256:			dw 256
lit_m3332:			dw -3332
lit_m3330:			dw -3330
lit_m2:			dw -2
lit_128:			dw 128
vp_var_b:			dw var_b
lit_129:			dw 129
vp_var_a:			dw var_a
lit_m2427:			dw -2427
lit_m1:			dw -1
lit_23:			dw 23
lit_64:			dw 64
lit_65:			dw 65
lit_57:			dw 57
lit_56:			dw 56
lit_49:			dw 49
lit_48:			dw 48
lit_41:			dw 41
lit_40:			dw 40
lit_33:			dw 33
lit_66:			dw 66
vp_arr_cybsys_b:			dw arr_cybsys_b
lit_131:			dw 131
vp_arr_cybsys_rn:			dw arr_cybsys_rn
lit_35:			dw 35
lit_36:			dw 36
lit_20:			dw 20
lit_7:			dw 7
llit_256:			dw 256, 0
lit_16:			dw 16
lit_17:			dw 17
lit_18:			dw 18
lit_19:			dw 19
lit_28:			dw 28
lit_29:			dw 29
lit_30:			dw 30
lit_31:			dw 31
lit_34:			dw 34
vp_arr_cybsys_pm:			dw arr_cybsys_pm

; ============================================================
; Strings
; ============================================================

str0:			db "CyborgOS needs 320K (a 256K expansion) or more", 0
str1:			db "Press a key", 0
str2:			db 0
str3:			db " KEYREP ", 0
str4:			db "RAMDISC", 0
str5:			db "Z SYSTEM ", 0
str6:			db "CyborgOS ended, ", 0
str7:			db " programs ran", 0
str8:			db 13, 0
str9:			db 10, 0
str10:			db 27, 0
str11:			db "E", 0
str12:			db "[", 0
str13:			db "]   ", 0
str14:			db "CyborgOS TOP", 0
str15:			db "Control + ESC: back, ", 0
str16:			db ": that slot", 0
str17:			db "SLOT  STATE          PROGRAM         TURNS/S   BDOS/S  CHARS/S   (last second)", 0
str18:			db "-", 0
str19:			db "command line", 0
str20:			db "paused", 0
str21:			db "waiting (key)", 0
str22:			db "running", 0
str23:			db " ", 0
str24:			db "*", 0
str25:			db "  ", 0
str26:			db "Total memory: ", 0
str27:			db " KB   Free memory: ", 0
str28:			db " KB", 0
str29:			db "CyborgOS slot ", 0
str30:			db " of ", 0
str31:			db " - ", 0
str32:			db ", Control + ESC TOP, HELP", 0
str33:			db "Control + 1-", 0
str34:			db "Control + 1-9, 0", 0
str35:			db "Control + 1-9, 0 (twice 11-", 0
str36:			db ")", 0
str37:			db "> ", 0
str38:			db ":", 0
str39:			db "CV", 0
str40:			db "CLS", 0
str41:			db "RUN", 0
str42:			db "no slot", 0
str43:			db "slot", 0
str44:			db " is busy", 0
str45:			db "QUIT", 0
str46:			db "RUN what?", 0
str47:			db ".", 0
str48:			db ".CYB", 0
str49:			db ".COM", 0
str50:			db "RUN ", 0
str51:			db " runs in slot", 0
str52:			db "? ", 0
str53:			db " (HELP)", 0
str54:			db ": not found", 0
str55:			db " ended]", 0
str56:			db "esxDOS", 0
str57:			db "UniDOS", 0

;## ntc_data @shared ntc_d_nmode
; ------------------------------------------------------------
; Scratch space: the core every program has (with ntc_d_nmode). The rest of
; the run time's variables are @data sections, each linked only when a
; linked section's code names one of its labels (no header lists them).
; They stay in this order: the keyword ROM's registry keeps each variable's
; address (a Library: ROM program has them as fixed addresses)
; ------------------------------------------------------------
ntc_next:		ret				; IX target that continues the thread
ntc_csp:		dw 0			; caller SP, for kw_stop (and the normal mode stack)
ntc_ip:			dw 0			; normal mode: thread position while out of the thread

;## ntc_d_gnlo @data
ntc_gnlo:		db 0			; ntc_getn: low byte

;## ntc_d_nmode @data
ntc_nmode:		db 0			; 1 = running in normal mode (waits let interrupts in)

;## ntc_d_div @data
ntc_mode:		db 0			; div mode 0=quotient 1=remainder
ntc_sgnq:		db 0			; quotient sign (bit 7)
ntc_sgnr:		db 0			; remainder sign (bit 7)

;## ntc_d_lead @data
ntc_lead:		db 0			; printint: digit seen

;## ntc_d_sptr @data
ntc_sptr:		dw 0			; printbuf: text pointer

;## ntc_d_iptr @data
ntc_iptr:		dw 0			; gets: buffer pointer
ntc_ilink:		dw 0			; gets: where to go when done

;## ntc_d_ivar @data
ntc_ivar:		dw 0			; inputint / inkey: dest var

;## ntc_d_aptr @data
ntc_aptr:		dw 0			; atoi: text pointer

;## ntc_d_hook @data
ntc_hookon:		db 0			; 1 = the Interrupt hook may run (set, and not running now)
ntc_hookset:	db 0			; 1 = an Interrupt hook is set
ntc_hookpend:	db 0			; 1 = an interrupt came, the hook runs at the next safe point
ntc_hook:		dw 0			; the hook Sub's call stub

;## ntc_d_hostix @data
ntc_hostix:		dw 0			; host platforms: IX kept over a firmware / BDOS call

;## ntc_d_rampt @data
ntc_rampt:		dw #7FC0		; the gate array's RAM setting now (B = port, C = value): the
								; Memory class keeps it, Graphics puts it back after drawing

;## ntc_d_numbuf @data
ntc_numbuf:		ds 14			; printint / long print: digits (+ spaces for Option VBPrint)

;## ntc_d_inbuf @data
				db 40			; ntc_inbuf's capacity (as every string variable has)
ntc_inbuf:		ds 41			; inputint: typed text

;## ntc_buf2k
ntc_buf	equ 16256		; Option Buffer: the buffer outside the program

;## ntc_plat_data
ntc_curx:		db 0			; cursor column (0 based) - kept here for Tab
ntc_cury:		db 0			; cursor row (0 based)
ntc_scols:		db 40			; columns in this mode
ntc_smode:		db 1			; screen mode (for the Graphics class)
ntc_fwa:		db 0			; ntc_fwcall: A on return
ntc_fwwrap:		db 0			; 1 = the last character made the firmware wrap
ntc_irqset:		db 0			; 1 = the firmware's fast ticker calls ntc_fwevt
ntc_irqv:		dw 0			; interrupt classes' counting (ntc_isl_tick), 0 = none
ntc_irqix:		dw 0
NTC_FWBLK	equ #A5F0		; the fast ticker's event block (central 32K, below the firmware)
ntc_fwtop:		dw #A600		; the top of free RAM (#A5F0 with the fast ticker's block)
ntc_fwblk:		dw NTC_FWBLK		; the fast ticker's event block: lower (and the top with it) when the ROMs
								; started take more RAM than AMSDOS's #A700-#ABFF (Option RomEnable)

ntc_end:				; the end of the program (and of its file)
var_ramdisc_p		equ var_ramdisc_t + 2
var_sys_p		equ var_sys_t + 2
var_far_a		equ var_far_t + 2
var_setmode_m		equ var_setmode_t + 2
var_starttask_s		equ var_starttask_t + 2
var_hyp_con_src		equ var_hyp_con_pg + 2
var_hyp_con_n		equ var_hyp_con_pg + 4
var_hyp_con_front		equ var_hyp_con_pg + 6
var_hyp_say_n		equ var_hyp_say_p + 2
var_hyp_say_col		equ var_hyp_say_p + 4
var_hyp_say_row		equ var_hyp_say_p + 6
var_hyp_scr_k		equ var_hyp_scr_m + 2
var_hyp_inks_q		equ var_hyp_inks_p + 2
var_hyp_inks_b		equ var_hyp_inks_p + 4
var_hyp_reply_hl		equ var_hyp_reply_a + 2
var_hyp_filecall_fcb		equ var_hyp_filecall_f + 2
var_hyp_filecall_slot		equ var_hyp_filecall_f + 4
var_hyp_filecall_setting		equ var_hyp_filecall_f + 6
var_hyp_filecall_dma		equ var_hyp_filecall_f + 8
var_hyp_filecall_drive		equ var_hyp_filecall_f + 10
var_hyp_filecall_buf		equ var_hyp_filecall_f + 12
var_hyp_svcvars_vsg		equ var_hyp_svcvars_vst + 2
var_hyp_svcvars_vns		equ var_hyp_svcvars_vst + 4
var_hyp_svcvars_vfr		equ var_hyp_svcvars_vst + 6
var_hyp_svcvars_vdp		equ var_hyp_svcvars_vst + 8
var_hyp_svc_p		equ var_hyp_svc_t + 2
var_hyp_svc_setting		equ var_hyp_svc_t + 4
var_hyp_svc_buf		equ var_hyp_svc_t + 6
var_memory_bankpage_n		equ var_memory_bankpage_bank + 2
ntc_fileend:			; the file ends here
; arrays: after the program, not in its file - kw_bssinit checks they fit and clears them
ntc_bssfrom	equ ntc_end
ntc_bss		equ ntc_bssfrom
arr_bk		equ ntc_bss + 0		; 42 bytes
arr_sg		equ ntc_bss + 42		; 42 bytes
arr_st		equ ntc_bss + 84		; 42 bytes
arr_kq		equ ntc_bss + 126		; 42 bytes
arr_wp		equ ntc_bss + 168		; 42 bytes
arr_dm		equ ntc_bss + 210		; 42 bytes
arr_pz		equ ntc_bss + 252		; 42 bytes
arr_rk		equ ntc_bss + 294		; 169 bytes
arr_dv		equ ntc_bss + 463		; 42 bytes
arr_ra		equ ntc_bss + 505		; 42 bytes
arr_wk		equ ntc_bss + 547		; 42 bytes
arr_tn		equ ntc_bss + 589		; 42 bytes
arr_nb		equ ntc_bss + 631		; 42 bytes
arr_nc		equ ntc_bss + 673		; 42 bytes
arr_lt		equ ntc_bss + 715		; 42 bytes
arr_lb		equ ntc_bss + 757		; 42 bytes
arr_lc		equ ntc_bss + 799		; 42 bytes
arr_rb		equ ntc_bss + 841		; 128 bytes
arr_hyp_hft		equ ntc_bss + 969		; 768 bytes
arr_ent_en		equ ntc_bss + 1737		; 12 bytes
arr_cybsys_rn		equ ntc_bss + 1749		; 64 bytes
arr_cybsys_b		equ ntc_bss + 1813		; 64 bytes
arr_cybsys_pm		equ ntc_bss + 1877		; 128 bytes
ntc_bss_size	equ 2005
ntc_free	equ ntc_bss + ntc_bss_size	; the first free byte (heap, Memory tables)
ntc_memtab	equ ntc_free		; the Memory class's tables
; Option Reserve: the program and its arrays (ntc_start .. ntc_free) must stay out of these
			ASSERT (ntc_free <= 16384) || (ntc_bss >= 32768), "the program (or its arrays) reaches into Option Memory Reserved #4000-#7FFF (Main.bas line 28)"
			ASSERT (ntc_free <= 16256) || (ntc_bss >= 16384), "the program (or its arrays) reaches into Option Memory Reserved #3F80-#3FFF (Main.bas line 40)"
; Option Memory Paged: the arrays (data) must stay out of these
			ASSERT (ntc_free <= ntc_bss) || (ntc_free <= 16384) || (ntc_bss >= 32768), "the arrays reach into Option Memory Paged #4000-#7FFF (Main.bas line 27)"
			SAVEAMSDOS "CYBC0.BIN", ntc_start, ntc_fileend - ntc_start, ntc_start