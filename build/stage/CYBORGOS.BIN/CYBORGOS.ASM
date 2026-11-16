; the window data (; @window ... ; @endwindow in #asm): put in the window hole by its guard
			MACRO ntc_windata
; (the hypervisor's page from #5300 - #4000-#4FFF free, #5000 the font: Install copies
; these into each bank from there, FileCall 99 put them there at the start)
; v9_f6: the V9990's font (V9.cls's Init reads it from main RAM's own #4000-#7FFF at the start,
; where the file put it - not copied to the page): NTC's ntc_font6, characters 32-126 in the left
; 6 pixels - the X11 "misc-fixed" 5x8 font (public domain), a pixel in from the left
@v9_f6:		; Hyp.cls 2179
			db #00, #00, #00, #00, #00, #00, #00, #00	; 32 [2180]
			db #00, #10, #10, #10, #10, #00, #10, #00	; 33 ! [2181]
			db #00, #28, #28, #28, #00, #00, #00, #00	; 34 " [2182]
			db #28, #28, #7C, #28, #7C, #28, #28, #00	; 35 # [2183]
			db #10, #38, #50, #38, #14, #38, #10, #00	; 36 $ [2184]
			db #00, #20, #28, #10, #28, #08, #00, #00	; 37 % [2185]
			db #20, #50, #50, #20, #50, #50, #28, #00	; 38 & [2186]
			db #00, #10, #10, #10, #00, #00, #00, #00	; 39 ' [2187]
			db #00, #10, #20, #20, #20, #20, #10, #00	; 40 ( [2188]
			db #00, #20, #10, #10, #10, #10, #20, #00	; 41 ) [2189]
			db #00, #00, #48, #30, #78, #30, #48, #00	; 42 * [2190]
			db #00, #00, #10, #10, #7C, #10, #10, #00	; 43 + [2191]
			db #00, #00, #00, #00, #00, #18, #10, #20	; 44 , [2192]
			db #00, #00, #00, #00, #78, #00, #00, #00	; 45 - [2193]
			db #00, #00, #00, #00, #00, #10, #38, #10	; 46 . [2194]
			db #00, #08, #08, #10, #20, #40, #40, #00	; 47 / [2195]
			db #00, #10, #28, #28, #28, #28, #10, #00	; 48 0 [2196]
			db #00, #10, #30, #10, #10, #10, #38, #00	; 49 1 [2197]
			db #00, #30, #48, #08, #30, #40, #78, #00	; 50 2 [2198]
			db #00, #78, #10, #30, #08, #48, #30, #00	; 51 3 [2199]
			db #00, #10, #30, #50, #78, #10, #10, #00	; 52 4 [2200]
			db #00, #78, #40, #70, #08, #48, #30, #00	; 53 5 [2201]
			db #00, #30, #40, #70, #48, #48, #30, #00	; 54 6 [2202]
			db #00, #78, #08, #10, #10, #20, #20, #00	; 55 7 [2203]
			db #00, #30, #48, #30, #48, #48, #30, #00	; 56 8 [2204]
			db #00, #30, #48, #48, #38, #08, #30, #00	; 57 9 [2205]
			db #00, #00, #30, #30, #00, #30, #30, #00	; 58 : [2206]
			db #00, #00, #18, #18, #00, #18, #10, #20	; 59 semicolon [2207]
			db #00, #08, #10, #20, #20, #10, #08, #00	; 60 < [2208]
			db #00, #00, #00, #78, #00, #78, #00, #00	; 61 = [2209]
			db #00, #20, #10, #08, #08, #10, #20, #00	; 62 > [2210]
			db #00, #10, #28, #08, #10, #00, #10, #00	; 63 ? [2211]
			db #18, #24, #4C, #54, #54, #48, #20, #18	; 64 @ [2212]
			db #00, #30, #48, #48, #78, #48, #48, #00	; 65 A [2213]
			db #00, #70, #48, #70, #48, #48, #70, #00	; 66 B [2214]
			db #00, #30, #48, #40, #40, #48, #30, #00	; 67 C [2215]
			db #00, #70, #48, #48, #48, #48, #70, #00	; 68 D [2216]
			db #00, #78, #40, #70, #40, #40, #78, #00	; 69 E [2217]
			db #00, #78, #40, #70, #40, #40, #40, #00	; 70 F [2218]
			db #00, #30, #48, #40, #58, #48, #30, #00	; 71 G [2219]
			db #00, #48, #48, #78, #48, #48, #48, #00	; 72 H [2220]
			db #00, #38, #10, #10, #10, #10, #38, #00	; 73 I [2221]
			db #00, #38, #10, #10, #10, #50, #20, #00	; 74 J [2222]
			db #00, #48, #50, #60, #50, #50, #48, #00	; 75 K [2223]
			db #00, #40, #40, #40, #40, #40, #78, #00	; 76 L [2224]
			db #00, #48, #78, #78, #48, #48, #48, #00	; 77 M [2225]
			db #00, #48, #68, #78, #58, #58, #48, #00	; 78 N [2226]
			db #00, #30, #48, #48, #48, #48, #30, #00	; 79 O [2227]
			db #00, #70, #48, #48, #70, #40, #40, #00	; 80 P [2228]
			db #00, #30, #48, #48, #68, #58, #30, #08	; 81 Q [2229]
			db #00, #70, #48, #48, #70, #48, #48, #00	; 82 R [2230]
			db #00, #30, #48, #20, #10, #48, #30, #00	; 83 S [2231]
			db #00, #38, #10, #10, #10, #10, #10, #00	; 84 T [2232]
			db #00, #48, #48, #48, #48, #48, #30, #00	; 85 U [2233]
			db #00, #48, #48, #48, #48, #30, #30, #00	; 86 V [2234]
			db #00, #48, #48, #48, #78, #78, #48, #00	; 87 W [2235]
			db #00, #48, #48, #30, #30, #48, #48, #00	; 88 X [2236]
			db #00, #44, #44, #28, #10, #10, #10, #00	; 89 Y [2237]
			db #00, #78, #08, #10, #20, #40, #78, #00	; 90 Z [2238]
			db #00, #38, #20, #20, #20, #20, #38, #00	; 91 [ [2239]
			db #00, #40, #40, #20, #10, #08, #08, #00	; 92 \ [2240]
			db #00, #38, #08, #08, #08, #08, #38, #00	; 93 ] [2241]
			db #00, #10, #28, #00, #00, #00, #00, #00	; 94 ^ [2242]
			db #00, #00, #00, #00, #00, #00, #00, #78	; 95 _ [2243]
			db #00, #20, #10, #00, #00, #00, #00, #00	; 96 ` [2244]
			db #00, #00, #00, #38, #48, #48, #38, #00	; 97 a [2245]
			db #00, #40, #40, #70, #48, #48, #70, #00	; 98 b [2246]
			db #00, #00, #00, #18, #20, #20, #18, #00	; 99 c [2247]
			db #00, #08, #08, #38, #48, #48, #38, #00	; 100 d [2248]
			db #00, #00, #00, #30, #58, #60, #30, #00	; 101 e [2249]
			db #00, #10, #28, #20, #70, #20, #20, #00	; 102 f [2250]
			db #00, #00, #00, #30, #48, #38, #08, #30	; 103 g [2251]
			db #00, #40, #40, #70, #48, #48, #48, #00	; 104 h [2252]
			db #00, #10, #00, #30, #10, #10, #38, #00	; 105 i [2253]
			db #00, #08, #00, #08, #08, #08, #28, #10	; 106 j [2254]
			db #00, #40, #40, #48, #70, #48, #48, #00	; 107 k [2255]
			db #00, #30, #10, #10, #10, #10, #38, #00	; 108 l [2256]
			db #00, #00, #00, #68, #54, #54, #54, #00	; 109 m [2257]
			db #00, #00, #00, #70, #48, #48, #48, #00	; 110 n [2258]
			db #00, #00, #00, #30, #48, #48, #30, #00	; 111 o [2259]
			db #00, #00, #00, #70, #48, #70, #40, #40	; 112 p [2260]
			db #00, #00, #00, #38, #48, #38, #08, #08	; 113 q [2261]
			db #00, #00, #00, #50, #68, #40, #40, #00	; 114 r [2262]
			db #00, #00, #00, #18, #30, #08, #30, #00	; 115 s [2263]
			db #00, #20, #20, #70, #20, #28, #10, #00	; 116 t [2264]
			db #00, #00, #00, #48, #48, #48, #38, #00	; 117 u [2265]
			db #00, #00, #00, #28, #28, #28, #10, #00	; 118 v [2266]
			db #00, #00, #00, #44, #54, #54, #28, #00	; 119 w [2267]
			db #00, #00, #00, #48, #30, #30, #48, #00	; 120 x [2268]
			db #00, #00, #00, #48, #48, #38, #48, #30	; 121 y [2269]
			db #00, #00, #00, #78, #10, #20, #78, #00	; 122 z [2270]
			db #18, #20, #10, #60, #10, #20, #18, #00	; 123 { [2271]
			db #00, #10, #10, #10, #10, #10, #10, #00	; 124 | [2272]
			db #60, #10, #20, #18, #20, #10, #60, #00	; 125 } [2273]
			db #00, #28, #50, #00, #00, #00, #00, #00	; 126 ~ [2274]
            ds #5300 - $		; Hyp.cls 2275
; page zero (#0000-#0080)
fn_hyp_info_hi_p0:		; Hyp.cls 2277
            db #C3		; Hyp.cls 2278
            dw fn_hyp_info_sb_bwb                           ; #0000: warm boot - the BIOS's WBOOT (the task [2279]
            db 0, 0                             ; ends); (#0001) - 3: the BIOS jump table [2280]
            db #C3		; Hyp.cls 2281
            dw fn_hyp_info_sb_start                         ; #0005: BDOS (#0006: the top of the TPA) [2282]
; #0008: a far call's route (sb_call jumps here: A = C = the function, DE = its argument): the
; kernel's (0 the end, #81 a key wait, 131's ops 0-9: PS, KILL, RESET, FG, WAIT, TOP, MEM, MODE)
; to the kernel's bank (its RAM setting at #003B - Install), the rest (the files, the console's
; #80, RAMDISC, 131's memory / claims / network / ports) to main RAM (C0); HL = this bank's slot
; (#003D: 0 the kernel's own), carry set: a call (RST 1-5's bytes: CP/M leaves them unused)
            or a		; Hyp.cls 2288
            jr z, fn_hyp_info_hi_rk		; Hyp.cls 2289
            cp #81		; Hyp.cls 2290
            jr z, fn_hyp_info_hi_rk		; Hyp.cls 2291
            cp 131		; Hyp.cls 2292
            jr nz, fn_hyp_info_hi_r0		; Hyp.cls 2293
            ld a, (de)                          ; 131: its op [2294]
            cp 10		; Hyp.cls 2295
            ld a, c		; Hyp.cls 2296
            jr c, fn_hyp_info_hi_rk		; Hyp.cls 2297
            ld a, (de)		; Hyp.cls 2298
            sub 48                              ; 48-63: the lists (the kernel's too) [2299]
            cp 16		; Hyp.cls 2300
            ld a, c		; Hyp.cls 2301
            jr c, fn_hyp_info_hi_rk		; Hyp.cls 2302
fn_hyp_info_hi_r0:		; Hyp.cls 2303
            ld bc, #7FC0		; Hyp.cls 2304
            jr fn_hyp_info_hi_rg		; Hyp.cls 2305
fn_hyp_info_hi_rk:		; Hyp.cls 2306
            ld bc, (#003B)		; Hyp.cls 2307
fn_hyp_info_hi_rg:		; Hyp.cls 2308
            ld hl, (#003D)		; Hyp.cls 2309
            scf		; Hyp.cls 2310
            jp #0044		; Hyp.cls 2311
            ASSERT $ - fn_hyp_info_hi_p0 <= #38, "the route must end below #0038"		; Hyp.cls 2312
            ds #38 - ($ - fn_hyp_info_hi_p0)		; Hyp.cls 2313
            db #C3		; Hyp.cls 2314
            dw fn_hyp_info_sb_int                           ; #0038: the interrupt (to the kernel: sb_int) [2315]
            dw #7FC0                            ; #003B: the kernel's RAM setting (Install; the [2316]
            dw 0                                ; kernel's own: main RAM), #003D: this bank's slot [2317]
            ds #44 - #3F		; Hyp.cls 2318
            db #ED, #49                         ; #0044: out (c), c [2319]
            db #C3		; Hyp.cls 2320
            dw fn_hyp_info_sb_land                          ; #0046: this bank switched in [2321]
            ds #51 - #49                                                                                               ; <--- NEW [2322]
            dw 13680                   ; #0051: CyborgOS's version - the build's date, (year - 2000) * 512 + <--- NEW [2323]
            db 7                    ; #0053: month * 32 + day, and its number that day (VER reads them: <--- NEW [2324]
            ds #5C - #54                        ; CybSys.VersionDate / VersionNum; src/bas/Version.cls, the builder's) <--- CHANGED [2325]
            db 0, "           "                 ; #005C: the default FCB [2326]
            ds #80 - #68		; Hyp.cls 2327
            db 0                                ; #0080: no command tail [2328]
fn_hyp_info_hi_p0e:		; Hyp.cls 2329
; the stubs: assembled here, run at STUB in the bank (DISP: their labels are the bank's
; addresses). The BDOS: what needs nothing of the hypervisor is answered here, with no
; switch - the console out (2, 9: collected at OBUF; the hypervisor gets them, IX = how many, at
; the next far call or interrupt, or when 128 wait), the keys (1, 6, 10, 11: from KEY, where
; the hypervisor leaves the slot's next key), the IOBYTE (7, 8), the disc's parameters (27, 31)
; and the calls with nothing to do (3, 4, 5, 28, 29, 30, 37 - 30 with #C0 on at DE is CyborgOS's
; UniDOS call), CP/M 3's 49 for the console's size (MODE); the rest is a far call. Then the
; BIOS (its jump table: (#0001) - 3) and the start-up (the default FCBs)
fn_hyp_info_sb_img:		; Hyp.cls 2338
            DISP 61184		; Hyp.cls 2339
fn_hyp_info_sb_start:		; Hyp.cls 2340
            di                                  ; BDOS: C = function, DE = argument [2341]
            ld a, c		; Hyp.cls 2342
            cp 2		; Hyp.cls 2343
            jp z, fn_hyp_info_sb_put		; Hyp.cls 2344
            cp 6		; Hyp.cls 2345
            jr z, fn_hyp_info_sb_f6		; Hyp.cls 2346
            cp 11		; Hyp.cls 2347
            jr z, fn_hyp_info_sb_stat		; Hyp.cls 2348
            cp 1		; Hyp.cls 2349
            jr z, fn_hyp_info_sb_f1		; Hyp.cls 2350
            cp 9		; Hyp.cls 2351
            jp z, fn_hyp_info_sb_str		; Hyp.cls 2352
            cp 10		; Hyp.cls 2353
            jp z, fn_hyp_info_sb_line		; Hyp.cls 2354
            cp 3		; Hyp.cls 2355
            jr z, fn_hyp_info_sb_rdr		; Hyp.cls 2356
            cp 7		; Hyp.cls 2357
            jr z, fn_hyp_info_sb_iob		; Hyp.cls 2358
            cp 8		; Hyp.cls 2359
            jr z, fn_hyp_info_sb_siob		; Hyp.cls 2360
            cp 27		; Hyp.cls 2361
            jr z, fn_hyp_info_sb_alv		; Hyp.cls 2362
            cp 31		; Hyp.cls 2363
            jr z, fn_hyp_info_sb_dpb		; Hyp.cls 2364
            cp 4		; Hyp.cls 2365
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 2366
            cp 5		; Hyp.cls 2367
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 2368
            cp 28		; Hyp.cls 2369
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 2370
            cp 29		; Hyp.cls 2371
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 2372
            cp 30		; Hyp.cls 2373
            jr z, fn_hyp_info_sb_f30		; Hyp.cls 2374
            cp 37		; Hyp.cls 2375
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 2376
            cp 49		; Hyp.cls 2377
            jp z, fn_hyp_info_sb_scb		; Hyp.cls 2378
            jp fn_hyp_info_sb_call		; Hyp.cls 2379
fn_hyp_info_sb_f30:                                         ; 30: nothing - unless #C0 on at DE: CyborgOS's [2380]
            ld a, (de)                          ; UniDOS call (CD, DIR: the hypervisor's) [2381]
            cp #C0		; Hyp.cls 2382
            jp nc, fn_hyp_info_sb_call		; Hyp.cls 2383
fn_hyp_info_sb_zero:		; Hyp.cls 2384
            xor a                               ; 4, 5 (the printer: not yet), 28, 29, 30, 37 [2385]
fn_hyp_info_sb_ret:		; Hyp.cls 2386
            ld l, a		; Hyp.cls 2387
            ld h, 0		; Hyp.cls 2388
            ei		; Hyp.cls 2389
            ret		; Hyp.cls 2390
fn_hyp_info_sb_rdr:		; Hyp.cls 2391
            ld a, #1A                           ; 3: the reader - the end of a file [2392]
            jr fn_hyp_info_sb_ret		; Hyp.cls 2393
fn_hyp_info_sb_iob:		; Hyp.cls 2394
            ld a, (#0003)                       ; 7: the IOBYTE [2395]
            jr fn_hyp_info_sb_ret		; Hyp.cls 2396
fn_hyp_info_sb_siob:		; Hyp.cls 2397
            ld a, e                             ; 8 [2398]
            ld (#0003), a		; Hyp.cls 2399
            jr fn_hyp_info_sb_zero		; Hyp.cls 2400
fn_hyp_info_sb_alv:		; Hyp.cls 2401
            ld hl, fn_hyp_info_sb_alvec                     ; 27: the allocation vector (a CPC data disc's) [2402]
            ei		; Hyp.cls 2403
            ret		; Hyp.cls 2404
fn_hyp_info_sb_dpb:		; Hyp.cls 2405
            ld hl, fn_hyp_info_sb_dpbv                      ; 31: the disc parameter block [2406]
            ei		; Hyp.cls 2407
            ret		; Hyp.cls 2408
fn_hyp_info_sb_f6:		; Hyp.cls 2409
            ld a, e		; Hyp.cls 2410
            cp #FF		; Hyp.cls 2411
            jr z, fn_hyp_info_sb_get		; Hyp.cls 2412
            cp #FE		; Hyp.cls 2413
            jr c, fn_hyp_info_sb_put		; Hyp.cls 2414
fn_hyp_info_sb_stat:		; Hyp.cls 2415
            ld a, (63105)                       ; 6 / #FE, 11: is a key waiting (#FF / 0) [2416]
            or a		; Hyp.cls 2417
            jr z, fn_hyp_info_sb_ret		; Hyp.cls 2418
            ld a, #FF		; Hyp.cls 2419
            jr fn_hyp_info_sb_ret		; Hyp.cls 2420
fn_hyp_info_sb_get:		; Hyp.cls 2421
            ld hl, 63105                        ; 6 / #FF: the key or 0 (no wait) [2422]
            ld a, (hl)		; Hyp.cls 2423
            ld (hl), 0		; Hyp.cls 2424
            jr fn_hyp_info_sb_ret		; Hyp.cls 2425
fn_hyp_info_sb_f1:		; Hyp.cls 2426
            call fn_hyp_info_sb_key                         ; 1: a key (waited for), echoed [2427]
            push af		; Hyp.cls 2428
            ld e, a		; Hyp.cls 2429
            call fn_hyp_info_sb_putc		; Hyp.cls 2430
            pop af		; Hyp.cls 2431
            jr fn_hyp_info_sb_ret		; Hyp.cls 2432
fn_hyp_info_sb_put:		; Hyp.cls 2433
            call fn_hyp_info_sb_putc                        ; 2: E out [2434]
            ei		; Hyp.cls 2435
            ret		; Hyp.cls 2436
fn_hyp_info_sb_str:		; Hyp.cls 2437
            ld h, d                             ; 9: the string at DE, to "$" [2438]
            ld l, e		; Hyp.cls 2439
fn_hyp_info_sb_st_lp:		; Hyp.cls 2440
            ld a, (hl)		; Hyp.cls 2441
            cp '$'		; Hyp.cls 2442
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 2443
            push hl		; Hyp.cls 2444
            ld e, a		; Hyp.cls 2445
            call fn_hyp_info_sb_putc		; Hyp.cls 2446
            pop hl		; Hyp.cls 2447
            inc hl		; Hyp.cls 2448
            jr fn_hyp_info_sb_st_lp		; Hyp.cls 2449
; sb_putc - E collected at OBUF (the hypervisor shown them when 128 wait). Interrupts off
fn_hyp_info_sb_putc:		; Hyp.cls 2451
            ld hl, 62976 + 128                 ; the count [2452]
            ld a, (hl)		; Hyp.cls 2453
            inc (hl)		; Hyp.cls 2454
            ld l, a		; Hyp.cls 2455
            ld h, 62976 / 256		; Hyp.cls 2456
            ld (hl), e		; Hyp.cls 2457
            cp 127		; Hyp.cls 2458
            ret c		; Hyp.cls 2459
            push bc		; Hyp.cls 2460
            push de		; Hyp.cls 2461
            ld c, #80                           ; full: function #80, only the characters [2462]
            call fn_hyp_info_sb_call		; Hyp.cls 2463
            di		; Hyp.cls 2464
            pop de		; Hyp.cls 2465
            pop bc		; Hyp.cls 2466
            ret		; Hyp.cls 2467
; sb_key - A = the next key, waited for: none at KEY - a far call (#81) that has the hypervisor
; run the others until a key comes (or the clock moves on), then look again
fn_hyp_info_sb_key:		; Hyp.cls 2470
            ld hl, 63105		; Hyp.cls 2471
            ld a, (hl)		; Hyp.cls 2472
            or a		; Hyp.cls 2473
            jr z, fn_hyp_info_sb_k_wait		; Hyp.cls 2474
            ld (hl), 0		; Hyp.cls 2475
            ret		; Hyp.cls 2476
fn_hyp_info_sb_k_wait:		; Hyp.cls 2477
            push bc		; Hyp.cls 2478
            push de		; Hyp.cls 2479
            ld c, #81		; Hyp.cls 2480
            call fn_hyp_info_sb_call		; Hyp.cls 2481
            di		; Hyp.cls 2482
            pop de		; Hyp.cls 2483
            pop bc		; Hyp.cls 2484
            jr fn_hyp_info_sb_key		; Hyp.cls 2485
; 10: a line typed into the buffer at DE (its size, then how many came, then them): BS / DEL
; rub out, Control + U / X the whole line, Control + C at its start ends the program, CR / LF
; end it (CR echoed)
fn_hyp_info_sb_line:		; Hyp.cls 2489
            ld (fn_hyp_info_sb_lbuf), de		; Hyp.cls 2490
            xor a		; Hyp.cls 2491
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 2492
fn_hyp_info_sb_l_lp:		; Hyp.cls 2493
            call fn_hyp_info_sb_key		; Hyp.cls 2494
            cp 13		; Hyp.cls 2495
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 2496
            cp 10		; Hyp.cls 2497
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 2498
            cp 8		; Hyp.cls 2499
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 2500
            cp 127		; Hyp.cls 2501
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 2502
            cp 21		; Hyp.cls 2503
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 2504
            cp 24		; Hyp.cls 2505
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 2506
            cp 3		; Hyp.cls 2507
            jr nz, fn_hyp_info_sb_l_ch		; Hyp.cls 2508
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2509
            or a		; Hyp.cls 2510
            jr nz, fn_hyp_info_sb_l_lp		; Hyp.cls 2511
            ld c, 0                             ; Control + C: the program ends [2512]
            jp fn_hyp_info_sb_call		; Hyp.cls 2513
fn_hyp_info_sb_l_ch:		; Hyp.cls 2514
            cp 32		; Hyp.cls 2515
            jr c, fn_hyp_info_sb_l_lp		; Hyp.cls 2516
            ld b, a		; Hyp.cls 2517
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 2518
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2519
            cp (hl)		; Hyp.cls 2520
            jr nc, fn_hyp_info_sb_l_lp                      ; full [2521]
            inc a		; Hyp.cls 2522
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 2523
            ld e, a		; Hyp.cls 2524
            ld d, 0		; Hyp.cls 2525
            inc hl		; Hyp.cls 2526
            add hl, de		; Hyp.cls 2527
            ld (hl), b		; Hyp.cls 2528
            ld e, b		; Hyp.cls 2529
            call fn_hyp_info_sb_putc		; Hyp.cls 2530
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 2531
fn_hyp_info_sb_l_kill:		; Hyp.cls 2532
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2533
            or a		; Hyp.cls 2534
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 2535
            call fn_hyp_info_sb_l_rub		; Hyp.cls 2536
            jr fn_hyp_info_sb_l_kill		; Hyp.cls 2537
fn_hyp_info_sb_l_bs:		; Hyp.cls 2538
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2539
            or a		; Hyp.cls 2540
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 2541
            call fn_hyp_info_sb_l_rub		; Hyp.cls 2542
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 2543
fn_hyp_info_sb_l_rub:		; Hyp.cls 2544
            dec a		; Hyp.cls 2545
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 2546
            ld e, 8		; Hyp.cls 2547
            call fn_hyp_info_sb_putc		; Hyp.cls 2548
            ld e, ' '		; Hyp.cls 2549
            call fn_hyp_info_sb_putc		; Hyp.cls 2550
            ld e, 8		; Hyp.cls 2551
            jp fn_hyp_info_sb_putc		; Hyp.cls 2552
fn_hyp_info_sb_l_end:		; Hyp.cls 2553
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 2554
            inc hl		; Hyp.cls 2555
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 2556
            ld (hl), a		; Hyp.cls 2557
            ld e, 13		; Hyp.cls 2558
            call fn_hyp_info_sb_putc		; Hyp.cls 2559
            jp fn_hyp_info_sb_zero		; Hyp.cls 2560
fn_hyp_info_sb_lbuf:    dw 0		; Hyp.cls 2561
fn_hyp_info_sb_lcnt:    db 0		; Hyp.cls 2562
fn_hyp_info_sb_call:		; Hyp.cls 2563
            push ix                             ; a far call: IX, IY and the alternate [2564]
            push iy                             ; registers kept over it (ex af, af') [2565]
            db #08		; Hyp.cls 2566
            exx		; Hyp.cls 2567
            push af		; Hyp.cls 2568
            push bc		; Hyp.cls 2569
            push de		; Hyp.cls 2570
            push hl		; Hyp.cls 2571
            exx		; Hyp.cls 2572
            db #08		; Hyp.cls 2573
            ld a, (62976 + 128)		; Hyp.cls 2574
            ld ixl, a		; Hyp.cls 2575
            ld ixh, 0		; Hyp.cls 2576
            ld a, c		; Hyp.cls 2577
            ld hl, fn_hyp_info_sb_far		; Hyp.cls 2578
            push hl		; Hyp.cls 2579
            ld (#FFFE), sp		; Hyp.cls 2580
            jp #0008                            ; its route: the kernel or main RAM (carry: a call) [2581]
fn_hyp_info_sb_far:		; Hyp.cls 2582
            db #08                              ; the answer in A and HL; the program's [2583]
            exx                                 ; other registers back [2584]
            pop hl		; Hyp.cls 2585
            pop de		; Hyp.cls 2586
            pop bc		; Hyp.cls 2587
            pop af		; Hyp.cls 2588
            exx		; Hyp.cls 2589
            db #08		; Hyp.cls 2590
            pop iy		; Hyp.cls 2591
            pop ix		; Hyp.cls 2592
            ei		; Hyp.cls 2593
            ret		; Hyp.cls 2594
fn_hyp_info_sb_int:		; Hyp.cls 2595
            push af                             ; an interrupt: everything kept [2596]
            push bc		; Hyp.cls 2597
            push de		; Hyp.cls 2598
            push hl		; Hyp.cls 2599
            db #08                              ; ex af, af' [2600]
            exx		; Hyp.cls 2601
            push af		; Hyp.cls 2602
            push bc		; Hyp.cls 2603
            push de		; Hyp.cls 2604
            push hl		; Hyp.cls 2605
            push ix		; Hyp.cls 2606
            push iy		; Hyp.cls 2607
            ld a, (62976 + 128)		; Hyp.cls 2608
            ld ixl, a		; Hyp.cls 2609
            ld ixh, 0		; Hyp.cls 2610
            ld hl, fn_hyp_info_sb_rest		; Hyp.cls 2611
            push hl		; Hyp.cls 2612
            ld (#FFFE), sp		; Hyp.cls 2613
            ld hl, (#003D)                      ; (this slot) [2614]
            ld bc, (#003B)                      ; to the kernel: it runs the slots, counts the [2615]
            or a                                ; slices (no carry: an interrupt) [2616]
            jp #0044		; Hyp.cls 2617
fn_hyp_info_sb_rest:		; Hyp.cls 2618
            pop iy		; Hyp.cls 2619
            pop ix		; Hyp.cls 2620
            pop hl		; Hyp.cls 2621
            pop de		; Hyp.cls 2622
            pop bc		; Hyp.cls 2623
            pop af		; Hyp.cls 2624
            exx		; Hyp.cls 2625
            db #08                              ; ex af, af' [2626]
            pop hl		; Hyp.cls 2627
            pop de		; Hyp.cls 2628
            pop bc		; Hyp.cls 2629
            pop af		; Hyp.cls 2630
            ei		; Hyp.cls 2631
            ret		; Hyp.cls 2632
fn_hyp_info_sb_land:		; Hyp.cls 2633
            ld sp, (#FFFE)                      ; this bank's SP [2634]
            push af		; Hyp.cls 2635
            ld a, e                             ; E = 1: the hypervisor has the characters [2636]
            or a		; Hyp.cls 2637
            jr z, fn_hyp_info_sb_lkeep		; Hyp.cls 2638
            xor a		; Hyp.cls 2639
            ld (62976 + 128), a		; Hyp.cls 2640
fn_hyp_info_sb_lkeep:		; Hyp.cls 2641
            pop af		; Hyp.cls 2642
            ret		; Hyp.cls 2643
fn_hyp_info_sb_scb:		; Hyp.cls 2644
            ld h, d                             ; 49 (CP/M 3's system control block): the [2645]
            ld l, e                             ; console's width - 1 (#1A), its page length [2646]
            inc hl                              ; (#1C) - MODE's; other bytes 0, sets kept [2647]
            ld a, (hl)                          ; nowhere [2648]
            or a		; Hyp.cls 2649
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 2650
            ld a, (de)		; Hyp.cls 2651
            cp #1C		; Hyp.cls 2652
            ld hl, 63112		; Hyp.cls 2653
            jr z, fn_hyp_info_sb_scb_a		; Hyp.cls 2654
            cp #1A		; Hyp.cls 2655
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 2656
            ld a, (63111)		; Hyp.cls 2657
            dec a		; Hyp.cls 2658
            jp fn_hyp_info_sb_ret		; Hyp.cls 2659
fn_hyp_info_sb_scb_a:		; Hyp.cls 2660
            ld a, (hl)		; Hyp.cls 2661
            jp fn_hyp_info_sb_ret		; Hyp.cls 2662
; the BIOS: CP/M 2.2's 17 entries. The console ones as the BDOS's; the printer and punch take
; nothing yet; the disc ones (sectors) can't be had here: SELDSK gives 0 (no such drive),
; READ / WRITE 1 (an error)
fn_hyp_info_sb_bios:		; Hyp.cls 2666
            jp fn_hyp_info_sb_bboot                         ; BOOT [2667]
fn_hyp_info_sb_bwb:		; Hyp.cls 2668
            jp fn_hyp_info_sb_bboot                         ; WBOOT: (#0001) [2669]
            jp fn_hyp_info_sb_bconst                        ; CONST [2670]
            jp fn_hyp_info_sb_bconin                        ; CONIN [2671]
            jp fn_hyp_info_sb_bconout                       ; CONOUT [2672]
            jp fn_hyp_info_sb_bnone                         ; LIST [2673]
            jp fn_hyp_info_sb_bnone                         ; PUNCH [2674]
            jp fn_hyp_info_sb_brdr                          ; READER [2675]
            jp fn_hyp_info_sb_bnone                         ; HOME [2676]
            jp fn_hyp_info_sb_bseld                         ; SELDSK [2677]
            jp fn_hyp_info_sb_bnone                         ; SETTRK [2678]
            jp fn_hyp_info_sb_bnone                         ; SETSEC [2679]
            jp fn_hyp_info_sb_bdma                          ; SETDMA [2680]
            jp fn_hyp_info_sb_bfail                         ; READ [2681]
            jp fn_hyp_info_sb_bfail                         ; WRITE [2682]
            jp fn_hyp_info_sb_blstst                        ; LISTST [2683]
            jp fn_hyp_info_sb_bsectr                        ; SECTRAN [2684]
fn_hyp_info_sb_bboot:		; Hyp.cls 2685
            ld c, 0                             ; the task ends [2686]
            jp fn_hyp_info_sb_start		; Hyp.cls 2687
fn_hyp_info_sb_bconst:		; Hyp.cls 2688
            di		; Hyp.cls 2689
            ld a, (63105)		; Hyp.cls 2690
            or a		; Hyp.cls 2691
            jr z, fn_hyp_info_sb_bc_n		; Hyp.cls 2692
            ld a, #FF		; Hyp.cls 2693
fn_hyp_info_sb_bc_n:		; Hyp.cls 2694
            ei		; Hyp.cls 2695
            ret		; Hyp.cls 2696
fn_hyp_info_sb_bconin:		; Hyp.cls 2697
            di		; Hyp.cls 2698
            call fn_hyp_info_sb_key		; Hyp.cls 2699
            ei		; Hyp.cls 2700
            ret		; Hyp.cls 2701
fn_hyp_info_sb_bconout:		; Hyp.cls 2702
            di		; Hyp.cls 2703
            ld e, c		; Hyp.cls 2704
            call fn_hyp_info_sb_putc		; Hyp.cls 2705
            ei		; Hyp.cls 2706
fn_hyp_info_sb_bnone:		; Hyp.cls 2707
            ret		; Hyp.cls 2708
fn_hyp_info_sb_brdr:		; Hyp.cls 2709
            ld a, #1A		; Hyp.cls 2710
            ret		; Hyp.cls 2711
fn_hyp_info_sb_bseld:		; Hyp.cls 2712
            ld hl, 0		; Hyp.cls 2713
            ret		; Hyp.cls 2714
fn_hyp_info_sb_bdma:		; Hyp.cls 2715
            ld d, b		; Hyp.cls 2716
            ld e, c		; Hyp.cls 2717
            ld c, 26		; Hyp.cls 2718
            jp fn_hyp_info_sb_start		; Hyp.cls 2719
fn_hyp_info_sb_bfail:		; Hyp.cls 2720
            ld a, 1		; Hyp.cls 2721
            ret		; Hyp.cls 2722
fn_hyp_info_sb_blstst:		; Hyp.cls 2723
            ld a, #FF		; Hyp.cls 2724
            ret		; Hyp.cls 2725
fn_hyp_info_sb_bsectr:		; Hyp.cls 2726
            ld h, b		; Hyp.cls 2727
            ld l, c		; Hyp.cls 2728
            ret		; Hyp.cls 2729
; a CPC data format disc's parameters (31) and allocation vector (27): 180 1K blocks, 64
; directory entries in the first two
fn_hyp_info_sb_dpbv:		; Hyp.cls 2732
            dw 36                               ; SPT: 128 byte records a track [2733]
            db 3, 7, 0                          ; BSH, BLM, EXM [2734]
            dw 179, 63                          ; DSM, DRM [2735]
            db #C0, 0                           ; AL0, AL1 [2736]
            dw 16, 0                            ; CKS, OFF [2737]
fn_hyp_info_sb_alvec:		; Hyp.cls 2738
            db #C0		; Hyp.cls 2739
            ds 22		; Hyp.cls 2740
; the start-up: the default FCBs (#005C, #006C) from the command tail (#0080), as the CCP
; makes them - "B:NAME.EXT", * as ?s - then the program at #0100
fn_hyp_info_sb_init:		; Hyp.cls 2743
            ld hl, #005C		; Hyp.cls 2744
            call fn_hyp_info_sb_iclr		; Hyp.cls 2745
            ld hl, #006C		; Hyp.cls 2746
            call fn_hyp_info_sb_iclr		; Hyp.cls 2747
            ld hl, #0081		; Hyp.cls 2748
            ld a, (#0080)		; Hyp.cls 2749
            ld b, a		; Hyp.cls 2750
            ld de, #005C		; Hyp.cls 2751
            call fn_hyp_info_sb_parse		; Hyp.cls 2752
            ld de, #006C		; Hyp.cls 2753
            call fn_hyp_info_sb_parse		; Hyp.cls 2754
            jp #0100		; Hyp.cls 2755
fn_hyp_info_sb_iclr:		; Hyp.cls 2756
            ld (hl), 0		; Hyp.cls 2757
            inc hl		; Hyp.cls 2758
            ld c, 11		; Hyp.cls 2759
fn_hyp_info_sb_ic_sp:		; Hyp.cls 2760
            ld (hl), ' '		; Hyp.cls 2761
            inc hl		; Hyp.cls 2762
            dec c		; Hyp.cls 2763
            jr nz, fn_hyp_info_sb_ic_sp		; Hyp.cls 2764
            ld c, 4		; Hyp.cls 2765
fn_hyp_info_sb_ic_z:		; Hyp.cls 2766
            ld (hl), 0		; Hyp.cls 2767
            inc hl		; Hyp.cls 2768
            dec c		; Hyp.cls 2769
            jr nz, fn_hyp_info_sb_ic_z		; Hyp.cls 2770
            ret		; Hyp.cls 2771
; sb_parse - HL = the tail, B = characters left; DE = an FCB: the next word into it
fn_hyp_info_sb_parse:		; Hyp.cls 2773
            ld a, b		; Hyp.cls 2774
            or a		; Hyp.cls 2775
            ret z		; Hyp.cls 2776
            ld a, (hl)		; Hyp.cls 2777
            cp ' '		; Hyp.cls 2778
            jr nz, fn_hyp_info_sb_p_word		; Hyp.cls 2779
            inc hl		; Hyp.cls 2780
            dec b		; Hyp.cls 2781
            jr fn_hyp_info_sb_parse		; Hyp.cls 2782
fn_hyp_info_sb_p_word:		; Hyp.cls 2783
            ld (fn_hyp_info_sb_pfcb), de		; Hyp.cls 2784
            ld a, b		; Hyp.cls 2785
            cp 2		; Hyp.cls 2786
            jr c, fn_hyp_info_sb_p_name		; Hyp.cls 2787
            inc hl		; Hyp.cls 2788
            ld a, (hl)		; Hyp.cls 2789
            dec hl		; Hyp.cls 2790
            cp ':'		; Hyp.cls 2791
            jr nz, fn_hyp_info_sb_p_name		; Hyp.cls 2792
            ld a, (hl)		; Hyp.cls 2793
            sub '@'		; Hyp.cls 2794
            ld (de), a                          ; its drive [2795]
            inc hl		; Hyp.cls 2796
            inc hl		; Hyp.cls 2797
            dec b		; Hyp.cls 2798
            dec b		; Hyp.cls 2799
fn_hyp_info_sb_p_name:		; Hyp.cls 2800
            inc de		; Hyp.cls 2801
            ld c, 8		; Hyp.cls 2802
            call fn_hyp_info_sb_pfield		; Hyp.cls 2803
            ld a, b		; Hyp.cls 2804
            or a		; Hyp.cls 2805
            ret z		; Hyp.cls 2806
            ld a, (hl)		; Hyp.cls 2807
            cp '.'		; Hyp.cls 2808
            jr nz, fn_hyp_info_sb_p_skip		; Hyp.cls 2809
            inc hl		; Hyp.cls 2810
            dec b		; Hyp.cls 2811
            ld de, (fn_hyp_info_sb_pfcb)		; Hyp.cls 2812
            ld a, e		; Hyp.cls 2813
            add a, 9		; Hyp.cls 2814
            ld e, a		; Hyp.cls 2815
            ld c, 3		; Hyp.cls 2816
            call fn_hyp_info_sb_pfield		; Hyp.cls 2817
fn_hyp_info_sb_p_skip:		; Hyp.cls 2818
            ld a, b                             ; the rest of the word [2819]
            or a		; Hyp.cls 2820
            ret z		; Hyp.cls 2821
            ld a, (hl)		; Hyp.cls 2822
            cp ' '		; Hyp.cls 2823
            ret z		; Hyp.cls 2824
            inc hl		; Hyp.cls 2825
            dec b		; Hyp.cls 2826
            jr fn_hyp_info_sb_p_skip		; Hyp.cls 2827
; sb_pfield - up to C characters into the field at DE, to a "." or a space; * fills it with ?
fn_hyp_info_sb_pfield:		; Hyp.cls 2829
            ld a, b		; Hyp.cls 2830
            or a		; Hyp.cls 2831
            ret z		; Hyp.cls 2832
            ld a, (hl)		; Hyp.cls 2833
            cp ' '		; Hyp.cls 2834
            ret z		; Hyp.cls 2835
            cp '.'		; Hyp.cls 2836
            ret z		; Hyp.cls 2837
            cp '*'		; Hyp.cls 2838
            jr z, fn_hyp_info_sb_pf_star		; Hyp.cls 2839
            inc c		; Hyp.cls 2840
            dec c		; Hyp.cls 2841
            jr z, fn_hyp_info_sb_pf_on                      ; (the field full: the extra left out) [2842]
            ld (de), a		; Hyp.cls 2843
            inc de		; Hyp.cls 2844
            dec c		; Hyp.cls 2845
fn_hyp_info_sb_pf_on:		; Hyp.cls 2846
            inc hl		; Hyp.cls 2847
            dec b		; Hyp.cls 2848
            jr fn_hyp_info_sb_pfield		; Hyp.cls 2849
fn_hyp_info_sb_pf_star:		; Hyp.cls 2850
            inc c		; Hyp.cls 2851
            dec c		; Hyp.cls 2852
            jr z, fn_hyp_info_sb_pf_on		; Hyp.cls 2853
            ld a, '?'		; Hyp.cls 2854
            ld (de), a		; Hyp.cls 2855
            inc de		; Hyp.cls 2856
            dec c		; Hyp.cls 2857
            jr fn_hyp_info_sb_pf_star		; Hyp.cls 2858
fn_hyp_info_sb_pfcb:    dw 0		; Hyp.cls 2859
fn_hyp_info_sb_end:		; Hyp.cls 2860
            ENT		; Hyp.cls 2861
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= 62208 - 61184, "the bank stubs must fit below FONT"		; Hyp.cls 2862
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= #340, "the stubs must leave a program's first stack (#F240-#F2FF) free"		; Hyp.cls 2863
; ---- the page code: in the hypervisor's page (window data), called with it in the window
asm_1_2910_n_fp_start:		; Hyp.cls 3252
            ASSERT asm_1_2910_n_fp_start >= #5300, "FileCall's page code: after the font"		; Hyp.cls 3253
asm_1_2910_n_fp_go:		; Hyp.cls 3254
            ld (asm_1_2910_n_fp_sp), sp		; Hyp.cls 3255
            ld a, (var_hyp_filecall_f)		; Hyp.cls 3256
            cp 15		; Hyp.cls 3257
            jp z, asm_1_2910_n_fl_open		; Hyp.cls 3258
            cp 16		; Hyp.cls 3259
            jp z, asm_1_2910_n_fl_close		; Hyp.cls 3260
            cp 19		; Hyp.cls 3261
            jp z, asm_1_2910_n_fl_del		; Hyp.cls 3262
            cp 23		; Hyp.cls 3263
            jp z, asm_1_2910_n_fl_ren		; Hyp.cls 3264
            cp 20		; Hyp.cls 3265
            jp z, asm_1_2910_n_fl_rdseq		; Hyp.cls 3266
            cp 33		; Hyp.cls 3267
            jp z, asm_1_2910_n_fl_rdran		; Hyp.cls 3268
            cp 21		; Hyp.cls 3269
            jp z, asm_1_2910_n_fl_write		; Hyp.cls 3270
            cp 34		; Hyp.cls 3271
            jp z, asm_1_2910_n_fl_write		; Hyp.cls 3272
            cp 22		; Hyp.cls 3273
            jp z, asm_1_2910_n_fl_make		; Hyp.cls 3274
            cp 17		; Hyp.cls 3275
            jp z, asm_1_2910_n_fl_srch1		; Hyp.cls 3276
            cp 18		; Hyp.cls 3277
            jp z, asm_1_2910_n_fl_srch		; Hyp.cls 3278
            cp 35		; Hyp.cls 3279
            jp z, asm_1_2910_n_fl_size		; Hyp.cls 3280
            cp 36		; Hyp.cls 3281
            jp z, asm_1_2910_n_fl_setran		; Hyp.cls 3282
            cp 100		; Hyp.cls 3283
            jp z, asm_1_2910_n_fl_hopen		; Hyp.cls 3284
            cp 101		; Hyp.cls 3285
            jp z, asm_1_2910_n_fl_hread		; Hyp.cls 3286
            cp 102		; Hyp.cls 3287
            jp z, asm_1_2910_n_fl_hclose		; Hyp.cls 3288
            cp 103		; Hyp.cls 3289
            jp z, asm_1_2910_n_fl_hload		; Hyp.cls 3290
            cp 30		; Hyp.cls 3291
            jp z, asm_1_2910_n_fl_unicall		; Hyp.cls 3292
            jp asm_1_2910_n_fp_done		; Hyp.cls 3293
; ---- the hypervisor's own reading (RUN, DIR, CD): 100 open the file named at fcb (dma
; characters, main RAM); 101 read dma bytes (128 at most) to buf: how many; 102 close; 103 the
; rest of it into the slot (setting) from address dma, fcb bytes at most: how many. Not while
; a slot reads a file (255)
asm_1_2910_n_fl_hopen:		; Hyp.cls 3298
            ld a, (var_hyp_fin)		; Hyp.cls 3299
            or a		; Hyp.cls 3300
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3301
            ld de, asm_1_2910_n_fl_name_s + 1		; Hyp.cls 3302
            ld hl, (var_hyp_filecall_fcb)          ; a name with no drive: the hypervisor's drive's path first [3303]
            ld bc, (var_hyp_filecall_dma)          ; when it has one (UniDOS: CD IDE: ...) [3304]
            ld a, ':'		; Hyp.cls 3305
            cpir		; Hyp.cls 3306
            jr z, asm_1_2910_n_fl_ho_nm		; Hyp.cls 3307
            ld a, (var_hyp_hdr)		; Hyp.cls 3308
            call asm_1_2910_n_fl_pfxm		; Hyp.cls 3309
asm_1_2910_n_fl_ho_nm:		; Hyp.cls 3310
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3311
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 3312
            ldir		; Hyp.cls 3313
            call asm_1_2910_n_fl_nlen		; Hyp.cls 3314
            call asm_1_2910_n_fl_inopen		; Hyp.cls 3315
            jr c, asm_1_2910_n_fl_ho_ok		; Hyp.cls 3316
            ld hl, asm_1_2910_n_fl_name_s        ; NAME.CYB not there: with UniDOS NAME.COM instead (RUN - a [3317]
            ld e, (hl)              ; .COM with no entry: UniDOS reads a file with no header to [3318]
            ld d, 0                 ; its real end) [3319]
            add hl, de		; Hyp.cls 3320
            ld a, (hl)		; Hyp.cls 3321
            cp 'B'		; Hyp.cls 3322
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3323
            ld (hl), 'M'		; Hyp.cls 3324
            dec hl		; Hyp.cls 3325
            ld a, (hl)		; Hyp.cls 3326
            cp 'Y'		; Hyp.cls 3327
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3328
            ld (hl), 'O'		; Hyp.cls 3329
            call asm_1_2910_n_fl_uni		; Hyp.cls 3330
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3331
            call asm_1_2910_n_fl_inopen		; Hyp.cls 3332
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3333
            ld hl, (var_hyp_filecall_fcb)          ; (the caller's name too: NAME.COM) [3334]
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 3335
            add hl, bc		; Hyp.cls 3336
            dec hl		; Hyp.cls 3337
            ld (hl), 'M'		; Hyp.cls 3338
            dec hl		; Hyp.cls 3339
            ld (hl), 'O'		; Hyp.cls 3340
asm_1_2910_n_fl_ho_ok:		; Hyp.cls 3341
            ld a, 99                ; (99: the hypervisor's) [3342]
            ld (var_hyp_fin), a		; Hyp.cls 3343
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3344
asm_1_2910_n_fl_hread:		; Hyp.cls 3345
            ld a, (var_hyp_filecall_dma)		; Hyp.cls 3346
            ld (asm_1_2910_n_fl_n), a		; Hyp.cls 3347
            call asm_1_2910_n_fl_rdrec		; Hyp.cls 3348
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 3349
            jp asm_1_2910_n_fp_done		; Hyp.cls 3350
asm_1_2910_n_fl_hclose:		; Hyp.cls 3351
            ld a, (var_hyp_fin)		; Hyp.cls 3352
            cp 99		; Hyp.cls 3353
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3354
            call asm_1_2910_n_fl_inclose		; Hyp.cls 3355
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3356
asm_1_2910_n_fl_hload:		; Hyp.cls 3357
            ld hl, 0		; Hyp.cls 3358
            ld (asm_1_2910_n_fl_cnt), hl		; Hyp.cls 3359
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 3360
            ld (asm_1_2910_n_fl_at), hl		; Hyp.cls 3361
asm_1_2910_n_fl_hl_lp:		; Hyp.cls 3362
            ld hl, (var_hyp_filecall_fcb)          ; what is left to load (fcb bytes at most) [3363]
            ld de, (asm_1_2910_n_fl_cnt)		; Hyp.cls 3364
            or a		; Hyp.cls 3365
            sbc hl, de		; Hyp.cls 3366
            jr z, asm_1_2910_n_fl_hl_end		; Hyp.cls 3367
            ld a, h		; Hyp.cls 3368
            or a		; Hyp.cls 3369
            ld a, 128		; Hyp.cls 3370
            jr nz, asm_1_2910_n_fl_hl_n		; Hyp.cls 3371
            ld a, l		; Hyp.cls 3372
            cp 128		; Hyp.cls 3373
            jr c, asm_1_2910_n_fl_hl_n		; Hyp.cls 3374
            ld a, 128		; Hyp.cls 3375
asm_1_2910_n_fl_hl_n:		; Hyp.cls 3376
            ld (asm_1_2910_n_fl_n), a		; Hyp.cls 3377
            ld (asm_1_2910_n_fl_want), a		; Hyp.cls 3378
            call asm_1_2910_n_fl_rdrec           ; a record's worth into buf [3379]
            jr z, asm_1_2910_n_fl_hl_end		; Hyp.cls 3380
            ld b, a		; Hyp.cls 3381
            ld (asm_1_2910_n_fl_want + 1), a		; Hyp.cls 3382
            ld hl, (asm_1_2910_n_fl_cnt)		; Hyp.cls 3383
            ld e, a		; Hyp.cls 3384
            ld d, 0		; Hyp.cls 3385
            add hl, de		; Hyp.cls 3386
            ld (asm_1_2910_n_fl_cnt), hl		; Hyp.cls 3387
            ld hl, (asm_1_2910_n_fl_at)		; Hyp.cls 3388
            ld c, b		; Hyp.cls 3389
            ld b, 0		; Hyp.cls 3390
            call asm_1_2910_n_fl_fits		; Hyp.cls 3391
            jr c, asm_1_2910_n_fl_hl_slow		; Hyp.cls 3392
            push bc		; Hyp.cls 3393
            ld de, (var_hyp_filecall_buf)          ; in one page: one ldir [3394]
            call asm_1_2910_n_fl_toslot		; Hyp.cls 3395
            pop bc		; Hyp.cls 3396
            ld hl, (asm_1_2910_n_fl_at)		; Hyp.cls 3397
            add hl, bc		; Hyp.cls 3398
            jr asm_1_2910_n_fl_hl_put		; Hyp.cls 3399
asm_1_2910_n_fl_hl_slow:		; Hyp.cls 3400
            ld b, c		; Hyp.cls 3401
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3402
asm_1_2910_n_fl_hl_cp:		; Hyp.cls 3403
            ld a, (de)              ; into the slot [3404]
            call asm_1_2910_n_fl_poke		; Hyp.cls 3405
            inc hl		; Hyp.cls 3406
            inc de		; Hyp.cls 3407
            djnz asm_1_2910_n_fl_hl_cp		; Hyp.cls 3408
asm_1_2910_n_fl_hl_put:		; Hyp.cls 3409
            ld (asm_1_2910_n_fl_at), hl		; Hyp.cls 3410
            ld a, (asm_1_2910_n_fl_want)		; Hyp.cls 3411
            ld b, a		; Hyp.cls 3412
            ld a, (asm_1_2910_n_fl_want + 1)		; Hyp.cls 3413
            cp b		; Hyp.cls 3414
            jr z, asm_1_2910_n_fl_hl_lp          ; a whole one: on [3415]
asm_1_2910_n_fl_hl_end:		; Hyp.cls 3416
            ld hl, (asm_1_2910_n_fl_cnt)		; Hyp.cls 3417
            ld (asm_1_2910_n_fl_res16), hl		; Hyp.cls 3418
            ld a, 1		; Hyp.cls 3419
            ld (asm_1_2910_n_fl_r16), a		; Hyp.cls 3420
            jp asm_1_2910_n_fp_done		; Hyp.cls 3421
; ---- 15: open (to read)
asm_1_2910_n_fl_open:		; Hyp.cls 3423
            ld a, (var_hyp_fin)		; Hyp.cls 3424
            or a		; Hyp.cls 3425
            jr z, asm_1_2910_n_fl_op_new		; Hyp.cls 3426
            ld b, a		; Hyp.cls 3427
            ld a, (asm_1_2910_n_fl_slot)		; Hyp.cls 3428
            cp b		; Hyp.cls 3429
            jp nz, asm_1_2910_n_fp_done          ; another slot's being read [3430]
            call asm_1_2910_n_fl_inclose         ; this slot's: CP/M needs no close after reading - this open [3431]
asm_1_2910_n_fl_op_new:                          ; replaces it (Exists opens and leaves it) [3432]
            call asm_1_2910_n_fl_name		; Hyp.cls 3433
            call asm_1_2910_n_fl_inopen		; Hyp.cls 3434
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3435
            ld hl, asm_1_2910_n_fl_name_s        ; kept, to open it again (33 going back) [3436]
            ld de, asm_1_2910_n_fl_inname		; Hyp.cls 3437
            ld bc, asm_1_2910_n_FL_NL		; Hyp.cls 3438
            ldir		; Hyp.cls 3439
            ld a, (asm_1_2910_n_fl_slot)		; Hyp.cls 3440
            ld (var_hyp_fin), a		; Hyp.cls 3441
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3442
            ld (asm_1_2910_n_fl_infcb), hl		; Hyp.cls 3443
            ld a, 1		; Hyp.cls 3444
            ld (asm_1_2910_n_fl_infcb + 2), a		; Hyp.cls 3445
            ld hl, 0		; Hyp.cls 3446
            ld (asm_1_2910_n_fl_inrec), hl		; Hyp.cls 3447
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3448
; ---- 22: make (a new file, to write)
asm_1_2910_n_fl_make:		; Hyp.cls 3450
            ld a, (var_hyp_fout)		; Hyp.cls 3451
            or a		; Hyp.cls 3452
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3453
            call asm_1_2910_n_fl_name		; Hyp.cls 3454
            call asm_1_2910_n_fl_plain		; Hyp.cls 3455
            ld hl, asm_1_2910_n_fl_name_s + 1		; Hyp.cls 3456
            ld a, (asm_1_2910_n_fl_name_s)		; Hyp.cls 3457
            ld b, a		; Hyp.cls 3458
            ld de, arr_hyp_fob            ; (its 2K buffer: main RAM) [3459]
            call #BC8C              ; CAS OUT OPEN [3460]
            di		; Hyp.cls 3461
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3462
            ld a, (asm_1_2910_n_fl_slot)		; Hyp.cls 3463
            ld (var_hyp_fout), a		; Hyp.cls 3464
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3465
            ld (asm_1_2910_n_fl_outfcb), hl		; Hyp.cls 3466
            ld a, 1		; Hyp.cls 3467
            ld (asm_1_2910_n_fl_outfcb + 2), a		; Hyp.cls 3468
            ld hl, 0		; Hyp.cls 3469
            ld (asm_1_2910_n_fl_outrec), hl		; Hyp.cls 3470
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3471
; ---- 16: close
asm_1_2910_n_fl_close:		; Hyp.cls 3473
            call asm_1_2910_n_fl_isin		; Hyp.cls 3474
            jr nz, asm_1_2910_n_fl_cl_out		; Hyp.cls 3475
            call asm_1_2910_n_fl_inclose		; Hyp.cls 3476
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3477
asm_1_2910_n_fl_cl_out:		; Hyp.cls 3478
            call asm_1_2910_n_fl_isout		; Hyp.cls 3479
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3480
            xor a		; Hyp.cls 3481
            ld (var_hyp_fout), a		; Hyp.cls 3482
            call asm_1_2910_n_fl_plain		; Hyp.cls 3483
            call #BC8F              ; CAS OUT CLOSE [3484]
            di		; Hyp.cls 3485
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3486
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3487
; ---- 19: delete (|ERA, "name")
asm_1_2910_n_fl_del:		; Hyp.cls 3489
            call asm_1_2910_n_fl_name		; Hyp.cls 3490
            call asm_1_2910_n_fl_plain		; Hyp.cls 3491
            ld hl, asm_1_2910_n_fl_name_s + 1		; Hyp.cls 3492
            ld (asm_1_2910_n_fl_desc + 1), hl		; Hyp.cls 3493
            ld a, (asm_1_2910_n_fl_name_s)		; Hyp.cls 3494
            ld (asm_1_2910_n_fl_desc), a		; Hyp.cls 3495
            ld hl, asm_1_2910_n_fl_yes           ; (UniDOS asks before it deletes a folder - all it holds too -, [3496]
            ld a, (hl)              ; a read-only or a hidden file: KM WAIT CHAR, its text unseen, [3497]
            ld (hl), 0              ; the VDU off. KM CHAR RETURN: the answer waiting for it - N, [3498]
            or a                    ; so a CP/M program's delete never takes a folder; Y only after [3499]
            ld a, 'N'               ; BDOS 30 op 8, RMDIR's, for its empty folder) [3500]
            jr z, asm_1_2910_n_fl_del_n		; Hyp.cls 3501
            ld a, 'Y'		; Hyp.cls 3502
asm_1_2910_n_fl_del_n:		; Hyp.cls 3503
            call #BB0C		; Hyp.cls 3504
            ld hl, asm_1_2910_n_fl_era           ; KL FIND COMMAND; KM READ CHAR after [3505]
            call #BCD4              ; takes the answer back when nothing asked [3506]
            di		; Hyp.cls 3507
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3508
            ld ix, asm_1_2910_n_fl_par		; Hyp.cls 3509
            ld a, 1                 ; one parameter: the string [3510]
            call #001B              ; KL FAR PCALL [3511]
            call #BB09              ; KM READ CHAR (interrupts: off again in fl_done) [3512]
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3513
; ---- 23: rename (the disc ROM's |REN, "new", "old"): the old name at FCB 0-11, the new
; at 16-27 (its drive 0: the old one's)
asm_1_2910_n_fl_ren:		; Hyp.cls 3516
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3517
            call asm_1_2910_n_fl_peek		; Hyp.cls 3518
            ld (asm_1_2910_n_fl_dfl), a		; Hyp.cls 3519
            ld de, 16		; Hyp.cls 3520
            add hl, de		; Hyp.cls 3521
            call asm_1_2910_n_fl_namehl          ; the new name [3522]
            xor a		; Hyp.cls 3523
            ld (asm_1_2910_n_fl_dfl), a		; Hyp.cls 3524
            ld hl, asm_1_2910_n_fl_name_s		; Hyp.cls 3525
            ld de, asm_1_2910_n_fl_new_s		; Hyp.cls 3526
            ld bc, asm_1_2910_n_FL_NL		; Hyp.cls 3527
            ldir		; Hyp.cls 3528
            call asm_1_2910_n_fl_name            ; the old one [3529]
            call asm_1_2910_n_fl_plain		; Hyp.cls 3530
            ld hl, asm_1_2910_n_fl_name_s + 1		; Hyp.cls 3531
            ld (asm_1_2910_n_fl_desc + 1), hl		; Hyp.cls 3532
            ld a, (asm_1_2910_n_fl_name_s)		; Hyp.cls 3533
            ld (asm_1_2910_n_fl_desc), a		; Hyp.cls 3534
            ld hl, asm_1_2910_n_fl_new_s + 1		; Hyp.cls 3535
            ld (asm_1_2910_n_fl_desc2 + 1), hl		; Hyp.cls 3536
            ld a, (asm_1_2910_n_fl_new_s)		; Hyp.cls 3537
            ld (asm_1_2910_n_fl_desc2), a		; Hyp.cls 3538
            ld hl, asm_1_2910_n_fl_rencmd		; Hyp.cls 3539
            call #BCD4              ; KL FIND COMMAND [3540]
            di		; Hyp.cls 3541
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3542
            ld ix, asm_1_2910_n_fl_par2          ; IX+0: the last parameter (the old name), IX+2: the new [3543]
            ld a, 2		; Hyp.cls 3544
            call #001B              ; KL FAR PCALL [3545]
            jp asm_1_2910_n_fl_ok              ; (interrupts: off again in fl_done) [3546]
; ---- 33: read record r0-r1: on to it (from the start again if it is behind)
asm_1_2910_n_fl_rdran:		; Hyp.cls 3548
            call asm_1_2910_n_fl_isin		; Hyp.cls 3549
            jp nz, asm_1_2910_n_fl_rdout		; Hyp.cls 3550
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3551
            ld de, 33		; Hyp.cls 3552
            add hl, de		; Hyp.cls 3553
            call asm_1_2910_n_fl_peek		; Hyp.cls 3554
            ld e, a		; Hyp.cls 3555
            inc hl		; Hyp.cls 3556
            call asm_1_2910_n_fl_peek		; Hyp.cls 3557
            ld d, a		; Hyp.cls 3558
            ld (asm_1_2910_n_fl_want), de		; Hyp.cls 3559
            ld hl, (asm_1_2910_n_fl_inrec)		; Hyp.cls 3560
            or a		; Hyp.cls 3561
            sbc hl, de		; Hyp.cls 3562
            jr c, asm_1_2910_n_fl_rr_on		; Hyp.cls 3563
            jr z, asm_1_2910_n_fl_rr_on		; Hyp.cls 3564
            call asm_1_2910_n_fl_inclose         ; behind: open it again [3565]
            ld hl, asm_1_2910_n_fl_inname		; Hyp.cls 3566
            ld de, asm_1_2910_n_fl_name_s		; Hyp.cls 3567
            ld bc, asm_1_2910_n_FL_NL		; Hyp.cls 3568
            ldir		; Hyp.cls 3569
            call asm_1_2910_n_fl_inopen		; Hyp.cls 3570
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3571
            ld a, (asm_1_2910_n_fl_slot)		; Hyp.cls 3572
            ld (var_hyp_fin), a		; Hyp.cls 3573
            ld hl, 0		; Hyp.cls 3574
            ld (asm_1_2910_n_fl_inrec), hl		; Hyp.cls 3575
asm_1_2910_n_fl_rr_on:		; Hyp.cls 3576
            ld hl, (asm_1_2910_n_fl_inrec)		; Hyp.cls 3577
            ld de, (asm_1_2910_n_fl_want)		; Hyp.cls 3578
            or a		; Hyp.cls 3579
            sbc hl, de		; Hyp.cls 3580
            jr nc, asm_1_2910_n_fl_rdseq		; Hyp.cls 3581
            call asm_1_2910_n_fl_rdrec		; Hyp.cls 3582
            jp z, asm_1_2910_n_fl_eof		; Hyp.cls 3583
            ld hl, (asm_1_2910_n_fl_inrec)		; Hyp.cls 3584
            inc hl		; Hyp.cls 3585
            ld (asm_1_2910_n_fl_inrec), hl		; Hyp.cls 3586
            jr asm_1_2910_n_fl_rr_on		; Hyp.cls 3587
; ---- 20: read the next record
asm_1_2910_n_fl_rdseq:		; Hyp.cls 3589
            call asm_1_2910_n_fl_isin		; Hyp.cls 3590
            jr nz, asm_1_2910_n_fl_rdout		; Hyp.cls 3591
            call asm_1_2910_n_fl_rdrec		; Hyp.cls 3592
            jr z, asm_1_2910_n_fl_eof		; Hyp.cls 3593
            ex de, hl		; Hyp.cls 3594
            ld hl, (asm_1_2910_n_fl_inrec)		; Hyp.cls 3595
            inc hl		; Hyp.cls 3596
            ld (asm_1_2910_n_fl_inrec), hl		; Hyp.cls 3597
            ex de, hl		; Hyp.cls 3598
            ld b, a                 ; the record padded with #1A [3599]
            ld a, 128		; Hyp.cls 3600
            sub b		; Hyp.cls 3601
            jr z, asm_1_2910_n_fl_rd_put		; Hyp.cls 3602
            ld b, a		; Hyp.cls 3603
            ld a, #1A		; Hyp.cls 3604
asm_1_2910_n_fl_rd_pad:		; Hyp.cls 3605
            ld (hl), a		; Hyp.cls 3606
            inc hl		; Hyp.cls 3607
            djnz asm_1_2910_n_fl_rd_pad		; Hyp.cls 3608
asm_1_2910_n_fl_rd_put:		; Hyp.cls 3609
            ld hl, (var_hyp_filecall_dma)          ; into the slot's DMA: in one page, one ldir [3610]
            ld bc, 128		; Hyp.cls 3611
            call asm_1_2910_n_fl_fits		; Hyp.cls 3612
            jr c, asm_1_2910_n_fl_rd_slow		; Hyp.cls 3613
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3614
            call asm_1_2910_n_fl_toslot		; Hyp.cls 3615
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3616
asm_1_2910_n_fl_rd_slow:                         ; (across two pages: a byte at a time) [3617]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3618
            ld de, (var_hyp_filecall_dma)		; Hyp.cls 3619
            ld b, 128		; Hyp.cls 3620
asm_1_2910_n_fl_rd_cp:		; Hyp.cls 3621
            ld a, (hl)		; Hyp.cls 3622
            ex de, hl		; Hyp.cls 3623
            call asm_1_2910_n_fl_poke		; Hyp.cls 3624
            ex de, hl		; Hyp.cls 3625
            inc hl		; Hyp.cls 3626
            inc de		; Hyp.cls 3627
            djnz asm_1_2910_n_fl_rd_cp		; Hyp.cls 3628
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3629
asm_1_2910_n_fl_rdout:		; Hyp.cls 3630
            call asm_1_2910_n_fl_isout           ; a file being written: nothing to read back [3631]
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3632
asm_1_2910_n_fl_eof:		; Hyp.cls 3633
            ld a, 1		; Hyp.cls 3634
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 3635
            jp asm_1_2910_n_fp_done		; Hyp.cls 3636
; ---- 21 / 34: write the next record
asm_1_2910_n_fl_write:		; Hyp.cls 3638
            call asm_1_2910_n_fl_isout		; Hyp.cls 3639
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3640
            ld hl, (var_hyp_filecall_dma)          ; the slot's DMA into buf [3641]
            ld bc, 128		; Hyp.cls 3642
            call asm_1_2910_n_fl_fits		; Hyp.cls 3643
            jr c, asm_1_2910_n_fl_wr_slow		; Hyp.cls 3644
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3645
            call asm_1_2910_n_fl_fromslot		; Hyp.cls 3646
            jr asm_1_2910_n_fl_wr_got		; Hyp.cls 3647
asm_1_2910_n_fl_wr_slow:		; Hyp.cls 3648
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3649
            ld b, 128		; Hyp.cls 3650
asm_1_2910_n_fl_wr_cp:		; Hyp.cls 3651
            call asm_1_2910_n_fl_peek		; Hyp.cls 3652
            ld (de), a		; Hyp.cls 3653
            inc hl		; Hyp.cls 3654
            inc de		; Hyp.cls 3655
            djnz asm_1_2910_n_fl_wr_cp		; Hyp.cls 3656
asm_1_2910_n_fl_wr_got:		; Hyp.cls 3657
            call asm_1_2910_n_fl_plain		; Hyp.cls 3658
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3659
            ld b, 128		; Hyp.cls 3660
asm_1_2910_n_fl_wr_lp:		; Hyp.cls 3661
            ld a, (hl)		; Hyp.cls 3662
            push bc		; Hyp.cls 3663
            push hl		; Hyp.cls 3664
            call #BC95              ; CAS OUT CHAR [3665]
            di		; Hyp.cls 3666
            pop hl		; Hyp.cls 3667
            pop bc		; Hyp.cls 3668
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3669
            inc hl		; Hyp.cls 3670
            djnz asm_1_2910_n_fl_wr_lp		; Hyp.cls 3671
            ld hl, (asm_1_2910_n_fl_outrec)		; Hyp.cls 3672
            inc hl		; Hyp.cls 3673
            ld (asm_1_2910_n_fl_outrec), hl		; Hyp.cls 3674
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3675
; ---- 35: the file's size in records (r0-r2): counted, reading it through. The file this slot
; is reading is opened again after, at its record; another slot's being read: 255
asm_1_2910_n_fl_size:		; Hyp.cls 3678
            ld a, (var_hyp_fin)		; Hyp.cls 3679
            or a		; Hyp.cls 3680
            jr z, asm_1_2910_n_fl_sz_free		; Hyp.cls 3681
            ld b, a		; Hyp.cls 3682
            ld a, (asm_1_2910_n_fl_slot)		; Hyp.cls 3683
            cp b		; Hyp.cls 3684
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 3685
            call asm_1_2910_n_fl_inclose		; Hyp.cls 3686
            ld a, 1		; Hyp.cls 3687
asm_1_2910_n_fl_sz_free:		; Hyp.cls 3688
            ld (asm_1_2910_n_fl_had), a		; Hyp.cls 3689
            call asm_1_2910_n_fl_name		; Hyp.cls 3690
            call asm_1_2910_n_fl_inopen		; Hyp.cls 3691
            jr nc, asm_1_2910_n_fl_sz_back		; Hyp.cls 3692
            ld hl, 0		; Hyp.cls 3693
            ld (asm_1_2910_n_fl_cnt), hl		; Hyp.cls 3694
asm_1_2910_n_fl_sz_lp:		; Hyp.cls 3695
            call asm_1_2910_n_fl_rdrec		; Hyp.cls 3696
            jr z, asm_1_2910_n_fl_sz_end		; Hyp.cls 3697
            ld hl, (asm_1_2910_n_fl_cnt)		; Hyp.cls 3698
            inc hl		; Hyp.cls 3699
            ld (asm_1_2910_n_fl_cnt), hl		; Hyp.cls 3700
            cp 128		; Hyp.cls 3701
            jr z, asm_1_2910_n_fl_sz_lp		; Hyp.cls 3702
asm_1_2910_n_fl_sz_end:		; Hyp.cls 3703
            call asm_1_2910_n_fl_inclose		; Hyp.cls 3704
            ld hl, (asm_1_2910_n_fl_cnt)		; Hyp.cls 3705
            call asm_1_2910_n_fl_ranput		; Hyp.cls 3706
            xor a		; Hyp.cls 3707
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 3708
asm_1_2910_n_fl_sz_back:		; Hyp.cls 3709
            ld a, (asm_1_2910_n_fl_had)		; Hyp.cls 3710
            or a		; Hyp.cls 3711
            jp z, asm_1_2910_n_fp_done		; Hyp.cls 3712
            ld hl, asm_1_2910_n_fl_inname        ; the slot's read file again, on to its record [3713]
            ld de, asm_1_2910_n_fl_name_s		; Hyp.cls 3714
            ld bc, asm_1_2910_n_FL_NL		; Hyp.cls 3715
            ldir		; Hyp.cls 3716
            call asm_1_2910_n_fl_inopen		; Hyp.cls 3717
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 3718
            ld a, (asm_1_2910_n_fl_slot)		; Hyp.cls 3719
            ld (var_hyp_fin), a		; Hyp.cls 3720
            ld hl, (asm_1_2910_n_fl_inrec)		; Hyp.cls 3721
asm_1_2910_n_fl_sz_skip:		; Hyp.cls 3722
            ld a, h		; Hyp.cls 3723
            or l		; Hyp.cls 3724
            jp z, asm_1_2910_n_fp_done		; Hyp.cls 3725
            push hl		; Hyp.cls 3726
            call asm_1_2910_n_fl_rdrec		; Hyp.cls 3727
            pop hl		; Hyp.cls 3728
            dec hl		; Hyp.cls 3729
            jr asm_1_2910_n_fl_sz_skip		; Hyp.cls 3730
; ---- 36: set the random record (r0-r2) from where the file is: the next record read or
; written; a file not open here: from the FCB's extent and record (ex * 128 + cr)
asm_1_2910_n_fl_setran:		; Hyp.cls 3733
            call asm_1_2910_n_fl_isin		; Hyp.cls 3734
            ld hl, (asm_1_2910_n_fl_inrec)		; Hyp.cls 3735
            jr z, asm_1_2910_n_fl_sr_put		; Hyp.cls 3736
            call asm_1_2910_n_fl_isout		; Hyp.cls 3737
            ld hl, (asm_1_2910_n_fl_outrec)		; Hyp.cls 3738
            jr z, asm_1_2910_n_fl_sr_put		; Hyp.cls 3739
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3740
            ld de, 32		; Hyp.cls 3741
            add hl, de		; Hyp.cls 3742
            call asm_1_2910_n_fl_peek            ; cr [3743]
            ld e, a		; Hyp.cls 3744
            ld bc, -20		; Hyp.cls 3745
            add hl, bc		; Hyp.cls 3746
            call asm_1_2910_n_fl_peek            ; ex [3747]
            ld h, a		; Hyp.cls 3748
            srl h		; Hyp.cls 3749
            ld a, e		; Hyp.cls 3750
            jr nc, asm_1_2910_n_fl_sr_lo		; Hyp.cls 3751
            or #80		; Hyp.cls 3752
asm_1_2910_n_fl_sr_lo:		; Hyp.cls 3753
            ld l, a		; Hyp.cls 3754
asm_1_2910_n_fl_sr_put:		; Hyp.cls 3755
            call asm_1_2910_n_fl_ranput		; Hyp.cls 3756
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3757
; ---- 17 / 18: search the folder (UniDOS: the FCB's drive's, else the slot's) for BDOS 17's
; name ("?" any character; kept at SRCH in the bank, SRCH + 12 the entries passed - 18 goes on
; from there): the next one, as a CP/M directory entry at the DMA (its record count from its
; length, 128 at most). 17 examines the folder (Ctrl J) into the hypervisor's page (FL_CACHE-#7BFF:
; 112 entries at most), then 17 and 18 look there. No UniDOS (or an AMSDOS floppy): none (255)
asm_1_2910_n_fl_srch1:		; Hyp.cls 3763
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3764
            ld de, 63216		; Hyp.cls 3765
            ld b, 12		; Hyp.cls 3766
asm_1_2910_n_fl_s1_lp:		; Hyp.cls 3767
            call asm_1_2910_n_fl_peek		; Hyp.cls 3768
            ex de, hl		; Hyp.cls 3769
            call asm_1_2910_n_fl_poke		; Hyp.cls 3770
            ex de, hl		; Hyp.cls 3771
            inc hl		; Hyp.cls 3772
            inc de		; Hyp.cls 3773
            djnz asm_1_2910_n_fl_s1_lp		; Hyp.cls 3774
            ex de, hl		; Hyp.cls 3775
            xor a		; Hyp.cls 3776
            call asm_1_2910_n_fl_poke            ; none passed [3777]
            xor a		; Hyp.cls 3778
            ld (asm_1_2910_n_fl_cn), a		; Hyp.cls 3779
            ld hl, asm_1_2910_n_FL_CACHE		; Hyp.cls 3780
            ld (asm_1_2910_n_fl_at), hl		; Hyp.cls 3781
            ld de, asm_1_2910_n_fl_name_s + 1    ; "B:" (or B's path) [3782]
            ld hl, 63216		; Hyp.cls 3783
            call asm_1_2910_n_fl_peek		; Hyp.cls 3784
            or a		; Hyp.cls 3785
            jr z, asm_1_2910_n_fl_s_own		; Hyp.cls 3786
            add a, 64		; Hyp.cls 3787
            jr asm_1_2910_n_fl_s_drv		; Hyp.cls 3788
asm_1_2910_n_fl_s_own:		; Hyp.cls 3789
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 3790
            or a		; Hyp.cls 3791
            jr z, asm_1_2910_n_fl_s_nod		; Hyp.cls 3792
asm_1_2910_n_fl_s_drv:		; Hyp.cls 3793
            call asm_1_2910_n_fl_pfx		; Hyp.cls 3794
asm_1_2910_n_fl_s_nod:		; Hyp.cls 3795
; UniDOS: the directory itself (Ctrl J examine), its files into the cache - no file opened (so
; not held up by another slot's reading)
            push de		; Hyp.cls 3798
            call asm_1_2910_n_fl_exdir		; Hyp.cls 3799
            pop de		; Hyp.cls 3800
            jp nz, asm_1_2910_n_fp_done          ; (none to list: no UniDOS, an AMSDOS floppy - 255) [3801]
asm_1_2910_n_fl_sx_lp:		; Hyp.cls 3802
            ld hl, (asm_1_2910_n_fl_at)		; Hyp.cls 3803
            inc hl                  ; (the name straight into the entry) [3804]
            ld ix, asm_1_2910_n_FL_DATE		; Hyp.cls 3805
            ld c, 13                ; examine next [3806]
            call asm_1_2910_n_fl_cjc		; Hyp.cls 3807
            jr nc, asm_1_2910_n_fl_sx_end		; Hyp.cls 3808
            jr nz, asm_1_2910_n_fl_sx_end		; Hyp.cls 3809
            bit 4, a		; Hyp.cls 3810
            jr nz, asm_1_2910_n_fl_sx_lp         ; (a folder: not for CP/M) [3811]
            ld hl, (asm_1_2910_n_fl_at)		; Hyp.cls 3812
            ld (hl), 1              ; in use [3813]
            ld a, b		; Hyp.cls 3814
            or c		; Hyp.cls 3815
            jr z, asm_1_2910_n_fl_sx_sz		; Hyp.cls 3816
            ld de, #FFFF            ; (64K or more) [3817]
asm_1_2910_n_fl_sx_sz:		; Hyp.cls 3818
            ld bc, 12		; Hyp.cls 3819
            add hl, bc		; Hyp.cls 3820
            ld (hl), b              ; kind, flags 0 [3821]
            inc hl		; Hyp.cls 3822
            ld (hl), b		; Hyp.cls 3823
            inc hl		; Hyp.cls 3824
            ld (hl), e              ; its length [3825]
            inc hl		; Hyp.cls 3826
            ld (hl), d		; Hyp.cls 3827
            ld hl, (asm_1_2910_n_fl_at)		; Hyp.cls 3828
            ld bc, 64		; Hyp.cls 3829
            add hl, bc		; Hyp.cls 3830
            ld (asm_1_2910_n_fl_at), hl		; Hyp.cls 3831
            ld hl, asm_1_2910_n_fl_cn		; Hyp.cls 3832
            inc (hl)		; Hyp.cls 3833
            ld a, (hl)		; Hyp.cls 3834
            cp asm_1_2910_n_FL_CMAX		; Hyp.cls 3835
            jr c, asm_1_2910_n_fl_sx_lp		; Hyp.cls 3836
asm_1_2910_n_fl_sx_end:		; Hyp.cls 3837
            jp asm_1_2910_n_fl_srch		; Hyp.cls 3838
asm_1_2910_n_fl_srch:		; Hyp.cls 3839
            ld hl, 63216 + 12		; Hyp.cls 3840
            call asm_1_2910_n_fl_peek		; Hyp.cls 3841
            ld (asm_1_2910_n_fl_skip), a		; Hyp.cls 3842
            xor a		; Hyp.cls 3843
            ld (asm_1_2910_n_fl_k), a		; Hyp.cls 3844
asm_1_2910_n_fl_s_lp:		; Hyp.cls 3845
            ld a, (asm_1_2910_n_fl_cn)           ; the next entry, from the cache [3846]
            ld b, a		; Hyp.cls 3847
            ld a, (asm_1_2910_n_fl_k)		; Hyp.cls 3848
            cp b		; Hyp.cls 3849
            jp nc, asm_1_2910_n_fp_done          ; (none: 255) [3850]
            ld l, a		; Hyp.cls 3851
            ld h, 0		; Hyp.cls 3852
            add hl, hl		; Hyp.cls 3853
            add hl, hl		; Hyp.cls 3854
            add hl, hl		; Hyp.cls 3855
            add hl, hl		; Hyp.cls 3856
            add hl, hl		; Hyp.cls 3857
            add hl, hl		; Hyp.cls 3858
            ld de, asm_1_2910_n_FL_CACHE		; Hyp.cls 3859
            add hl, de		; Hyp.cls 3860
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3861
            ld bc, 64		; Hyp.cls 3862
            ldir		; Hyp.cls 3863
            ld hl, asm_1_2910_n_fl_k		; Hyp.cls 3864
            inc (hl)		; Hyp.cls 3865
            ld a, (asm_1_2910_n_fl_skip)		; Hyp.cls 3866
            cp (hl)		; Hyp.cls 3867
            jr nc, asm_1_2910_n_fl_s_lp          ; passed already [3868]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3869
            ld a, (hl)		; Hyp.cls 3870
            dec a		; Hyp.cls 3871
            jr nz, asm_1_2910_n_fl_s_lp          ; not in use (1) [3872]
            inc hl		; Hyp.cls 3873
            ld de, 63216 + 1		; Hyp.cls 3874
            ld b, 11		; Hyp.cls 3875
asm_1_2910_n_fl_s_cmp:		; Hyp.cls 3876
            ex de, hl		; Hyp.cls 3877
            call asm_1_2910_n_fl_peek		; Hyp.cls 3878
            ex de, hl		; Hyp.cls 3879
            and #7F		; Hyp.cls 3880
            cp '?'		; Hyp.cls 3881
            jr z, asm_1_2910_n_fl_s_any		; Hyp.cls 3882
            ld c, a		; Hyp.cls 3883
            ld a, (hl)		; Hyp.cls 3884
            and #7F		; Hyp.cls 3885
            cp c		; Hyp.cls 3886
            jr nz, asm_1_2910_n_fl_s_lp		; Hyp.cls 3887
asm_1_2910_n_fl_s_any:		; Hyp.cls 3888
            inc hl		; Hyp.cls 3889
            inc de		; Hyp.cls 3890
            djnz asm_1_2910_n_fl_s_cmp		; Hyp.cls 3891
            ld hl, (var_hyp_filecall_buf)          ; the entry: user 0, the name, extent 0, the records, no blocks [3892]
            ld (hl), 0		; Hyp.cls 3893
            ld de, 14		; Hyp.cls 3894
            add hl, de		; Hyp.cls 3895
            ld e, (hl)		; Hyp.cls 3896
            inc hl		; Hyp.cls 3897
            ld d, (hl)		; Hyp.cls 3898
            ex de, hl		; Hyp.cls 3899
            ld bc, 127		; Hyp.cls 3900
            add hl, bc		; Hyp.cls 3901
            jr c, asm_1_2910_n_fl_s_big		; Hyp.cls 3902
            ld a, h		; Hyp.cls 3903
            cp #40		; Hyp.cls 3904
            jr nc, asm_1_2910_n_fl_s_big		; Hyp.cls 3905
            sla l		; Hyp.cls 3906
            rla		; Hyp.cls 3907
            jr asm_1_2910_n_fl_s_rc		; Hyp.cls 3908
asm_1_2910_n_fl_s_big:		; Hyp.cls 3909
            ld a, 128		; Hyp.cls 3910
asm_1_2910_n_fl_s_rc:		; Hyp.cls 3911
            ex de, hl		; Hyp.cls 3912
            ld (hl), a		; Hyp.cls 3913
            ld b, 3		; Hyp.cls 3914
asm_1_2910_n_fl_s_z1:		; Hyp.cls 3915
            dec hl		; Hyp.cls 3916
            ld (hl), 0		; Hyp.cls 3917
            djnz asm_1_2910_n_fl_s_z1		; Hyp.cls 3918
            ld de, 4		; Hyp.cls 3919
            add hl, de		; Hyp.cls 3920
            ld b, 16		; Hyp.cls 3921
asm_1_2910_n_fl_s_z2:		; Hyp.cls 3922
            ld (hl), 0		; Hyp.cls 3923
            inc hl		; Hyp.cls 3924
            djnz asm_1_2910_n_fl_s_z2		; Hyp.cls 3925
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 3926
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3927
            ld b, 32		; Hyp.cls 3928
asm_1_2910_n_fl_s_put:		; Hyp.cls 3929
            ld a, (de)		; Hyp.cls 3930
            call asm_1_2910_n_fl_poke		; Hyp.cls 3931
            inc hl		; Hyp.cls 3932
            inc de		; Hyp.cls 3933
            djnz asm_1_2910_n_fl_s_put		; Hyp.cls 3934
            ld hl, 63216 + 12		; Hyp.cls 3935
            ld a, (asm_1_2910_n_fl_k)		; Hyp.cls 3936
            call asm_1_2910_n_fl_poke		; Hyp.cls 3937
            jp asm_1_2910_n_fl_ok		; Hyp.cls 3938
asm_1_2910_n_fl_skip:    db 0		; Hyp.cls 3939
asm_1_2910_n_fl_k:       db 0		; Hyp.cls 3940
asm_1_2910_n_fl_cn:      db 0                    ; the folder's entries in the cache (FL_CACHE) [3941]
asm_1_2910_n_fl_ranput:                          ; the FCB's r0-r2 = HL [3942]
            ex de, hl		; Hyp.cls 3943
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3944
            ld bc, 33		; Hyp.cls 3945
            add hl, bc		; Hyp.cls 3946
            ld a, e		; Hyp.cls 3947
            call asm_1_2910_n_fl_poke		; Hyp.cls 3948
            inc hl		; Hyp.cls 3949
            ld a, d		; Hyp.cls 3950
            call asm_1_2910_n_fl_poke		; Hyp.cls 3951
            inc hl		; Hyp.cls 3952
            xor a		; Hyp.cls 3953
            jp asm_1_2910_n_fl_poke		; Hyp.cls 3954
; ---- the parts
asm_1_2910_n_fl_inopen:                          ; open fl_name_s to read: carry = done [3956]
            call asm_1_2910_n_fl_plain		; Hyp.cls 3957
            ld hl, asm_1_2910_n_fl_name_s + 1		; Hyp.cls 3958
            ld a, (asm_1_2910_n_fl_name_s)		; Hyp.cls 3959
            ld b, a		; Hyp.cls 3960
            ld de, arr_hyp_fib            ; (its 2K buffer: main RAM) [3961]
            call #BC77              ; CAS IN OPEN [3962]
            di		; Hyp.cls 3963
            jp @g_fl_open           ; (its header kept: BDOS 30 #C7, the fast way - main RAM) [3964]
asm_1_2910_n_fl_inclose:		; Hyp.cls 3965
            xor a		; Hyp.cls 3966
            ld (var_hyp_fin), a		; Hyp.cls 3967
            call asm_1_2910_n_fl_plain		; Hyp.cls 3968
            call #BC7A              ; CAS IN CLOSE [3969]
            di		; Hyp.cls 3970
            ret		; Hyp.cls 3971
asm_1_2910_n_fl_rdrec:                           ; read up to fl_n bytes (128) into buf: A = how many (Z [3972]
            call asm_1_2910_n_fl_plain           ; none), HL past them. A #1A is a byte (the soft end of file) [3973]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3974
            ld a, (asm_1_2910_n_fl_n)		; Hyp.cls 3975
            ld b, a		; Hyp.cls 3976
asm_1_2910_n_fl_rr_lp:		; Hyp.cls 3977
            call @g_fl_fast         ; (main RAM: as many as the disc ROM's buffer has, straight out of [3978]
            jr z, asm_1_2910_n_fl_rr_end         ; it, when that is safe - Z: all read; else CAS IN CHAR a byte) [3979]
            push bc		; Hyp.cls 3980
            push hl		; Hyp.cls 3981
            call #BC80              ; CAS IN CHAR [3982]
            di		; Hyp.cls 3983
            pop hl		; Hyp.cls 3984
            pop bc		; Hyp.cls 3985
            jr c, asm_1_2910_n_fl_rr_b		; Hyp.cls 3986
            cp #1A		; Hyp.cls 3987
            jr nz, asm_1_2910_n_fl_rr_end		; Hyp.cls 3988
asm_1_2910_n_fl_rr_b:		; Hyp.cls 3989
            ld (hl), a		; Hyp.cls 3990
            inc hl		; Hyp.cls 3991
            call @g_fl_vfy          ; (after the first: the fast way from now on, or never) [3992]
            djnz asm_1_2910_n_fl_rr_lp		; Hyp.cls 3993
asm_1_2910_n_fl_rr_end:		; Hyp.cls 3994
            ld a, (asm_1_2910_n_fl_n)		; Hyp.cls 3995
            sub b		; Hyp.cls 3996
            ld c, a		; Hyp.cls 3997
            ld a, 128		; Hyp.cls 3998
            ld (asm_1_2910_n_fl_n), a            ; (128 again for the next) [3999]
            ld a, c		; Hyp.cls 4000
            or a		; Hyp.cls 4001
            ret		; Hyp.cls 4002
asm_1_2910_n_fl_fits:                            ; HL = a slot address, BC = bytes: NC = all in its 16K page. [4003]
            push hl                 ; Keeps BC, DE, HL [4004]
            ld a, h		; Hyp.cls 4005
            and #3F		; Hyp.cls 4006
            ld h, a		; Hyp.cls 4007
            add hl, bc		; Hyp.cls 4008
            ld a, h		; Hyp.cls 4009
            cp #40		; Hyp.cls 4010
            jr c, asm_1_2910_n_fl_ft_ok		; Hyp.cls 4011
            jr nz, asm_1_2910_n_fl_ft_no		; Hyp.cls 4012
            ld a, l		; Hyp.cls 4013
            or a		; Hyp.cls 4014
            jr nz, asm_1_2910_n_fl_ft_no		; Hyp.cls 4015
asm_1_2910_n_fl_ft_ok:		; Hyp.cls 4016
            pop hl		; Hyp.cls 4017
            or a		; Hyp.cls 4018
            ret		; Hyp.cls 4019
asm_1_2910_n_fl_ft_no:		; Hyp.cls 4020
            pop hl		; Hyp.cls 4021
            scf		; Hyp.cls 4022
            ret		; Hyp.cls 4023
asm_1_2910_n_fl_plain:                           ; the hypervisor's page in the window (the page code) [4024]
            ld bc, (var_hyp_hps)		; Hyp.cls 4025
            out (c), c		; Hyp.cls 4026
            ret		; Hyp.cls 4027
            ASSERT (arr_hyp_fib >= #8000) && (arr_hyp_fob >= #8000), "the disc buffers must be at #8000 or above (a firmware call has the lower ROM in)"		; Hyp.cls 4028
asm_1_2910_n_fl_name:                            ; fl_name_s = the FCB's file: length, "B:NAME.EXT" [4029]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4030
asm_1_2910_n_fl_namehl:                          ; (HL = an FCB in the slot) [4031]
            ld de, asm_1_2910_n_fl_name_s + 1		; Hyp.cls 4032
            call asm_1_2910_n_fl_peek            ; its drive: 0 = the slot's (or fl_dfl's) [4033]
            or a		; Hyp.cls 4034
            jr nz, asm_1_2910_n_fl_nm_d		; Hyp.cls 4035
            ld a, (asm_1_2910_n_fl_dfl)		; Hyp.cls 4036
            or a		; Hyp.cls 4037
            jr nz, asm_1_2910_n_fl_nm_d		; Hyp.cls 4038
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 4039
            or a		; Hyp.cls 4040
            jr z, asm_1_2910_n_fl_nm_nod		; Hyp.cls 4041
            sub 64		; Hyp.cls 4042
asm_1_2910_n_fl_nm_d:		; Hyp.cls 4043
            add a, 64		; Hyp.cls 4044
            call asm_1_2910_n_fl_pfx             ; "B:", or B's path (UniDOS: "IDE:GAMES/") [4045]
asm_1_2910_n_fl_nm_nod:		; Hyp.cls 4046
            ld b, 11		; Hyp.cls 4047
asm_1_2910_n_fl_nm_lp:		; Hyp.cls 4048
            inc hl		; Hyp.cls 4049
            ld a, b		; Hyp.cls 4050
            cp 3		; Hyp.cls 4051
            jr nz, asm_1_2910_n_fl_nm_c		; Hyp.cls 4052
            ld a, '.'		; Hyp.cls 4053
            ld (de), a		; Hyp.cls 4054
            inc de		; Hyp.cls 4055
asm_1_2910_n_fl_nm_c:		; Hyp.cls 4056
            call asm_1_2910_n_fl_peek		; Hyp.cls 4057
            and #7F		; Hyp.cls 4058
            cp ' ' + 1		; Hyp.cls 4059
            jr c, asm_1_2910_n_fl_nm_sk		; Hyp.cls 4060
            ld (de), a		; Hyp.cls 4061
            inc de		; Hyp.cls 4062
asm_1_2910_n_fl_nm_sk:		; Hyp.cls 4063
            djnz asm_1_2910_n_fl_nm_lp		; Hyp.cls 4064
            ex de, hl		; Hyp.cls 4065
            ld de, asm_1_2910_n_fl_name_s + 1		; Hyp.cls 4066
            or a		; Hyp.cls 4067
            sbc hl, de		; Hyp.cls 4068
            ld a, l		; Hyp.cls 4069
            ld (asm_1_2910_n_fl_name_s), a		; Hyp.cls 4070
            ret		; Hyp.cls 4071
asm_1_2910_n_fl_ok:		; Hyp.cls 4072
            xor a		; Hyp.cls 4073
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 4074
asm_1_2910_n_fp_done:                            ; back to FileCall in main RAM (fp_done) [4075]
            ld sp, (asm_1_2910_n_fp_sp)		; Hyp.cls 4076
            ret		; Hyp.cls 4077
asm_1_2910_n_fl_era:     db "ER", "A" + #80		; Hyp.cls 4078
asm_1_2910_n_fl_rencmd:  db "RE", "N" + #80		; Hyp.cls 4079
asm_1_2910_n_fl_par2:    dw asm_1_2910_n_fl_desc, asm_1_2910_n_fl_desc2		; Hyp.cls 4080
asm_1_2910_n_fl_desc2:   db 0		; Hyp.cls 4081
            dw 0		; Hyp.cls 4082
asm_1_2910_n_fl_dfl:     db 0                    ; fl_name: the drive for an FCB whose own is 0 (rename) [4083]
asm_1_2910_n_fl_par:     dw asm_1_2910_n_fl_desc		; Hyp.cls 4084
asm_1_2910_n_fl_desc:    db 0		; Hyp.cls 4085
            dw 0		; Hyp.cls 4086
asm_1_2910_n_fl_n:       db 128                  ; bytes fl_rdrec reads [4087]
asm_1_2910_n_fl_cnt:     dw 0		; Hyp.cls 4088
asm_1_2910_n_fl_at:      dw 0		; Hyp.cls 4089
asm_1_2910_n_fl_infcb:   dw 0		; Hyp.cls 4090
            db 0                    ; (1: fl_infcb the open's - fl_is) [4091]
asm_1_2910_n_fl_inrec:   dw 0		; Hyp.cls 4092
asm_1_2910_n_fl_want:    dw 0		; Hyp.cls 4093
asm_1_2910_n_fl_outfcb:  dw 0		; Hyp.cls 4094
            db 0		; Hyp.cls 4095
asm_1_2910_n_fl_outrec:  dw 0                    ; the next record written (36) [4096]
asm_1_2910_n_fl_had:     db 0                    ; 35: this slot's read file closed for it [4097]
asm_1_2910_n_fp_sp:      dw 0		; Hyp.cls 4098
; ---- UniDOS: its Ctrl J BIOS command (found once, KL FIND COMMAND) - a drive letter can be a
; path (CD IDE:, CD SD:GAMES ...: any UniDOS device's folder), folders listed (examine). FL_MAP:
; letters A-P, 32 bytes each: the path's length (0 none: the letter itself, "B:"), the path
; ("IDE:GAMES/": a device or logical drive, its folders, the last "/" or ":"). Cleared when
; UniDOS is found, and only set with it: with AMSDOS no letter has a path. Up there with the
; names (48 characters: a path and NAME.EXT), BDOS 132's block, DIR's listing: the FILES.DIR
; cache is #6000-#7BFF (112 entries; the page code ends by #6000: the service page's code is
; there in the file)
asm_1_2910_n_FL_CACHE:   equ #6000               ; the cache's first entry [4107]
asm_1_2910_n_FL_CMAX:    equ 112                 ; the cache's entries [4108]
asm_1_2910_n_FL_NL:      equ 49                  ; a name: its length, then the characters [4109]
asm_1_2910_n_fl_name_s:  equ #7C00               ; length, then "B:NAME.EXT" (or "IDE:GAMES/NAME.EXT") [4110]
asm_1_2910_n_fl_inname:  equ asm_1_2910_n_fl_name_s + asm_1_2910_n_FL_NL   ; the one being read's (33 going back) [4111]
asm_1_2910_n_fl_new_s:   equ asm_1_2910_n_fl_inname + asm_1_2910_n_FL_NL   ; (23: the new name) [4112]
asm_1_2910_n_FL_UB:      equ #7D00               ; BDOS 132's block (72 bytes) [4113]
asm_1_2910_n_FL_EXK:     equ #7D48               ; the folder DIR lists (its path: length, 31 characters) [4114]
asm_1_2910_n_FL_DATE:    equ #7D68               ; a date examine gives (7), then a name (11) [4115]
asm_1_2910_n_FL_TN:      equ #7D70		; Hyp.cls 4116
asm_1_2910_n_FL_MAP:     equ #7E00		; Hyp.cls 4117
            ASSERT asm_1_2910_n_FL_CACHE + asm_1_2910_n_FL_CMAX * 64 <= asm_1_2910_n_fl_name_s, "the search's cache, below the names"		; Hyp.cls 4118
            ASSERT asm_1_2910_n_fl_new_s + asm_1_2910_n_FL_NL <= asm_1_2910_n_FL_UB, "the names, below BDOS 132's block"		; Hyp.cls 4119
            ASSERT (asm_1_2910_n_FL_MAP & 255) = 0, "asm_1_2910_n_FL_MAP: a page's start (asm_1_2910_n_fl_mapa)"		; Hyp.cls 4120
asm_1_2910_n_fl_cjf:     db 0                    ; 0: not looked for yet, 1: UniDOS, 2: none [4121]
asm_1_2910_n_fl_cjn:     db #8A                  ; (its name) [4122]
asm_1_2910_n_fl_exv:     db 0                    ; FL_EXK's listing is the one UniDOS examines now ... [4123]
asm_1_2910_n_fl_exi:     dw 0                    ; ... at this entry next [4124]
asm_1_2910_n_fl_ue:      dw 0		; Hyp.cls 4125
; carry: UniDOS here (the first time: looked for, the paths cleared)
asm_1_2910_n_fl_uni:		; Hyp.cls 4127
            ld a, (asm_1_2910_n_fl_cjf)		; Hyp.cls 4128
            cp 1		; Hyp.cls 4129
            jr z, asm_1_2910_n_fl_un_y		; Hyp.cls 4130
            or a		; Hyp.cls 4131
            ret nz                  ; (2: none - NC) [4132]
            call asm_1_2910_n_fl_fcj             ; C = its ROM, HL = its address (not KL FIND COMMAND: the M4's [4133]
            di                      ; ROM has a Ctrl J too - a restart - and is found first) [4134]
            ld a, 2		; Hyp.cls 4135
            jr nc, asm_1_2910_n_fl_un_s		; Hyp.cls 4136
            ld (asm_1_2910_n_fl_cjfa), hl        ; (in main RAM: fl_cjm calls it from there) [4137]
            ld a, c		; Hyp.cls 4138
            ld (asm_1_2910_n_fl_cjfa + 2), a		; Hyp.cls 4139
            ld hl, asm_1_2910_n_FL_MAP		; Hyp.cls 4140
            ld de, asm_1_2910_n_FL_MAP + 1		; Hyp.cls 4141
            ld bc, 511		; Hyp.cls 4142
            ld (hl), 0		; Hyp.cls 4143
            ldir		; Hyp.cls 4144
            ld a, 1		; Hyp.cls 4145
asm_1_2910_n_fl_un_s:		; Hyp.cls 4146
            ld (asm_1_2910_n_fl_cjf), a		; Hyp.cls 4147
            jr asm_1_2910_n_fl_uni		; Hyp.cls 4148
asm_1_2910_n_fl_un_y:		; Hyp.cls 4149
            scf		; Hyp.cls 4150
            ret		; Hyp.cls 4151
; Ctrl J command C (the other registers its input; its output back)
asm_1_2910_n_fl_cjc:		; Hyp.cls 4153
            jp asm_1_2910_n_fl_cjm               ; (from main RAM: UniDOS leaves C0 in, not this page) [4154]
; A = a drive letter: HL = its FL_MAP entry, A = its path's length (Z: none). Carry: not A-P,
; or no UniDOS (no paths). A, HL only
asm_1_2910_n_fl_mapa:		; Hyp.cls 4157
            sub 'A'		; Hyp.cls 4158
            cp 16		; Hyp.cls 4159
            ccf		; Hyp.cls 4160
            ret c		; Hyp.cls 4161
            ld l, a		; Hyp.cls 4162
            ld a, (asm_1_2910_n_fl_cjf)		; Hyp.cls 4163
            cp 1		; Hyp.cls 4164
            scf		; Hyp.cls 4165
            ret nz		; Hyp.cls 4166
            ld h, 0		; Hyp.cls 4167
            add hl, hl		; Hyp.cls 4168
            add hl, hl		; Hyp.cls 4169
            add hl, hl		; Hyp.cls 4170
            add hl, hl		; Hyp.cls 4171
            add hl, hl		; Hyp.cls 4172
            ld a, h		; Hyp.cls 4173
            add a, asm_1_2910_n_FL_MAP / 256		; Hyp.cls 4174
            ld h, a		; Hyp.cls 4175
            ld a, (hl)		; Hyp.cls 4176
            or a		; Hyp.cls 4177
            ret		; Hyp.cls 4178
; A = a drive letter: "B:" at DE, or its path - DE past it (BC, HL kept). Without UniDOS the
; boot drive's letter is left off (the bare name: the current drive's): the M4's ROM knows no
; drive letters - "A:KERNEL.CYB" isn't found there. With UniDOS "A:" stays: it's A's own folder
; (IDE:CYBORGOS ...) there, and DIR's listings need it
asm_1_2910_n_fl_pfx:		; Hyp.cls 4183
            push af		; Hyp.cls 4184
            call asm_1_2910_n_fl_pfxm		; Hyp.cls 4185
            jr nz, asm_1_2910_n_fl_px_d		; Hyp.cls 4186
            push bc		; Hyp.cls 4187
            push de		; Hyp.cls 4188
            push hl		; Hyp.cls 4189
            call asm_1_2910_n_fl_uni             ; (carry: UniDOS - looked for the first time) [4190]
            pop hl		; Hyp.cls 4191
            pop de		; Hyp.cls 4192
            pop bc		; Hyp.cls 4193
            jr c, asm_1_2910_n_fl_px_u		; Hyp.cls 4194
            pop af		; Hyp.cls 4195
            push hl		; Hyp.cls 4196
            ld hl, var_hyp_svbd		; Hyp.cls 4197
            cp (hl)		; Hyp.cls 4198
            pop hl		; Hyp.cls 4199
            ret z		; Hyp.cls 4200
            jr asm_1_2910_n_fl_px_l		; Hyp.cls 4201
asm_1_2910_n_fl_px_u:		; Hyp.cls 4202
            pop af		; Hyp.cls 4203
asm_1_2910_n_fl_px_l:		; Hyp.cls 4204
            ld (de), a		; Hyp.cls 4205
            inc de		; Hyp.cls 4206
            ld a, ':'		; Hyp.cls 4207
            ld (de), a		; Hyp.cls 4208
            inc de		; Hyp.cls 4209
            ret		; Hyp.cls 4210
asm_1_2910_n_fl_px_d:		; Hyp.cls 4211
            pop af		; Hyp.cls 4212
            ret		; Hyp.cls 4213
; ... its path only, if it has one (NZ; Z: none, nothing put)
asm_1_2910_n_fl_pfxm:		; Hyp.cls 4215
            push hl		; Hyp.cls 4216
            call asm_1_2910_n_fl_mapa		; Hyp.cls 4217
            jr c, asm_1_2910_n_fl_pm_no		; Hyp.cls 4218
            jr z, asm_1_2910_n_fl_pm_no		; Hyp.cls 4219
            push bc		; Hyp.cls 4220
            ld c, a		; Hyp.cls 4221
            ld b, 0		; Hyp.cls 4222
            inc hl		; Hyp.cls 4223
            ldir		; Hyp.cls 4224
            pop bc		; Hyp.cls 4225
            or a		; Hyp.cls 4226
            jr asm_1_2910_n_fl_pm_r		; Hyp.cls 4227
asm_1_2910_n_fl_pm_no:		; Hyp.cls 4228
            xor a		; Hyp.cls 4229
asm_1_2910_n_fl_pm_r:		; Hyp.cls 4230
            pop hl		; Hyp.cls 4231
            ret		; Hyp.cls 4232
asm_1_2910_n_fl_nlen:                            ; fl_name_s's length: its characters end at DE [4233]
            ld hl, -(asm_1_2910_n_fl_name_s + 1)		; Hyp.cls 4234
            add hl, de		; Hyp.cls 4235
            ld a, l		; Hyp.cls 4236
            ld (asm_1_2910_n_fl_name_s), a		; Hyp.cls 4237
            ret		; Hyp.cls 4238
; the folder whose path is at fl_name_s + 1 to DE (fl_exdir2: fl_name_s, its length set)
; examined (Ctrl J 12): Z its listing ready (examine next: Ctrl J 13), NZ no UniDOS, a drive
; it can't examine (AMSDOS's floppies), not a folder
asm_1_2910_n_fl_exdir:		; Hyp.cls 4242
            call asm_1_2910_n_fl_nlen		; Hyp.cls 4243
asm_1_2910_n_fl_exdir2:		; Hyp.cls 4244
            call asm_1_2910_n_fl_uni		; Hyp.cls 4245
            jr nc, asm_1_2910_n_fl_ed_no		; Hyp.cls 4246
            xor a		; Hyp.cls 4247
            ld (asm_1_2910_n_fl_exv), a		; Hyp.cls 4248
            ld hl, asm_1_2910_n_fl_name_s		; Hyp.cls 4249
            ld b, (hl)		; Hyp.cls 4250
            inc hl		; Hyp.cls 4251
            ld ix, asm_1_2910_n_FL_DATE		; Hyp.cls 4252
            ld c, 12		; Hyp.cls 4253
            call asm_1_2910_n_fl_cjc		; Hyp.cls 4254
            ret c		; Hyp.cls 4255
asm_1_2910_n_fl_ed_no:		; Hyp.cls 4256
            ld a, 254               ; (254: no UniDOS, or a drive it can't examine) [4257]
            or a		; Hyp.cls 4258
            ret		; Hyp.cls 4259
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
asm_1_2910_n_fl_unicall:		; Hyp.cls 4283
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4284
            ld de, asm_1_2910_n_FL_UB		; Hyp.cls 4285
            ld b, 72		; Hyp.cls 4286
asm_1_2910_n_fl_uc_in:		; Hyp.cls 4287
            call asm_1_2910_n_fl_peek		; Hyp.cls 4288
            ld (de), a		; Hyp.cls 4289
            inc hl		; Hyp.cls 4290
            inc de		; Hyp.cls 4291
            djnz asm_1_2910_n_fl_uc_in		; Hyp.cls 4292
            ld a, (asm_1_2910_n_FL_UB)		; Hyp.cls 4293
            sub #C0		; Hyp.cls 4294
            cp 9		; Hyp.cls 4295
            jp nc, asm_1_2910_n_fp_done          ; (CP/M's 30) [4296]
            ld (asm_1_2910_n_FL_UB), a		; Hyp.cls 4297
            call asm_1_2910_n_fl_uni		; Hyp.cls 4298
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 4299
            ld a, (asm_1_2910_n_FL_UB)		; Hyp.cls 4300
            or a		; Hyp.cls 4301
            jp z, asm_1_2910_n_fl_ok		; Hyp.cls 4302
            dec a		; Hyp.cls 4303
            jp z, asm_1_2910_n_fl_uc_get		; Hyp.cls 4304
            dec a		; Hyp.cls 4305
            jp z, asm_1_2910_n_fl_uc_set		; Hyp.cls 4306
            dec a		; Hyp.cls 4307
            jp z, asm_1_2910_n_fl_uc_dev		; Hyp.cls 4308
            dec a		; Hyp.cls 4309
            jp z, asm_1_2910_n_fl_uc_inf		; Hyp.cls 4310
            dec a		; Hyp.cls 4311
            jp z, asm_1_2910_n_fl_uc_dir		; Hyp.cls 4312
            dec a		; Hyp.cls 4313
            jr z, asm_1_2910_n_fl_uc_md		; Hyp.cls 4314
            cp 2		; Hyp.cls 4315
            jr z, asm_1_2910_n_fl_uc_yes		; Hyp.cls 4316
            ld a, (var_hyp_fin)           ; 7: the header of the file this slot reads (the disc ROM's, [4317]
            ld hl, asm_1_2910_n_fl_slot          ; from CAS IN OPEN: 69 bytes) to Byte(2) [4318]
            cp (hl)		; Hyp.cls 4319
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 4320
            ld hl, (asm_1_2910_n_fl_hdr)		; Hyp.cls 4321
            ld de, asm_1_2910_n_FL_UB + 2		; Hyp.cls 4322
            ld bc, 69		; Hyp.cls 4323
            ldir		; Hyp.cls 4324
            xor a		; Hyp.cls 4325
            ld b, 71		; Hyp.cls 4326
            jp asm_1_2910_n_fl_uc_back		; Hyp.cls 4327
asm_1_2910_n_fl_hdr:     dw 0		; Hyp.cls 4328
@g_fl_hdr:  EQU asm_1_2910_n_fl_hdr                  ; (for main RAM's g_fl_open) [4329]
asm_1_2910_n_fl_uc_yes:                          ; 8: the next delete (19) may take a folder (RMDIR's) [4330]
            ld a, 1		; Hyp.cls 4331
            ld (asm_1_2910_n_fl_yes), a		; Hyp.cls 4332
            jp asm_1_2910_n_fl_ok		; Hyp.cls 4333
asm_1_2910_n_fl_yes:     db 0		; Hyp.cls 4334
asm_1_2910_n_fl_uc_md:                           ; 6: a folder made (CAS OUT OPEN, the path ending "/") [4335]
            ld a, (var_hyp_fout)		; Hyp.cls 4336
            or a		; Hyp.cls 4337
            jp nz, asm_1_2910_n_fp_done		; Hyp.cls 4338
            ld hl, asm_1_2910_n_FL_UB + 2		; Hyp.cls 4339
            ld a, (hl)		; Hyp.cls 4340
            or a		; Hyp.cls 4341
            jp z, asm_1_2910_n_fp_done		; Hyp.cls 4342
            ld b, a		; Hyp.cls 4343
            inc hl		; Hyp.cls 4344
            ld de, arr_hyp_fob            ; (its 2K buffer: main RAM) [4345]
            call #BC8C              ; CAS OUT OPEN [4346]
            di		; Hyp.cls 4347
            jr nc, asm_1_2910_n_fl_md_nc		; Hyp.cls 4348
            call #BC92              ; (a file: CAS OUT ABANDON - not made) [4349]
            di		; Hyp.cls 4350
            ld a, 1		; Hyp.cls 4351
            jr asm_1_2910_n_fl_md_r		; Hyp.cls 4352
asm_1_2910_n_fl_md_nc:		; Hyp.cls 4353
            and #7F		; Hyp.cls 4354
            cp #17                  ; (DSK_ERR_DIRECTORY_FOUND: made) [4355]
            jp z, asm_1_2910_n_fl_ok		; Hyp.cls 4356
            or a		; Hyp.cls 4357
            jr nz, asm_1_2910_n_fl_md_r		; Hyp.cls 4358
            inc a		; Hyp.cls 4359
asm_1_2910_n_fl_md_r:		; Hyp.cls 4360
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 4361
            jp asm_1_2910_n_fp_done		; Hyp.cls 4362
asm_1_2910_n_fl_uc_back:                         ; A the answer, the block's first B bytes back to the slot [4363]
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 4364
            ld a, (asm_1_2910_n_FL_UB)		; Hyp.cls 4365
            add a, #C0		; Hyp.cls 4366
            ld (asm_1_2910_n_FL_UB), a		; Hyp.cls 4367
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4368
            ld de, asm_1_2910_n_FL_UB		; Hyp.cls 4369
asm_1_2910_n_fl_uc_out:		; Hyp.cls 4370
            ld a, (de)		; Hyp.cls 4371
            call asm_1_2910_n_fl_poke		; Hyp.cls 4372
            inc hl		; Hyp.cls 4373
            inc de		; Hyp.cls 4374
            djnz asm_1_2910_n_fl_uc_out		; Hyp.cls 4375
            jp asm_1_2910_n_fp_done		; Hyp.cls 4376
asm_1_2910_n_fl_uc_get:		; Hyp.cls 4377
            ld a, (asm_1_2910_n_FL_UB + 1)		; Hyp.cls 4378
            call asm_1_2910_n_fl_mapa		; Hyp.cls 4379
            jp c, asm_1_2910_n_fp_done		; Hyp.cls 4380
            ld de, asm_1_2910_n_FL_UB + 2		; Hyp.cls 4381
            ld c, (hl)		; Hyp.cls 4382
            ld b, 0		; Hyp.cls 4383
            inc bc		; Hyp.cls 4384
            ldir		; Hyp.cls 4385
            xor a		; Hyp.cls 4386
            ld b, 34		; Hyp.cls 4387
            jr asm_1_2910_n_fl_uc_back		; Hyp.cls 4388
asm_1_2910_n_fl_uc_dev:		; Hyp.cls 4389
            ld de, asm_1_2910_n_FL_UB + 2		; Hyp.cls 4390
            ld c, 1		; Hyp.cls 4391
            call asm_1_2910_n_fl_cjc		; Hyp.cls 4392
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 4393
            xor a		; Hyp.cls 4394
            ld b, 66		; Hyp.cls 4395
            jr asm_1_2910_n_fl_uc_back		; Hyp.cls 4396
asm_1_2910_n_fl_uc_inf:		; Hyp.cls 4397
            ld hl, asm_1_2910_n_FL_UB + 2		; Hyp.cls 4398
            ld de, asm_1_2910_n_FL_UB + 8		; Hyp.cls 4399
            ld c, 2		; Hyp.cls 4400
            call asm_1_2910_n_fl_cjc		; Hyp.cls 4401
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 4402
            xor a		; Hyp.cls 4403
            ld b, 72		; Hyp.cls 4404
            jr asm_1_2910_n_fl_uc_back		; Hyp.cls 4405
asm_1_2910_n_fl_uc_set:		; Hyp.cls 4406
            ld a, (asm_1_2910_n_FL_UB + 1)		; Hyp.cls 4407
            call asm_1_2910_n_fl_mapa		; Hyp.cls 4408
            jp c, asm_1_2910_n_fp_done		; Hyp.cls 4409
            ld (asm_1_2910_n_fl_ue), hl		; Hyp.cls 4410
            xor a		; Hyp.cls 4411
            ld (asm_1_2910_n_fl_exv), a		; Hyp.cls 4412
            ld a, (asm_1_2910_n_FL_UB + 2)		; Hyp.cls 4413
            or a		; Hyp.cls 4414
            jr z, asm_1_2910_n_fl_us_put         ; none: the letter itself again [4415]
            cp 32		; Hyp.cls 4416
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 4417
            ld b, a		; Hyp.cls 4418
            ld hl, asm_1_2910_n_FL_UB + 3		; Hyp.cls 4419
asm_1_2910_n_fl_us_up:                           ; capitals [4420]
            ld a, (hl)		; Hyp.cls 4421
            cp 'a'		; Hyp.cls 4422
            jr c, asm_1_2910_n_fl_us_c		; Hyp.cls 4423
            cp 'z' + 1		; Hyp.cls 4424
            jr nc, asm_1_2910_n_fl_us_c		; Hyp.cls 4425
            sub 32		; Hyp.cls 4426
            ld (hl), a		; Hyp.cls 4427
asm_1_2910_n_fl_us_c:		; Hyp.cls 4428
            inc hl		; Hyp.cls 4429
            djnz asm_1_2910_n_fl_us_up		; Hyp.cls 4430
            dec hl		; Hyp.cls 4431
            ld a, (hl)		; Hyp.cls 4432
            cp ':'		; Hyp.cls 4433
            jr z, asm_1_2910_n_fl_us_ex		; Hyp.cls 4434
            cp '/'		; Hyp.cls 4435
            jr z, asm_1_2910_n_fl_us_ex		; Hyp.cls 4436
            ld a, (asm_1_2910_n_FL_UB + 2)		; Hyp.cls 4437
            cp 31		; Hyp.cls 4438
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 4439
            inc a		; Hyp.cls 4440
            ld (asm_1_2910_n_FL_UB + 2), a		; Hyp.cls 4441
            inc hl		; Hyp.cls 4442
            ld (hl), '/'		; Hyp.cls 4443
asm_1_2910_n_fl_us_ex:		; Hyp.cls 4444
            ld a, (hl)              ; (its last character, kept: ':' a device's top) [4445]
            push af		; Hyp.cls 4446
            ld hl, asm_1_2910_n_FL_UB + 2        ; a folder? [4447]
            ld de, asm_1_2910_n_fl_name_s		; Hyp.cls 4448
            ld bc, 32		; Hyp.cls 4449
            ldir		; Hyp.cls 4450
            call asm_1_2910_n_fl_exdir2		; Hyp.cls 4451
            pop bc                  ; (B: the last character - the flags kept) [4452]
            jr z, asm_1_2910_n_fl_us_put		; Hyp.cls 4453
            cp 254		; Hyp.cls 4454
            jr z, asm_1_2910_n_fl_us_put         ; (a floppy AMSDOS runs - DFA:, DFB: - can't be examined: taken) [4455]
            cp 18                   ; a device's top with nothing on it (UniDOS's examine: 18, no [4456]
            jr nz, asm_1_2910_n_fl_us_e18        ; entry - an empty SD: or UMS:): taken, as BASIC takes it [4457]
            ld a, b		; Hyp.cls 4458
            cp ':'		; Hyp.cls 4459
            jr z, asm_1_2910_n_fl_us_put		; Hyp.cls 4460
            ld a, 18		; Hyp.cls 4461
asm_1_2910_n_fl_us_e18:		; Hyp.cls 4462
            or a		; Hyp.cls 4463
            jr nz, asm_1_2910_n_fl_us_err		; Hyp.cls 4464
            inc a		; Hyp.cls 4465
asm_1_2910_n_fl_us_err:		; Hyp.cls 4466
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 4467
            jp asm_1_2910_n_fp_done		; Hyp.cls 4468
asm_1_2910_n_fl_us_put:		; Hyp.cls 4469
            ld hl, asm_1_2910_n_FL_UB + 2		; Hyp.cls 4470
            ld de, (asm_1_2910_n_fl_ue)		; Hyp.cls 4471
            ld bc, 32		; Hyp.cls 4472
            ldir		; Hyp.cls 4473
            jp asm_1_2910_n_fl_ok		; Hyp.cls 4474
asm_1_2910_n_fl_uc_dir:		; Hyp.cls 4475
            ld de, asm_1_2910_n_fl_name_s + 1    ; the folder's path [4476]
            ld a, (asm_1_2910_n_FL_UB + 1)		; Hyp.cls 4477
            or a		; Hyp.cls 4478
            jr z, asm_1_2910_n_fl_ud_p		; Hyp.cls 4479
            call asm_1_2910_n_fl_pfx		; Hyp.cls 4480
            jr asm_1_2910_n_fl_ud_k		; Hyp.cls 4481
asm_1_2910_n_fl_ud_p:		; Hyp.cls 4482
            ld hl, asm_1_2910_n_FL_UB + 28		; Hyp.cls 4483
            ld a, (hl)		; Hyp.cls 4484
            cp 32		; Hyp.cls 4485
            jp nc, asm_1_2910_n_fp_done		; Hyp.cls 4486
            ld c, a		; Hyp.cls 4487
            ld b, 0		; Hyp.cls 4488
            inc hl		; Hyp.cls 4489
            ldir		; Hyp.cls 4490
asm_1_2910_n_fl_ud_k:		; Hyp.cls 4491
            call asm_1_2910_n_fl_nlen		; Hyp.cls 4492
            ld hl, asm_1_2910_n_fl_name_s        ; the same folder, still the one examined, at this entry: [4493]
            ld de, asm_1_2910_n_FL_EXK           ; on from there [4494]
            ld a, (asm_1_2910_n_fl_exv)		; Hyp.cls 4495
            or a		; Hyp.cls 4496
            jr z, asm_1_2910_n_fl_ud_new		; Hyp.cls 4497
            ld a, (hl)		; Hyp.cls 4498
            inc a		; Hyp.cls 4499
            ld b, a		; Hyp.cls 4500
asm_1_2910_n_fl_ud_cmp:		; Hyp.cls 4501
            ld a, (de)		; Hyp.cls 4502
            cp (hl)		; Hyp.cls 4503
            jr nz, asm_1_2910_n_fl_ud_new		; Hyp.cls 4504
            inc hl		; Hyp.cls 4505
            inc de		; Hyp.cls 4506
            djnz asm_1_2910_n_fl_ud_cmp		; Hyp.cls 4507
            ld hl, (asm_1_2910_n_fl_exi)		; Hyp.cls 4508
            ld de, (asm_1_2910_n_FL_UB + 2)		; Hyp.cls 4509
            or a		; Hyp.cls 4510
            sbc hl, de		; Hyp.cls 4511
            jr z, asm_1_2910_n_fl_ud_next		; Hyp.cls 4512
asm_1_2910_n_fl_ud_new:		; Hyp.cls 4513
            ld hl, asm_1_2910_n_fl_name_s		; Hyp.cls 4514
            ld de, asm_1_2910_n_FL_EXK		; Hyp.cls 4515
            ld bc, 32		; Hyp.cls 4516
            ldir		; Hyp.cls 4517
            call asm_1_2910_n_fl_exdir2		; Hyp.cls 4518
            jr z, asm_1_2910_n_fl_ud_ok		; Hyp.cls 4519
            or a		; Hyp.cls 4520
            jr nz, asm_1_2910_n_fl_us_err		; Hyp.cls 4521
            inc a		; Hyp.cls 4522
            jr asm_1_2910_n_fl_us_err		; Hyp.cls 4523
asm_1_2910_n_fl_ud_ok:		; Hyp.cls 4524
            ld hl, 0		; Hyp.cls 4525
            ld (asm_1_2910_n_fl_exi), hl		; Hyp.cls 4526
            ld a, 1		; Hyp.cls 4527
            ld (asm_1_2910_n_fl_exv), a		; Hyp.cls 4528
asm_1_2910_n_fl_ud_skip:                         ; on to entry Word(2) [4529]
            ld hl, (asm_1_2910_n_fl_exi)		; Hyp.cls 4530
            ld de, (asm_1_2910_n_FL_UB + 2)		; Hyp.cls 4531
            or a		; Hyp.cls 4532
            sbc hl, de		; Hyp.cls 4533
            jr z, asm_1_2910_n_fl_ud_next		; Hyp.cls 4534
            ld hl, asm_1_2910_n_FL_TN		; Hyp.cls 4535
            ld ix, asm_1_2910_n_FL_DATE		; Hyp.cls 4536
            ld c, 13		; Hyp.cls 4537
            call asm_1_2910_n_fl_cjc		; Hyp.cls 4538
            jr nc, asm_1_2910_n_fl_ud_end		; Hyp.cls 4539
            jr nz, asm_1_2910_n_fl_ud_end		; Hyp.cls 4540
            ld hl, (asm_1_2910_n_fl_exi)		; Hyp.cls 4541
            inc hl		; Hyp.cls 4542
            ld (asm_1_2910_n_fl_exi), hl		; Hyp.cls 4543
            jr asm_1_2910_n_fl_ud_skip		; Hyp.cls 4544
asm_1_2910_n_fl_ud_next:		; Hyp.cls 4545
            ld hl, asm_1_2910_n_FL_UB + 16		; Hyp.cls 4546
            ld ix, asm_1_2910_n_FL_UB + 9		; Hyp.cls 4547
            ld c, 13		; Hyp.cls 4548
            call asm_1_2910_n_fl_cjc		; Hyp.cls 4549
            jr nc, asm_1_2910_n_fl_ud_end		; Hyp.cls 4550
            jr nz, asm_1_2910_n_fl_ud_end		; Hyp.cls 4551
            ld (asm_1_2910_n_FL_UB + 4), a		; Hyp.cls 4552
            ld (asm_1_2910_n_FL_UB + 5), de		; Hyp.cls 4553
            ld (asm_1_2910_n_FL_UB + 7), bc		; Hyp.cls 4554
            ld hl, (asm_1_2910_n_fl_exi)		; Hyp.cls 4555
            inc hl		; Hyp.cls 4556
            ld (asm_1_2910_n_fl_exi), hl		; Hyp.cls 4557
            xor a		; Hyp.cls 4558
            ld b, 28		; Hyp.cls 4559
            jp asm_1_2910_n_fl_uc_back		; Hyp.cls 4560
asm_1_2910_n_fl_ud_end:		; Hyp.cls 4561
            xor a		; Hyp.cls 4562
            ld (asm_1_2910_n_fl_exv), a		; Hyp.cls 4563
            inc a		; Hyp.cls 4564
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 4565
            jp asm_1_2910_n_fp_done		; Hyp.cls 4566
asm_1_2910_n_fp_end:		; Hyp.cls 4567
            ASSERT asm_1_2910_n_fp_end <= asm_1_2910_n_FL_CACHE, "FileCall's page code: below the search's cache (asm_1_2910_n_FL_CACHE)"		; Hyp.cls 4568
            ASSERT asm_1_2910_n_fp_end <= #6000, "FileCall's page code: below #6000 (the service page's code is there in the file: ds #6000 - $)"		; Hyp.cls 4569
; ---- the service page's code (window data from #6000, copied there by FileCall 99)
            ds #6000 - $		; Hyp.cls 4864
asm_1_4776_n_sv_go:		; Hyp.cls 4865
            ld (asm_1_4776_n_sv_sp), sp		; Hyp.cls 4866
            ld hl, (var_hyp_svc_p)            ; p 0: slot t's claims freed (Main's FilesShut) [4867]
            ld a, h		; Hyp.cls 4868
            or l		; Hyp.cls 4869
            jp z, asm_1_4776_n_sv_cfree		; Hyp.cls 4870
            ld hl, (var_hyp_svc_p)            ; the request (16 bytes) from the slot [4871]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 4872
            call asm_1_4776_n_sv_sw		; Hyp.cls 4873
            push bc		; Hyp.cls 4874
            pop ix		; Hyp.cls 4875
            ld iy, (var_hyp_svp)		; Hyp.cls 4876
            ld de, asm_1_4776_n_sv_blk		; Hyp.cls 4877
            ld a, 16		; Hyp.cls 4878
            call asm_1_4776_n_sv_dx		; Hyp.cls 4879
            ld hl, (asm_1_4776_n_sv_blk + 8)     ; how many: 2K at most [4880]
            bit 7, h		; Hyp.cls 4881
            jr nz, asm_1_4776_n_sv_n2		; Hyp.cls 4882
            ld de, 2049		; Hyp.cls 4883
            or a		; Hyp.cls 4884
            sbc hl, de		; Hyp.cls 4885
            add hl, de		; Hyp.cls 4886
            jr c, asm_1_4776_n_sv_n1		; Hyp.cls 4887
asm_1_4776_n_sv_n2:		; Hyp.cls 4888
            ld hl, 2048		; Hyp.cls 4889
asm_1_4776_n_sv_n1:		; Hyp.cls 4890
            ld (asm_1_4776_n_sv_n), hl		; Hyp.cls 4891
            xor a		; Hyp.cls 4892
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 4893
            ld a, 2                 ; (the copies to the slot: its bank) [4894]
            ld (asm_1_4776_n_sv_dk), a		; Hyp.cls 4895
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 4896
            ld (asm_1_4776_n_sv_ds), hl		; Hyp.cls 4897
            ld hl, (asm_1_4776_n_sv_blk + 6)		; Hyp.cls 4898
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 4899
            ld a, (asm_1_4776_n_sv_blk)		; Hyp.cls 4900
            cp 10		; Hyp.cls 4901
            jp z, asm_1_4776_n_sv_mem		; Hyp.cls 4902
            cp 11		; Hyp.cls 4903
            jp z, asm_1_4776_n_sv_ptr		; Hyp.cls 4904
            cp 13		; Hyp.cls 4905
            jp z, asm_1_4776_n_sv_store		; Hyp.cls 4906
            cp 14		; Hyp.cls 4907
            jp z, asm_1_4776_n_sv_store		; Hyp.cls 4908
            cp 15		; Hyp.cls 4909
            jp z, asm_1_4776_n_sv_tab		; Hyp.cls 4910
            cp 16		; Hyp.cls 4911
            jp c, asm_1_4776_n_sv_err		; Hyp.cls 4912
            cp 20		; Hyp.cls 4913
            jp c, asm_1_4776_n_sv_claim		; Hyp.cls 4914
            cp 28		; Hyp.cls 4915
            jp c, asm_1_4776_n_sv_net		; Hyp.cls 4916
            cp 34		; Hyp.cls 4917
            jp c, asm_1_4776_n_sv_port		; Hyp.cls 4918
            jp z, asm_1_4776_n_pt_list		; Hyp.cls 4919
            cp 37		; Hyp.cls 4920
            jp c, asm_1_4776_n_sv_net            ; (35, 36: listening - the network's) [4921]
asm_1_4776_n_sv_err:		; Hyp.cls 4922
            ld sp, (asm_1_4776_n_sv_sp)		; Hyp.cls 4923
            ld a, 255		; Hyp.cls 4924
            ret		; Hyp.cls 4925
asm_1_4776_n_sv_ok:		; Hyp.cls 4926
            ld sp, (asm_1_4776_n_sv_sp)		; Hyp.cls 4927
            xor a		; Hyp.cls 4928
            ret		; Hyp.cls 4929
; 10: memory
asm_1_4776_n_sv_mem:		; Hyp.cls 4931
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 4932
            cp 4		; Hyp.cls 4933
            jr z, asm_1_4776_n_sv_m4             ; 4: the caller's Word(6) into slot Word(2) at Word(4) [4934]
            ld hl, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 4935
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 4936
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 4937
            or a		; Hyp.cls 4938
            jr nz, asm_1_4776_n_sv_m1		; Hyp.cls 4939
            ld de, (mem_count)      ; 0: a page (below Pages) [4940]
            push hl		; Hyp.cls 4941
            or a		; Hyp.cls 4942
            sbc hl, de		; Hyp.cls 4943
            pop hl		; Hyp.cls 4944
            jp nc, asm_1_4776_n_sv_err		; Hyp.cls 4945
            call asm_1_4776_n_sv_pgset		; Hyp.cls 4946
            ld (asm_1_4776_n_sv_ss), bc		; Hyp.cls 4947
            ld a, 1		; Hyp.cls 4948
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 4949
            jr asm_1_4776_n_sv_mgo		; Hyp.cls 4950
asm_1_4776_n_sv_m1:		; Hyp.cls 4951
            dec a		; Hyp.cls 4952
            jr nz, asm_1_4776_n_sv_m2		; Hyp.cls 4953
            ld (asm_1_4776_n_sv_ss), hl          ; 1: a ROM [4954]
            ld a, 1		; Hyp.cls 4955
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 4956
            ld a, 3		; Hyp.cls 4957
            jr asm_1_4776_n_sv_mgo1		; Hyp.cls 4958
asm_1_4776_n_sv_m2:		; Hyp.cls 4959
            dec a		; Hyp.cls 4960
            jr nz, asm_1_4776_n_sv_m3		; Hyp.cls 4961
            ld a, 4                 ; 2: main RAM [4962]
            jr asm_1_4776_n_sv_mgo1		; Hyp.cls 4963
asm_1_4776_n_sv_m3:		; Hyp.cls 4964
            dec a		; Hyp.cls 4965
            jp nz, asm_1_4776_n_sv_err		; Hyp.cls 4966
            call asm_1_4776_n_sv_slot            ; 3: a slot's memory (one in use) [4967]
            jp z, asm_1_4776_n_sv_err		; Hyp.cls 4968
            ld (asm_1_4776_n_sv_ss), de		; Hyp.cls 4969
            ld a, 2		; Hyp.cls 4970
            jr asm_1_4776_n_sv_mgo1		; Hyp.cls 4971
asm_1_4776_n_sv_mgo:		; Hyp.cls 4972
            ld a, 1		; Hyp.cls 4973
asm_1_4776_n_sv_mgo1:		; Hyp.cls 4974
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 4975
            call asm_1_4776_n_sv_copy		; Hyp.cls 4976
            jr asm_1_4776_n_sv_ok		; Hyp.cls 4977
; 10 Byte(1) 4: the caller's own Word(6) written into slot Word(2) at Word(4), Word(8) bytes
asm_1_4776_n_sv_m4:		; Hyp.cls 4979
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 4980
            call asm_1_4776_n_sv_slot            ; the target slot (one in use): DE its RAM setting [4981]
            jp z, asm_1_4776_n_sv_err		; Hyp.cls 4982
            ld (asm_1_4776_n_sv_ds), de          ; dest: that slot's bank, at Word(4) [4983]
            ld a, 2		; Hyp.cls 4984
            ld (asm_1_4776_n_sv_dk), a		; Hyp.cls 4985
            ld hl, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 4986
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 4987
            ld hl, (var_hyp_svc_setting)      ; source: the caller's bank, at Word(6) [4988]
            ld (asm_1_4776_n_sv_ss), hl		; Hyp.cls 4989
            ld a, 2		; Hyp.cls 4990
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 4991
            ld hl, (asm_1_4776_n_sv_blk + 6)		; Hyp.cls 4992
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 4993
            xor a		; Hyp.cls 4994
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 4995
            call asm_1_4776_n_sv_copy		; Hyp.cls 4996
            jp asm_1_4776_n_sv_ok		; Hyp.cls 4997
; HL = a slot number: Z when it isn't one in use, else DE = its RAM setting
asm_1_4776_n_sv_slot:		; Hyp.cls 4999
            ld a, h		; Hyp.cls 5000
            or a		; Hyp.cls 5001
            jr nz, asm_1_4776_n_sv_sl0		; Hyp.cls 5002
            or l		; Hyp.cls 5003
            ret z		; Hyp.cls 5004
            ld de, (var_hyp_svns)		; Hyp.cls 5005
            ld a, (de)		; Hyp.cls 5006
            cp l		; Hyp.cls 5007
            jr c, asm_1_4776_n_sv_sl0		; Hyp.cls 5008
            add hl, hl		; Hyp.cls 5009
            push hl		; Hyp.cls 5010
            ld de, (var_hyp_svst)		; Hyp.cls 5011
            add hl, de		; Hyp.cls 5012
            ld a, (hl)		; Hyp.cls 5013
            pop hl		; Hyp.cls 5014
            or a		; Hyp.cls 5015
            ret z		; Hyp.cls 5016
            ld de, (var_hyp_svsg)		; Hyp.cls 5017
            add hl, de		; Hyp.cls 5018
            ld e, (hl)		; Hyp.cls 5019
            inc hl		; Hyp.cls 5020
            ld d, (hl)		; Hyp.cls 5021
            or 1                    ; (NZ) [5022]
            ret		; Hyp.cls 5023
asm_1_4776_n_sv_sl0:		; Hyp.cls 5024
            xor a		; Hyp.cls 5025
            ret		; Hyp.cls 5026
; 13 / 14: a 2K block of the store (13 from the slot, 14 to it) - Byte(1) 1: from Word(4) bytes into
; the block (any part of its 16K page, not past the page's end: Pluto's KEYMAN reads a key a byte at a time)
asm_1_4776_n_sv_store:		; Hyp.cls 5029
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 5030
            ld a, h		; Hyp.cls 5031
            or a		; Hyp.cls 5032
            jp nz, asm_1_4776_n_sv_err		; Hyp.cls 5033
            ld a, l		; Hyp.cls 5034
            and 7		; Hyp.cls 5035
            add a, a		; Hyp.cls 5036
            add a, a		; Hyp.cls 5037
            add a, a		; Hyp.cls 5038
            ld (asm_1_4776_n_sv_sa + 1), a       ; the block's place in its page [5039]
            xor a		; Hyp.cls 5040
            ld (asm_1_4776_n_sv_sa), a		; Hyp.cls 5041
            srl l		; Hyp.cls 5042
            srl l		; Hyp.cls 5043
            srl l		; Hyp.cls 5044
            ld a, (asm_1_4776_n_sv_blk + 1)      ; Byte(1) 1: Word(4) bytes on from the block's start (its page's end the limit) [5045]
            or a		; Hyp.cls 5046
            jr z, asm_1_4776_n_sv_sto0		; Hyp.cls 5047
            ld a, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 5048
            ld (asm_1_4776_n_sv_sa), a		; Hyp.cls 5049
            ld a, (asm_1_4776_n_sv_blk + 5)		; Hyp.cls 5050
            ld b, a		; Hyp.cls 5051
            ld a, (asm_1_4776_n_sv_sa + 1)		; Hyp.cls 5052
            add a, b		; Hyp.cls 5053
            and #3F		; Hyp.cls 5054
            ld (asm_1_4776_n_sv_sa + 1), a		; Hyp.cls 5055
asm_1_4776_n_sv_sto0:		; Hyp.cls 5056
            ld h, #FF               ; its page: the slot's byte at #FF00 + block / 8 [5057]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 5058
            call asm_1_4776_n_sv_sw		; Hyp.cls 5059
            push bc		; Hyp.cls 5060
            pop ix		; Hyp.cls 5061
            ld iy, (var_hyp_svp)		; Hyp.cls 5062
            ld de, asm_1_4776_n_sv_tmp		; Hyp.cls 5063
            ld a, 1		; Hyp.cls 5064
            call asm_1_4776_n_sv_dx		; Hyp.cls 5065
            ld a, (asm_1_4776_n_sv_tmp)		; Hyp.cls 5066
            or a		; Hyp.cls 5067
            jp z, asm_1_4776_n_sv_err		; Hyp.cls 5068
            ld l, a		; Hyp.cls 5069
            ld h, 0		; Hyp.cls 5070
            call asm_1_4776_n_sv_pgset		; Hyp.cls 5071
            ld (asm_1_4776_n_sv_ss), bc		; Hyp.cls 5072
            ld a, 1		; Hyp.cls 5073
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 5074
            ld a, (asm_1_4776_n_sv_blk)		; Hyp.cls 5075
            cp 14		; Hyp.cls 5076
            jr z, asm_1_4776_n_sv_st1		; Hyp.cls 5077
            ld hl, (asm_1_4776_n_sv_sa)          ; 13: the slot to the page [5078]
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 5079
            ld hl, (asm_1_4776_n_sv_ss)		; Hyp.cls 5080
            ld (asm_1_4776_n_sv_ds), hl		; Hyp.cls 5081
            ld a, 1		; Hyp.cls 5082
            ld (asm_1_4776_n_sv_dk), a		; Hyp.cls 5083
            ld hl, (asm_1_4776_n_sv_blk + 6)		; Hyp.cls 5084
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 5085
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 5086
            ld (asm_1_4776_n_sv_ss), hl		; Hyp.cls 5087
            ld a, 2		; Hyp.cls 5088
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 5089
asm_1_4776_n_sv_st1:		; Hyp.cls 5090
            call asm_1_4776_n_sv_copy		; Hyp.cls 5091
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5092
; 11: the pointer, while the slot is in front
asm_1_4776_n_sv_ptr:		; Hyp.cls 5094
            ld hl, (var_hyp_svfr)		; Hyp.cls 5095
            ld a, (hl)		; Hyp.cls 5096
            ld hl, var_hyp_svc_t		; Hyp.cls 5097
            cp (hl)		; Hyp.cls 5098
            jp nz, asm_1_4776_n_sv_ok		; Hyp.cls 5099
            ld a, (var_hyp_pon)		; Hyp.cls 5100
            or a		; Hyp.cls 5101
            call nz, asm_1_4776_n_pt_xor		; Hyp.cls 5102
            xor a		; Hyp.cls 5103
            ld (var_hyp_pon), a		; Hyp.cls 5104
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 5105
            or a		; Hyp.cls 5106
            jp z, asm_1_4776_n_sv_ok		; Hyp.cls 5107
            ld a, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 5108
            ld hl, var_hyp_scc		; Hyp.cls 5109
            cp (hl)		; Hyp.cls 5110
            jp nc, asm_1_4776_n_sv_ok            ; (off the screen: none) [5111]
            ld (var_hyp_pox), a		; Hyp.cls 5112
            ld a, (asm_1_4776_n_sv_blk + 3)		; Hyp.cls 5113
            ld (var_hyp_poy), a		; Hyp.cls 5114
            call asm_1_4776_n_pt_xor		; Hyp.cls 5115
            ld a, 1		; Hyp.cls 5116
            ld (var_hyp_pon), a		; Hyp.cls 5117
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5118
asm_1_4776_n_pt_xor:                             ; the checkerboard XORed at pox, poy (the screen is main RAM) [5119]
            ld a, (var_hyp_poy)		; Hyp.cls 5120
            ld e, a		; Hyp.cls 5121
            ld d, 0		; Hyp.cls 5122
            ld hl, 0		; Hyp.cls 5123
            ld a, (var_hyp_scc)		; Hyp.cls 5124
            ld b, 8		; Hyp.cls 5125
asm_1_4776_n_pt_mul:		; Hyp.cls 5126
            add hl, hl		; Hyp.cls 5127
            rlca		; Hyp.cls 5128
            jr nc, asm_1_4776_n_pt_mn		; Hyp.cls 5129
            add hl, de		; Hyp.cls 5130
asm_1_4776_n_pt_mn:		; Hyp.cls 5131
            djnz asm_1_4776_n_pt_mul		; Hyp.cls 5132
            ld a, (var_hyp_pox)		; Hyp.cls 5133
            ld e, a		; Hyp.cls 5134
            add hl, de		; Hyp.cls 5135
            ld de, (var_hyp_sco)		; Hyp.cls 5136
            add hl, de		; Hyp.cls 5137
            ld a, h		; Hyp.cls 5138
            and #07		; Hyp.cls 5139
            or #C0		; Hyp.cls 5140
            ld h, a		; Hyp.cls 5141
            ld b, 4		; Hyp.cls 5142
asm_1_4776_n_pt_ln:		; Hyp.cls 5143
            ld a, (hl)		; Hyp.cls 5144
            xor #AA		; Hyp.cls 5145
            ld (hl), a		; Hyp.cls 5146
            ld a, h		; Hyp.cls 5147
            add a, 8		; Hyp.cls 5148
            ld h, a		; Hyp.cls 5149
            ld a, (hl)		; Hyp.cls 5150
            xor #55		; Hyp.cls 5151
            ld (hl), a		; Hyp.cls 5152
            ld a, h		; Hyp.cls 5153
            add a, 8		; Hyp.cls 5154
            ld h, a		; Hyp.cls 5155
            djnz asm_1_4776_n_pt_ln		; Hyp.cls 5156
            ret		; Hyp.cls 5157
; 15: a table
asm_1_4776_n_sv_tab:		; Hyp.cls 5159
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 5160
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 5161
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 5162
            or a		; Hyp.cls 5163
            jr z, asm_1_4776_n_sv_t0		; Hyp.cls 5164
            dec a		; Hyp.cls 5165
            jp z, asm_1_4776_n_sv_t1		; Hyp.cls 5166
            dec a		; Hyp.cls 5167
            jp z, asm_1_4776_n_sv_t2		; Hyp.cls 5168
            dec a		; Hyp.cls 5169
            jp z, asm_1_4776_n_sv_t3		; Hyp.cls 5170
            dec a		; Hyp.cls 5171
            jp z, asm_1_4776_n_sv_t4		; Hyp.cls 5172
            jp asm_1_4776_n_sv_err		; Hyp.cls 5173
; 4: the claims - CL_N records of 10 bytes: the slot holding it (0: a free record), the unit,
; the name (8 characters, spaces after it)
asm_1_4776_n_sv_t4:		; Hyp.cls 5176
            ld hl, asm_1_4776_n_sv_cl		; Hyp.cls 5177
            ld de, (asm_1_4776_n_sv_da)		; Hyp.cls 5178
            ld bc, asm_1_4776_n_CL_N * 10		; Hyp.cls 5179
            call asm_1_4776_n_sv_out		; Hyp.cls 5180
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5181
; 0: the slots - a word how many, then from 16 a record each: state, in front, MODE, the name's
; length, the name
asm_1_4776_n_sv_t0:		; Hyp.cls 5184
            call asm_1_4776_n_sv_clr		; Hyp.cls 5185
            ld hl, (var_hyp_svns)		; Hyp.cls 5186
            ld a, (hl)		; Hyp.cls 5187
            ld (asm_1_4776_n_sv_rec), a		; Hyp.cls 5188
            ld (asm_1_4776_n_sv_tn), a		; Hyp.cls 5189
            call asm_1_4776_n_sv_out16		; Hyp.cls 5190
            ld a, 1		; Hyp.cls 5191
            ld (asm_1_4776_n_sv_tj), a		; Hyp.cls 5192
asm_1_4776_n_sv_t0lp:		; Hyp.cls 5193
            ld a, (asm_1_4776_n_sv_tn)		; Hyp.cls 5194
            ld b, a		; Hyp.cls 5195
            ld a, (asm_1_4776_n_sv_tj)		; Hyp.cls 5196
            cp b		; Hyp.cls 5197
            jr z, asm_1_4776_n_sv_t0a		; Hyp.cls 5198
            jp nc, asm_1_4776_n_sv_ok		; Hyp.cls 5199
asm_1_4776_n_sv_t0a:		; Hyp.cls 5200
            ld hl, (asm_1_4776_n_sv_da)		; Hyp.cls 5201
            ld de, 16		; Hyp.cls 5202
            add hl, de		; Hyp.cls 5203
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 5204
            call asm_1_4776_n_sv_clr		; Hyp.cls 5205
            ld a, (asm_1_4776_n_sv_tj)		; Hyp.cls 5206
            ld l, a		; Hyp.cls 5207
            ld h, 0		; Hyp.cls 5208
            add hl, hl		; Hyp.cls 5209
            ld de, (var_hyp_svst)		; Hyp.cls 5210
            add hl, de		; Hyp.cls 5211
            ld a, (hl)		; Hyp.cls 5212
            ld (asm_1_4776_n_sv_rec), a          ; its state [5213]
            ld hl, (var_hyp_svfr)		; Hyp.cls 5214
            ld a, (asm_1_4776_n_sv_tj)		; Hyp.cls 5215
            cp (hl)		; Hyp.cls 5216
            jr nz, asm_1_4776_n_sv_t0b		; Hyp.cls 5217
            ld a, 1		; Hyp.cls 5218
            ld (asm_1_4776_n_sv_rec + 1), a      ; in front [5219]
asm_1_4776_n_sv_t0b:		; Hyp.cls 5220
            ld a, (asm_1_4776_n_sv_rec)		; Hyp.cls 5221
            or a		; Hyp.cls 5222
            jr z, asm_1_4776_n_sv_t0d		; Hyp.cls 5223
            ld a, (asm_1_4776_n_sv_tj)           ; its RAM setting [5224]
            ld l, a		; Hyp.cls 5225
            ld h, 0		; Hyp.cls 5226
            add hl, hl		; Hyp.cls 5227
            ld de, (var_hyp_svsg)		; Hyp.cls 5228
            add hl, de		; Hyp.cls 5229
            ld e, (hl)		; Hyp.cls 5230
            inc hl		; Hyp.cls 5231
            ld d, (hl)		; Hyp.cls 5232
            ld (asm_1_4776_n_sv_tsg), de		; Hyp.cls 5233
            ld hl, 63113          ; MODE [5234]
            ld a, 1		; Hyp.cls 5235
            call asm_1_4776_n_sv_from		; Hyp.cls 5236
            ld a, (asm_1_4776_n_sv_tmp)		; Hyp.cls 5237
            ld (asm_1_4776_n_sv_rec + 2), a		; Hyp.cls 5238
            ld a, (asm_1_4776_n_sv_rec)		; Hyp.cls 5239
            cp 2		; Hyp.cls 5240
            jr nz, asm_1_4776_n_sv_t0d		; Hyp.cls 5241
            ld de, (asm_1_4776_n_sv_tsg)		; Hyp.cls 5242
            ld hl, #F6D8            ; the program's name: its length, then 12 [5243]
            ld a, 13		; Hyp.cls 5244
            call asm_1_4776_n_sv_from		; Hyp.cls 5245
            ld a, (asm_1_4776_n_sv_tmp)		; Hyp.cls 5246
            cp 13		; Hyp.cls 5247
            jr c, asm_1_4776_n_sv_t0c		; Hyp.cls 5248
            ld a, 12		; Hyp.cls 5249
asm_1_4776_n_sv_t0c:		; Hyp.cls 5250
            ld (asm_1_4776_n_sv_rec + 3), a		; Hyp.cls 5251
            ld hl, asm_1_4776_n_sv_tmp + 1		; Hyp.cls 5252
            ld de, asm_1_4776_n_sv_rec + 4		; Hyp.cls 5253
            ld bc, 12		; Hyp.cls 5254
            ldir		; Hyp.cls 5255
asm_1_4776_n_sv_t0d:		; Hyp.cls 5256
            ld hl, asm_1_4776_n_sv_tj		; Hyp.cls 5257
            push hl		; Hyp.cls 5258
            call asm_1_4776_n_sv_out16		; Hyp.cls 5259
            pop hl		; Hyp.cls 5260
            inc (hl)		; Hyp.cls 5261
            jp asm_1_4776_n_sv_t0lp		; Hyp.cls 5262
; 1: the memory - words: the tables' end, the top, the pages, total K, free pages; from 16 a byte a page
asm_1_4776_n_sv_t1:		; Hyp.cls 5264
            call asm_1_4776_n_sv_clr		; Hyp.cls 5265
            ld hl, (mem_tend)		; Hyp.cls 5266
            ld (asm_1_4776_n_sv_rec), hl		; Hyp.cls 5267
            call mem_top		; Hyp.cls 5268
            ld (asm_1_4776_n_sv_rec + 2), hl		; Hyp.cls 5269
            ld hl, (mem_count)		; Hyp.cls 5270
            ld (asm_1_4776_n_sv_rec + 4), hl		; Hyp.cls 5271
            call mem_ramsize		; Hyp.cls 5272
            ld (asm_1_4776_n_sv_rec + 6), hl		; Hyp.cls 5273
            call mem_freepages		; Hyp.cls 5274
            ld (asm_1_4776_n_sv_rec + 8), hl		; Hyp.cls 5275
            ld hl, asm_1_4776_n_sv_rec		; Hyp.cls 5276
            ld de, (asm_1_4776_n_sv_da)		; Hyp.cls 5277
            ld bc, 18               ; (and pages 0, 1: 0) [5278]
            call asm_1_4776_n_sv_out		; Hyp.cls 5279
            ld hl, (mem_count)      ; pages 2 on: the RAT (2030 at most) [5280]
            dec hl		; Hyp.cls 5281
            ld a, h		; Hyp.cls 5282
            or l		; Hyp.cls 5283
            jp z, asm_1_4776_n_sv_ok		; Hyp.cls 5284
            ld de, 2031		; Hyp.cls 5285
            or a		; Hyp.cls 5286
            sbc hl, de		; Hyp.cls 5287
            add hl, de		; Hyp.cls 5288
            jr c, asm_1_4776_n_sv_t1a		; Hyp.cls 5289
            ld hl, 2030		; Hyp.cls 5290
asm_1_4776_n_sv_t1a:		; Hyp.cls 5291
            ld (asm_1_4776_n_sv_n), hl		; Hyp.cls 5292
            ld hl, (mem_ttype)		; Hyp.cls 5293
            inc hl		; Hyp.cls 5294
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 5295
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 5296
            ld de, 18		; Hyp.cls 5297
            add hl, de		; Hyp.cls 5298
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 5299
            xor a		; Hyp.cls 5300
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 5301
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 5302
            call asm_1_4776_n_sv_copy		; Hyp.cls 5303
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5304
; 2: the upper ROMs 0-31 - 64 bytes each: the first 16, then 48 of the name table (0s if none)
asm_1_4776_n_sv_t2:		; Hyp.cls 5306
            xor a		; Hyp.cls 5307
            ld (asm_1_4776_n_sv_tj), a		; Hyp.cls 5308
asm_1_4776_n_sv_t2lp:		; Hyp.cls 5309
            call asm_1_4776_n_sv_clr		; Hyp.cls 5310
            ld a, (asm_1_4776_n_sv_tj)		; Hyp.cls 5311
            ld c, a		; Hyp.cls 5312
            call #B90F              ; KL ROM SELECT (#C000 only: this code at #6000 stays) [5313]
            di		; Hyp.cls 5314
            push bc		; Hyp.cls 5315
            ld hl, #C000		; Hyp.cls 5316
            ld de, asm_1_4776_n_sv_rec		; Hyp.cls 5317
            ld bc, 16		; Hyp.cls 5318
            ldir		; Hyp.cls 5319
            ld hl, (asm_1_4776_n_sv_rec + 4)		; Hyp.cls 5320
            ld a, h		; Hyp.cls 5321
            and #C0		; Hyp.cls 5322
            cp #C0		; Hyp.cls 5323
            jr nz, asm_1_4776_n_sv_t2a		; Hyp.cls 5324
            ld de, #FF90		; Hyp.cls 5325
            or a		; Hyp.cls 5326
            sbc hl, de		; Hyp.cls 5327
            add hl, de		; Hyp.cls 5328
            jr nc, asm_1_4776_n_sv_t2a		; Hyp.cls 5329
            ld de, asm_1_4776_n_sv_rec + 16		; Hyp.cls 5330
            ld bc, 48		; Hyp.cls 5331
            ldir		; Hyp.cls 5332
asm_1_4776_n_sv_t2a:		; Hyp.cls 5333
            pop bc		; Hyp.cls 5334
            call #B918              ; KL ROM DESELECT [5335]
            di		; Hyp.cls 5336
            ld hl, asm_1_4776_n_sv_rec		; Hyp.cls 5337
            ld de, (asm_1_4776_n_sv_da)		; Hyp.cls 5338
            ld bc, 64		; Hyp.cls 5339
            call asm_1_4776_n_sv_out		; Hyp.cls 5340
            ld hl, (asm_1_4776_n_sv_da)		; Hyp.cls 5341
            ld de, 64		; Hyp.cls 5342
            add hl, de		; Hyp.cls 5343
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 5344
            ld hl, asm_1_4776_n_sv_tj		; Hyp.cls 5345
            inc (hl)		; Hyp.cls 5346
            ld a, (hl)		; Hyp.cls 5347
            cp 32		; Hyp.cls 5348
            jr c, asm_1_4776_n_sv_t2lp		; Hyp.cls 5349
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5350
; 3: the RAM discs - the driver's table (its page, #6A00: 128 bytes), 0s if none
asm_1_4776_n_sv_t3:		; Hyp.cls 5352
            call asm_1_4776_n_sv_clr		; Hyp.cls 5353
            ld hl, (var_hyp_svdp)		; Hyp.cls 5354
            ld e, (hl)		; Hyp.cls 5355
            inc hl		; Hyp.cls 5356
            ld d, (hl)		; Hyp.cls 5357
            ld a, d		; Hyp.cls 5358
            or e		; Hyp.cls 5359
            jr z, asm_1_4776_n_sv_t3a		; Hyp.cls 5360
            ex de, hl		; Hyp.cls 5361
            call asm_1_4776_n_sv_pgset		; Hyp.cls 5362
            ld (asm_1_4776_n_sv_ss), bc		; Hyp.cls 5363
            ld hl, #6A00		; Hyp.cls 5364
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 5365
            ld hl, 128		; Hyp.cls 5366
            ld (asm_1_4776_n_sv_n), hl		; Hyp.cls 5367
            ld a, 1		; Hyp.cls 5368
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 5369
            xor a		; Hyp.cls 5370
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 5371
            call asm_1_4776_n_sv_copy		; Hyp.cls 5372
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5373
asm_1_4776_n_sv_t3a:		; Hyp.cls 5374
            ld hl, asm_1_4776_n_sv_rec		; Hyp.cls 5375
            ld de, (asm_1_4776_n_sv_da)		; Hyp.cls 5376
            ld bc, 128		; Hyp.cls 5377
            call asm_1_4776_n_sv_out		; Hyp.cls 5378
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5379
; sv_from - A bytes from slot (sv_tsg's) HL into sv_tmp
asm_1_4776_n_sv_from:		; Hyp.cls 5381
            ld de, (asm_1_4776_n_sv_tsg)		; Hyp.cls 5382
            push af		; Hyp.cls 5383
            call asm_1_4776_n_sv_sw		; Hyp.cls 5384
            push bc		; Hyp.cls 5385
            pop ix		; Hyp.cls 5386
            ld iy, (var_hyp_svp)		; Hyp.cls 5387
            ld de, asm_1_4776_n_sv_tmp		; Hyp.cls 5388
            pop af		; Hyp.cls 5389
            jp asm_1_4776_n_sv_dx		; Hyp.cls 5390
; sv_clr - sv_rec (128 bytes) 0
asm_1_4776_n_sv_clr:		; Hyp.cls 5392
            ld hl, asm_1_4776_n_sv_rec		; Hyp.cls 5393
            ld de, asm_1_4776_n_sv_rec + 1		; Hyp.cls 5394
            ld bc, 127		; Hyp.cls 5395
            ld (hl), 0		; Hyp.cls 5396
            ldir		; Hyp.cls 5397
            ret		; Hyp.cls 5398
; sv_out16 - sv_rec's first 16 to the slot at sv_da; sv_out - BC bytes from HL (here) to the slot's DE
asm_1_4776_n_sv_out16:		; Hyp.cls 5400
            ld hl, asm_1_4776_n_sv_rec		; Hyp.cls 5401
            ld de, (asm_1_4776_n_sv_da)		; Hyp.cls 5402
            ld bc, 16		; Hyp.cls 5403
asm_1_4776_n_sv_out:		; Hyp.cls 5404
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 5405
            ld (asm_1_4776_n_sv_da), de		; Hyp.cls 5406
            ld (asm_1_4776_n_sv_n), bc		; Hyp.cls 5407
            ld a, 1		; Hyp.cls 5408
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 5409
            ld hl, (var_hyp_svp)		; Hyp.cls 5410
            ld (asm_1_4776_n_sv_ss), hl		; Hyp.cls 5411
            xor a		; Hyp.cls 5412
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 5413
            ld hl, (asm_1_4776_n_sv_da)		; Hyp.cls 5414
            push hl		; Hyp.cls 5415
            call asm_1_4776_n_sv_copy		; Hyp.cls 5416
            pop hl		; Hyp.cls 5417
            ld (asm_1_4776_n_sv_da), hl          ; (where it went: kept) [5418]
            ret		; Hyp.cls 5419
; sv_copy - sv_n bytes from the source (sv_sk: 0 main RAM outside the window, 1 a page - RAM setting
; sv_ss, 2 a bank - C2 setting sv_ss, 3 ROM sv_ss, 4 main RAM anywhere) at sv_sa to the
; destination (sv_dk: 1 a page, 2 a bank; sv_ds) at sv_da, 128 at most a go, none across a 16K
; page's end; sv_stop: at the source's page end, stop
asm_1_4776_n_sv_copy:		; Hyp.cls 5424
            ld hl, (asm_1_4776_n_sv_n)		; Hyp.cls 5425
            ld a, h		; Hyp.cls 5426
            or l		; Hyp.cls 5427
            ret z		; Hyp.cls 5428
            ld bc, 128		; Hyp.cls 5429
            or a		; Hyp.cls 5430
            sbc hl, bc		; Hyp.cls 5431
            add hl, bc		; Hyp.cls 5432
            jr nc, asm_1_4776_n_sc_c1		; Hyp.cls 5433
            ld b, h		; Hyp.cls 5434
            ld c, l		; Hyp.cls 5435
asm_1_4776_n_sc_c1:		; Hyp.cls 5436
            ld (asm_1_4776_n_sv_c), bc		; Hyp.cls 5437
            ld a, (asm_1_4776_n_sv_sk)		; Hyp.cls 5438
            or a		; Hyp.cls 5439
            jr z, asm_1_4776_n_sc_dl		; Hyp.cls 5440
            ld hl, (asm_1_4776_n_sv_sa)		; Hyp.cls 5441
            call asm_1_4776_n_sc_room		; Hyp.cls 5442
asm_1_4776_n_sc_dl:		; Hyp.cls 5443
            ld hl, (asm_1_4776_n_sv_da)		; Hyp.cls 5444
            call asm_1_4776_n_sc_room		; Hyp.cls 5445
            ld a, (asm_1_4776_n_sv_sk)           ; the source: IX its RAM setting, HL where [5446]
            ld hl, (asm_1_4776_n_sv_sa)		; Hyp.cls 5447
            ld ix, 0		; Hyp.cls 5448
            or a		; Hyp.cls 5449
            jr z, asm_1_4776_n_sc_sok		; Hyp.cls 5450
            cp 1		; Hyp.cls 5451
            jr nz, asm_1_4776_n_sc_s2		; Hyp.cls 5452
            ld ix, (asm_1_4776_n_sv_ss)		; Hyp.cls 5453
            call asm_1_4776_n_sc_win		; Hyp.cls 5454
            jr asm_1_4776_n_sc_sok		; Hyp.cls 5455
asm_1_4776_n_sc_s2:		; Hyp.cls 5456
            cp 2		; Hyp.cls 5457
            jr nz, asm_1_4776_n_sc_s3		; Hyp.cls 5458
            ld de, (asm_1_4776_n_sv_ss)		; Hyp.cls 5459
            call asm_1_4776_n_sv_sw		; Hyp.cls 5460
            push bc		; Hyp.cls 5461
            pop ix		; Hyp.cls 5462
            jr asm_1_4776_n_sc_sok		; Hyp.cls 5463
asm_1_4776_n_sc_s3:		; Hyp.cls 5464
            cp 3		; Hyp.cls 5465
            jr nz, asm_1_4776_n_sc_s4		; Hyp.cls 5466
            ld a, (asm_1_4776_n_sv_ss)           ; a ROM: its bytes into buf first [5467]
            ld c, a		; Hyp.cls 5468
            call #B90F              ; KL ROM SELECT [5469]
            di		; Hyp.cls 5470
            push bc		; Hyp.cls 5471
            ld hl, (asm_1_4776_n_sv_sa)		; Hyp.cls 5472
            ld a, h		; Hyp.cls 5473
            or #C0		; Hyp.cls 5474
            ld h, a		; Hyp.cls 5475
            ld de, (var_hyp_svc_buf)		; Hyp.cls 5476
            ld bc, (asm_1_4776_n_sv_c)		; Hyp.cls 5477
            ldir		; Hyp.cls 5478
            pop bc		; Hyp.cls 5479
            call #B918              ; KL ROM DESELECT [5480]
            di		; Hyp.cls 5481
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 5482
            jr asm_1_4776_n_sc_sok		; Hyp.cls 5483
asm_1_4776_n_sc_s4:		; Hyp.cls 5484
            ld a, h                 ; main RAM: its #4000-#7FFF is page 1 [5485]
            and #C0		; Hyp.cls 5486
            cp #40		; Hyp.cls 5487
            jr nz, asm_1_4776_n_sc_sok		; Hyp.cls 5488
            push hl		; Hyp.cls 5489
            ld hl, 1		; Hyp.cls 5490
            call asm_1_4776_n_sv_pgset		; Hyp.cls 5491
            pop hl		; Hyp.cls 5492
            push bc		; Hyp.cls 5493
            pop ix		; Hyp.cls 5494
asm_1_4776_n_sc_sok:		; Hyp.cls 5495
            push hl		; Hyp.cls 5496
            ld a, (asm_1_4776_n_sv_dk)           ; the destination: IY, DE [5497]
            ld hl, (asm_1_4776_n_sv_da)		; Hyp.cls 5498
            cp 1		; Hyp.cls 5499
            jr nz, asm_1_4776_n_sc_d2		; Hyp.cls 5500
            ld iy, (asm_1_4776_n_sv_ds)		; Hyp.cls 5501
            call asm_1_4776_n_sc_win		; Hyp.cls 5502
            jr asm_1_4776_n_sc_dok		; Hyp.cls 5503
asm_1_4776_n_sc_d2:		; Hyp.cls 5504
            ld de, (asm_1_4776_n_sv_ds)		; Hyp.cls 5505
            call asm_1_4776_n_sv_sw		; Hyp.cls 5506
            push bc		; Hyp.cls 5507
            pop iy		; Hyp.cls 5508
asm_1_4776_n_sc_dok:		; Hyp.cls 5509
            ex de, hl		; Hyp.cls 5510
            pop hl		; Hyp.cls 5511
            ld a, (asm_1_4776_n_sv_c)		; Hyp.cls 5512
            call asm_1_4776_n_sv_dx		; Hyp.cls 5513
            ld bc, (asm_1_4776_n_sv_c)		; Hyp.cls 5514
            ld hl, (asm_1_4776_n_sv_sa)		; Hyp.cls 5515
            add hl, bc		; Hyp.cls 5516
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 5517
            ld hl, (asm_1_4776_n_sv_da)		; Hyp.cls 5518
            add hl, bc		; Hyp.cls 5519
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 5520
            ld hl, (asm_1_4776_n_sv_n)		; Hyp.cls 5521
            or a		; Hyp.cls 5522
            sbc hl, bc		; Hyp.cls 5523
            ld (asm_1_4776_n_sv_n), hl		; Hyp.cls 5524
            ld a, (asm_1_4776_n_sv_stop)		; Hyp.cls 5525
            or a		; Hyp.cls 5526
            jp z, asm_1_4776_n_sv_copy		; Hyp.cls 5527
            ld a, (asm_1_4776_n_sv_sa + 1)		; Hyp.cls 5528
            and #3F		; Hyp.cls 5529
            ld b, a		; Hyp.cls 5530
            ld a, (asm_1_4776_n_sv_sa)		; Hyp.cls 5531
            or b		; Hyp.cls 5532
            jp nz, asm_1_4776_n_sv_copy		; Hyp.cls 5533
            ret		; Hyp.cls 5534
asm_1_4776_n_sc_room:                            ; sv_c no more than to HL's 16K page's end [5535]
            ld a, h		; Hyp.cls 5536
            and #3F		; Hyp.cls 5537
            ld h, a		; Hyp.cls 5538
            ex de, hl		; Hyp.cls 5539
            ld hl, 16384		; Hyp.cls 5540
            or a		; Hyp.cls 5541
            sbc hl, de		; Hyp.cls 5542
            ld de, (asm_1_4776_n_sv_c)		; Hyp.cls 5543
            or a		; Hyp.cls 5544
            sbc hl, de		; Hyp.cls 5545
            ret nc		; Hyp.cls 5546
            add hl, de		; Hyp.cls 5547
            ld (asm_1_4776_n_sv_c), hl		; Hyp.cls 5548
            ret		; Hyp.cls 5549
asm_1_4776_n_sc_win:                             ; HL: its place in the window [5550]
            ld a, h		; Hyp.cls 5551
            and #3F		; Hyp.cls 5552
            or #40		; Hyp.cls 5553
            ld h, a		; Hyp.cls 5554
            ret		; Hyp.cls 5555
; sv_sw - DE = a bank's C2 setting, HL = an address in it: BC = the setting with its page in the
; window, HL = the address there
asm_1_4776_n_sv_sw:		; Hyp.cls 5558
            ld a, h		; Hyp.cls 5559
            rlca		; Hyp.cls 5560
            rlca		; Hyp.cls 5561
            and 3		; Hyp.cls 5562
            add a, 4		; Hyp.cls 5563
            ld b, a		; Hyp.cls 5564
            ld a, e		; Hyp.cls 5565
            and #F8		; Hyp.cls 5566
            or b		; Hyp.cls 5567
            ld c, a		; Hyp.cls 5568
            ld b, d		; Hyp.cls 5569
            jr asm_1_4776_n_sc_win		; Hyp.cls 5570
; sv_pgset - HL = a page: BC = its RAM setting (the Memory class's port table; 0 main RAM)
asm_1_4776_n_sv_pgset:		; Hyp.cls 5572
            ld a, h		; Hyp.cls 5573
            or l		; Hyp.cls 5574
            ld bc, #7FC0		; Hyp.cls 5575
            ret z		; Hyp.cls 5576
            add hl, hl		; Hyp.cls 5577
            ld de, (mem_tport)		; Hyp.cls 5578
            add hl, de		; Hyp.cls 5579
            dec hl		; Hyp.cls 5580
            ld b, (hl)		; Hyp.cls 5581
            dec hl		; Hyp.cls 5582
            ld c, (hl)		; Hyp.cls 5583
            ret		; Hyp.cls 5584
; ---- 16-19: the claims - hardware a program drives itself (FDC, SOUND, MF2, NVRAM, M4 ...): a
; name (Byte(2-9): 8 characters, spaces after) and a unit (Byte(1): which of them - a LUN), held
; by one slot at a time; all a slot's freed when its program ends, is killed or reset (p 0). The
; answer: 16 claim - 0 yours (now, or already), else the slot holding it (255: CL_N in use);
; 17 release - 0 done, 1 not yours; 18 take - yours now, whoever had it: the slot that had it
; (0 nobody); 19 held - 0 yours, else the slot holding it (254 nobody)
asm_1_4776_n_CL_N:       equ 16		; Hyp.cls 5591
asm_1_4776_n_sv_claim:		; Hyp.cls 5592
            ld b, a                 ; B = the op [5593]
            call asm_1_4776_n_cl_find            ; Z: HL = its record [5594]
            ld a, (var_hyp_svc_t)		; Hyp.cls 5595
            ld c, a                 ; C = this slot [5596]
            jr nz, asm_1_4776_n_cl_none		; Hyp.cls 5597
            ld a, b		; Hyp.cls 5598
            cp 17		; Hyp.cls 5599
            jr z, asm_1_4776_n_cl_rel		; Hyp.cls 5600
            ld a, (hl)              ; who has it [5601]
            ld (asm_1_4776_n_sv_tn), a		; Hyp.cls 5602
            ld a, b		; Hyp.cls 5603
            cp 18		; Hyp.cls 5604
            jr nz, asm_1_4776_n_cl_who		; Hyp.cls 5605
            ld (hl), c              ; 18: taken [5606]
            ld a, (asm_1_4776_n_sv_tn)		; Hyp.cls 5607
            jr asm_1_4776_n_cl_ret		; Hyp.cls 5608
asm_1_4776_n_cl_who:		; Hyp.cls 5609
            ld a, (asm_1_4776_n_sv_tn)           ; 16, 19: 0 when it is this slot's [5610]
            cp c		; Hyp.cls 5611
            jp z, asm_1_4776_n_sv_ok		; Hyp.cls 5612
            jr asm_1_4776_n_cl_ret		; Hyp.cls 5613
asm_1_4776_n_cl_rel:		; Hyp.cls 5614
            ld a, (hl)		; Hyp.cls 5615
            cp c		; Hyp.cls 5616
            jr nz, asm_1_4776_n_cl_one		; Hyp.cls 5617
            ld (hl), 0		; Hyp.cls 5618
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5619
asm_1_4776_n_cl_none:		; Hyp.cls 5620
            ld a, b		; Hyp.cls 5621
            cp 17		; Hyp.cls 5622
            jr z, asm_1_4776_n_cl_one		; Hyp.cls 5623
            cp 19		; Hyp.cls 5624
            ld a, 254		; Hyp.cls 5625
            jr z, asm_1_4776_n_cl_ret		; Hyp.cls 5626
            ld hl, asm_1_4776_n_sv_cl            ; 16, 18: into a free record [5627]
            ld de, 10		; Hyp.cls 5628
            ld b, asm_1_4776_n_CL_N		; Hyp.cls 5629
asm_1_4776_n_cl_fr:		; Hyp.cls 5630
            ld a, (hl)		; Hyp.cls 5631
            or a		; Hyp.cls 5632
            jr z, asm_1_4776_n_cl_put		; Hyp.cls 5633
            add hl, de		; Hyp.cls 5634
            djnz asm_1_4776_n_cl_fr		; Hyp.cls 5635
            jp asm_1_4776_n_sv_err		; Hyp.cls 5636
asm_1_4776_n_cl_put:		; Hyp.cls 5637
            ld (hl), c		; Hyp.cls 5638
            inc hl		; Hyp.cls 5639
            ex de, hl		; Hyp.cls 5640
            ld hl, asm_1_4776_n_sv_blk + 1		; Hyp.cls 5641
            ld bc, 9		; Hyp.cls 5642
            ldir		; Hyp.cls 5643
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5644
asm_1_4776_n_cl_one:		; Hyp.cls 5645
            ld a, 1		; Hyp.cls 5646
asm_1_4776_n_cl_ret:		; Hyp.cls 5647
            ld sp, (asm_1_4776_n_sv_sp)		; Hyp.cls 5648
            ret		; Hyp.cls 5649
; cl_find - Z: HL = the record with sv_blk's unit and name, else NZ (B kept)
asm_1_4776_n_cl_find:		; Hyp.cls 5651
            ld hl, asm_1_4776_n_sv_cl		; Hyp.cls 5652
            ld c, asm_1_4776_n_CL_N		; Hyp.cls 5653
asm_1_4776_n_cl_f1:		; Hyp.cls 5654
            ld a, (hl)		; Hyp.cls 5655
            or a		; Hyp.cls 5656
            jr z, asm_1_4776_n_cl_f3             ; (a free record) [5657]
            push hl		; Hyp.cls 5658
            push bc		; Hyp.cls 5659
            inc hl		; Hyp.cls 5660
            ld de, asm_1_4776_n_sv_blk + 1		; Hyp.cls 5661
            ld b, 9		; Hyp.cls 5662
asm_1_4776_n_cl_f2:		; Hyp.cls 5663
            ld a, (de)		; Hyp.cls 5664
            cp (hl)		; Hyp.cls 5665
            jr nz, asm_1_4776_n_cl_f4		; Hyp.cls 5666
            inc hl		; Hyp.cls 5667
            inc de		; Hyp.cls 5668
            djnz asm_1_4776_n_cl_f2		; Hyp.cls 5669
asm_1_4776_n_cl_f4:		; Hyp.cls 5670
            pop bc		; Hyp.cls 5671
            pop hl		; Hyp.cls 5672
            ret z		; Hyp.cls 5673
asm_1_4776_n_cl_f3:		; Hyp.cls 5674
            ld de, 10		; Hyp.cls 5675
            add hl, de		; Hyp.cls 5676
            dec c		; Hyp.cls 5677
            jr nz, asm_1_4776_n_cl_f1		; Hyp.cls 5678
            or 1		; Hyp.cls 5679
            ret		; Hyp.cls 5680
; p 0: slot t's claims all freed
asm_1_4776_n_sv_cfree:		; Hyp.cls 5682
            ld a, (var_hyp_svc_t)		; Hyp.cls 5683
            ld c, a		; Hyp.cls 5684
            ld hl, asm_1_4776_n_sv_cl		; Hyp.cls 5685
            ld de, 10		; Hyp.cls 5686
            ld b, asm_1_4776_n_CL_N		; Hyp.cls 5687
asm_1_4776_n_cl_cf:		; Hyp.cls 5688
            ld a, (hl)		; Hyp.cls 5689
            cp c		; Hyp.cls 5690
            jr nz, asm_1_4776_n_cl_cf1		; Hyp.cls 5691
            ld (hl), 0		; Hyp.cls 5692
asm_1_4776_n_cl_cf1:		; Hyp.cls 5693
            add hl, de		; Hyp.cls 5694
            djnz asm_1_4776_n_cl_cf		; Hyp.cls 5695
            call asm_1_4776_n_pt_free            ; its ports closed, its calls forgotten (C = the slot) [5696]
            ld a, (asm_1_4776_n_nt_rom)          ; its sockets closed [5697]
            inc a		; Hyp.cls 5698
            jp z, asm_1_4776_n_sv_ok		; Hyp.cls 5699
            ld b, 0		; Hyp.cls 5700
asm_1_4776_n_cl_cs:		; Hyp.cls 5701
            ld hl, asm_1_4776_n_nt_own		; Hyp.cls 5702
            ld e, b		; Hyp.cls 5703
            ld d, 0		; Hyp.cls 5704
            add hl, de		; Hyp.cls 5705
            ld a, (hl)		; Hyp.cls 5706
            cp c		; Hyp.cls 5707
            jr nz, asm_1_4776_n_cl_cs1		; Hyp.cls 5708
            push bc		; Hyp.cls 5709
            ld a, b		; Hyp.cls 5710
            call asm_1_4776_n_nt_close		; Hyp.cls 5711
            pop bc		; Hyp.cls 5712
asm_1_4776_n_cl_cs1:		; Hyp.cls 5713
            inc b		; Hyp.cls 5714
            ld a, b		; Hyp.cls 5715
            cp 8		; Hyp.cls 5716
            jr c, asm_1_4776_n_cl_cs		; Hyp.cls 5717
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5718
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
;       it (0: free), its state, the bytes waiting (a word), its IP - A how many are in use;
;       11: the M4's clock (M4TIME) - Byte(2) the M4's ROM, the network on or not: its text to
;       Byte(6) (its length, then its characters)
;   21  a name looked up: Word(2) where it is, Byte(4) its length (63 at most) - 1: started
;       (22 with 255 then: the state, 0 found - its IP at +4)
;   22  socket Byte(1)'s 16 bytes to Word(2) (255: the lookup's): its state
;   23  a TCP socket: its number (255 none)
;   24  socket Byte(1) connected to IP Byte(2-5), port Word(6): 0 started (22: 1 still, 0 done)
;   25  Word(4) bytes (1-240) from Word(2) sent on socket Byte(1): 0 done
;   26  up to Word(4) bytes (2048 at most) of socket Byte(1)'s to Word(2): 0 done - how many
;       written back to the request's Word(6)
;   27  socket Byte(1) closed
asm_1_4776_n_NT_N:       equ 8                   ; sockets 0-7 [5749]
asm_1_4776_n_sv_net:		; Hyp.cls 5750
            ld b, a		; Hyp.cls 5751
            cp 20		; Hyp.cls 5752
            jr z, asm_1_4776_n_nt_20		; Hyp.cls 5753
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 5754
            inc a		; Hyp.cls 5755
            jp z, asm_1_4776_n_sv_err            ; (no network) [5756]
            ld a, b		; Hyp.cls 5757
            cp 21		; Hyp.cls 5758
            jp z, asm_1_4776_n_nt_look		; Hyp.cls 5759
            cp 23		; Hyp.cls 5760
            jp z, asm_1_4776_n_nt_sock		; Hyp.cls 5761
            cp 35		; Hyp.cls 5762
            jp z, asm_1_4776_n_nt_lis		; Hyp.cls 5763
            call asm_1_4776_n_nt_chk             ; (the rest: one of the slot's sockets) [5764]
            ld a, b		; Hyp.cls 5765
            cp 36		; Hyp.cls 5766
            jp z, asm_1_4776_n_nt_acc		; Hyp.cls 5767
            cp 22		; Hyp.cls 5768
            jp z, asm_1_4776_n_nt_stat		; Hyp.cls 5769
            cp 24		; Hyp.cls 5770
            jp z, asm_1_4776_n_nt_conn		; Hyp.cls 5771
            cp 25		; Hyp.cls 5772
            jp z, asm_1_4776_n_nt_send		; Hyp.cls 5773
            cp 26		; Hyp.cls 5774
            jp z, asm_1_4776_n_nt_recv		; Hyp.cls 5775
            ld a, (asm_1_4776_n_sv_blk + 1)      ; 27 [5776]
            call asm_1_4776_n_nt_close		; Hyp.cls 5777
            jp asm_1_4776_n_nt_ans		; Hyp.cls 5778
asm_1_4776_n_nt_20:		; Hyp.cls 5779
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 5780
            or a		; Hyp.cls 5781
            jr nz, asm_1_4776_n_nt_20a		; Hyp.cls 5782
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 5783
            jp asm_1_4776_n_nt_ret		; Hyp.cls 5784
asm_1_4776_n_nt_20a:		; Hyp.cls 5785
            cp 11		; Hyp.cls 5786
            jp z, asm_1_4776_n_nt_m4t		; Hyp.cls 5787
            cp 10		; Hyp.cls 5788
            jp z, asm_1_4776_n_nt_list		; Hyp.cls 5789
            cp 9		; Hyp.cls 5790
            jp z, asm_1_4776_n_nt_set		; Hyp.cls 5791
            cp 8		; Hyp.cls 5792
            jp z, asm_1_4776_n_nt_info		; Hyp.cls 5793
            cp 7		; Hyp.cls 5794
            jp z, asm_1_4776_n_nt_shared		; Hyp.cls 5795
            cp 6		; Hyp.cls 5796
            jp z, asm_1_4776_n_nt_boot		; Hyp.cls 5797
            cp 5		; Hyp.cls 5798
            jp z, asm_1_4776_n_nt_host		; Hyp.cls 5799
            cp 4		; Hyp.cls 5800
            jp z, asm_1_4776_n_nt_uptime		; Hyp.cls 5801
            cp 3		; Hyp.cls 5802
            jp z, asm_1_4776_n_nt_time		; Hyp.cls 5803
            dec a		; Hyp.cls 5804
            jp nz, asm_1_4776_n_nt_off		; Hyp.cls 5805
            ld a, (asm_1_4776_n_sv_blk + 2)      ; on: the M4's ROM, where its answers and sockets are [5806]
            ld (asm_1_4776_n_nt_rom), a		; Hyp.cls 5807
            ld a, 1                 ; the network indicator: up [5808]
            ld (var_hyp_ntu), a		; Hyp.cls 5809
            ld hl, #FF02		; Hyp.cls 5810
            ld de, asm_1_4776_n_nt_rsp		; Hyp.cls 5811
            ld bc, 2		; Hyp.cls 5812
            call asm_1_4776_n_nt_rd		; Hyp.cls 5813
            ld hl, #FF06		; Hyp.cls 5814
            ld de, asm_1_4776_n_nt_skt		; Hyp.cls 5815
            ld bc, 2		; Hyp.cls 5816
            call asm_1_4776_n_nt_rd		; Hyp.cls 5817
            ld c, 255               ; M4 0: CyborgOS's [5818]
            call asm_1_4776_n_nt_m4c		; Hyp.cls 5819
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5820
asm_1_4776_n_nt_off:		; Hyp.cls 5821
            ld b, 0                 ; off: every socket closed, M4 0 given back [5822]
asm_1_4776_n_nt_of1:		; Hyp.cls 5823
            ld hl, asm_1_4776_n_nt_own		; Hyp.cls 5824
            ld e, b		; Hyp.cls 5825
            ld d, 0		; Hyp.cls 5826
            add hl, de		; Hyp.cls 5827
            ld a, (hl)		; Hyp.cls 5828
            or a		; Hyp.cls 5829
            jr z, asm_1_4776_n_nt_of2		; Hyp.cls 5830
            push bc		; Hyp.cls 5831
            ld a, b		; Hyp.cls 5832
            call asm_1_4776_n_nt_close		; Hyp.cls 5833
            pop bc		; Hyp.cls 5834
asm_1_4776_n_nt_of2:		; Hyp.cls 5835
            inc b		; Hyp.cls 5836
            ld a, b		; Hyp.cls 5837
            cp asm_1_4776_n_NT_N		; Hyp.cls 5838
            jr c, asm_1_4776_n_nt_of1		; Hyp.cls 5839
            ld c, 0		; Hyp.cls 5840
            call asm_1_4776_n_nt_m4c		; Hyp.cls 5841
            ld a, 255		; Hyp.cls 5842
            ld (asm_1_4776_n_nt_rom), a		; Hyp.cls 5843
            xor a                   ; the network indicator: off [5844]
            ld (var_hyp_ntu), a		; Hyp.cls 5845
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5846
asm_1_4776_n_nt_time:		; Hyp.cls 5847
            call #BD0D              ; 3: KL TIME PLEASE - its low word (300 a second) to Word(6) [5848]
            di		; Hyp.cls 5849
            ld (asm_1_4776_n_sv_tmp + 4), hl		; Hyp.cls 5850
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5851
            ld de, 6		; Hyp.cls 5852
            add hl, de		; Hyp.cls 5853
            ex de, hl		; Hyp.cls 5854
            ld hl, asm_1_4776_n_sv_tmp + 4		; Hyp.cls 5855
            ld bc, 2		; Hyp.cls 5856
            call asm_1_4776_n_sv_out		; Hyp.cls 5857
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5858
; 11: the M4's clock - C_TIME ("hh:mm:ss yyyy-mm-dd", the M4 keeps it from NTP itself) from the M4
; whose ROM is Byte(2), the network on or not (M4TIME): its length and text to the request's
; Byte(6) on (30 characters at most). nt_rom / nt_rsp are that M4's while it is asked
asm_1_4776_n_nt_m4t:		; Hyp.cls 5862
            ld hl, (asm_1_4776_n_nt_rsp)		; Hyp.cls 5863
            ld (asm_1_4776_n_nt_mrs), hl		; Hyp.cls 5864
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 5865
            ld (asm_1_4776_n_nt_mro), a		; Hyp.cls 5866
            ld a, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 5867
            ld (asm_1_4776_n_nt_rom), a		; Hyp.cls 5868
            ld hl, #FF02            ; (where its answers are) [5869]
            ld de, asm_1_4776_n_nt_rsp		; Hyp.cls 5870
            ld bc, 2		; Hyp.cls 5871
            call asm_1_4776_n_nt_rd		; Hyp.cls 5872
            ld a, 2		; Hyp.cls 5873
            ld hl, #4324            ; C_TIME [5874]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 5875
            call asm_1_4776_n_nt_go		; Hyp.cls 5876
            ld hl, (asm_1_4776_n_nt_rsp)		; Hyp.cls 5877
            inc hl		; Hyp.cls 5878
            inc hl		; Hyp.cls 5879
            inc hl		; Hyp.cls 5880
            ld de, asm_1_4776_n_nt_pk + 1		; Hyp.cls 5881
            ld bc, 30		; Hyp.cls 5882
            call asm_1_4776_n_nt_rd		; Hyp.cls 5883
            ld hl, asm_1_4776_n_nt_pk + 1        ; its length: to a 0 or a control character [5884]
            ld b, 0		; Hyp.cls 5885
asm_1_4776_n_nm_len:		; Hyp.cls 5886
            ld a, (hl)		; Hyp.cls 5887
            cp 32		; Hyp.cls 5888
            jr c, asm_1_4776_n_nm_end		; Hyp.cls 5889
            inc hl		; Hyp.cls 5890
            inc b		; Hyp.cls 5891
            ld a, b		; Hyp.cls 5892
            cp 30		; Hyp.cls 5893
            jr c, asm_1_4776_n_nm_len		; Hyp.cls 5894
asm_1_4776_n_nm_end:		; Hyp.cls 5895
            ld a, b		; Hyp.cls 5896
            ld (asm_1_4776_n_nt_pk), a		; Hyp.cls 5897
            ld hl, (asm_1_4776_n_nt_mrs)		; Hyp.cls 5898
            ld (asm_1_4776_n_nt_rsp), hl		; Hyp.cls 5899
            ld a, (asm_1_4776_n_nt_mro)		; Hyp.cls 5900
            ld (asm_1_4776_n_nt_rom), a		; Hyp.cls 5901
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5902
            ld de, 6		; Hyp.cls 5903
            add hl, de		; Hyp.cls 5904
            ex de, hl		; Hyp.cls 5905
            ld hl, asm_1_4776_n_nt_pk		; Hyp.cls 5906
            ld c, b		; Hyp.cls 5907
            ld b, 0		; Hyp.cls 5908
            inc c		; Hyp.cls 5909
            call asm_1_4776_n_sv_out		; Hyp.cls 5910
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5911
asm_1_4776_n_nt_mrs:     dw 0		; Hyp.cls 5912
asm_1_4776_n_nt_mro:     db 0		; Hyp.cls 5913
asm_1_4776_n_nt_uptime:		; Hyp.cls 5914
            call #BD0D              ; 4: KL TIME PLEASE - all 32 bits (300 a second since the reset) to Word(6), Word(8) [5915]
            di		; Hyp.cls 5916
            ld (asm_1_4776_n_sv_tmp + 4), hl		; Hyp.cls 5917
            ld (asm_1_4776_n_sv_tmp + 6), de		; Hyp.cls 5918
            ld hl, (var_hyp_svc_p)		; Hyp.cls 5919
            ld de, 6		; Hyp.cls 5920
            add hl, de		; Hyp.cls 5921
            ex de, hl		; Hyp.cls 5922
            ld hl, asm_1_4776_n_sv_tmp + 4		; Hyp.cls 5923
            ld bc, 4		; Hyp.cls 5924
            call asm_1_4776_n_sv_out		; Hyp.cls 5925
            jp asm_1_4776_n_sv_ok		; Hyp.cls 5926
asm_1_4776_n_nt_ans:		; Hyp.cls 5927
            ld a, (asm_1_4776_n_sv_tmp + 3)      ; the M4's answer [5928]
asm_1_4776_n_nt_ret:		; Hyp.cls 5929
            ld sp, (asm_1_4776_n_sv_sp)		; Hyp.cls 5930
            ret		; Hyp.cls 5931
asm_1_4776_n_nt_host:                            ; 5: the host machine (CybSys.Host): 0 an Amstrad CPC, 1 a ZX Spectrum Next [5932]
            xor a		; Hyp.cls 5933
            jp asm_1_4776_n_nt_ret		; Hyp.cls 5934
asm_1_4776_n_nt_boot:                            ; 6: the boot drive's letter (CybSys.BootDrive): CD on it gives the [5935]
            ld a, (var_hyp_svbd)          ; slot a free letter, as on A and B (the letter is every slot's: [5936]
            jp asm_1_4776_n_nt_ret               ; its path changed would move them all) [5937]
asm_1_4776_n_nt_shared:                          ; 7: the other slots (open) on drive letter Byte(2) - their dv(), [5938]
            ld a, (var_hyp_svc_t)             ; 0 being the boot drive's (CybSys.Shared: CD moves a letter only [5939]
            ld c, a                 ; nobody else is on - a letter's path is every slot's) [5940]
            ld b, 0                 ; B = the count [5941]
            ld hl, (var_hyp_svns)		; Hyp.cls 5942
            ld a, (hl)		; Hyp.cls 5943
            or a		; Hyp.cls 5944
            jr z, asm_1_4776_n_ns_end		; Hyp.cls 5945
            ld e, a                 ; E = the slot [5946]
asm_1_4776_n_ns_lp:		; Hyp.cls 5947
            ld a, e		; Hyp.cls 5948
            cp c		; Hyp.cls 5949
            jr z, asm_1_4776_n_ns_nx		; Hyp.cls 5950
            ld l, e		; Hyp.cls 5951
            ld h, 0		; Hyp.cls 5952
            add hl, hl		; Hyp.cls 5953
            push hl		; Hyp.cls 5954
            push de		; Hyp.cls 5955
            ld de, (var_hyp_svst)		; Hyp.cls 5956
            add hl, de		; Hyp.cls 5957
            ld a, (hl)		; Hyp.cls 5958
            pop de		; Hyp.cls 5959
            pop hl		; Hyp.cls 5960
            or a		; Hyp.cls 5961
            jr z, asm_1_4776_n_ns_nx		; Hyp.cls 5962
            push de		; Hyp.cls 5963
            ld de, (var_hyp_svdv)		; Hyp.cls 5964
            add hl, de		; Hyp.cls 5965
            pop de		; Hyp.cls 5966
            ld a, (hl)		; Hyp.cls 5967
            or a		; Hyp.cls 5968
            jr nz, asm_1_4776_n_ns_d		; Hyp.cls 5969
            ld a, (var_hyp_svbd)		; Hyp.cls 5970
asm_1_4776_n_ns_d:		; Hyp.cls 5971
            ld d, a		; Hyp.cls 5972
            ld a, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 5973
            cp d		; Hyp.cls 5974
            jr nz, asm_1_4776_n_ns_nx		; Hyp.cls 5975
            inc b		; Hyp.cls 5976
asm_1_4776_n_ns_nx:		; Hyp.cls 5977
            dec e		; Hyp.cls 5978
            jr nz, asm_1_4776_n_ns_lp		; Hyp.cls 5979
asm_1_4776_n_ns_end:		; Hyp.cls 5980
            ld a, b		; Hyp.cls 5981
            jp asm_1_4776_n_nt_ret		; Hyp.cls 5982
; 8: the network's details (IPCONFIG): the M4's NETSTAT (its message; 5 at its end: connected),
; then NETRSSI (the signal) and GETNETWORK (+112 the addresses, +190 the MAC) - as its |NETSTAT
asm_1_4776_n_nt_info:		; Hyp.cls 5985
            ld hl, asm_1_4776_n_nt_pk + 192      ; (the 64 bytes made at nt_pk + 192; the M4's answers read to nt_pk) [5986]
            ld b, 64		; Hyp.cls 5987
asm_1_4776_n_ni_clr:		; Hyp.cls 5988
            ld (hl), 0		; Hyp.cls 5989
            inc hl		; Hyp.cls 5990
            djnz asm_1_4776_n_ni_clr		; Hyp.cls 5991
            ld a, 255		; Hyp.cls 5992
            ld (asm_1_4776_n_nt_pk + 193), a     ; (the signal: none) [5993]
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 5994
            inc a		; Hyp.cls 5995
            jp z, asm_1_4776_n_ni_out            ; (off: 0) [5996]
            ld a, 2		; Hyp.cls 5997
            ld hl, #4323            ; C_NETSTAT [5998]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 5999
            call asm_1_4776_n_nt_go		; Hyp.cls 6000
            ld hl, (asm_1_4776_n_nt_rsp)		; Hyp.cls 6001
            ld de, asm_1_4776_n_nt_pk		; Hyp.cls 6002
            ld bc, 64		; Hyp.cls 6003
            call asm_1_4776_n_nt_rd		; Hyp.cls 6004
            ld hl, asm_1_4776_n_nt_pk + 3        ; its message, to its end or a control character [6005]
            ld de, asm_1_4776_n_nt_pk + 220		; Hyp.cls 6006
            ld b, 31		; Hyp.cls 6007
asm_1_4776_n_ni_txt:		; Hyp.cls 6008
            ld a, (hl)		; Hyp.cls 6009
            cp 32		; Hyp.cls 6010
            jr c, asm_1_4776_n_ni_t1		; Hyp.cls 6011
            ld (de), a		; Hyp.cls 6012
            inc hl		; Hyp.cls 6013
            inc de		; Hyp.cls 6014
            djnz asm_1_4776_n_ni_txt		; Hyp.cls 6015
asm_1_4776_n_ni_t1:		; Hyp.cls 6016
            ld a, 1		; Hyp.cls 6017
            ld (asm_1_4776_n_nt_pk + 192), a     ; on (not connected) [6018]
            ld a, (asm_1_4776_n_nt_pk)           ; the state: at [the answer's length] [6019]
            cp 64		; Hyp.cls 6020
            jp nc, asm_1_4776_n_ni_out		; Hyp.cls 6021
            ld e, a		; Hyp.cls 6022
            ld d, 0		; Hyp.cls 6023
            ld hl, asm_1_4776_n_nt_pk		; Hyp.cls 6024
            add hl, de		; Hyp.cls 6025
            ld a, (hl)		; Hyp.cls 6026
            cp 5		; Hyp.cls 6027
            jp nz, asm_1_4776_n_ni_out		; Hyp.cls 6028
            ld a, 2		; Hyp.cls 6029
            ld (asm_1_4776_n_nt_pk + 192), a     ; connected [6030]
            ld hl, #4337            ; C_NETRSSI [6031]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6032
            call asm_1_4776_n_nt_go		; Hyp.cls 6033
            ld a, (asm_1_4776_n_sv_tmp + 3)		; Hyp.cls 6034
            ld (asm_1_4776_n_nt_pk + 193), a		; Hyp.cls 6035
            ld a, 2		; Hyp.cls 6036
            ld hl, #433B            ; C_GETNETWORK [6037]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6038
            call asm_1_4776_n_nt_go		; Hyp.cls 6039
            ld hl, (asm_1_4776_n_nt_rsp)		; Hyp.cls 6040
            ld de, 115		; Hyp.cls 6041
            add hl, de		; Hyp.cls 6042
            ld de, asm_1_4776_n_nt_pk		; Hyp.cls 6043
            ld bc, 84               ; (its +115 to +198: the addresses, the MAC) [6044]
            call asm_1_4776_n_nt_rd		; Hyp.cls 6045
            ld hl, asm_1_4776_n_nt_pk		; Hyp.cls 6046
            ld de, asm_1_4776_n_nt_pk + 194		; Hyp.cls 6047
            ld bc, 20		; Hyp.cls 6048
            ldir		; Hyp.cls 6049
            ld hl, asm_1_4776_n_nt_pk + 78		; Hyp.cls 6050
            ld de, asm_1_4776_n_nt_pk + 214		; Hyp.cls 6051
            ld bc, 6		; Hyp.cls 6052
            ldir		; Hyp.cls 6053
asm_1_4776_n_ni_out:		; Hyp.cls 6054
            ld hl, asm_1_4776_n_nt_pk + 192		; Hyp.cls 6055
            ld de, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6056
            ld bc, 64		; Hyp.cls 6057
            call asm_1_4776_n_sv_out		; Hyp.cls 6058
            ld a, (asm_1_4776_n_nt_pk + 192)		; Hyp.cls 6059
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6060
; 9: the network set - the M4's SETNETWORK with the text (what |NETSET takes)
asm_1_4776_n_nt_set:		; Hyp.cls 6062
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 6063
            inc a		; Hyp.cls 6064
            jp z, asm_1_4776_n_sv_err		; Hyp.cls 6065
            ld a, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 6066
            cp 120		; Hyp.cls 6067
            jp nc, asm_1_4776_n_sv_err		; Hyp.cls 6068
            ld c, a		; Hyp.cls 6069
            ld b, 0		; Hyp.cls 6070
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6071
            ld de, asm_1_4776_n_nt_pk + 3		; Hyp.cls 6072
            push bc		; Hyp.cls 6073
            call asm_1_4776_n_sv_in		; Hyp.cls 6074
            pop bc		; Hyp.cls 6075
            ld hl, asm_1_4776_n_nt_pk + 3		; Hyp.cls 6076
            add hl, bc		; Hyp.cls 6077
            ld (hl), 0		; Hyp.cls 6078
            ld a, c		; Hyp.cls 6079
            add a, 3		; Hyp.cls 6080
            ld hl, #4321            ; C_SETNETWORK [6081]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6082
            call asm_1_4776_n_nt_go		; Hyp.cls 6083
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6084
; 10: the sockets (NETSTAT): 8 bytes each - the slot, the state, the bytes waiting, the IP
asm_1_4776_n_nt_list:		; Hyp.cls 6086
            ld hl, asm_1_4776_n_nt_pk + 192		; Hyp.cls 6087
            ld b, 64		; Hyp.cls 6088
asm_1_4776_n_nl_clr:		; Hyp.cls 6089
            ld (hl), 0		; Hyp.cls 6090
            inc hl		; Hyp.cls 6091
            djnz asm_1_4776_n_nl_clr		; Hyp.cls 6092
            xor a		; Hyp.cls 6093
            ld (asm_1_4776_n_sv_tmp), a		; Hyp.cls 6094
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 6095
            inc a		; Hyp.cls 6096
            jp z, asm_1_4776_n_nl_out		; Hyp.cls 6097
            ld bc, 0                ; B the socket, C how many in use [6098]
asm_1_4776_n_nl_lp:		; Hyp.cls 6099
            push bc		; Hyp.cls 6100
            ld hl, asm_1_4776_n_nt_own		; Hyp.cls 6101
            ld e, b		; Hyp.cls 6102
            ld d, 0		; Hyp.cls 6103
            add hl, de		; Hyp.cls 6104
            ld a, (hl)		; Hyp.cls 6105
            or a		; Hyp.cls 6106
            jr z, asm_1_4776_n_nl_nx		; Hyp.cls 6107
            ld l, b		; Hyp.cls 6108
            ld h, 0		; Hyp.cls 6109
            add hl, hl		; Hyp.cls 6110
            add hl, hl		; Hyp.cls 6111
            add hl, hl		; Hyp.cls 6112
            ld de, asm_1_4776_n_nt_pk + 192		; Hyp.cls 6113
            add hl, de		; Hyp.cls 6114
            ld (hl), a              ; the slot [6115]
            push hl		; Hyp.cls 6116
            ld a, b		; Hyp.cls 6117
            call asm_1_4776_n_nt_ent		; Hyp.cls 6118
            ld de, asm_1_4776_n_sv_tmp + 8       ; (its 16 bytes: the state, +2 the bytes waiting, +4 the IP) [6119]
            ld bc, 8		; Hyp.cls 6120
            call asm_1_4776_n_nt_rd		; Hyp.cls 6121
            pop de		; Hyp.cls 6122
            inc de		; Hyp.cls 6123
            ld hl, asm_1_4776_n_sv_tmp + 8		; Hyp.cls 6124
            ldi                     ; the state [6125]
            inc hl		; Hyp.cls 6126
            ldi                     ; the bytes waiting [6127]
            ldi		; Hyp.cls 6128
            ldi                     ; the IP [6129]
            ldi		; Hyp.cls 6130
            ldi		; Hyp.cls 6131
            ldi		; Hyp.cls 6132
            pop bc		; Hyp.cls 6133
            inc c		; Hyp.cls 6134
            push bc		; Hyp.cls 6135
asm_1_4776_n_nl_nx:		; Hyp.cls 6136
            pop bc		; Hyp.cls 6137
            inc b		; Hyp.cls 6138
            ld a, b		; Hyp.cls 6139
            cp asm_1_4776_n_NT_N		; Hyp.cls 6140
            jr c, asm_1_4776_n_nl_lp		; Hyp.cls 6141
            ld a, c		; Hyp.cls 6142
            ld (asm_1_4776_n_sv_tmp), a		; Hyp.cls 6143
asm_1_4776_n_nl_out:		; Hyp.cls 6144
            ld hl, asm_1_4776_n_nt_pk + 192		; Hyp.cls 6145
            ld de, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6146
            ld bc, 64		; Hyp.cls 6147
            call asm_1_4776_n_sv_out		; Hyp.cls 6148
            ld a, (asm_1_4776_n_sv_tmp)		; Hyp.cls 6149
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6150
; 21: a name looked up
asm_1_4776_n_nt_look:		; Hyp.cls 6152
            ld a, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 6153
            cp 64		; Hyp.cls 6154
            jp nc, asm_1_4776_n_sv_err		; Hyp.cls 6155
            ld c, a		; Hyp.cls 6156
            ld b, 0		; Hyp.cls 6157
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6158
            ld de, asm_1_4776_n_nt_pk + 3		; Hyp.cls 6159
            push bc		; Hyp.cls 6160
            call asm_1_4776_n_sv_in		; Hyp.cls 6161
            pop bc		; Hyp.cls 6162
            ld hl, asm_1_4776_n_nt_pk + 3		; Hyp.cls 6163
            add hl, bc		; Hyp.cls 6164
            ld (hl), 0		; Hyp.cls 6165
            ld a, c		; Hyp.cls 6166
            add a, 3		; Hyp.cls 6167
            ld hl, #4336            ; C_NETHOSTIP [6168]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6169
            call asm_1_4776_n_nt_go		; Hyp.cls 6170
            jp asm_1_4776_n_nt_ans		; Hyp.cls 6171
; 22: a socket's 16 bytes to the slot
asm_1_4776_n_nt_stat:		; Hyp.cls 6173
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 6174
            call asm_1_4776_n_nt_ent		; Hyp.cls 6175
            ld de, asm_1_4776_n_sv_tmp		; Hyp.cls 6176
            ld bc, 16		; Hyp.cls 6177
            call asm_1_4776_n_nt_rd		; Hyp.cls 6178
            ld hl, asm_1_4776_n_sv_tmp		; Hyp.cls 6179
            ld de, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6180
            ld bc, 16		; Hyp.cls 6181
            call asm_1_4776_n_sv_out		; Hyp.cls 6182
            ld a, (asm_1_4776_n_sv_tmp)		; Hyp.cls 6183
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6184
; 23: a TCP socket
asm_1_4776_n_nt_sock:		; Hyp.cls 6186
            ld hl, #0600            ; (domain 0, type 0, protocol 6: TCP) [6187]
            ld (asm_1_4776_n_nt_pk + 4), hl		; Hyp.cls 6188
            xor a		; Hyp.cls 6189
            ld (asm_1_4776_n_nt_pk + 3), a		; Hyp.cls 6190
            ld a, 5		; Hyp.cls 6191
            ld hl, #4331            ; C_NETSOCKET [6192]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6193
            call asm_1_4776_n_nt_go		; Hyp.cls 6194
            ld a, (asm_1_4776_n_sv_tmp + 3)		; Hyp.cls 6195
            cp asm_1_4776_n_NT_N		; Hyp.cls 6196
            jp nc, asm_1_4776_n_nt_sk1		; Hyp.cls 6197
            ld e, a		; Hyp.cls 6198
            ld d, 0		; Hyp.cls 6199
            ld hl, asm_1_4776_n_nt_own		; Hyp.cls 6200
            add hl, de		; Hyp.cls 6201
            ld a, (var_hyp_svc_t)		; Hyp.cls 6202
            ld (hl), a		; Hyp.cls 6203
            jp asm_1_4776_n_nt_ans		; Hyp.cls 6204
asm_1_4776_n_nt_sk1:		; Hyp.cls 6205
            cp 255		; Hyp.cls 6206
            jp z, asm_1_4776_n_nt_ret		; Hyp.cls 6207
            call asm_1_4776_n_nt_close           ; (one this can't keep: closed) [6208]
            ld a, 255		; Hyp.cls 6209
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6210
; 35: listening on port Word(2) - SLOTD's: nothing listens otherwise. A socket (C_NETSOCKET), bound
; to the port (C_NETBIND, any address), listening (C_NETLISTEN), waiting (C_NETACCEPT: its status
; 4 - when a connection comes the M4 makes this socket the connection, status 0, the listening
; over): its number, 255 none (the socket closed again if the M4 refused a step)
asm_1_4776_n_nt_lis:		; Hyp.cls 6215
            ld hl, #0600		; Hyp.cls 6216
            ld (asm_1_4776_n_nt_pk + 4), hl		; Hyp.cls 6217
            xor a		; Hyp.cls 6218
            ld (asm_1_4776_n_nt_pk + 3), a		; Hyp.cls 6219
            ld a, 5		; Hyp.cls 6220
            ld hl, #4331            ; C_NETSOCKET [6221]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6222
            call asm_1_4776_n_nt_go		; Hyp.cls 6223
            ld a, (asm_1_4776_n_sv_tmp + 3)		; Hyp.cls 6224
            cp asm_1_4776_n_NT_N		; Hyp.cls 6225
            jp nc, asm_1_4776_n_nt_sk1		; Hyp.cls 6226
            ld (asm_1_4776_n_nt_lsk), a		; Hyp.cls 6227
            ld e, a		; Hyp.cls 6228
            ld d, 0		; Hyp.cls 6229
            ld hl, asm_1_4776_n_nt_own		; Hyp.cls 6230
            add hl, de		; Hyp.cls 6231
            ld a, (var_hyp_svc_t)		; Hyp.cls 6232
            ld (hl), a		; Hyp.cls 6233
            ld a, (asm_1_4776_n_nt_lsk)          ; C_NETBIND socket, 0.0.0.0, the port [6234]
            ld (asm_1_4776_n_nt_pk + 3), a		; Hyp.cls 6235
            ld hl, 0		; Hyp.cls 6236
            ld (asm_1_4776_n_nt_pk + 4), hl		; Hyp.cls 6237
            ld (asm_1_4776_n_nt_pk + 6), hl		; Hyp.cls 6238
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6239
            ld (asm_1_4776_n_nt_pk + 8), hl		; Hyp.cls 6240
            ld a, 9		; Hyp.cls 6241
            ld hl, #4338            ; C_NETBIND [6242]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6243
            call asm_1_4776_n_nt_go		; Hyp.cls 6244
            ld a, (asm_1_4776_n_sv_tmp + 3)		; Hyp.cls 6245
            or a		; Hyp.cls 6246
            jr nz, asm_1_4776_n_nt_ls_no		; Hyp.cls 6247
            ld a, 3		; Hyp.cls 6248
            ld hl, #4339            ; C_NETLISTEN (the socket: still at nt_pk + 3) [6249]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6250
            call asm_1_4776_n_nt_go		; Hyp.cls 6251
            ld a, (asm_1_4776_n_sv_tmp + 3)		; Hyp.cls 6252
            or a		; Hyp.cls 6253
            jr nz, asm_1_4776_n_nt_ls_no		; Hyp.cls 6254
            ld a, 3		; Hyp.cls 6255
            ld hl, #433A            ; C_NETACCEPT [6256]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6257
            call asm_1_4776_n_nt_go		; Hyp.cls 6258
            ld a, (asm_1_4776_n_sv_tmp + 3)		; Hyp.cls 6259
            or a		; Hyp.cls 6260
            jr nz, asm_1_4776_n_nt_ls_no		; Hyp.cls 6261
            ld a, (asm_1_4776_n_nt_lsk)		; Hyp.cls 6262
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6263
asm_1_4776_n_nt_ls_no:		; Hyp.cls 6264
            ld a, (asm_1_4776_n_nt_lsk)		; Hyp.cls 6265
            call asm_1_4776_n_nt_close		; Hyp.cls 6266
            ld a, 255		; Hyp.cls 6267
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6268
; 36: a connection to listening socket Byte(1) - the M4 made it the connection (status 0): that
; socket's number again; 254 none yet (status 4: waiting), 255 not listening
asm_1_4776_n_nt_acc:		; Hyp.cls 6271
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 6272
            call asm_1_4776_n_nt_ent		; Hyp.cls 6273
            ld de, asm_1_4776_n_sv_tmp		; Hyp.cls 6274
            ld bc, 16		; Hyp.cls 6275
            call asm_1_4776_n_nt_rd		; Hyp.cls 6276
            ld a, (asm_1_4776_n_sv_tmp)		; Hyp.cls 6277
            or a		; Hyp.cls 6278
            jr z, asm_1_4776_n_nt_ac1		; Hyp.cls 6279
            cp 4		; Hyp.cls 6280
            ld a, 254		; Hyp.cls 6281
            jp z, asm_1_4776_n_nt_ret		; Hyp.cls 6282
            ld a, 255		; Hyp.cls 6283
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6284
asm_1_4776_n_nt_ac1:		; Hyp.cls 6285
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 6286
            jp asm_1_4776_n_nt_ret		; Hyp.cls 6287
asm_1_4776_n_nt_lsk:     db 0		; Hyp.cls 6288
; 24: connected to an IP address and port
asm_1_4776_n_nt_conn:		; Hyp.cls 6290
            ld hl, asm_1_4776_n_sv_blk + 1		; Hyp.cls 6291
            ld de, asm_1_4776_n_nt_pk + 3		; Hyp.cls 6292
            ld bc, 7		; Hyp.cls 6293
            ldir		; Hyp.cls 6294
            ld a, 9		; Hyp.cls 6295
            ld hl, #4332            ; C_NETCONNECT [6296]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6297
            call asm_1_4776_n_nt_go		; Hyp.cls 6298
            jp asm_1_4776_n_nt_ans		; Hyp.cls 6299
; 25: bytes sent
asm_1_4776_n_nt_send:		; Hyp.cls 6301
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [6302]
            ld (var_hyp_nta), a		; Hyp.cls 6303
            ld hl, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 6304
            ld a, h		; Hyp.cls 6305
            or a		; Hyp.cls 6306
            jp nz, asm_1_4776_n_sv_err		; Hyp.cls 6307
            ld a, l		; Hyp.cls 6308
            or a		; Hyp.cls 6309
            jp z, asm_1_4776_n_sv_err		; Hyp.cls 6310
            cp 241		; Hyp.cls 6311
            jp nc, asm_1_4776_n_sv_err		; Hyp.cls 6312
            ld (asm_1_4776_n_nt_pk + 4), hl		; Hyp.cls 6313
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 6314
            ld (asm_1_4776_n_nt_pk + 3), a		; Hyp.cls 6315
            ld b, h		; Hyp.cls 6316
            ld c, l		; Hyp.cls 6317
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6318
            ld de, asm_1_4776_n_nt_pk + 6		; Hyp.cls 6319
            call asm_1_4776_n_sv_in		; Hyp.cls 6320
            ld a, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 6321
            add a, 5		; Hyp.cls 6322
            ld hl, #4334            ; C_NETSEND [6323]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6324
            call asm_1_4776_n_nt_go		; Hyp.cls 6325
            jp asm_1_4776_n_nt_ans		; Hyp.cls 6326
; 26: bytes received
asm_1_4776_n_nt_recv:		; Hyp.cls 6328
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [6329]
            ld (var_hyp_nta), a		; Hyp.cls 6330
            ld hl, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 6331
            ld de, 2049		; Hyp.cls 6332
            or a		; Hyp.cls 6333
            sbc hl, de		; Hyp.cls 6334
            jp nc, asm_1_4776_n_sv_err		; Hyp.cls 6335
            ld hl, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 6336
            ld (asm_1_4776_n_nt_pk + 4), hl		; Hyp.cls 6337
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 6338
            ld (asm_1_4776_n_nt_pk + 3), a		; Hyp.cls 6339
            ld a, 5		; Hyp.cls 6340
            ld hl, #4335            ; C_NETRECV [6341]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6342
            call asm_1_4776_n_nt_go		; Hyp.cls 6343
            ld hl, 0		; Hyp.cls 6344
            ld a, (asm_1_4776_n_sv_tmp + 3)		; Hyp.cls 6345
            or a		; Hyp.cls 6346
            jr nz, asm_1_4776_n_nt_rc1		; Hyp.cls 6347
            ld hl, (asm_1_4776_n_sv_tmp + 4)     ; how many (no more than asked for) [6348]
            ld de, (asm_1_4776_n_sv_blk + 4)		; Hyp.cls 6349
            or a		; Hyp.cls 6350
            sbc hl, de		; Hyp.cls 6351
            add hl, de		; Hyp.cls 6352
            jr c, asm_1_4776_n_nt_rc0		; Hyp.cls 6353
            ex de, hl		; Hyp.cls 6354
asm_1_4776_n_nt_rc0:		; Hyp.cls 6355
            ld (asm_1_4776_n_sv_n), hl		; Hyp.cls 6356
            push hl		; Hyp.cls 6357
            ld hl, (asm_1_4776_n_nt_rsp)         ; from the M4's ROM to the slot [6358]
            ld de, 6		; Hyp.cls 6359
            add hl, de		; Hyp.cls 6360
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 6361
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 6362
            ld (asm_1_4776_n_sv_ss), a		; Hyp.cls 6363
            ld a, 3		; Hyp.cls 6364
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 6365
            ld hl, (asm_1_4776_n_sv_blk + 2)		; Hyp.cls 6366
            ld (asm_1_4776_n_sv_da), hl		; Hyp.cls 6367
            xor a		; Hyp.cls 6368
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 6369
            call asm_1_4776_n_sv_copy		; Hyp.cls 6370
            pop hl		; Hyp.cls 6371
asm_1_4776_n_nt_rc1:		; Hyp.cls 6372
            ld (asm_1_4776_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [6373]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 6374
            ld de, 6		; Hyp.cls 6375
            add hl, de		; Hyp.cls 6376
            ex de, hl		; Hyp.cls 6377
            ld hl, asm_1_4776_n_sv_tmp + 4		; Hyp.cls 6378
            ld bc, 2		; Hyp.cls 6379
            call asm_1_4776_n_sv_out		; Hyp.cls 6380
            jp asm_1_4776_n_nt_ans		; Hyp.cls 6381
; nt_chk - Byte(1): a socket of this slot's (else the request fails)
asm_1_4776_n_nt_chk:		; Hyp.cls 6383
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 6384
            cp asm_1_4776_n_NT_N		; Hyp.cls 6385
            jp nc, asm_1_4776_n_nt_chk1		; Hyp.cls 6386
            ld e, a		; Hyp.cls 6387
            ld d, 0		; Hyp.cls 6388
            ld hl, asm_1_4776_n_nt_own		; Hyp.cls 6389
            add hl, de		; Hyp.cls 6390
            ld a, (var_hyp_svc_t)		; Hyp.cls 6391
            cp (hl)		; Hyp.cls 6392
            ret z		; Hyp.cls 6393
            jp asm_1_4776_n_sv_err		; Hyp.cls 6394
asm_1_4776_n_nt_chk1:		; Hyp.cls 6395
            cp 255                  ; (255: the lookup's - 22 only) [6396]
            jp nz, asm_1_4776_n_sv_err		; Hyp.cls 6397
            ld a, b		; Hyp.cls 6398
            cp 22		; Hyp.cls 6399
            ret z		; Hyp.cls 6400
            jp asm_1_4776_n_sv_err		; Hyp.cls 6401
; nt_close - socket A closed (no longer anyone's)
asm_1_4776_n_nt_close:		; Hyp.cls 6403
            ld (asm_1_4776_n_nt_pk + 3), a		; Hyp.cls 6404
            cp asm_1_4776_n_NT_N		; Hyp.cls 6405
            jr nc, asm_1_4776_n_nt_cl1		; Hyp.cls 6406
            ld e, a		; Hyp.cls 6407
            ld d, 0		; Hyp.cls 6408
            ld hl, asm_1_4776_n_nt_own		; Hyp.cls 6409
            add hl, de		; Hyp.cls 6410
            ld (hl), 0		; Hyp.cls 6411
asm_1_4776_n_nt_cl1:		; Hyp.cls 6412
            ld a, 3		; Hyp.cls 6413
            ld hl, #4333            ; C_NETCLOSE [6414]
            call asm_1_4776_n_nt_hdr		; Hyp.cls 6415
; nt_go - the packet at nt_pk to the M4 (its size first); the answer's first 8 bytes to sv_tmp
asm_1_4776_n_nt_go:		; Hyp.cls 6417
            ld hl, asm_1_4776_n_nt_pk		; Hyp.cls 6418
            ld bc, #FE00		; Hyp.cls 6419
            ld d, (hl)		; Hyp.cls 6420
            inc d		; Hyp.cls 6421
asm_1_4776_n_nt_go1:		; Hyp.cls 6422
            inc b		; Hyp.cls 6423
            outi		; Hyp.cls 6424
            dec d		; Hyp.cls 6425
            jr nz, asm_1_4776_n_nt_go1		; Hyp.cls 6426
            ld bc, #FC00		; Hyp.cls 6427
            out (c), c		; Hyp.cls 6428
            ld hl, (asm_1_4776_n_nt_rsp)		; Hyp.cls 6429
            ld de, asm_1_4776_n_sv_tmp		; Hyp.cls 6430
            ld bc, 8		; Hyp.cls 6431
; nt_rd - BC bytes of the M4's ROM from HL to DE (here)
asm_1_4776_n_nt_rd:		; Hyp.cls 6433
            push hl		; Hyp.cls 6434
            push de		; Hyp.cls 6435
            push bc		; Hyp.cls 6436
            ld a, (asm_1_4776_n_nt_rom)		; Hyp.cls 6437
            ld c, a		; Hyp.cls 6438
            call #B90F              ; KL ROM SELECT [6439]
            di		; Hyp.cls 6440
            ld (asm_1_4776_n_nt_old), bc		; Hyp.cls 6441
            pop bc		; Hyp.cls 6442
            pop de		; Hyp.cls 6443
            pop hl		; Hyp.cls 6444
            ld a, h		; Hyp.cls 6445
            or #C0		; Hyp.cls 6446
            ld h, a		; Hyp.cls 6447
            ldir		; Hyp.cls 6448
            ld bc, (asm_1_4776_n_nt_old)		; Hyp.cls 6449
            call #B918              ; KL ROM DESELECT [6450]
            di		; Hyp.cls 6451
            ret		; Hyp.cls 6452
; nt_hdr - the packet's size A, its command HL
asm_1_4776_n_nt_hdr:		; Hyp.cls 6454
            ld (asm_1_4776_n_nt_pk), a		; Hyp.cls 6455
            ld (asm_1_4776_n_nt_pk + 1), hl		; Hyp.cls 6456
            ret		; Hyp.cls 6457
; nt_ent - socket A's 16 bytes in the M4's table: HL (255: the first - the lookup's)
asm_1_4776_n_nt_ent:		; Hyp.cls 6459
            cp 255		; Hyp.cls 6460
            jr nz, asm_1_4776_n_nt_e1		; Hyp.cls 6461
            xor a		; Hyp.cls 6462
asm_1_4776_n_nt_e1:		; Hyp.cls 6463
            ld l, a		; Hyp.cls 6464
            ld h, 0		; Hyp.cls 6465
            add hl, hl		; Hyp.cls 6466
            add hl, hl		; Hyp.cls 6467
            add hl, hl		; Hyp.cls 6468
            add hl, hl		; Hyp.cls 6469
            ld de, (asm_1_4776_n_nt_skt)		; Hyp.cls 6470
            add hl, de		; Hyp.cls 6471
            ret		; Hyp.cls 6472
; nt_m4c - the claim on M4 0 held by C (255 CyborgOS, 0 given back)
asm_1_4776_n_nt_m4c:		; Hyp.cls 6474
            push bc		; Hyp.cls 6475
            ld hl, asm_1_4776_n_sv_blk + 1		; Hyp.cls 6476
            ld (hl), 0		; Hyp.cls 6477
            inc hl		; Hyp.cls 6478
            ld (hl), 'M'		; Hyp.cls 6479
            inc hl		; Hyp.cls 6480
            ld (hl), '4'		; Hyp.cls 6481
            ld b, 6		; Hyp.cls 6482
asm_1_4776_n_nt_m4c1:		; Hyp.cls 6483
            inc hl		; Hyp.cls 6484
            ld (hl), ' '		; Hyp.cls 6485
            djnz asm_1_4776_n_nt_m4c1		; Hyp.cls 6486
            call asm_1_4776_n_cl_find		; Hyp.cls 6487
            pop bc		; Hyp.cls 6488
            jr nz, asm_1_4776_n_nt_m4c2		; Hyp.cls 6489
            ld (hl), c              ; (CyborgOS's now - or no one's) [6490]
            ret		; Hyp.cls 6491
asm_1_4776_n_nt_m4c2:		; Hyp.cls 6492
            ld a, c		; Hyp.cls 6493
            or a		; Hyp.cls 6494
            ret z		; Hyp.cls 6495
            ld hl, asm_1_4776_n_sv_cl            ; into a free record [6496]
            ld de, 10		; Hyp.cls 6497
            ld b, asm_1_4776_n_CL_N		; Hyp.cls 6498
asm_1_4776_n_nt_m4c3:		; Hyp.cls 6499
            ld a, (hl)		; Hyp.cls 6500
            or a		; Hyp.cls 6501
            jr z, asm_1_4776_n_nt_m4c4		; Hyp.cls 6502
            add hl, de		; Hyp.cls 6503
            djnz asm_1_4776_n_nt_m4c3		; Hyp.cls 6504
            ret		; Hyp.cls 6505
asm_1_4776_n_nt_m4c4:		; Hyp.cls 6506
            ld (hl), c		; Hyp.cls 6507
            inc hl		; Hyp.cls 6508
            ex de, hl		; Hyp.cls 6509
            ld hl, asm_1_4776_n_sv_blk + 1		; Hyp.cls 6510
            ld bc, 9		; Hyp.cls 6511
            ldir		; Hyp.cls 6512
            ret		; Hyp.cls 6513
; sv_in - BC bytes from the slot's HL to DE (here, in the service page)
asm_1_4776_n_sv_in:		; Hyp.cls 6515
            ld (asm_1_4776_n_sv_sa), hl		; Hyp.cls 6516
            ld (asm_1_4776_n_sv_da), de		; Hyp.cls 6517
            ld (asm_1_4776_n_sv_n), bc		; Hyp.cls 6518
            ld a, 2		; Hyp.cls 6519
            ld (asm_1_4776_n_sv_sk), a		; Hyp.cls 6520
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6521
            ld (asm_1_4776_n_sv_ss), hl		; Hyp.cls 6522
            ld a, 1		; Hyp.cls 6523
            ld (asm_1_4776_n_sv_dk), a		; Hyp.cls 6524
            ld hl, (var_hyp_svp)		; Hyp.cls 6525
            ld (asm_1_4776_n_sv_ds), hl		; Hyp.cls 6526
            xor a		; Hyp.cls 6527
            ld (asm_1_4776_n_sv_stop), a		; Hyp.cls 6528
            call asm_1_4776_n_sv_copy		; Hyp.cls 6529
            ld a, 2                 ; (the copies to the slot again) [6530]
            ld (asm_1_4776_n_sv_dk), a		; Hyp.cls 6531
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6532
            ld (asm_1_4776_n_sv_ds), hl		; Hyp.cls 6533
            ret		; Hyp.cls 6534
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
asm_1_4776_n_PT_N:       equ 8		; Hyp.cls 6550
asm_1_4776_n_PT_SZ:      equ 140		; Hyp.cls 6551
asm_1_4776_n_sv_port:		; Hyp.cls 6552
            ld (asm_1_4776_n_pt_op), a		; Hyp.cls 6553
            call asm_1_4776_n_pt_find            ; Z: HL = the port named Byte(2-9); pt_fr: a free record (0: none) [6554]
            ld (asm_1_4776_n_pt_rec), hl		; Hyp.cls 6555
            ld a, 0		; Hyp.cls 6556
            jr z, asm_1_4776_n_sp_f		; Hyp.cls 6557
            inc a		; Hyp.cls 6558
asm_1_4776_n_sp_f:		; Hyp.cls 6559
            ld (asm_1_4776_n_pt_has), a          ; 0 there, 1 not [6560]
            ld a, (var_hyp_svc_t)		; Hyp.cls 6561
            ld (asm_1_4776_n_pt_me), a		; Hyp.cls 6562
            ld a, (asm_1_4776_n_sv_blk + 12)     ; the length: 128 at most [6563]
            cp 129		; Hyp.cls 6564
            jr c, asm_1_4776_n_sp_l		; Hyp.cls 6565
            ld a, 128		; Hyp.cls 6566
            ld (asm_1_4776_n_sv_blk + 12), a		; Hyp.cls 6567
asm_1_4776_n_sp_l:		; Hyp.cls 6568
            ld a, (asm_1_4776_n_pt_op)		; Hyp.cls 6569
            cp 28		; Hyp.cls 6570
            jr z, asm_1_4776_n_pt_open		; Hyp.cls 6571
            ld a, (asm_1_4776_n_pt_has)		; Hyp.cls 6572
            or a		; Hyp.cls 6573
            jr nz, asm_1_4776_n_pt_two           ; (no such port) [6574]
            ld hl, (asm_1_4776_n_pt_rec)		; Hyp.cls 6575
            ld a, (asm_1_4776_n_pt_op)		; Hyp.cls 6576
            cp 29		; Hyp.cls 6577
            jr z, asm_1_4776_n_pt_close		; Hyp.cls 6578
            cp 30		; Hyp.cls 6579
            jp z, asm_1_4776_n_pt_call		; Hyp.cls 6580
            cp 31		; Hyp.cls 6581
            jp z, asm_1_4776_n_pt_poll		; Hyp.cls 6582
            cp 32		; Hyp.cls 6583
            jp z, asm_1_4776_n_pt_recv		; Hyp.cls 6584
            jp asm_1_4776_n_pt_reply		; Hyp.cls 6585
asm_1_4776_n_pt_two:		; Hyp.cls 6586
            ld a, 2		; Hyp.cls 6587
            jr asm_1_4776_n_pt_ret		; Hyp.cls 6588
asm_1_4776_n_pt_one:		; Hyp.cls 6589
            ld a, 1		; Hyp.cls 6590
asm_1_4776_n_pt_ret:		; Hyp.cls 6591
            ld sp, (asm_1_4776_n_sv_sp)		; Hyp.cls 6592
            ret		; Hyp.cls 6593
; 28: open
asm_1_4776_n_pt_open:		; Hyp.cls 6595
            ld a, (asm_1_4776_n_pt_has)		; Hyp.cls 6596
            or a		; Hyp.cls 6597
            jr nz, asm_1_4776_n_po_new		; Hyp.cls 6598
            ld hl, (asm_1_4776_n_pt_rec)		; Hyp.cls 6599
            ld a, (asm_1_4776_n_pt_me)		; Hyp.cls 6600
            cp (hl)		; Hyp.cls 6601
            jp z, asm_1_4776_n_sv_ok		; Hyp.cls 6602
            jr asm_1_4776_n_pt_two		; Hyp.cls 6603
asm_1_4776_n_po_new:		; Hyp.cls 6604
            ld hl, (asm_1_4776_n_pt_fr)		; Hyp.cls 6605
            ld a, h		; Hyp.cls 6606
            or l		; Hyp.cls 6607
            jp z, asm_1_4776_n_sv_err		; Hyp.cls 6608
            ld a, (asm_1_4776_n_pt_me)		; Hyp.cls 6609
            ld (hl), a		; Hyp.cls 6610
            inc hl		; Hyp.cls 6611
            ex de, hl		; Hyp.cls 6612
            ld hl, asm_1_4776_n_sv_blk + 2		; Hyp.cls 6613
            ld bc, 8		; Hyp.cls 6614
            ldir		; Hyp.cls 6615
            ex de, hl		; Hyp.cls 6616
            xor a		; Hyp.cls 6617
            ld (hl), a              ; free [6618]
            inc hl		; Hyp.cls 6619
            ld (hl), a              ; no caller [6620]
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6621
; 29: close
asm_1_4776_n_pt_close:		; Hyp.cls 6623
            ld a, (asm_1_4776_n_pt_me)		; Hyp.cls 6624
            cp (hl)		; Hyp.cls 6625
            jr nz, asm_1_4776_n_pt_two		; Hyp.cls 6626
            ld (hl), 0		; Hyp.cls 6627
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6628
; 30: call - the message into the box (the box busy: 1)
asm_1_4776_n_pt_call:		; Hyp.cls 6630
            ld de, 9		; Hyp.cls 6631
            add hl, de		; Hyp.cls 6632
            ld a, (hl)		; Hyp.cls 6633
            or a		; Hyp.cls 6634
            jr nz, asm_1_4776_n_pt_one		; Hyp.cls 6635
            inc hl		; Hyp.cls 6636
            ld a, (asm_1_4776_n_pt_me)		; Hyp.cls 6637
            ld (hl), a              ; the caller [6638]
            inc hl		; Hyp.cls 6639
            ld a, (asm_1_4776_n_sv_blk + 12)		; Hyp.cls 6640
            ld (hl), a              ; the length [6641]
            inc hl		; Hyp.cls 6642
            ex de, hl               ; DE = the box [6643]
            ld c, a		; Hyp.cls 6644
            ld b, 0		; Hyp.cls 6645
            ld a, b		; Hyp.cls 6646
            or c		; Hyp.cls 6647
            jr z, asm_1_4776_n_pc_0		; Hyp.cls 6648
            ld hl, (asm_1_4776_n_sv_blk + 10)		; Hyp.cls 6649
            call asm_1_4776_n_sv_in		; Hyp.cls 6650
asm_1_4776_n_pc_0:		; Hyp.cls 6651
            ld hl, (asm_1_4776_n_pt_rec)		; Hyp.cls 6652
            ld de, 9		; Hyp.cls 6653
            add hl, de		; Hyp.cls 6654
            ld (hl), 1              ; a message in [6655]
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6656
; 31: the answer to this slot's call
asm_1_4776_n_pt_poll:		; Hyp.cls 6658
            ld de, 9		; Hyp.cls 6659
            add hl, de		; Hyp.cls 6660
            ld a, (hl)		; Hyp.cls 6661
            or a		; Hyp.cls 6662
            jp z, asm_1_4776_n_pt_two            ; (no call) [6663]
            inc hl		; Hyp.cls 6664
            ld a, (asm_1_4776_n_pt_me)		; Hyp.cls 6665
            cp (hl)		; Hyp.cls 6666
            jp nz, asm_1_4776_n_pt_two           ; (not this slot's call) [6667]
            dec hl		; Hyp.cls 6668
            ld a, (hl)		; Hyp.cls 6669
            cp 3		; Hyp.cls 6670
            jp nz, asm_1_4776_n_pt_one           ; not answered yet [6671]
            ld (hl), 0              ; the box free again [6672]
            inc hl		; Hyp.cls 6673
            ld (hl), 0		; Hyp.cls 6674
            call asm_1_4776_n_pt_give            ; the answer to the slot, its length to Byte(12) [6675]
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6676
; 32: the server's next message
asm_1_4776_n_pt_recv:		; Hyp.cls 6678
            ld a, (asm_1_4776_n_pt_me)		; Hyp.cls 6679
            cp (hl)		; Hyp.cls 6680
            jp nz, asm_1_4776_n_pt_two		; Hyp.cls 6681
            ld de, 9		; Hyp.cls 6682
            add hl, de		; Hyp.cls 6683
            ld a, (hl)		; Hyp.cls 6684
            cp 1		; Hyp.cls 6685
            jp nz, asm_1_4776_n_pt_one           ; nothing in [6686]
            ld (hl), 2              ; received [6687]
            call asm_1_4776_n_pt_give		; Hyp.cls 6688
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6689
; 33: the server's reply
asm_1_4776_n_pt_reply:		; Hyp.cls 6691
            ld a, (asm_1_4776_n_pt_me)		; Hyp.cls 6692
            cp (hl)		; Hyp.cls 6693
            jp nz, asm_1_4776_n_pt_two		; Hyp.cls 6694
            ld de, 9		; Hyp.cls 6695
            add hl, de		; Hyp.cls 6696
            ld a, (hl)		; Hyp.cls 6697
            cp 2		; Hyp.cls 6698
            jp nz, asm_1_4776_n_pt_two           ; (nothing received to reply to) [6699]
            inc hl		; Hyp.cls 6700
            ld a, (hl)		; Hyp.cls 6701
            dec hl		; Hyp.cls 6702
            or a		; Hyp.cls 6703
            jr nz, asm_1_4776_n_pr_1		; Hyp.cls 6704
            ld (hl), a              ; its caller gone: dropped, the box free [6705]
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6706
asm_1_4776_n_pr_1:		; Hyp.cls 6707
            ld (hl), 3              ; answered [6708]
            inc hl		; Hyp.cls 6709
            inc hl		; Hyp.cls 6710
            ld a, (asm_1_4776_n_sv_blk + 12)		; Hyp.cls 6711
            ld (hl), a		; Hyp.cls 6712
            inc hl		; Hyp.cls 6713
            ex de, hl		; Hyp.cls 6714
            ld c, a		; Hyp.cls 6715
            ld b, 0		; Hyp.cls 6716
            ld a, b		; Hyp.cls 6717
            or c		; Hyp.cls 6718
            jp z, asm_1_4776_n_sv_ok		; Hyp.cls 6719
            ld hl, (asm_1_4776_n_sv_blk + 10)		; Hyp.cls 6720
            call asm_1_4776_n_sv_in		; Hyp.cls 6721
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6722
; 34: port Byte(1) (0-7) - its name to the request's Byte(2-9), its slot to Byte(10) (0: free);
; 255 no such port number (PROBE lists the services with it)
asm_1_4776_n_pt_list:		; Hyp.cls 6725
            ld a, (asm_1_4776_n_sv_blk + 1)		; Hyp.cls 6726
            cp asm_1_4776_n_PT_N		; Hyp.cls 6727
            jp nc, asm_1_4776_n_sv_err		; Hyp.cls 6728
            ld hl, asm_1_4776_n_pt_tab		; Hyp.cls 6729
            ld de, asm_1_4776_n_PT_SZ		; Hyp.cls 6730
            or a		; Hyp.cls 6731
            jr z, asm_1_4776_n_pl_2		; Hyp.cls 6732
            ld b, a		; Hyp.cls 6733
asm_1_4776_n_pl_1:		; Hyp.cls 6734
            add hl, de		; Hyp.cls 6735
            djnz asm_1_4776_n_pl_1		; Hyp.cls 6736
asm_1_4776_n_pl_2:		; Hyp.cls 6737
            ld a, (hl)              ; the slot (0 free) [6738]
            inc hl		; Hyp.cls 6739
            ld de, asm_1_4776_n_sv_rec		; Hyp.cls 6740
            ld bc, 8		; Hyp.cls 6741
            ldir		; Hyp.cls 6742
            ld (de), a		; Hyp.cls 6743
            ld hl, (var_hyp_svc_p)		; Hyp.cls 6744
            ld de, 2		; Hyp.cls 6745
            add hl, de		; Hyp.cls 6746
            ex de, hl		; Hyp.cls 6747
            ld hl, asm_1_4776_n_sv_rec		; Hyp.cls 6748
            ld bc, 9		; Hyp.cls 6749
            call asm_1_4776_n_sv_out		; Hyp.cls 6750
            jp asm_1_4776_n_sv_ok		; Hyp.cls 6751
; pt_give - the port's box (pt_rec) to the slot's Word(10); its length and the caller to the
; request's Byte(12), Byte(13)
asm_1_4776_n_pt_give:		; Hyp.cls 6754
            ld hl, (asm_1_4776_n_pt_rec)		; Hyp.cls 6755
            ld de, 10		; Hyp.cls 6756
            add hl, de		; Hyp.cls 6757
            ld a, (hl)		; Hyp.cls 6758
            ld (asm_1_4776_n_pt_tmp + 1), a      ; the caller [6759]
            inc hl		; Hyp.cls 6760
            ld a, (hl)		; Hyp.cls 6761
            ld (asm_1_4776_n_pt_tmp), a          ; the length [6762]
            inc hl		; Hyp.cls 6763
            ld c, a		; Hyp.cls 6764
            ld b, 0		; Hyp.cls 6765
            or a		; Hyp.cls 6766
            jr z, asm_1_4776_n_pg_0		; Hyp.cls 6767
            ld de, (asm_1_4776_n_sv_blk + 10)		; Hyp.cls 6768
            call asm_1_4776_n_sv_out		; Hyp.cls 6769
asm_1_4776_n_pg_0:		; Hyp.cls 6770
            ld hl, (var_hyp_svc_p)		; Hyp.cls 6771
            ld de, 12		; Hyp.cls 6772
            add hl, de		; Hyp.cls 6773
            ex de, hl		; Hyp.cls 6774
            ld hl, asm_1_4776_n_pt_tmp		; Hyp.cls 6775
            ld bc, 2		; Hyp.cls 6776
            jp asm_1_4776_n_sv_out		; Hyp.cls 6777
; pt_find - Z: HL = the port named sv_blk's Byte(2-9), else NZ; pt_fr: a free record (0 none)
asm_1_4776_n_pt_find:		; Hyp.cls 6779
            ld hl, 0		; Hyp.cls 6780
            ld (asm_1_4776_n_pt_fr), hl		; Hyp.cls 6781
            ld hl, asm_1_4776_n_pt_tab		; Hyp.cls 6782
            ld b, asm_1_4776_n_PT_N		; Hyp.cls 6783
asm_1_4776_n_pf_1:		; Hyp.cls 6784
            ld a, (hl)		; Hyp.cls 6785
            or a		; Hyp.cls 6786
            jr nz, asm_1_4776_n_pf_2		; Hyp.cls 6787
            ld a, (asm_1_4776_n_pt_fr + 1)		; Hyp.cls 6788
            or a		; Hyp.cls 6789
            jr nz, asm_1_4776_n_pf_n		; Hyp.cls 6790
            ld (asm_1_4776_n_pt_fr), hl		; Hyp.cls 6791
            jr asm_1_4776_n_pf_n		; Hyp.cls 6792
asm_1_4776_n_pf_2:		; Hyp.cls 6793
            push hl		; Hyp.cls 6794
            push bc		; Hyp.cls 6795
            inc hl		; Hyp.cls 6796
            ld de, asm_1_4776_n_sv_blk + 2		; Hyp.cls 6797
            ld b, 8		; Hyp.cls 6798
asm_1_4776_n_pf_3:		; Hyp.cls 6799
            ld a, (de)		; Hyp.cls 6800
            cp (hl)		; Hyp.cls 6801
            jr nz, asm_1_4776_n_pf_4		; Hyp.cls 6802
            inc hl		; Hyp.cls 6803
            inc de		; Hyp.cls 6804
            djnz asm_1_4776_n_pf_3		; Hyp.cls 6805
asm_1_4776_n_pf_4:		; Hyp.cls 6806
            pop bc		; Hyp.cls 6807
            pop hl		; Hyp.cls 6808
            ret z		; Hyp.cls 6809
asm_1_4776_n_pf_n:		; Hyp.cls 6810
            ld de, asm_1_4776_n_PT_SZ		; Hyp.cls 6811
            add hl, de		; Hyp.cls 6812
            djnz asm_1_4776_n_pf_1		; Hyp.cls 6813
            or 1		; Hyp.cls 6814
            ret		; Hyp.cls 6815
; pt_free - slot C's ports closed; its calls forgotten (a message not received yet, an answer not
; taken: the box free; one being worked on: its reply dropped). Keeps C
asm_1_4776_n_pt_free:		; Hyp.cls 6818
            ld hl, asm_1_4776_n_pt_tab		; Hyp.cls 6819
            ld b, asm_1_4776_n_PT_N		; Hyp.cls 6820
asm_1_4776_n_pt_fr1:		; Hyp.cls 6821
            ld a, (hl)		; Hyp.cls 6822
            cp c		; Hyp.cls 6823
            jr nz, asm_1_4776_n_pt_fr2		; Hyp.cls 6824
            ld (hl), 0		; Hyp.cls 6825
asm_1_4776_n_pt_fr2:		; Hyp.cls 6826
            push hl		; Hyp.cls 6827
            ld de, 10		; Hyp.cls 6828
            add hl, de		; Hyp.cls 6829
            ld a, (hl)		; Hyp.cls 6830
            cp c		; Hyp.cls 6831
            jr nz, asm_1_4776_n_pt_fr4		; Hyp.cls 6832
            ld (hl), 0              ; no caller [6833]
            dec hl		; Hyp.cls 6834
            ld a, (hl)		; Hyp.cls 6835
            cp 2		; Hyp.cls 6836
            jr z, asm_1_4776_n_pt_fr4            ; (being worked on: its reply dropped then) [6837]
            ld (hl), 0		; Hyp.cls 6838
asm_1_4776_n_pt_fr4:		; Hyp.cls 6839
            pop hl		; Hyp.cls 6840
            ld de, asm_1_4776_n_PT_SZ		; Hyp.cls 6841
            add hl, de		; Hyp.cls 6842
            djnz asm_1_4776_n_pt_fr1		; Hyp.cls 6843
            ret		; Hyp.cls 6844
asm_1_4776_n_pt_op:      db 0		; Hyp.cls 6845
asm_1_4776_n_pt_has:     db 0		; Hyp.cls 6846
asm_1_4776_n_pt_me:      db 0		; Hyp.cls 6847
asm_1_4776_n_pt_rec:     dw 0		; Hyp.cls 6848
asm_1_4776_n_pt_fr:      dw 0		; Hyp.cls 6849
asm_1_4776_n_pt_tmp:     dw 0		; Hyp.cls 6850
asm_1_4776_n_nt_rom:     db 255		; Hyp.cls 6851
asm_1_4776_n_nt_old:     dw 0		; Hyp.cls 6852
asm_1_4776_n_nt_rsp:     dw 0		; Hyp.cls 6853
asm_1_4776_n_nt_skt:     dw 0		; Hyp.cls 6854
asm_1_4776_n_nt_own:     ds asm_1_4776_n_NT_N		; Hyp.cls 6855
asm_1_4776_n_sv_sp:      dw 0		; Hyp.cls 6856
asm_1_4776_n_sv_n:       dw 0		; Hyp.cls 6857
asm_1_4776_n_sv_c:       dw 0		; Hyp.cls 6858
asm_1_4776_n_sv_sk:      db 0		; Hyp.cls 6859
asm_1_4776_n_sv_ss:      dw 0		; Hyp.cls 6860
asm_1_4776_n_sv_sa:      dw 0		; Hyp.cls 6861
asm_1_4776_n_sv_dk:      db 0		; Hyp.cls 6862
asm_1_4776_n_sv_ds:      dw 0		; Hyp.cls 6863
asm_1_4776_n_sv_da:      dw 0		; Hyp.cls 6864
asm_1_4776_n_sv_stop:    db 0		; Hyp.cls 6865
asm_1_4776_n_sv_tj:      db 0		; Hyp.cls 6866
asm_1_4776_n_sv_tn:      db 0		; Hyp.cls 6867
asm_1_4776_n_sv_tsg:     dw 0		; Hyp.cls 6868
asm_1_4776_n_sv_blk:     ds 16		; Hyp.cls 6869
asm_1_4776_n_sv_tmp:     ds 16		; Hyp.cls 6870
asm_1_4776_n_sv_rec:     ds 128		; Hyp.cls 6871
asm_1_4776_n_sv_cl:      ds asm_1_4776_n_CL_N * 10            ; the claims (16-19; table 4) [6872]
asm_1_4776_n_nt_pk:      ds 256                  ; a packet to the M4 (21-27) [6873]
asm_1_4776_n_pt_tab:     ds asm_1_4776_n_PT_N * asm_1_4776_n_PT_SZ         ; the ports (28-33) [6874]
asm_1_4776_n_sv_end:		; Hyp.cls 6875
            ASSERT asm_1_4776_n_sv_end <= #8000, "the service page's code"		; Hyp.cls 6876
			ENDM
ntc_sa1_ed = 64		; Option Memory Safe #0040-#3F7F: used up to here (the rest of it is ordinary memory)
ntc_sa2_ed = 32768		; Option Memory Safe #8000-#A2FF: used up to here (the rest of it is ordinary memory)
ntc_pl = 0		; the Safe range the part in hand went into (0: none had the room)
ntc_oos = 0		; 1 = out of safe memory: said once
; ============================================================
; NTC program - generated by NTC BASIC (VB style BASIC to NTC)
; platform: cpcfw (Amstrad CPC - firmware text and keys), starts in normal mode
; ============================================================

			DEVICE AMSTRADCPC6128		; for SAVEAMSDOS at the end
			org #0040

NTC_TERM	equ 0		; Option Terminal: 0 none, 1 VT52, 2 ANSI, 3 ADM-3A, 4 Televideo (CP/M)
NTC_TERM_RT	equ 0		; 1: the program calls StdIO.SetTerminal (the terminal is chosen while it runs)
NTC_STRMAX	equ 72		; the longest string (library buffers, temps)
NTC_MEMBANKS	equ 64		; Option Memory: the most 64K banks the Memory class looks for
NTC_ROMENABLE	equ 1		; Option RomEnable (cpcfw, cpcmin): the start code starts the ROMs
NTC_ROMLIB	equ 0		; 1 = the library is the keyword ROM (Library: ROM; ntcRomAsm builds it)
NTC_WINHOLE	equ 1		; 1 = the program is built round an Option Reserve range over the window #4000-#7FFF
NTC_WINPAGED	equ 0		; 1 = page 0 code may sit under the window (Option Memory Paged, not Reserved): the Memory class never hands out page 1 (main RAM's own #4000-#7FFF) when the code reaches past #4000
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
			ld sp, main_thread
			ret

ntc_fb = $		; the fill starts here, once the safe memory has its parts
			IF ($ > 64) && ($ < 16256)
ntc_sa1_ed = $		; (the start code is in this Safe range)
			ENDIF
			IF ($ > 32768) && ($ < 41728)
ntc_sa2_ed = $		; (the start code is in this Safe range)
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg1_e - ntc_rg1 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg1_e - ntc_rg1 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_usedriver fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg1:
; @@npart Option Class Safe: p_hyp_usedriver@@

; sub usedriver (normal mode)

p_hyp_usedriver:

			; Hyp.cls 68: dxb = b
			dw kw_vtov, var_hyp_usedriver_b, var_hyp_dxb

			; Hyp.cls 69: #asm
			dw asm_1_69_n
			dw p_hyp_usedriver_r

ntc_rg1_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg2_e - ntc_rg2 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg2_e - ntc_rg2 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_claimpage fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg2:
; @@npart Option Class Safe: p_hyp_claimpage@@

; function claimpage (normal mode)

p_hyp_claimpage:

			; Hyp.cls 79: #asm
			dw asm_1_79_n
			dw p_hyp_claimpage_r

ntc_rg2_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg3_e - ntc_rg3 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg3_e - ntc_rg3 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_conclear fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg3:
; @@npart Option Class Safe: p_hyp_conclear@@

; sub conclear (normal mode)

p_hyp_conclear:

			; Hyp.cls 127: #asm
			dw asm_1_127_n
			dw p_hyp_conclear_r

ntc_rg3_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg4_e - ntc_rg4 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg4_e - ntc_rg4 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_con fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg4:
; @@npart Option Class Safe: p_hyp_con@@

; sub con (normal mode)

p_hyp_con:

			; Hyp.cls 323: #asm
			dw asm_1_323_n
			dw p_hyp_con_r

ntc_rg4_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg5_e - ntc_rg5 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg5_e - ntc_rg5 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_say fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg5:
; @@npart Option Class Safe: p_hyp_say@@

; sub say (normal mode)

p_hyp_say:

			; Hyp.cls 1559: #asm
			dw asm_1_1559_n
			dw p_hyp_say_r

ntc_rg5_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg6_e - ntc_rg6 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg6_e - ntc_rg6 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_scr fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg6:
; @@npart Option Class Safe: p_hyp_scr@@

; function scr (normal mode)

p_hyp_scr:

			; Hyp.cls 1688: #asm
			dw asm_1_1688_n
			dw p_hyp_scr_r

ntc_rg6_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg7_e - ntc_rg7 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg7_e - ntc_rg7 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_inks fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg7:
; @@npart Option Class Safe: p_hyp_inks@@

; sub inks (normal mode)

p_hyp_inks:

			; Hyp.cls 1818: #asm
			dw asm_1_1818_n
			dw p_hyp_inks_r

ntc_rg7_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg8_e - ntc_rg8 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg8_e - ntc_rg8 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_keyrep fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg8:
; @@npart Option Class Safe: p_hyp_keyrep@@

; sub keyrep (normal mode)

p_hyp_keyrep:

			; Hyp.cls 1879: #asm
			dw asm_1_1879_n
			dw p_hyp_keyrep_r

ntc_rg8_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg9_e - ntc_rg9 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg9_e - ntc_rg9 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_reply fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg9:
; @@npart Option Class Safe: p_hyp_reply@@

; sub reply (normal mode)

p_hyp_reply:

			; Hyp.cls 1925: ra = a : rhl = hl
			dw kw_vtov, var_hyp_reply_a, var_hyp_ra
			dw kw_vtov, var_hyp_reply_hl, var_hyp_rhl
			dw p_hyp_reply_r

ntc_rg9_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg10_e - ntc_rg10 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg10_e - ntc_rg10 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_fn fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg10:
; @@npart Option Class Safe: p_hyp_fn@@

; function fn (normal mode)

p_hyp_fn:

			; Hyp.cls 1929: Fn = rfn And 255
			dw kw_andvl, var_hyp_rfn, 255, var_hyp_fn_fn
			dw p_hyp_fn_r

ntc_rg10_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg11_e - ntc_rg11 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg11_e - ntc_rg11 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_arg fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg11:
; @@npart Option Class Safe: p_hyp_arg@@

; function arg (normal mode)

p_hyp_arg:

			; Hyp.cls 1933: Arg = rde
			dw kw_vtov, var_hyp_rde, var_hyp_arg_arg
			dw p_hyp_arg_r

ntc_rg11_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg12_e - ntc_rg12 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg12_e - ntc_rg12 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_count fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg12:
; @@npart Option Class Safe: p_hyp_count@@

; function count (normal mode)

p_hyp_count:

			; Hyp.cls 1938: Count = rcnt
			dw kw_vtov, var_hyp_rcnt, var_hyp_count_count
			dw p_hyp_count_r

ntc_rg12_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg13_e - ntc_rg13 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg13_e - ntc_rg13 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_go fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg13:
; @@npart Option Class Safe: p_hyp_go@@

; function go (normal mode)

p_hyp_go:

			; Hyp.cls 2028: #asm
			dw asm_1_2028_n
			dw p_hyp_go_r

ntc_rg13_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg14_e - ntc_rg14 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg14_e - ntc_rg14 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_goinit fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg14:
; @@npart Option Class Safe: p_hyp_goinit@@

; sub goinit (normal mode)

p_hyp_goinit:

			; Hyp.cls 2125: gsg = v
			dw kw_vtov, var_hyp_goinit_v, var_hyp_gsg
			dw p_hyp_goinit_r

ntc_rg14_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg15_e - ntc_rg15 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg15_e - ntc_rg15 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_src fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg15:
; @@npart Option Class Safe: p_hyp_src@@

; function src (normal mode)

p_hyp_src:

			; Hyp.cls 2130: Src = rsrc
			dw kw_vtov, var_hyp_rsrc, var_hyp_src_src
			dw p_hyp_src_r

ntc_rg15_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg16_e - ntc_rg16 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg16_e - ntc_rg16 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_replye fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg16:
; @@npart Option Class Safe: p_hyp_replye@@

; sub replye (normal mode)

p_hyp_replye:

			; Hyp.cls 2135: rclr = e
			dw kw_vtov, var_hyp_replye_e, var_hyp_rclr
			dw p_hyp_replye_r

ntc_rg16_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg17_e - ntc_rg17 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg17_e - ntc_rg17 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_vdu fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg17:
; @@npart Option Class Safe: p_hyp_vdu@@

; sub vdu (normal mode)

p_hyp_vdu:

			; Hyp.cls 2874: #asm
			dw asm_1_2874_n
			dw p_hyp_vdu_r

ntc_rg17_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg18_e - ntc_rg18 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg18_e - ntc_rg18 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_filecall fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg18:
; @@npart Option Class Safe: p_hyp_filecall@@

; function filecall (normal mode)

p_hyp_filecall:

			; Hyp.cls 2910: #asm
			dw asm_1_2910_n
			dw p_hyp_filecall_r

ntc_rg18_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg19_e - ntc_rg19 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg19_e - ntc_rg19 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_fileowns fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg19:
; @@npart Option Class Safe: p_hyp_fileowns@@

; function fileowns (normal mode)

p_hyp_fileowns:

			; Hyp.cls 4578: FileOwns = (fin = slot) Or (fout = slot)
			dw kw_cpeqvv, var_hyp_fin, var_hyp_fileowns_slot
			dw kw_ftov, tmp0
			dw kw_cpeqvv, var_hyp_fout, var_hyp_fileowns_slot
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, var_hyp_fileowns_fileowns
			dw p_hyp_fileowns_r

ntc_rg19_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg20_e - ntc_rg20 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg20_e - ntc_rg20 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_fileshut fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg20:
; @@npart Option Class Safe: p_hyp_fileshut@@

; sub fileshut (normal mode)

p_hyp_fileshut:

			; Hyp.cls 4583: #asm
			dw asm_1_4583_n
			dw p_hyp_fileshut_r

ntc_rg20_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg21_e - ntc_rg21 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg21_e - ntc_rg21 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_svcvars fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg21:
; @@npart Option Class Safe: p_hyp_svcvars@@

; sub svcvars (normal mode)

p_hyp_svcvars:

			; Hyp.cls 4764: svst = vst : svsg = vsg : svns = vns : svfr = vfr : svdp = vdp
			dw kw_vtov, var_hyp_svcvars_vst, var_hyp_svst
			dw kw_vtov, var_hyp_svcvars_vsg, var_hyp_svsg
			dw kw_vtov, var_hyp_svcvars_vns, var_hyp_svns
			dw kw_vtov, var_hyp_svcvars_vfr, var_hyp_svfr
			dw kw_vtov, var_hyp_svcvars_vdp, var_hyp_svdp
			dw p_hyp_svcvars_r

ntc_rg21_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg22_e - ntc_rg22 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg22_e - ntc_rg22 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_bootdrive fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg22:
; @@npart Option Class Safe: p_hyp_bootdrive@@

; sub bootdrive (normal mode)

p_hyp_bootdrive:

			; Hyp.cls 4769: svbd = d : svdv = vdv                         ' (and the slots' drives, dv(): 20/7)
			dw kw_vtov, var_hyp_bootdrive_d, var_hyp_svbd
			dw kw_vtov, var_hyp_bootdrive_vdv, var_hyp_svdv
			dw p_hyp_bootdrive_r

ntc_rg22_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg23_e - ntc_rg23 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg23_e - ntc_rg23 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_svc fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg23:
; @@npart Option Class Safe: p_hyp_svc@@

; function svc (normal mode)

p_hyp_svc:

			; Hyp.cls 4776: #asm
			dw asm_1_4776_n
			dw p_hyp_svc_r

ntc_rg23_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg24_e - ntc_rg24 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg24_e - ntc_rg24 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hyp_drive fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg24:
; @@npart Option Class Safe: p_hyp_drive@@

; function drive (normal mode)

p_hyp_drive:

			; Hyp.cls 6890: #asm
			dw asm_1_6890_n
			dw p_hyp_drive_r

ntc_rg24_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg25_e - ntc_rg25 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg25_e - ntc_rg25 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hot_speed fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg25:
; @@npart Option Class Safe: p_hot_speed@@

; sub speed (normal mode)

p_hot_speed:

			; Hot.cls 20: If f < 1 Then f = 1
			dw kw_scpltvl, var_hot_speed_f, 1
			dw kw_goto_iffalse_n, if74_1
			dw kw_ltov, 1, var_hot_speed_f
if74_1:

			; Hot.cls 21: If f > 40 Then f = 40
			dw kw_scpgtvl, var_hot_speed_f, 40
			dw kw_goto_iffalse_n, if75_1
			dw kw_ltov, 40, var_hot_speed_f
if75_1:

			; Hot.cls 22: dbl = DOUBLE * f
			dw kw_mulvl, var_hot_speed_f, 15, var_hot_dbl
			dw p_hot_speed_r

ntc_rg25_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg26_e - ntc_rg26 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg26_e - ntc_rg26 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hot_slots fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg26:
; @@npart Option Class Safe: p_hot_slots@@

; sub slots (normal mode)

p_hot_slots:

			; Hot.cls 26: ns = n
ntc_rf10:
			dw kw_vtov, 0, var_hot_ns
			dw p_hot_slots_r

ntc_rg26_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg27_e - ntc_rg27 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg27_e - ntc_rg27 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hot_tick fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg27:
; @@npart Option Class Safe: p_hot_tick@@

; sub tick (normal mode)

p_hot_tick:

			; Hot.cls 30: Dim k As Integer

			; Hot.cls 31: ctl = Keys.Down(Keys.KeyControl)
			dw fn_keys_down, lit_23, var_hot_ctl

			; Hot.cls 32: If ctl Then
			dw kw_goto_ifzero_n, var_hot_ctl, if76_1

			; Hot.cls 33: If Keys.Down(64) Then k = 1
			dw fn_keys_down, lit_64, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if77_1
			dw kw_ltov, 1, var_hot_tick_k
if77_1:

			; Hot.cls 34: If Keys.Down(65) Then k = 2
			dw fn_keys_down, lit_65, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if78_1
			dw kw_ltov, 2, var_hot_tick_k
if78_1:

			; Hot.cls 35: If Keys.Down(57) Then k = 3
			dw fn_keys_down, lit_57, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if79_1
			dw kw_ltov, 3, var_hot_tick_k
if79_1:

			; Hot.cls 36: If Keys.Down(56) Then k = 4
			dw fn_keys_down, lit_56, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if80_1
			dw kw_ltov, 4, var_hot_tick_k
if80_1:

			; Hot.cls 37: If Keys.Down(49) Then k = 5
			dw fn_keys_down, lit_49, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if81_1
			dw kw_ltov, 5, var_hot_tick_k
if81_1:

			; Hot.cls 38: If Keys.Down(48) Then k = 6
			dw fn_keys_down, lit_48, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if82_1
			dw kw_ltov, 6, var_hot_tick_k
if82_1:

			; Hot.cls 39: If Keys.Down(41) Then k = 7
			dw fn_keys_down, lit_41, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if83_1
			dw kw_ltov, 7, var_hot_tick_k
if83_1:

			; Hot.cls 40: If Keys.Down(40) Then k = 8
			dw fn_keys_down, lit_40, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if84_1
			dw kw_ltov, 8, var_hot_tick_k
if84_1:

			; Hot.cls 41: If Keys.Down(33) Then k = 9
			dw fn_keys_down, lit_33, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if85_1
			dw kw_ltov, 9, var_hot_tick_k
if85_1:

			; Hot.cls 42: If Keys.Down(32) Then k = 10
			dw fn_keys_down, lit_32, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if86_1
			dw kw_ltov, 10, var_hot_tick_k
if86_1:

			; Hot.cls 43: If Keys.Down(Keys.KeyEsc) Then k = TOPKEY
			dw fn_keys_down, lit_66, var_keys_down_down
			dw kw_goto_ifzero_n, var_keys_down_down, if87_1
			dw kw_ltov, 99, var_hot_tick_k
if87_1:

			; Hot.cls 44: End If
if76_1:

			; Hot.cls 45: If k <> 0 And k <> last Then
			dw kw_cpnevl, var_hot_tick_k, 0
			dw kw_ftov, tmp6
			dw kw_cpnevv, var_hot_tick_k, var_hot_last
			dw kw_ftov, tmp7
			dw kw_andvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if88_1

			; Hot.cls 46: If k = TOPKEY Or ns <= 10 Then
			dw kw_cpeqvl, var_hot_tick_k, 99
			dw kw_ftov, tmp6
			dw kw_scplevl, var_hot_ns, 10
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if89_1

			; Hot.cls 47: If one <> 0 Then one = 0
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if90_1
			dw kw_ztov, var_hot_one
if90_1:

			; Hot.cls 48: pend = k                          ' at once (no double taps to wait for)
			dw kw_vtov, var_hot_tick_k, var_hot_pend

			; Hot.cls 49: ElseIf one = k Then
			dw if89_e_go
if89_1:
			dw kw_cpeqvv, var_hot_one, var_hot_tick_k
			dw kw_goto_iffalse_n, if89_2

			; Hot.cls 50: one = 0
			dw kw_ztov, var_hot_one

			; Hot.cls 51: If k + 10 <= ns Then pend = k + 10 Else pend = k  ' the second press: slot 11-20
			dw kw_addl, var_hot_tick_k, 10, tmp6
			dw kw_scplevv, tmp6, var_hot_ns
			dw kw_goto_iffalse_n, if91_1
			dw kw_addl, var_hot_tick_k, 10, var_hot_pend
			dw if89_e_go
if91_1:
			dw kw_vtov, var_hot_tick_k, var_hot_pend
if91_e:

			; Hot.cls 52: Else
			dw if89_e_go
if89_2:

			; Hot.cls 53: If one <> 0 Then pend = one       ' another number: the waiting one counts now
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if92_1
			dw kw_vtov, var_hot_one, var_hot_pend
if92_1:

			; Hot.cls 54: one = k : age = 0
			dw kw_vtov, var_hot_tick_k, var_hot_one
			dw kw_ztov, var_hot_age

			; Hot.cls 55: End If
if89_e:

			; Hot.cls 56: End If
if88_1:

			; Hot.cls 57: If one <> 0 Then
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if93_1

			; Hot.cls 58: age = age + 1
			dw kw_inc, var_hot_age

			; Hot.cls 59: If dbl = 0 Then dbl = DOUBLE
			dw kw_cpeqvl, var_hot_dbl, 0
			dw kw_goto_iffalse_n, if94_1
			dw kw_ltov, 15, var_hot_dbl
if94_1:

			; Hot.cls 60: If age > dbl Or ctl = 0 Then pend = one : one = 0       ' no second press (or Control let go)
			dw kw_scpgtvv, var_hot_age, var_hot_dbl
			dw kw_ftov, tmp6
			dw kw_cpeqvl, var_hot_ctl, 0
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if95_1
			dw kw_vtov, var_hot_one, var_hot_pend
			dw kw_ztov, var_hot_one
if95_1:

			; Hot.cls 61: End If
if93_1:

			; Hot.cls 62: last = k
			dw kw_vtov, var_hot_tick_k, var_hot_last
			dw p_hot_tick_r

ntc_rg27_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg28_e - ntc_rg28 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg28_e - ntc_rg28 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hot_take fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg28:
; @@npart Option Class Safe: p_hot_take@@

; function take (normal mode)

p_hot_take:

			; Hot.cls 66: Take = pend
			dw kw_vtov, var_hot_pend, var_hot_take_take

			; Hot.cls 67: pend = 0
			dw kw_ztov, var_hot_pend
			dw p_hot_take_r

ntc_rg28_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg29_e - ntc_rg29 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg29_e - ntc_rg29 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hot_control fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg29:
; @@npart Option Class Safe: p_hot_control@@

; function control (normal mode)

p_hot_control:

			; Hot.cls 72: Control = ctl
			dw kw_vtov, var_hot_ctl, var_hot_control_control
			dw p_hot_control_r

ntc_rg29_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg30_e - ntc_rg30 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg30_e - ntc_rg30 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_hot_held fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg30:
; @@npart Option Class Safe: p_hot_held@@

; function held (normal mode)

p_hot_held:

			; Hot.cls 78: Held = last
			dw kw_vtov, var_hot_last, var_hot_held_held
			dw p_hot_held_r

ntc_rg30_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg31_e - ntc_rg31 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg31_e - ntc_rg31 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_v9_probe fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg31:
; @@npart Option Class Safe: p_v9_probe@@

; function probe (normal mode)

p_v9_probe:

			; V9.cls 30: #asm
			dw asm_5_30_n
			dw p_v9_probe_r

ntc_rg31_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
ntc_pl = 0
			IF (ntc_pl == 0) && (ntc_sa1_ed + ntc_rg32_e - ntc_rg32 <= 16256)	; fwdref-ok
ntc_pl = 1
			org ntc_sa1_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_sa2_ed + ntc_rg32_e - ntc_rg32 <= 41728)	; fwdref-ok
ntc_pl = 2
			org ntc_sa2_ed
			ENDIF
			IF (ntc_pl == 0) && (ntc_oos == 0)
ntc_oos = 1
			ASSERT 0, "Option Class Safe: p_v9_init fits in no Option Memory Safe range (#0040-#3F7F, #8000-#A2FF) - make one bigger, or add one"
			ENDIF
ntc_rg32:
; @@npart Option Class Safe: p_v9_init@@

; sub init (normal mode)

p_v9_init:

			; V9.cls 68: #asm
			dw asm_5_68_n
			dw p_v9_init_r

ntc_rg32_e:
			IF ntc_pl == 1
ntc_sa1_ed = $
			ENDIF
			IF ntc_pl == 2
ntc_sa2_ed = $
			ENDIF
			org ntc_fb		; the fill: from the bottom
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg33_e - ntc_rg33 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg33_e - ntc_rg33 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg33_e - ntc_rg33 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg33:
; ============================================================
; Main Thread
; ============================================================

main_thread:
			dw kw_bssinit, ntc_bss, ntc_bss_size		; the arrays: do they fit, clear them

			; Main.bas 76: Mode 2
			dw kw_model, 2

			; Main.bas 77: #asm
			dw asm_0_77_n

			; Main.bas 84: Hyp.Vdu 0                         ' the firmware's text off (TXT VDU DISABLE): AMSDOS says "NAME.CYB not
			dw p_hyp_vdu_c, lit_0

			; Main.bas 86: Poke &HBE78, &HFF                 ' AMSDOS's disc error messages off: with AMSDOS in (UniDOS's DFA:/DFB:)
			dw kw_ltolptr8, 255, -16776

			; Main.bas 89: k = Memory.Banks()
			dw fn_memory_banks, var_k

			; Main.bas 90: If k < 4 Then Hyp.Vdu 1 : Print "CyborgOS needs 320K (a 256K expansion) or more" : End
			dw kw_scpltvl, var_k, 4
			dw kw_goto_iffalse_n, if1_1
			dw p_hyp_vdu_c, lit_1
			dw kw_printstrvar, str0
			dw kw_printnl
			dw kw_printnl0
			dw kw_printstrvar, str1
			dw kw_waitkey
			dw kw_stop
if1_1:

			; Main.bas 91: ns = k \ 2                                      ' half the banks are slots (the first bank never:
			dw kw_divvl, var_k, 2, var_ns

			; Main.bas 92: If ns > MAXS Then ns = MAXS                     ' its pages are the hypervisor's)
			dw kw_scpgtvl, var_ns, 20
			dw kw_goto_iffalse_n, if2_1
			dw kw_ltov, 20, var_ns
if2_1:

			; Main.bas 93: Hot.Slots ns                                    ' (more than 10: Control + a number twice is 11-20)
			dw p_hot_slots_c, var_ns

			; Main.bas 97: i = Memory.AllocPage(Memory.TypeUser)           ' (page 1)
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 98: hp = Memory.AllocPage(Memory.TypeUser)          ' bank 1's page 0 (C4): the font, the bank image ...
			dw fn_memory_allocpage, lit_85, var_hp

			; Main.bas 99: Memory.SelectPage hp
			dw fn_memory_selectpage, var_hp, var_memory_selectpage_selectpage

			; Main.bas 100: Hyp.UsePage                                     ' (its RAM setting, for Hyp.FileCall)
			dw fn_hyp_usepage

			; Main.bas 101: Hyp.FontInit                                    ' (the font into it, at #5000)
			dw fn_hyp_fontinit

			; Main.bas 102: For i = 0 To 767                                ' characters 160-255 blank until LANG gives them (HFONT2)
			dw kw_ztov, var_i
for3_t:

			; Main.bas 103: Memory.WriteByte Hyp.FarPtr(hp, Hyp.HFONT2 + i), 0
			dw fn_hyp_farptr, var_hp, var_i, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 104: Next
			dw kw_next1l_n, var_i, 767, for3_t
for3_e:

			; Main.bas 105: i = Memory.AllocPage(Memory.TypeUser)           ' bank 1's page 1 (C5): the services (Hyp.Svc: BDOS
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 106: Memory.SelectPage i                             ' 131 ops 10-15), out of main RAM
			dw fn_memory_selectpage, var_i, var_memory_selectpage_selectpage

			; Main.bas 107: Hyp.UseSvc
			dw fn_hyp_usesvc

			; Main.bas 108: Hyp.SvcVars VarPtr(st), VarPtr(sg), VarPtr(ns), VarPtr(front), VarPtr(dp)
			dw p_hyp_svcvars_c, vp_arr_st, vp_arr_sg, vp_var_ns, vp_var_front, vp_var_dp

			; Main.bas 109: i = Hyp.FileCall(99, 0, 0, 0, 0, 0, VarPtr(rb))  ' (the bank image and FileCall's page code into it,
			dw p_hyp_filecall_c, lit_99, lit_0, lit_0, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 112: i = Hyp.Svc(0, 0, 0, VarPtr(rb))                ' (the services' code into the service page: #6000 on)
			dw p_hyp_svc_c, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_i

			; Main.bas 113: mz = 0
			dw kw_ztov, var_mz

			; Main.bas 114: If ProbeDiscs() = 0 And Memory.Banks() >= 8 Then mz = -1   ' no RAM discs survived a reset: the kernel makes Z
			dw p_probediscs_c
			dw kw_vtov, var_probediscs_probediscs, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_ftov, tmp0
			dw fn_memory_banks, var_memory_banks_banks
			dw kw_vtov, var_memory_banks_banks, tmp1
			dw kw_scpgevl, tmp1, 8
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if4_1
			dw kw_ltov, -1, var_mz
if4_1:

			; Main.bas 118: For i = 0 To ns                                 ' the kernel's bank (0), then the slots'
			dw kw_ztov, var_i
			dw kw_vtov, var_ns, for5_l
			dw kw_forupv_n, var_i, for5_l, for5_e
for5_t:

			; Main.bas 119: bk(i) = Memory.AllocBank()
			dw fn_memory_allocbank, var_memory_allocbank_allocbank
			dw kw_aset, arr_bk, var_i, var_memory_allocbank_allocbank

			; Main.bas 120: If bk(i) = 0 Then ns = i - 1 : Exit For         ' (no whole bank left: that many slots)
			dw kw_aget, arr_bk, var_i, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if6_1
			dw kw_addl, var_i, -1, var_ns
			dw for5_e_go
if6_1:

			; Main.bas 121: Memory.SelectPage Memory.BankPage(bk(i), 0)
			dw kw_aget, arr_bk, var_i, tmp0
			dw p_memory_bankpage_c, tmp0, lit_0
			dw kw_vtov, var_memory_bankpage_bankpage, tmp0
			dw fn_memory_selectpage, tmp0, var_memory_selectpage_selectpage

			; Main.bas 122: sg(i) = Hyp.Setting()
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_aset, arr_sg, var_i, var_hyp_setting_setting

			; Main.bas 123: wp(i) = (sg(i) And &HFFF8) Or 7                ' its page 3 (#C000-#FFFF: OBUF, the console) in the window
			dw kw_aget, arr_sg, var_i, tmp1
			dw kw_andvl, tmp1, -8, tmp1
			dw kw_orvl, tmp1, 7, tmp1
			dw kw_aset, arr_wp, var_i, tmp1

			; Main.bas 124: For k = 0 To 3
			dw kw_ztov, var_k
for7_t:

			; Main.bas 125: bpg(i * 4 + k) = Memory.BankPage(bk(i), k)
			dw kw_4x, var_i, tmp0
			dw kw_add, tmp0, var_k, tmp0
			dw kw_aget, arr_bk, var_i, tmp1
			dw p_memory_bankpage_c, tmp1, var_k
			dw kw_aset, arr_bpg, tmp0, var_memory_bankpage_bankpage

			; Main.bas 126: Next
			dw kw_next1l_n, var_k, 3, for7_t
for7_e:

			; Main.bas 127: If i > 0 Then Hyp.ConClear wp(i)               ' its console area cleared once (Z80: the window as it was after; not the kernel's)
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if8_1
			dw kw_aget, arr_wp, var_i, tmp0
			dw p_hyp_conclear_c, tmp0
if8_1:

			; Main.bas 133: Next
			dw kw_next1v_n, var_i, for5_l, for5_t
for5_e:

			; Main.bas 134: kwp = wp(0)
			dw kw_vtov, arr_wp, var_kwp

			; Main.bas 137: a = ""
			dw kw_strcpy, var_a, str2

			; Main.bas 138: If Peek(&HBE80) = 67 And Peek(&HBE81) = 89 And Peek(&HBE82) = 66 And Peek(&HBE83) = 32 Then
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
			dw kw_goto_ifzero_n, tmp0, if9_1

			; Main.bas 139: i = &HBE84
			dw kw_ltov, -16764, var_i

			; Main.bas 140: Do While Peek(i) <> 0 And i < &HBEC0
do10_t:
			dw kw_vptrtov8, var_i, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_i, -16704
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do10_e

			; Main.bas 141: a = a + Chr$(Peek(i))
			dw kw_vptrtov8, var_i, tmp1
			dw kw_strchr, stmp1, tmp1
			dw kw_strcat, var_a, stmp1

			; Main.bas 142: i = i + 1
			dw kw_inc, var_i

			; Main.bas 143: Loop
			dw do10_t_go
do10_e:

			; Main.bas 144: a = UCase$(a)
			dw kw_strucase, var_a, var_a

			; Main.bas 145: End If
if9_1:

			; Main.bas 146: i = InStr(a, " KEYREP ")
			dw kw_strinstr, lit_1, var_a, str3, var_i

			; Main.bas 147: If i > 0 Then
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if11_1

			; Main.bas 148: k = Val(Mid$(a, i + 8))
			dw kw_addl, var_i, 8, tmp1
			dw kw_strmid, stmp0, var_a, tmp1, lit_255
			dw kw_strval, stmp0, var_k

			; Main.bas 149: If k > 1 Then Hyp.KeyRep k : Hot.Speed k             ' (the double tap's time too: real time, not ticks)
			dw kw_scpgtvl, var_k, 1
			dw kw_goto_iffalse_n, if12_1
			dw p_hyp_keyrep_c, var_k
			dw p_hot_speed_c, var_k
if12_1:

			; Main.bas 150: End If
if11_1:

			; Main.bas 151: If InStr(a, " NOV9990") = 0 Then               ' a V9990 (the Powergraph, an MSX card through AMSDAP at
			dw kw_strinstr, lit_1, var_a, str4, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if13_1

			; Main.bas 152: If V9.Probe() Then V9.Init 1                  ' &FF60): the console on it (V9.cls: B3, 80 x 26, PAL)
			dw p_v9_probe_c
			dw kw_goto_ifzero_n, var_v9_probe_probe, if14_1
			dw p_v9_init_c, lit_1
if14_1:

			; Main.bas 153: End If
if13_1:

			; Main.bas 154: bd = 65                                         ' the boot drive: "CYB d" (A without it)
			dw kw_ltov, 65, var_bd

			; Main.bas 155: If a <> "" Then bd = Asc(a)
			dw kw_strcmpne, var_a, str2
			dw kw_goto_iffalse_n, if15_1
			dw kw_strasc, var_a, var_bd
if15_1:

			; Main.bas 170: Hyp.BootDrive bd, VarPtr(dv)                    ' (the boot drive known first: its files' names go without "A:" - the M4)
			dw p_hyp_bootdrive_c, var_bd, vp_arr_dv

			; Main.bas 171: i = Hyp.Drive(bd)
			dw p_hyp_drive_c, var_bd
			dw kw_vtov, var_hyp_drive_drive, var_i

			; Main.bas 172: dn = "KERNEL.CYB"
			dw kw_strcpy, var_dn, str5

			; Main.bas 173: If Hyp.FileCall(100, VarPtr(dn), 0, 0, Len(dn), 0, 0) <> 0 Then
			dw kw_strlen, var_dn, tmp4
			dw p_hyp_filecall_c, lit_100, vp_var_dn, lit_0, lit_0, tmp4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if16_1

			; Main.bas 174: Hyp.Vdu 1 : Mode 1
			dw p_hyp_vdu_c, lit_1
			dw kw_model, 1

			; Main.bas 175: Print "CyborgOS: no KERNEL.CYB on "; Chr$(bd); ":"
			dw kw_strchr, stmp0, var_bd
			dw kw_printstrvar, str6
			dw kw_printstrvar, stmp0
			dw kw_printstrvar, str7
			dw kw_printnl

			; Main.bas 176: End
			dw kw_printnl0
			dw kw_printstrvar, str1
			dw kw_waitkey
			dw kw_stop

			; Main.bas 177: End If
if16_1:

			; Main.bas 178: stamp = BankStamp()                               ' (the bank image's: REVIVE takes a bank DUMP wrote only from this build)
			dw p_bankstamp_c
			dw kw_vtov, var_bankstamp_bankstamp, var_stamp

			; Main.bas 179: Install 0
			dw p_install_c, lit_0

			; Main.bas 180: i = Hyp.FileCall(103, KB - &H100, 0, sg(0), &H100, 0, VarPtr(rb))   ' (#0100 to its block)
			dw p_hyp_filecall_c, lit_103, lit_m4864, lit_0, arr_sg, lit_256, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 181: i = Hyp.FileCall(102, 0, 0, 0, 0, 0, 0)
			dw p_hyp_filecall_c, lit_102, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 182: Launch 0
			dw p_launch_c, lit_0

			; Main.bas 183: Memory.WriteByte Far(0, &H80), 0                ' (no command tail)
			dw p_far_c, lit_0, lit_128
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 188: Hyp.GoInit VarPtr(sg)
			dw p_hyp_goinit_c, vp_arr_sg

			; Main.bas 189: Hyp.Reply 0, 0
			dw p_hyp_reply_c, lit_0, lit_0

			; Main.bas 190: Hyp.ReplyE 0
			dw p_hyp_replye_c, lit_0

			; Main.bas 191: k = sg(0)
			dw kw_vtov, arr_sg, var_k

			; Main.bas 192: Do
do17_t:

			; Main.bas 193: k = Hyp.Go(k)
			dw p_hyp_go_c, var_k
			dw kw_vtov, var_hyp_go_go, var_k

			; Main.bas 194: i = Hyp.Src()
			dw p_hyp_src_c
			dw kw_vtov, var_hyp_src_src, var_i

			; Main.bas 195: If k = 1 Then
			dw kw_cpeqvl, var_k, 1
			dw kw_goto_iffalse_n, if18_1

			; Main.bas 196: If i = 0 Then
			dw kw_cpeqvl, var_i, 0
			dw kw_goto_iffalse_n, if19_1

			; Main.bas 197: KCall
			dw p_kcall_c

			; Main.bas 198: Else
			dw if18_e_go
if19_1:

			; Main.bas 199: SlotCall i
			dw p_slotcall_c, var_i

			; Main.bas 200: End If
if19_e:

			; Main.bas 201: Else
			dw if18_e_go
if18_1:

			; Main.bas 202: Hyp.ReplyE 0                  ' (a visit: Hot ran at this loop's safe points - back to the visitor)
			dw p_hyp_replye_c, lit_0

			; Main.bas 203: End If
if18_e:

			; Main.bas 204: k = sg(i)
			dw kw_aget, arr_sg, var_i, var_k

			; Main.bas 205: Loop
			dw do17_t_go
do17_e:
			dw kw_printnl0
			dw kw_printstrvar, str1
			dw kw_waitkey
			dw kw_stop

ntc_rg33_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg34_e - ntc_rg34 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg34_e - ntc_rg34 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg34_e - ntc_rg34 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg34:
; ============================================================
; sub kcall (normal mode)
; ============================================================

p_kcall:

			; Main.bas 209: Dim c As Integer

			; Main.bas 210: c = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, var_kcall_c

			; Main.bas 211: If c > 0 Then KShow c
			dw kw_scpgtvl, var_kcall_c, 0
			dw kw_goto_iffalse_n, if20_1
			dw p_kshow_c, var_kcall_c
if20_1:

			; Main.bas 212: c = Hyp.Fn()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_kcall_c

			; Main.bas 213: Hyp.Reply 0, 0
			dw p_hyp_reply_c, lit_0, lit_0

			; Main.bas 214: Hyp.ReplyE 1
			dw p_hyp_replye_c, lit_1

			; Main.bas 215: If c = 132 Then
			dw kw_cpeqvl, var_kcall_c, 132
			dw kw_goto_iffalse_n, if21_1

			; Main.bas 216: Serve
			dw p_serve_c

			; Main.bas 217: ElseIf c = 0 Then
			dw if21_e_go
if21_1:
			dw kw_cpeqvl, var_kcall_c, 0
			dw kw_goto_iffalse_n, if21_2

			; Main.bas 218: Quit -1                       ' (the kernel ended: a fault in it)
			dw p_quit_c, lit_m1

			; Main.bas 219: ElseIf c <> 128 And c <> 129 Then
			dw if21_e_go
if21_2:
			dw kw_cpnevl, var_kcall_c, 128
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_kcall_c, 129
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if21_3

			; Main.bas 220: Hyp.Reply 255, 255
			dw p_hyp_reply_c, lit_255, lit_255

			; Main.bas 221: End If
if21_3:
if21_e:
			dw p_kcall_r

ntc_rg34_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg35_e - ntc_rg35 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg35_e - ntc_rg35 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg35_e - ntc_rg35 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg35:
; ============================================================
; sub slotcall (normal mode)
; ============================================================

p_slotcall:

			; Main.bas 227: Dim c As Integer

			; Main.bas 228: c = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, var_slotcall_c

			; Main.bas 229: Hyp.ReplyE 0
			dw p_hyp_replye_c, lit_0

			; Main.bas 230: If c > 0 Then
			dw kw_scpgtvl, var_slotcall_c, 0
			dw kw_goto_iffalse_n, if22_1

			; Main.bas 231: Hyp.Con wp(t), 0, c, IIf(t = front, 1, 0)    ' straight from the bank
			dw kw_aget, arr_wp, var_slotcall_t, tmp0
			dw kw_cpeqvv, var_slotcall_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch23_0
			dw kw_ltov, 1, tmp3
			dw ch23_e_go
ch23_0:
			dw kw_ztov, tmp3
			dw ch23_e_go
ch23_1:
			dw kw_ztov, tmp3
ch23_e:
			dw p_hyp_con_c, tmp0, lit_0, var_slotcall_c, tmp3

			; Main.bas 232: cnc(t) = cnc(t) + c
			dw kw_aget, arr_cnc, var_slotcall_t, tmp1
			dw kw_add, tmp1, var_slotcall_c, tmp1
			dw kw_aset, arr_cnc, var_slotcall_t, tmp1

			; Main.bas 233: Hyp.ReplyE 1
			dw p_hyp_replye_c, lit_1

			; Main.bas 234: End If
if22_1:

			; Main.bas 235: cnb(t) = cnb(t) + 1
			dw kw_aget, arr_cnb, var_slotcall_t, tmp1
			dw kw_inc, tmp1
			dw kw_aset, arr_cnb, var_slotcall_t, tmp1

			; Main.bas 236: OwnCall t
			dw p_owncall_c, var_slotcall_t

			; Main.bas 237: If cw = 1 Then ca = 255                         ' (not C0's: the route sends it to the kernel)
			dw kw_cpeqvl, var_cw, 1
			dw kw_goto_iffalse_n, if24_1
			dw kw_ltov, 255, var_ca
if24_1:

			; Main.bas 238: Hyp.Reply ca, ca
			dw p_hyp_reply_c, var_ca, var_ca
			dw p_slotcall_r

ntc_rg35_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg36_e - ntc_rg36 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg36_e - ntc_rg36 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg36_e - ntc_rg36 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg36:
; ============================================================
; sub serve (normal mode)
; ============================================================

p_serve:

			; Main.bas 244: Dim t As Integer, c As Integer

			; Main.bas 245: KIn
			dw fn_kin

			; Main.bas 246: t = kw(1)
			dw kw_vtov, arr_kw+2, var_serve_t

			; Main.bas 247: Select Case kw(0)                               ' (the op: the kernel's word, high byte 0)
			dw kw_vtov, arr_kw, var_serve___sel25

			; Main.bas 248: Case 22                                       ' HOT w (once a pass of the kernel's loop)
			dw kw_cpeqvl, var_serve___sel25, 22
			dw kw_goto_iffalse_n, sel25_1
sel25_b1:

			; Main.bas 256: kw(8) = Hot.Take()
			dw p_hot_take_c
			dw kw_vtov, var_hot_take_take, arr_kw+16

			; Main.bas 257: If kw(8) = 0 And t <> 0 Then kw(9) = Inkey : kw(10) = Hot.Control() : kw(11) = Hot.Held()
			dw kw_cpeqvl, arr_kw+16, 0
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_serve_t, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, sel25_e
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, arr_kw+18
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, arr_kw+20
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, arr_kw+22
if26_1:

			; Main.bas 258: Case 1
			dw sel25_e_go
sel25_1:
			dw kw_cpeqvl, var_serve___sel25, 1
			dw kw_goto_iffalse_n, sel25_2
sel25_b2:

			; Main.bas 259: kw(8) = Memory.ReadByte(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, arr_kw+16

			; Main.bas 260: Case 2
			dw sel25_e_go
sel25_2:
			dw kw_cpeqvl, var_serve___sel25, 2
			dw kw_goto_iffalse_n, sel25_3
sel25_b3:

			; Main.bas 261: Memory.WriteByte Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, arr_kw+6

			; Main.bas 262: Case 7                                        ' CON t n f
			dw sel25_e_go
sel25_3:
			dw kw_cpeqvl, var_serve___sel25, 7
			dw kw_goto_iffalse_n, sel25_4
sel25_b4:

			; Main.bas 263: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 264: Hyp.Con wp(t), VarPtr(kd), kw(2), kw(3)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, vp_arr_kd, arr_kw+4, arr_kw+6

			; Main.bas 265: Case 32
			dw sel25_e_go
sel25_4:
			dw kw_cpeqvl, var_serve___sel25, 32
			dw kw_goto_iffalse_n, sel25_5
sel25_b5:

			; Main.bas 266: kw(8) = Inkey : kw(9) = Hot.Control() : kw(10) = Hot.Held()
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, arr_kw+16
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, arr_kw+18
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, arr_kw+20

			; Main.bas 267: Case 3
			dw sel25_e_go
sel25_5:
			dw kw_cpeqvl, var_serve___sel25, 3
			dw kw_goto_iffalse_n, sel25_6
sel25_b6:

			; Main.bas 268: kw(8) = Memory.ReadWord(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readword, ltmp0, arr_kw+16

			; Main.bas 269: Case 4
			dw sel25_e_go
sel25_6:
			dw kw_cpeqvl, var_serve___sel25, 4
			dw kw_goto_iffalse_n, sel25_7
sel25_b7:

			; Main.bas 270: Memory.WriteWord Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, arr_kw+6

			; Main.bas 271: Case 5                                        ' TOSLOT t a n
			dw sel25_e_go
sel25_7:
			dw kw_cpeqvl, var_serve___sel25, 5
			dw kw_goto_iffalse_n, sel25_8
sel25_b8:

			; Main.bas 272: KDIn VarPtr(kd), kw(3)
			dw p_kdin_c, vp_arr_kd, arr_kw+6

			; Main.bas 273: Memory.Copy NearP(VarPtr(kd)), Far(t, kw(2)), kw(3)
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 274: Case 6                                        ' FROMSLOT t a n
			dw sel25_e_go
sel25_8:
			dw kw_cpeqvl, var_serve___sel25, 6
			dw kw_goto_iffalse_n, sel25_9
sel25_b9:

			; Main.bas 275: Memory.Copy Far(t, kw(2)), NearP(VarPtr(kd)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 276: KDOut VarPtr(kd), kw(3)
			dw p_kdout_c, vp_arr_kd, arr_kw+6

			; Main.bas 277: Case 8
			dw sel25_e_go
sel25_9:
			dw kw_cpeqvl, var_serve___sel25, 8
			dw kw_goto_iffalse_n, sel25_10
sel25_b10:

			; Main.bas 278: Hyp.Con wp(t), kw(2), kw(3), kw(4)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, arr_kw+4, arr_kw+6, arr_kw+8

			; Main.bas 279: Case 9
			dw sel25_e_go
sel25_10:
			dw kw_cpeqvl, var_serve___sel25, 9
			dw kw_goto_iffalse_n, sel25_11
sel25_b11:

			; Main.bas 280: kw(8) = Hyp.Scr(t, kw(2))
			dw p_hyp_scr_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_hyp_scr_scr, arr_kw+16

			; Main.bas 281: Case 13                                       ' FILE f x t d
			dw sel25_e_go
sel25_11:
			dw kw_cpeqvl, var_serve___sel25, 13
			dw kw_goto_iffalse_n, sel25_12
sel25_b12:

			; Main.bas 282: If t = 100 Then
			dw kw_cpeqvl, var_serve_t, 100
			dw kw_goto_iffalse_n, if27_1

			; Main.bas 283: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 284: kw(8) = Hyp.FileCall(100, VarPtr(kd), 0, 0, kw(2), 0, 0)
			dw p_hyp_filecall_c, lit_100, vp_arr_kd, lit_0, lit_0, arr_kw+4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 285: KDOut VarPtr(kd), kw(2)                  ' (NAME.CYB not there, NAME.COM: the name back)
			dw p_kdout_c, vp_arr_kd, arr_kw+4

			; Main.bas 286: ElseIf t >= 100 Then
			dw sel25_e_go
if27_1:
			dw kw_scpgevl, var_serve_t, 100
			dw kw_goto_iffalse_n, if27_2

			; Main.bas 287: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), kw(4), 0, VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, arr_kw+8, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 288: Else
			dw sel25_e_go
if27_2:

			; Main.bas 289: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), dm(kw(3)), dv(kw(3)), VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw kw_aget, arr_dm, arr_kw+6, tmp4
			dw kw_aget, arr_dv, arr_kw+6, tmp5
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 290: End If
if27_e:

			; Main.bas 291: Case 14
			dw sel25_e_go
sel25_12:
			dw kw_cpeqvl, var_serve___sel25, 14
			dw kw_goto_iffalse_n, sel25_13
sel25_b13:

			; Main.bas 292: kw(8) = Hyp.Drive(t)
			dw p_hyp_drive_c, var_serve_t
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 293: Case 28
			dw sel25_e_go
sel25_13:
			dw kw_cpeqvl, var_serve___sel25, 28
			dw kw_goto_iffalse_n, sel25_14
sel25_b14:

			; Main.bas 294: kw(8) = dv(t)
			dw kw_aget, arr_dv, var_serve_t, arr_kw+16

			; Main.bas 295: Case 29
			dw sel25_e_go
sel25_14:
			dw kw_cpeqvl, var_serve___sel25, 29
			dw kw_goto_iffalse_n, sel25_15
sel25_b15:

			; Main.bas 296: dv(t) = kw(2)
			dw kw_aset, arr_dv, var_serve_t, arr_kw+4

			; Main.bas 297: Case 31                                       ' OWNDRIVE t
			dw sel25_e_go
sel25_15:
			dw kw_cpeqvl, var_serve___sel25, 31
			dw kw_goto_iffalse_n, sel25_16
sel25_b16:

			; Main.bas 298: If dv(t) = 0 Then dv(t) = bd
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if28_1
			dw kw_aset, arr_dv, var_serve_t, var_bd
if28_1:

			; Main.bas 299: kw(8) = Hyp.Drive(dv(t))
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw p_hyp_drive_c, tmp0
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 300: Case 16
			dw sel25_e_go
sel25_16:
			dw kw_cpeqvl, var_serve___sel25, 16
			dw kw_goto_iffalse_n, sel25_17
sel25_b17:

			; Main.bas 301: kw(8) = Hyp.Svc(t, kw(2), sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_serve_t, tmp2
			dw p_hyp_svc_c, var_serve_t, arr_kw+4, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, arr_kw+16

			; Main.bas 302: Case 11                                       ' SAY n col row
			dw sel25_e_go
sel25_17:
			dw kw_cpeqvl, var_serve___sel25, 11
			dw kw_goto_iffalse_n, sel25_18
sel25_b18:

			; Main.bas 303: KDIn VarPtr(kd), t
			dw p_kdin_c, vp_arr_kd, var_serve_t

			; Main.bas 304: Hyp.Say VarPtr(kd), t, kw(2), kw(3)
			dw p_hyp_say_c, vp_arr_kd, var_serve_t, arr_kw+4, arr_kw+6

			; Main.bas 305: Case 10
			dw sel25_e_go
sel25_18:
			dw kw_cpeqvl, var_serve___sel25, 10
			dw kw_goto_iffalse_n, sel25_19
sel25_b19:

			; Main.bas 306: Hyp.Inks t, kw(2), kw(3)
			dw p_hyp_inks_c, var_serve_t, arr_kw+4, arr_kw+6

			; Main.bas 307: Case 23
			dw sel25_e_go
sel25_19:
			dw kw_cpeqvl, var_serve___sel25, 23
			dw kw_goto_iffalse_n, sel25_20
sel25_b20:

			; Main.bas 308: Frame
			dw kw_frame

			; Main.bas 309: Case 24
			dw sel25_e_go
sel25_20:
			dw kw_cpeqvl, var_serve___sel25, 24
			dw kw_goto_iffalse_n, sel25_21
sel25_b21:

			; Main.bas 310: st(t) = kw(2)
			dw kw_aset, arr_st, var_serve_t, arr_kw+4

			; Main.bas 311: Case 25
			dw sel25_e_go
sel25_21:
			dw kw_cpeqvl, var_serve___sel25, 25
			dw kw_goto_iffalse_n, sel25_22
sel25_b22:

			; Main.bas 312: front = t
			dw kw_vtov, var_serve_t, var_front

			; Main.bas 313: Case 19
			dw sel25_e_go
sel25_22:
			dw kw_cpeqvl, var_serve___sel25, 19
			dw kw_goto_iffalse_n, sel25_23
sel25_b23:

			; Main.bas 314: Install t
			dw p_install_c, var_serve_t

			; Main.bas 315: Case 30
			dw sel25_e_go
sel25_23:
			dw kw_cpeqvl, var_serve___sel25, 30
			dw kw_goto_iffalse_n, sel25_24
sel25_b24:

			; Main.bas 316: Launch t
			dw p_launch_c, var_serve_t

			; Main.bas 317: Case 15
			dw sel25_e_go
sel25_24:
			dw kw_cpeqvl, var_serve___sel25, 15
			dw kw_goto_iffalse_n, sel25_25
sel25_b25:

			; Main.bas 318: Hyp.FileShut t
			dw p_hyp_fileshut_c, var_serve_t

			; Main.bas 319: c = Hyp.Svc(t, 0, 0, VarPtr(rb))           ' its claims freed (the service page)
			dw p_hyp_svc_c, var_serve_t, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_serve_c

			; Main.bas 320: Case 17
			dw sel25_e_go
sel25_25:
			dw kw_cpeqvl, var_serve___sel25, 17
			dw kw_goto_iffalse_n, sel25_26
sel25_b26:

			; Main.bas 321: kw(8) = RamDisc(t, kw(2))
			dw p_ramdisc_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_ramdisc_ramdisc, arr_kw+16

			; Main.bas 322: Case 18
			dw sel25_e_go
sel25_26:
			dw kw_cpeqvl, var_serve___sel25, 18
			dw kw_goto_iffalse_n, sel25_27
sel25_b27:

			; Main.bas 323: kw(8) = StoreSize(t, kw(2))
			dw p_storesize_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_storesize_storesize, arr_kw+16

			; Main.bas 324: Case 43                                       ' PAGE p: p 0 a free page for the kernel's lists (r0 its number, 0 none),
			dw sel25_e_go
sel25_27:
			dw kw_cpeqvl, var_serve___sel25, 43
			dw kw_goto_iffalse_n, sel25_28
sel25_b28:

			; Main.bas 325: If kw(2) = 0 Then kw(8) = Memory.AllocPage(Memory.TypeUser) Else kw(8) = Memory.FreePage(kw(2))   ' else page p given back
			dw kw_cpeqvl, arr_kw+4, 0
			dw kw_goto_iffalse_n, if29_1
			dw fn_memory_allocpage, lit_85, arr_kw+16
			dw sel25_e_go
if29_1:
			dw fn_memory_freepage, arr_kw+4, arr_kw+16
if29_e:

			; Main.bas 326: Case 44, 45                                   ' COPY (44: page p at o to slot t at a; 45: the other way): n bytes (1K at
			dw sel25_e_go
sel25_28:
			dw kw_cpeqvl, var_serve___sel25, 44
			dw kw_goto_iftrue_n, sel25_b29
			dw kw_cpeqvl, var_serve___sel25, 45
			dw kw_goto_iffalse_n, sel25_29
sel25_b29:

			; Main.bas 327: c = (kw(1) \ 32) And &H3FF                  ' most) - p1 = t + 32 * n (t 0: the kernel's bank), p2 p, p3 o, p4 a
			dw kw_divvl, arr_kw+2, 32, tmp0
			dw kw_andvl, tmp0, 1023, var_serve_c

			; Main.bas 328: If c = 0 Then c = 1024
			dw kw_cpeqvl, var_serve_c, 0
			dw kw_goto_iffalse_n, if30_1
			dw kw_ltov, 1024, var_serve_c
if30_1:

			; Main.bas 329: t = kw(1) And 31
			dw kw_andvl, arr_kw+2, 31, var_serve_t

			; Main.bas 330: If kw(0) = 44 Then                          ' read: the page -> the slot (Memory.Copy is src, dst, n)
			dw kw_cpeqvl, arr_kw, 44
			dw kw_goto_iffalse_n, if31_1

			; Main.bas 331: Memory.Copy Hyp.FarPtr(kw(2), kw(3)), Far(t, kw(4)), c
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 332: Else                                        ' write: the slot -> the page
			dw sel25_e_go
if31_1:

			; Main.bas 333: Memory.Copy Far(t, kw(4)), Hyp.FarPtr(kw(2), kw(3)), c
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 334: End If
if31_e:

			; Main.bas 335: Case 20                                       ' MEMINFO
			dw sel25_e_go
sel25_29:
			dw kw_cpeqvl, var_serve___sel25, 20
			dw kw_goto_iffalse_n, sel25_30
sel25_b30:

			; Main.bas 336: kw(8) = Memory.TableEnd() : kw(9) = Memory.Top() : kw(10) = Memory.Pages()
			dw fn_memory_tableend, arr_kw+16
			dw fn_memory_top, arr_kw+18
			dw fn_memory_pages, arr_kw+20

			; Main.bas 337: kw(11) = Memory.RamSize() : kw(12) = Memory.FreePages()
			dw fn_memory_ramsize, arr_kw+22
			dw fn_memory_freepages, arr_kw+24

			; Main.bas 338: kw(13) = Memory.PagesCut()                  ' (pages NTC's runtime left out so their tables fit: MEM)
			dw p_memory_pagescut_c
			dw kw_vtov, var_memory_pagescut_pagescut, arr_kw+26

			; Main.bas 339: Case 21                                       ' MEMMAP p
			dw sel25_e_go
sel25_30:
			dw kw_cpeqvl, var_serve___sel25, 21
			dw kw_goto_iffalse_n, sel25_31
sel25_b31:

			; Main.bas 340: en = Memory.Map(t, 32)
			dw fn_memory_map, var_serve_t, lit_32, var_memory_map_map
			dw kw_strcpy, var_en, var_memory_map_map

			; Main.bas 341: kw(8) = Len(en)
			dw kw_strlen, var_en, arr_kw+16

			; Main.bas 342: KDOut VarPtr(en), Len(en)
			dw kw_strlen, var_en, tmp1
			dw p_kdout_c, vp_var_en, tmp1

			; Main.bas 343: Case 26                                       ' BOOT
			dw sel25_e_go
sel25_31:
			dw kw_cpeqvl, var_serve___sel25, 26
			dw kw_goto_iffalse_n, sel25_32
sel25_b32:

			; Main.bas 344: kw(8) = ns : kw(9) = bd : kw(10) = 0 : kw(11) = mz : kw(12) = 70 : kw(13) = 0
			dw kw_vtov, var_ns, arr_kw+16
			dw kw_vtov, var_bd, arr_kw+18
			dw kw_ztov, arr_kw+20
			dw kw_vtov, var_mz, arr_kw+22
			dw kw_ltov, 70, arr_kw+24
			dw kw_ztov, arr_kw+26

			; Main.bas 345: Case 33                                       ' BOOTDONE
			dw sel25_e_go
sel25_32:
			dw kw_cpeqvl, var_serve___sel25, 33
			dw kw_goto_iffalse_n, sel25_33
sel25_b33:

			; Main.bas 346: Hyp.BootDrive bd, VarPtr(dv)                ' (the services' 20/6 and 20/7: CD's checks)
			dw p_hyp_bootdrive_c, var_bd, vp_arr_dv

			; Main.bas 347: kw(8) = bd
			dw kw_vtov, var_bd, arr_kw+16

			; Main.bas 348: kw(9) = IIf(Keys.Down(Keys.KeyShift), 1, 0)  ' (Shift held: no AUTOEXEC)
			dw fn_keys_down, lit_21, var_keys_down_down
			dw kw_vtov, var_keys_down_down, tmp0
			dw kw_goto_ifzero_n, tmp0, ch32_0
			dw kw_ltov, 1, arr_kw+18
			dw sel25_e_go
ch32_0:
			dw kw_ztov, arr_kw+18
			dw sel25_e_go
ch32_1:
			dw kw_ztov, arr_kw+18
ch32_e:

			; Main.bas 349: Case 35                                       ' CONO t n: n characters at slot t's OBUF to its console
			dw sel25_e_go
sel25_33:
			dw kw_cpeqvl, var_serve___sel25, 35
			dw kw_goto_iffalse_n, sel25_34
sel25_b34:

			; Main.bas 350: Hyp.Con wp(t), 0, kw(2), IIf(t = front, 1, 0)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw kw_cpeqvv, var_serve_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch33_0
			dw kw_ltov, 1, tmp3
			dw ch33_e_go
ch33_0:
			dw kw_ztov, tmp3
			dw ch33_e_go
ch33_1:
			dw kw_ztov, tmp3
ch33_e:
			dw p_hyp_con_c, tmp0, lit_0, arr_kw+4, tmp3

			; Main.bas 351: Case 36                                       ' SG t: slot t's RAM setting (the kernel runs it)
			dw sel25_e_go
sel25_34:
			dw kw_cpeqvl, var_serve___sel25, 36
			dw kw_goto_iffalse_n, sel25_35
sel25_b35:

			; Main.bas 352: kw(8) = sg(t)
			dw kw_aget, arr_sg, var_serve_t, arr_kw+16

			; Main.bas 353: Case 34                                       ' STATS t: the calls and characters C0 answered for it
			dw sel25_e_go
sel25_35:
			dw kw_cpeqvl, var_serve___sel25, 34
			dw kw_goto_iffalse_n, sel25_36
sel25_b36:

			; Main.bas 354: kw(8) = cnb(t) : kw(9) = cnc(t) : cnb(t) = 0 : cnc(t) = 0
			dw kw_aget, arr_cnb, var_serve_t, arr_kw+16
			dw kw_aget, arr_cnc, var_serve_t, arr_kw+18
			dw kw_asetl, arr_cnb, var_serve_t, 0
			dw kw_asetl, arr_cnc, var_serve_t, 0

			; Main.bas 355: Case 27
			dw sel25_e_go
sel25_36:
			dw kw_cpeqvl, var_serve___sel25, 27
			dw kw_goto_iffalse_n, sel25_37
sel25_b37:

			; Main.bas 356: Quit t
			dw p_quit_c, var_serve_t

			; Main.bas 357: Case 37                                       ' SLOT t g v: r0 its DMA, r1 True when it has a file open,
			dw sel25_e_go
sel25_37:
			dw kw_cpeqvl, var_serve___sel25, 37
			dw kw_goto_iffalse_n, sel25_38
sel25_b38:

			; Main.bas 358: If kw(2) = 1 Then dm(t) = kw(3)             ' r2 the build's stamp (DUMP / REVIVE); g 1: its DMA = v, 3:
			dw kw_cpeqvl, arr_kw+4, 1
			dw kw_goto_iffalse_n, if34_1
			dw kw_aset, arr_dm, var_serve_t, arr_kw+6
if34_1:

			; Main.bas 359: If kw(2) = 3 Then SlotKeep t                ' its own words kept (the scrollback's, #FF20-#FF27), 2: its
			dw kw_cpeqvl, arr_kw+4, 3
			dw kw_goto_iffalse_n, if35_1
			dw p_slotkeep_c, var_serve_t
if35_1:

			; Main.bas 360: If kw(2) = 2 Then SlotBack t                ' bank made its own again after REVIVE wrote a dumped one
			dw kw_cpeqvl, arr_kw+4, 2
			dw kw_goto_iffalse_n, if36_1
			dw p_slotback_c, var_serve_t
if36_1:

			; Main.bas 361: kw(8) = dm(t) : kw(9) = Hyp.FileOwns(t) : kw(10) = stamp
			dw kw_aget, arr_dm, var_serve_t, arr_kw+16
			dw p_hyp_fileowns_c, var_serve_t
			dw kw_vtov, var_hyp_fileowns_fileowns, arr_kw+18
			dw kw_vtov, var_stamp, arr_kw+20

			; Main.bas 362: End Select
sel25_38:
sel25_e:

			; Main.bas 363: kw(15) = Ticks
			dw kw_ticks, tmp0
			dw kw_vtov, tmp0, arr_kw+30

			; Main.bas 364: KOut
			dw fn_kout
			dw p_serve_r

ntc_rg36_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg37_e - ntc_rg37 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg37_e - ntc_rg37 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg37_e - ntc_rg37 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg37:
; ============================================================
; sub kdin (normal mode)
; ============================================================

p_kdin:

			; Main.bas 397: #asm
			dw asm_0_397_n
			dw p_kdin_r

ntc_rg37_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg38_e - ntc_rg38 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg38_e - ntc_rg38 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg38_e - ntc_rg38 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg38:
; ============================================================
; sub kdout (normal mode)
; ============================================================

p_kdout:

			; Main.bas 417: #asm
			dw asm_0_417_n
			dw p_kdout_r

ntc_rg38_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg39_e - ntc_rg39 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg39_e - ntc_rg39 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg39_e - ntc_rg39 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg39:
; ============================================================
; sub kshow (normal mode)
; ============================================================

p_kshow:

			; Main.bas 436: Dim t As Integer

			; Main.bas 437: t = front
			dw kw_vtov, var_front, var_kshow_t

			; Main.bas 438: If t = 0 Then t = 1
			dw kw_cpeqvl, var_kshow_t, 0
			dw kw_goto_iffalse_n, if37_1
			dw kw_ltov, 1, var_kshow_t
if37_1:

			; Main.bas 439: Memory.Copy Far(0, Hyp.OBUF), NearP(VarPtr(kd)), n
			dw p_far_c, lit_0, lit_m2560
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
ntc_rf1:
			dw fn_memory_copy, ltmp0, ltmp1, 0, var_memory_copy_copy

			; Main.bas 440: Hyp.Con wp(t), VarPtr(kd), n, IIf(t = front, 1, 0)
			dw kw_aget, arr_wp, var_kshow_t, tmp0
			dw kw_cpeqvv, var_kshow_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch38_0
			dw kw_ltov, 1, tmp3
			dw ch38_e_go
ch38_0:
			dw kw_ztov, tmp3
			dw ch38_e_go
ch38_1:
			dw kw_ztov, tmp3
ch38_e:
ntc_rf2:
			dw p_hyp_con_c, tmp0, vp_arr_kd, 0, tmp3
			dw p_kshow_r

ntc_rg39_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg40_e - ntc_rg40 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg40_e - ntc_rg40 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg40_e - ntc_rg40 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg40:
; ============================================================
; sub quit (normal mode)
; ============================================================

p_quit:

			; Main.bas 445: i = Hyp.Scr(0, 2)               ' the CRTC as the firmware has it (80 x 25)
			dw p_hyp_scr_c, lit_0, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_i

			; Main.bas 446: Hyp.Vdu 1
			dw p_hyp_vdu_c, lit_1

			; Main.bas 447: Mode 1
			dw kw_model, 1

			; Main.bas 448: If n < 0 Then
ntc_rf3:
			dw kw_scpltvl, 0, 0
			dw kw_goto_iffalse_n, if39_1

			; Main.bas 449: Print "CyborgOS: the kernel ended"
			dw kw_printstrvar, str8
			dw kw_printnl

			; Main.bas 450: Else
			dw if39_e_go
if39_1:

			; Main.bas 451: Print "CyborgOS ended, "; n; " programs ran"
			dw kw_printstrvar, str9
ntc_rf4:
			dw kw_printint, 0
			dw kw_printstrvar, str10
			dw kw_printnl

			; Main.bas 452: End If
if39_e:

			; Main.bas 453: End
			dw kw_printnl0
			dw kw_printstrvar, str1
			dw kw_waitkey
			dw kw_stop

ntc_rg40_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg41_e - ntc_rg41 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg41_e - ntc_rg41 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg41_e - ntc_rg41 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg41:
; ============================================================
; sub owncall (normal mode)
; ============================================================

p_owncall:

			; Main.bas 460: Dim f As Integer, e As Integer, j As Integer, o As Integer

			; Main.bas 461: f = Hyp.Fn() : e = Hyp.Arg()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_owncall_f
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, var_owncall_e

			; Main.bas 462: ca = 0 : cw = 0
			dw kw_ztov, var_ca
			dw kw_ztov, var_cw

			; Main.bas 463: Select Case f
			dw kw_vtov, var_owncall_f, var_owncall___sel40

			; Main.bas 464: Case 128                                      ' only the characters (already shown)
			dw kw_cpeqvl, var_owncall___sel40, 128
			dw kw_goto_iffalse_n, sel40_1
sel40_b1:

			; Main.bas 465: Case 26                                       ' the DMA address (CP/M's record buffer)
			dw sel40_e_go
sel40_1:
			dw kw_cpeqvl, var_owncall___sel40, 26
			dw kw_goto_iffalse_n, sel40_2
sel40_b2:

			; Main.bas 466: dm(t) = e
			dw kw_aset, arr_dm, var_owncall_t, var_owncall_e

			; Main.bas 467: Case 14                                       ' select a disc: the slot's drive (as CD)
			dw sel40_e_go
sel40_2:
			dw kw_cpeqvl, var_owncall___sel40, 14
			dw kw_goto_iffalse_n, sel40_3
sel40_b3:

			; Main.bas 468: dv(t) = 65 + (e And 255)
			dw kw_andvl, var_owncall_e, 255, tmp2
			dw kw_addl, tmp2, 65, tmp1
			dw kw_aset, arr_dv, var_owncall_t, tmp1

			; Main.bas 469: Case 25
			dw sel40_e_go
sel40_3:
			dw kw_cpeqvl, var_owncall___sel40, 25
			dw kw_goto_iffalse_n, sel40_4
sel40_b4:

			; Main.bas 470: If dv(t) <> 0 Then ca = dv(t) - 65
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel40_e
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, var_ca
if41_1:

			; Main.bas 471: Case 24                                       ' the login vector: the slot's drive (a bit a drive:
			dw sel40_e_go
sel40_4:
			dw kw_cpeqvl, var_owncall___sel40, 24
			dw kw_goto_iffalse_n, sel40_5
sel40_b5:

			; Main.bas 472: ca = 1                                      ' A 1, B 2, C 4 - A to H: the low byte)
			dw kw_ltov, 1, var_ca

			; Main.bas 473: If dv(t) <> 0 Then
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel40_e

			; Main.bas 474: For j = 1 To (dv(t) - 65) And 7
			dw kw_ltov, 1, var_owncall_j
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, tmp0
			dw kw_andvl, tmp0, 7, for43_l
			dw kw_forupv_n, var_owncall_j, for43_l, sel40_e
for43_t:

			; Main.bas 475: ca = ca * 2
			dw kw_2x, var_ca, var_ca

			; Main.bas 476: Next
			dw kw_next1v_n, var_owncall_j, for43_l, for43_t
for43_e:

			; Main.bas 477: End If
if42_1:

			; Main.bas 478: Case 13, 32                                   ' reset the discs; user number: nothing to do
			dw sel40_e_go
sel40_5:
			dw kw_cpeqvl, var_owncall___sel40, 13
			dw kw_goto_iftrue_n, sel40_e
			dw kw_cpeqvl, var_owncall___sel40, 32
			dw kw_goto_iffalse_n, sel40_6
sel40_b6:

			; Main.bas 479: Case 15 To 36                                 ' files: Hyp.FileCall
			dw sel40_e_go
sel40_6:
			dw kw_scpltvl, var_owncall___sel40, 15
			dw kw_goto_iftrue_n, sel40_7
			dw kw_scplevl, var_owncall___sel40, 36
			dw kw_goto_iffalse_n, sel40_7
sel40_b7:

			; Main.bas 480: ca = Hyp.FileCall(f, e, t, sg(t), dm(t), dv(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, var_owncall_f, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca

			; Main.bas 481: Case 131                                      ' CyborgOS's own: memory, the pointer, the store's
			dw sel40_e_go
sel40_7:
			dw kw_cpeqvl, var_owncall___sel40, 131
			dw kw_goto_iffalse_n, sel40_8
sel40_b8:

			; Main.bas 482: o = Memory.ReadByte(Far(t, e))              ' blocks, tables, the claims (16-19), the network,
			dw p_far_c, var_owncall_t, var_owncall_e
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_owncall_o

			; Main.bas 483: If o = 42 Then                              ' the stubs' frame resume points (SlotFrame: a slot moved
			dw kw_cpeqvl, var_owncall_o, 42
			dw kw_goto_iffalse_n, if44_1

			; Main.bas 484: Memory.WriteWord Far(t, e + 2), Hyp.Info(5)   ' between machines): Word(2) an interrupt's, Word(4) a
			dw kw_addl, var_owncall_e, 2, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_5, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 485: Memory.WriteWord Far(t, e + 4), Hyp.Info(6)   ' call's
			dw kw_addl, var_owncall_e, 4, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_6, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 486: ca = 0
			dw kw_ztov, var_ca

			; Main.bas 487: ElseIf o = 41 Then                          ' LANG's characters 160-255: 768 bytes at Word(2) into
			dw sel40_e_go
if44_1:
			dw kw_cpeqvl, var_owncall_o, 41
			dw kw_goto_iffalse_n, if44_2

			; Main.bas 488: Memory.Copy Far(t, Memory.ReadWord(Far(t, e + 2))), Hyp.FarPtr(hp, Hyp.HFONT2), 768   ' the hypervisor's page
			dw kw_addl, var_owncall_e, 2, tmp2
			dw p_far_c, var_owncall_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_farptr, var_hp, lit_0, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_768, var_memory_copy_copy

			; Main.bas 489: ca = 0
			dw kw_ztov, var_ca

			; Main.bas 490: ElseIf o >= 48 And o < 64 Then          ' the lists (48-63): the kernel's
			dw sel40_e_go
if44_2:
			dw kw_scpgevl, var_owncall_o, 48
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_owncall_o, 64
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if44_3

			; Main.bas 491: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 492: ElseIf o = 10 Or o = 11 Or o >= 13 Then    ' the ports (28-33): in the service page
			dw sel40_e_go
if44_3:
			dw kw_cpeqvl, var_owncall_o, 10
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_owncall_o, 11
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_scpgevl, var_owncall_o, 13
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if44_4

			; Main.bas 493: ca = Hyp.Svc(t, e, sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp2
			dw p_hyp_svc_c, var_owncall_t, var_owncall_e, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_ca

			; Main.bas 494: If ca = 1 And o >= 30 Then cw = 3         ' (a port's "not yet": the slot sleeps a tick)
			dw kw_cpeqvl, var_ca, 1
			dw kw_ftov, tmp0
			dw kw_scpgevl, var_owncall_o, 30
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if45_1
			dw kw_ltov, 3, var_cw
if45_1:

			; Main.bas 495: If ca = 254 And o = 36 Then cw = 3        ' (no connection yet - SLOTD's ACCEPT: so does it)
			dw kw_cpeqvl, var_ca, 254
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_owncall_o, 36
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, sel40_e
			dw kw_ltov, 3, var_cw
if46_1:

			; Main.bas 496: ElseIf o = 12 Then                          ' the slot's store: Word(2) K
			dw sel40_e_go
if44_4:
			dw kw_cpeqvl, var_owncall_o, 12
			dw kw_goto_iffalse_n, if44_5

			; Main.bas 497: ca = StoreSize(t, Memory.ReadWord(Far(t, e + 2)))
			dw kw_addl, var_owncall_e, 2, tmp2
			dw p_far_c, var_owncall_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_storesize_c, var_owncall_t, tmp1
			dw kw_vtov, var_storesize_storesize, var_ca

			; Main.bas 498: Else
			dw sel40_e_go
if44_5:

			; Main.bas 499: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 500: End If
if44_e:

			; Main.bas 501: Case 12
			dw sel40_e_go
sel40_8:
			dw kw_cpeqvl, var_owncall___sel40, 12
			dw kw_goto_iffalse_n, sel40_9
sel40_b9:

			; Main.bas 502: ca = &H22 : cw = 2                          ' CP/M 2.2
			dw kw_ltov, 34, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 503: Case 40                                       ' write random with zero fill: as 34
			dw sel40_e_go
sel40_9:
			dw kw_cpeqvl, var_owncall___sel40, 40
			dw kw_goto_iffalse_n, sel40_10
sel40_b10:

			; Main.bas 504: ca = Hyp.FileCall(34, e, t, sg(t), dm(t), dv(t), VarPtr(rb)) : cw = 2
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, lit_34, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 505: Case 130                                      ' RAMDISC.CYB: the RAM discs' driver
			dw sel40_e_go
sel40_10:
			dw kw_cpeqvl, var_owncall___sel40, 130
			dw kw_goto_iffalse_n, sel40_11
sel40_b11:

			; Main.bas 506: ca = RamDisc(t, e) : cw = 2
			dw p_ramdisc_c, var_owncall_t, var_owncall_e
			dw kw_vtov, var_ramdisc_ramdisc, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 507: Case Else
			dw sel40_e_go
sel40_11:

			; Main.bas 508: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 509: End Select
sel40_e:
			dw p_owncall_r

ntc_rg41_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg42_e - ntc_rg42 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg42_e - ntc_rg42 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg42_e - ntc_rg42 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg42:
; ============================================================
; function ramdisc (normal mode)
; ============================================================

p_ramdisc:

			; Main.bas 519: Dim g As Integer, o As Integer, f As Long

			; Main.bas 520: o = Memory.ReadByte(Far(t, p))
			dw p_far_c, var_ramdisc_t, var_ramdisc_p
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_ramdisc_o

			; Main.bas 521: If dp = 0 Then
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if47_1

			; Main.bas 522: RamDisc = 255
			dw kw_ltov, 255, var_ramdisc_ramdisc

			; Main.bas 523: If o = 3 Then Exit Function                              ' (the list: none)
			dw kw_cpeqvl, var_ramdisc_o, 3
			dw kw_goto_iffalse_n, if48_1
			dw p_ramdisc_r
if48_1:

			; Main.bas 524: dp = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_dp

			; Main.bas 525: If dp = 0 Then RamDisc = 2 : Exit Function
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if49_1
			dw kw_ltov, 2, var_ramdisc_ramdisc
			dw p_ramdisc_r
if49_1:

			; Main.bas 526: f = Far(t, Memory.ReadWord(Far(t, p + 2)))                 ' (Far's FarPtr: one result for all calls)
			dw kw_addl, var_ramdisc_p, 2, tmp2
			dw p_far_c, var_ramdisc_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_far_c, var_ramdisc_t, tmp1
			dw kw_l_mov, var_far_far, var_ramdisc_f

			; Main.bas 527: Memory.Copy f, Hyp.FarPtr(dp, 0), Memory.ReadWord(Far(t, p + 4))
			dw fn_hyp_farptr, var_dp, lit_0, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw kw_addl, var_ramdisc_p, 4, tmp3
			dw p_far_c, var_ramdisc_t, tmp3
			dw kw_l_mov, var_far_far, ltmp2
			dw fn_memory_readword, ltmp2, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp2
			dw fn_memory_copy, var_ramdisc_f, ltmp1, tmp2, var_memory_copy_copy

			; Main.bas 528: g = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_ramdisc_g

			; Main.bas 529: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 530: g = Hyp.FileCall(110, 0, 0, 0, 0, 0, 0)                    ' (its tables cleared)
			dw p_hyp_filecall_c, lit_110, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_g

			; Main.bas 531: End If
if47_1:

			; Main.bas 532: g = 0
			dw kw_ztov, var_ramdisc_g

			; Main.bas 533: If o = 2 Then
			dw kw_cpeqvl, var_ramdisc_o, 2
			dw kw_goto_iffalse_n, if50_1

			; Main.bas 534: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_ramdisc_g

			; Main.bas 535: RamDisc = 2
			dw kw_ltov, 2, var_ramdisc_ramdisc

			; Main.bas 536: If g = 0 Then Exit Function
			dw kw_cpeqvl, var_ramdisc_g, 0
			dw kw_goto_iffalse_n, if51_1
			dw p_ramdisc_r
if51_1:

			; Main.bas 537: RamDisc = Memory.SelectPage(g)
			dw fn_memory_selectpage, var_ramdisc_g, var_ramdisc_ramdisc

			; Main.bas 538: End If
if50_1:

			; Main.bas 539: RamDisc = Hyp.FileCall(116, p, t, sg(t), g, Hyp.Setting(), 0)
			dw kw_aget, arr_sg, var_ramdisc_t, tmp3
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_vtov, var_hyp_setting_setting, tmp5
			dw p_hyp_filecall_c, lit_116, var_ramdisc_p, var_ramdisc_t, tmp3, var_ramdisc_g, tmp5, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_ramdisc

			; Main.bas 540: If RamDisc < 0 Then RamDisc = Memory.FreePage(RamDisc And &H7FFF) : RamDisc = 0   ' (a page back: + #8000)
			dw kw_scpltvl, var_ramdisc_ramdisc, 0
			dw kw_goto_iffalse_n, if52_1
			dw kw_andvl, var_ramdisc_ramdisc, 32767, tmp0
			dw fn_memory_freepage, tmp0, var_ramdisc_ramdisc
			dw kw_ztov, var_ramdisc_ramdisc
if52_1:

			; Main.bas 541: If g <> 0 And RamDisc <> 0 Then RamDisc = Memory.FreePage(g) : RamDisc = 2
			dw kw_cpnevl, var_ramdisc_g, 0
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_ramdisc_ramdisc, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if53_1
			dw fn_memory_freepage, var_ramdisc_g, var_ramdisc_ramdisc
			dw kw_ltov, 2, var_ramdisc_ramdisc
if53_1:
			dw p_ramdisc_r

ntc_rg42_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg43_e - ntc_rg43 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg43_e - ntc_rg43 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg43_e - ntc_rg43 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg43:
; ============================================================
; function storesize (normal mode)
; ============================================================

p_storesize:

			; Main.bas 549: Dim n As Integer, j As Integer, g As Integer

			; Main.bas 550: n = (kb + 15) \ 16
			dw kw_addl, var_storesize_kb, 15, tmp0
			dw kw_divvl, tmp0, 16, var_storesize_n

			; Main.bas 551: If kb < 0 Or n > 32 Then n = 32
			dw kw_scpltvl, var_storesize_kb, 0
			dw kw_ftov, tmp0
			dw kw_scpgtvl, var_storesize_n, 32
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if54_1
			dw kw_ltov, 32, var_storesize_n
if54_1:

			; Main.bas 552: For j = 0 To 31
			dw kw_ztov, var_storesize_j
for55_t:

			; Main.bas 553: g = Memory.ReadByte(Far(t, STORE + j))
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf5:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_storesize_g

			; Main.bas 554: If j < n And g = 0 Then
			dw kw_scpltvv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if56_1

			; Main.bas 555: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_storesize_g

			; Main.bas 556: If g = 0 Then StoreSize = 2 : Exit Function
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_goto_iffalse_n, if57_1
			dw kw_ltov, 2, var_storesize_storesize
			dw p_storesize_r
if57_1:

			; Main.bas 557: Memory.WriteByte Far(t, STORE + j), g
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf6:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_storesize_g

			; Main.bas 558: ElseIf j >= n And g <> 0 Then
			dw if56_e_go
if56_1:
			dw kw_scpgevv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if56_2

			; Main.bas 559: g = Memory.FreePage(g)
			dw fn_memory_freepage, var_storesize_g, var_memory_freepage_freepage
			dw kw_vtov, var_memory_freepage_freepage, var_storesize_g

			; Main.bas 560: Memory.WriteByte Far(t, STORE + j), 0
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf7:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 561: End If
if56_2:
if56_e:

			; Main.bas 562: Next
			dw kw_next1l_n, var_storesize_j, 31, for55_t
for55_e:
			dw p_storesize_r

ntc_rg43_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg44_e - ntc_rg44 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg44_e - ntc_rg44 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg44_e - ntc_rg44 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg44:
; ============================================================
; function probediscs (normal mode)
; ============================================================

p_probediscs:

			; Main.bas 569: Dim p As Integer, su As Integer, j As Integer, a As Integer, pg As Integer, r As Integer

			; Main.bas 570: ProbeDiscs = 0
			dw kw_ztov, var_probediscs_probediscs

			; Main.bas 571: For p = 2 To Memory.Pages()
			dw kw_ltov, 2, var_probediscs_p
			dw fn_memory_pages, for58_l
			dw kw_forupv_n, var_probediscs_p, for58_l, for58_e
for58_t:

			; Main.bas 572: If Memory.PageType(p) = Memory.TypeFree Then
			dw fn_memory_pagetype, var_probediscs_p, var_memory_pagetype_pagetype
			dw kw_vtov, var_memory_pagetype_pagetype, tmp0
			dw kw_cpeqvl, tmp0, 45
			dw kw_goto_iffalse_n, if59_1

			; Main.bas 573: r = Memory.SelectPage(p)
			dw fn_memory_selectpage, var_probediscs_p, var_probediscs_r

			; Main.bas 574: If Peek(&H7F00) = 67 And Peek(&H7F01) = 89 And Peek(&H7F02) = 66 And Peek(&H7F03) = 68 And Peek(&H7F04) = &H5A And Peek(&H7F05) = &HCB Then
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
			dw kw_goto_ifzero_n, tmp0, if60_1

			; Main.bas 575: su = 0
			dw kw_ztov, var_probediscs_su

			; Main.bas 576: For j = &H5400 To &H59FF
			dw kw_ltov, 21504, var_probediscs_j
for61_t:

			; Main.bas 577: su = (su + Peek(j)) And &HFFFF
			dw kw_vptrtov8, var_probediscs_j, tmp1
			dw kw_add, var_probediscs_su, tmp1, tmp0
			dw kw_vtov, tmp0, var_probediscs_su

			; Main.bas 578: Next
			dw kw_next1l_n, var_probediscs_j, 23039, for61_t
for61_e:

			; Main.bas 579: If su = Peek(&H7F06) + Peek(&H7F07) * 256 Then
			dw kw_lptrtov8, 32518, tmp1
			dw kw_lptrtov8, 32519, tmp2
			dw kw_mulvl, tmp2, 256, tmp2
			dw kw_add, tmp1, tmp2, tmp1
			dw kw_cpeqvv, var_probediscs_su, tmp1
			dw kw_goto_iffalse_n, if62_1

			; Main.bas 580: dp = Hyp.ClaimPage(p)
			dw p_hyp_claimpage_c, var_probediscs_p
			dw kw_vtov, var_hyp_claimpage_claimpage, var_dp

			; Main.bas 581: For j = 0 To 255                       ' the pages D_POOL lists (owner <> 0) back too
			dw kw_ztov, var_probediscs_j
for63_t:

			; Main.bas 582: a = &H5400 + j * 6
			dw kw_mulvl, var_probediscs_j, 6, tmp1
			dw kw_addl, tmp1, 21504, var_probediscs_a

			; Main.bas 583: If Peek(a) <> 0 Then
			dw kw_vptrtov8, var_probediscs_a, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if64_1

			; Main.bas 584: pg = Peek(a + 2) + Peek(a + 3) * 256
			dw kw_addl, var_probediscs_a, 2, tmp0
			dw kw_vptrtov8, tmp0, tmp0
			dw kw_addl, var_probediscs_a, 3, tmp1
			dw kw_vptrtov8, tmp1, tmp1
			dw kw_mulvl, tmp1, 256, tmp1
			dw kw_add, tmp0, tmp1, var_probediscs_pg

			; Main.bas 585: r = Hyp.ClaimPage(pg)
			dw p_hyp_claimpage_c, var_probediscs_pg
			dw kw_vtov, var_hyp_claimpage_claimpage, var_probediscs_r

			; Main.bas 586: End If
if64_1:

			; Main.bas 587: Next
			dw kw_next1l_n, var_probediscs_j, 255, for63_t
for63_e:

			; Main.bas 588: r = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_probediscs_r

			; Main.bas 589: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 590: ProbeDiscs = -1
			dw kw_ltov, -1, var_probediscs_probediscs

			; Main.bas 591: Exit Function
			dw p_probediscs_r

			; Main.bas 592: End If
if62_1:

			; Main.bas 593: End If
if60_1:

			; Main.bas 594: End If
if59_1:

			; Main.bas 595: Next
			dw kw_next1v_n, var_probediscs_p, for58_l, for58_t
for58_e:
			dw p_probediscs_r

ntc_rg44_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg45_e - ntc_rg45 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg45_e - ntc_rg45 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg45_e - ntc_rg45 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg45:
; ============================================================
; function nearp (normal mode)
; ============================================================

p_nearp:

			; Main.bas 601: NearP = CLng(p)
			dw kw_l_itol, var_nearp_p, var_nearp_nearp

			; Main.bas 602: If p < 0 Then NearP = NearP + 65536
			dw kw_scpltvl, var_nearp_p, 0
			dw kw_goto_iffalse_n, if65_1
			dw kw_l_add, var_nearp_nearp, llit_65536, var_nearp_nearp
if65_1:
			dw p_nearp_r

ntc_rg45_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg46_e - ntc_rg46 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg46_e - ntc_rg46 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg46_e - ntc_rg46 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg46:
; ============================================================
; function far (normal mode)
; ============================================================

p_far:

			; Main.bas 609: #asm
			dw asm_0_609_n
			dw p_far_r

ntc_rg46_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg47_e - ntc_rg47 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg47_e - ntc_rg47 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg47_e - ntc_rg47 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg47:
; ============================================================
; sub install (normal mode)
; ============================================================

p_install:

			; Main.bas 639: Dim p As Integer, n As Integer

			; Main.bas 640: p = Hyp.Info(0) : n = Hyp.Info(1)             ' (one Info result each: it is one variable)
			dw fn_hyp_info, lit_0, var_install_p
			dw fn_hyp_info, lit_1, var_install_n

			; Main.bas 641: Memory.Copy Hyp.FarPtr(hp, p), Far(t, 0), n   ' (from the hypervisor's page)
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_0
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 642: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_install_p
			dw fn_hyp_info, lit_3, var_install_n

			; Main.bas 643: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.STUB), n
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m4352
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 644: Memory.Copy Hyp.FarPtr(hp, Hyp.HFONT), Far(t, Hyp.FONT), 768   ' the font (Con draws from it)
			dw fn_hyp_farptr, var_hp, lit_4096, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m3328
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_768, var_memory_copy_copy

			; Main.bas 645: Memory.WriteByte Far(t, Hyp.OBUF + 128), 0      ' no characters collected
			dw p_far_c, var_install_t, lit_m2432
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 646: Memory.WriteByte Far(t, Hyp.KEY), 0             ' no key waiting
			dw p_far_c, var_install_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 647: If t = 0 Then                                   ' page zero's route (#0008): the kernel's RAM setting,
			dw kw_cpeqvl, var_install_t, 0
			dw kw_goto_iffalse_n, if66_1

			; Main.bas 648: Memory.WriteWord Far(t, &H3B), &H7FC0         ' this bank's slot - the kernel's own calls all go to
			dw p_far_c, var_install_t, lit_59
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_32704

			; Main.bas 649: Else                                            ' main RAM
			dw if66_e_go
if66_1:

			; Main.bas 650: Memory.WriteWord Far(t, &H3B), sg(0)
			dw p_far_c, var_install_t, lit_59
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, arr_sg

			; Main.bas 651: End If
if66_e:

			; Main.bas 652: Memory.WriteWord Far(t, &H3D), t
			dw p_far_c, var_install_t, lit_61
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, var_install_t

			; Main.bas 653: For n = 0 To 31                                 ' no store yet
			dw kw_ztov, var_install_n
for67_t:

			; Main.bas 654: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_install_n, -256, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 655: Next
			dw kw_next1l_n, var_install_n, 31, for67_t
for67_e:
			dw p_install_r

ntc_rg47_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg48_e - ntc_rg48 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg48_e - ntc_rg48 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg48_e - ntc_rg48 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg48:
; ============================================================
; sub slotkeep (normal mode)
; ============================================================

p_slotkeep:

			; Main.bas 662: Dim n As Integer

			; Main.bas 663: For n = 0 To 7
			dw kw_ztov, var_slotkeep_n
for68_t:

			; Main.bas 664: pk(t * 8 + n) = Memory.ReadByte(Far(t, &HFF20 + n))
ntc_rf8:
			dw kw_mulvl, 0, 8, tmp0
			dw kw_add, tmp0, var_slotkeep_n, tmp0
			dw kw_addl, var_slotkeep_n, -224, tmp2
ntc_rf9:
			dw p_far_c, 0, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_aset8, arr_pk, tmp0, var_memory_readbyte_readbyte

			; Main.bas 665: Next
			dw kw_next1l_n, var_slotkeep_n, 7, for68_t
for68_e:
			dw p_slotkeep_r

ntc_rg48_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg49_e - ntc_rg49 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg49_e - ntc_rg49 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg49_e - ntc_rg49 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg49:
; ============================================================
; sub slotback (normal mode)
; ============================================================

p_slotback:

			; Main.bas 669: Dim n As Integer, p As Integer

			; Main.bas 670: For n = 0 To 7
			dw kw_ztov, var_slotback_n
for69_t:

			; Main.bas 671: Memory.WriteByte Far(t, &HFF20 + n), pk(t * 8 + n)
			dw kw_addl, var_slotback_n, -224, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_mulvl, var_slotback_t, 8, tmp1
			dw kw_add, tmp1, var_slotback_n, tmp1
			dw kw_aget8, arr_pk, tmp1, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 672: Next
			dw kw_next1l_n, var_slotback_n, 7, for69_t
for69_e:

			; Main.bas 673: For n = 0 To 31
			dw kw_ztov, var_slotback_n
for70_t:

			; Main.bas 674: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_slotback_n, -256, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 675: Next
			dw kw_next1l_n, var_slotback_n, 31, for70_t
for70_e:

			; Main.bas 676: If t > 0 Then                                  ' the bytes of its own Install writes
			dw kw_scpgtvl, var_slotback_t, 0
			dw kw_goto_iffalse_n, if71_1

			; Main.bas 677: Memory.WriteWord Far(t, &H3B), sg(0)
			dw p_far_c, var_slotback_t, lit_59
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, arr_sg

			; Main.bas 678: Memory.WriteWord Far(t, &H3D), t
			dw p_far_c, var_slotback_t, lit_61
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, var_slotback_t

			; Main.bas 679: End If
if71_1:
			dw p_slotback_r

ntc_rg49_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg50_e - ntc_rg50 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg50_e - ntc_rg50 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg50_e - ntc_rg50 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg50:
; ============================================================
; function bankstamp (normal mode)
; ============================================================

p_bankstamp:

			; Main.bas 685: Dim p As Integer, n As Integer, i As Integer, s As Integer

			; Main.bas 686: s = 5381
			dw kw_ltov, 5381, var_bankstamp_s

			; Main.bas 687: p = Hyp.Info(0) : n = Hyp.Info(1)
			dw fn_hyp_info, lit_0, var_bankstamp_p
			dw fn_hyp_info, lit_1, var_bankstamp_n

			; Main.bas 688: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for72_l
			dw kw_forupv_n, var_bankstamp_i, for72_l, for72_e
for72_t:

			; Main.bas 689: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 690: Next
			dw kw_next1v_n, var_bankstamp_i, for72_l, for72_t
for72_e:

			; Main.bas 691: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_bankstamp_p
			dw fn_hyp_info, lit_3, var_bankstamp_n

			; Main.bas 692: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for73_l
			dw kw_forupv_n, var_bankstamp_i, for73_l, for73_e
for73_t:

			; Main.bas 693: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 694: Next
			dw kw_next1v_n, var_bankstamp_i, for73_l, for73_t
for73_e:

			; Main.bas 695: BankStamp = s
			dw kw_vtov, var_bankstamp_s, var_bankstamp_bankstamp
			dw p_bankstamp_r

ntc_rg50_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg51_e - ntc_rg51 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg51_e - ntc_rg51 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg51_e - ntc_rg51 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg51:
; ============================================================
; sub launch (normal mode)
; ============================================================

p_launch:

			; Main.bas 702: dm(s) = &H80                                   ' CP/M's record buffer to start with
			dw kw_asetl, arr_dm, var_launch_s, 128

			; Main.bas 703: Memory.WriteByte Far(s, &HF685), 0             ' no escape sequence rest half done (its console)
			dw p_far_c, var_launch_s, lit_m2427
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 704: Memory.WriteWord Far(s, &HF2FC), Hyp.Info(4)
			dw p_far_c, var_launch_s, lit_m3332
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_4, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 705: Memory.WriteWord Far(s, &HF2FE), 0
			dw p_far_c, var_launch_s, lit_m3330
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_0

			; Main.bas 706: Memory.WriteWord Far(s, &HFFFE), &HF2FC
			dw p_far_c, var_launch_s, lit_m2
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_m3332
			dw p_launch_r







































ntc_rg51_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg52_e - ntc_rg52 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg52_e - ntc_rg52 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg52_e - ntc_rg52 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg52:
; ============================================================
; function pagescut (normal mode)
; ============================================================

p_memory_pagescut:

			; Memory.cls 103: Dim k As Integer

			; Memory.cls 104: k = RamSize()
			dw fn_memory_ramsize, var_memory_pagescut_k

			; Memory.cls 105: If k = 0 Then
			dw kw_cpeqvl, var_memory_pagescut_k, 0
			dw kw_goto_iffalse_n, if126_1

			; Memory.cls 106: PagesCut = 0
			dw kw_ztov, var_memory_pagescut_pagescut

			; Memory.cls 107: Else
			dw if126_e_go
if126_1:

			; Memory.cls 108: PagesCut = (k \ 64 - 1) * 4 + 1 - Pages()
			dw kw_divvl, var_memory_pagescut_k, 64, tmp0
			dw kw_dec, tmp0
			dw kw_4x, tmp0, tmp0
			dw kw_inc, tmp0
			dw fn_memory_pages, var_memory_pages_pages
			dw kw_vtov, var_memory_pages_pages, tmp1
			dw kw_subvv, tmp0, tmp1, var_memory_pagescut_pagescut

			; Memory.cls 109: End If
if126_e:
			dw p_memory_pagescut_r

ntc_rg52_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg53_e - ntc_rg53 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg53_e - ntc_rg53 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg53_e - ntc_rg53 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg53:
; ============================================================
; function bankpage (normal mode)
; ============================================================

p_memory_bankpage:

			; Memory.cls 466: BankPage = 4 * bank - 2 + n
			dw kw_4x, var_memory_bankpage_bank, tmp1
			dw kw_addl, tmp1, -2, tmp1
			dw kw_add, tmp1, var_memory_bankpage_n, var_memory_bankpage_bankpage
			dw p_memory_bankpage_r

ntc_rg53_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg54_e - ntc_rg54 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg54_e - ntc_rg54 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg54_e - ntc_rg54 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg54:
; ============================================================
; Jump stubs (code, ROMable)
;   label_go: GOTO label
;   label_gs: GOSUB label, return point -> label_rs (RAM)
;   label_rt: RETURN from label
;   p_name_c: call a procedure, p_name_r: end of it
;   turbo mode ends with ret, normal mode with jp ntc_xn
; ============================================================

for5_e_go:			ld sp, for5_e
			jp ntc_xn
do10_t_go:			ld sp, do10_t
			jp ntc_xn
if18_e_go:			ld sp, if18_e
			jp ntc_xn
do17_t_go:			ld sp, do17_t
			jp ntc_xn
if21_e_go:			ld sp, if21_e
			jp ntc_xn
ch23_e_go:			ld sp, ch23_e
			jp ntc_xn
sel25_e_go:			ld sp, sel25_e
			jp ntc_xn
ch33_e_go:			ld sp, ch33_e
			jp ntc_xn
ch38_e_go:			ld sp, ch38_e
			jp ntc_xn
if39_e_go:			ld sp, if39_e
			jp ntc_xn
sel40_e_go:			ld sp, sel40_e
			jp ntc_xn
if56_e_go:			ld sp, if56_e
			jp ntc_xn
if66_e_go:			ld sp, if66_e
			jp ntc_xn
if89_e_go:			ld sp, if89_e
			jp ntc_xn
if126_e_go:			ld sp, if126_e
			jp ntc_xn

p_kcall_c:		; call kcall (normal)
			ld hl, 0
			ld (var_kcall_c), hl
			ld (p_kcall_rs), sp
			ld sp, p_kcall
			jp ntc_xn
p_kcall_r:		; end of kcall
			ld sp, (p_kcall_rs)
			jp ntc_xn
p_slotcall_c:		; call slotcall (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_slotcall_t), de
			ld hl, 0
			ld (var_slotcall_c), hl
			ld (p_slotcall_rs), sp
			ld sp, p_slotcall
			jp ntc_xn
p_slotcall_r:		; end of slotcall
			ld sp, (p_slotcall_rs)
			jp ntc_xn
p_serve_c:		; call serve (normal)
			ld hl, 0
			ld (var_serve_t), hl
			ld (var_serve_c), hl
			ld (p_serve_rs), sp
			ld sp, p_serve
			jp ntc_xn
p_serve_r:		; end of serve
			ld sp, (p_serve_rs)
			jp ntc_xn
p_kdin_c:		; call kdin (normal)
			pop hl			; p
			ld de, var_kdin_p		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; n
			ldi
			ldi
			ld (p_kdin_rs), sp
			ld sp, p_kdin
			jp ntc_xn
p_kdin_r:		; end of kdin
			ld sp, (p_kdin_rs)
			jp ntc_xn
p_kdout_c:		; call kdout (normal)
			pop hl			; p
			ld de, var_kdout_p		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; n
			ldi
			ldi
			ld (p_kdout_rs), sp
			ld sp, p_kdout
			jp ntc_xn
p_kdout_r:		; end of kdout
			ld sp, (p_kdout_rs)
			jp ntc_xn
p_kshow_c:		; call kshow (normal)
			pop hl			; n
			ld (ntc_rf1 + 6), hl		; (by reference: var_kshow_n)
			ld (ntc_rf2 + 6), hl		; (by reference: var_kshow_n)
			ld hl, 0
			ld (var_kshow_t), hl
			ld (p_kshow_rs), sp
			ld sp, p_kshow
			jp ntc_xn
p_kshow_r:		; end of kshow
			ld sp, (p_kshow_rs)
			jp ntc_xn
p_quit_c:		; call quit (normal)
			pop hl			; n
			ld (ntc_rf3 + 2), hl		; (by reference: var_quit_n)
			ld (ntc_rf4 + 2), hl		; (by reference: var_quit_n)
			ld (p_quit_rs), sp
			ld sp, p_quit
			jp ntc_xn
p_quit_r:		; end of quit
			ld sp, (p_quit_rs)
			jp ntc_xn
p_owncall_c:		; call owncall (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_owncall_t), de
			ld hl, 0
			ld (var_owncall_f), hl
			ld (var_owncall_e), hl
			ld (var_owncall_j), hl
			ld (var_owncall_o), hl
			ld (p_owncall_rs), sp
			ld sp, p_owncall
			jp ntc_xn
p_owncall_r:		; end of owncall
			ld sp, (p_owncall_rs)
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
			ld (ntc_rf5 + 2), hl		; (by reference: var_storesize_t)
			ld (ntc_rf6 + 2), hl		; (by reference: var_storesize_t)
			ld (ntc_rf7 + 2), hl		; (by reference: var_storesize_t)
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
p_slotkeep_c:		; call slotkeep (normal)
			pop hl			; t
			ld (ntc_rf8 + 2), hl		; (by reference: var_slotkeep_t)
			ld (ntc_rf9 + 2), hl		; (by reference: var_slotkeep_t)
			ld hl, 0
			ld (var_slotkeep_n), hl
			ld (p_slotkeep_rs), sp
			ld sp, p_slotkeep
			jp ntc_xn
p_slotkeep_r:		; end of slotkeep
			ld sp, (p_slotkeep_rs)
			jp ntc_xn
p_slotback_c:		; call slotback (normal)
			pop hl			; t
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_slotback_t), de
			ld hl, 0
			ld (var_slotback_n), hl
			ld (var_slotback_p), hl
			ld (p_slotback_rs), sp
			ld sp, p_slotback
			jp ntc_xn
p_slotback_r:		; end of slotback
			ld sp, (p_slotback_rs)
			jp ntc_xn
p_bankstamp_c:		; call bankstamp (normal)
			ld hl, 0
			ld (var_bankstamp_bankstamp), hl
			ld (var_bankstamp_p), hl
			ld (var_bankstamp_n), hl
			ld (var_bankstamp_i), hl
			ld (var_bankstamp_s), hl
			ld (p_bankstamp_rs), sp
			ld sp, p_bankstamp
			jp ntc_xn
p_bankstamp_r:		; end of bankstamp
			ld sp, (p_bankstamp_rs)
			jp ntc_xn
p_launch_c:		; call launch (normal)
			pop hl			; s
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_launch_s), de
			ld (p_launch_rs), sp
			ld sp, p_launch
			jp ntc_xn
p_launch_r:		; end of launch
			ld sp, (p_launch_rs)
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
p_hyp_conclear_c:		; call conclear (normal)
			pop hl			; pg
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_conclear_pg), de
			ld (p_hyp_conclear_rs), sp
			ld sp, p_hyp_conclear
			jp ntc_xn
p_hyp_conclear_r:		; end of conclear
			ld sp, (p_hyp_conclear_rs)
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
p_hyp_go_c:		; call go (normal)
			pop hl			; setting
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_go_setting), de
			ld hl, 0
			ld (var_hyp_go_go), hl
			ld (p_hyp_go_rs), sp
			ld sp, p_hyp_go
			jp ntc_xn
p_hyp_go_r:		; end of go
			ld sp, (p_hyp_go_rs)
			jp ntc_xn
p_hyp_goinit_c:		; call goinit (normal)
			pop hl			; v
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_goinit_v), de
			ld (p_hyp_goinit_rs), sp
			ld sp, p_hyp_goinit
			jp ntc_xn
p_hyp_goinit_r:		; end of goinit
			ld sp, (p_hyp_goinit_rs)
			jp ntc_xn
p_hyp_src_c:		; call src (normal)
			ld hl, 0
			ld (var_hyp_src_src), hl
			ld (p_hyp_src_rs), sp
			ld sp, p_hyp_src
			jp ntc_xn
p_hyp_src_r:		; end of src
			ld sp, (p_hyp_src_rs)
			jp ntc_xn
p_hyp_replye_c:		; call replye (normal)
			pop hl			; e
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_replye_e), de
			ld (p_hyp_replye_rs), sp
			ld sp, p_hyp_replye
			jp ntc_xn
p_hyp_replye_r:		; end of replye
			ld sp, (p_hyp_replye_rs)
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
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hyp_fileowns_slot), de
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
			ld de, var_hyp_bootdrive_d		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; vdv
			ldi
			ldi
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
			ld (ntc_rf10 + 2), hl		; (by reference: var_hot_slots_n)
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
p_v9_probe_c:		; call probe (normal)
			ld hl, 0
			ld (var_v9_probe_probe), hl
			ld (p_v9_probe_rs), sp
			ld sp, p_v9_probe
			jp ntc_xn
p_v9_probe_r:		; end of probe
			ld sp, (p_v9_probe_rs)
			jp ntc_xn
p_v9_init_c:		; call init (normal)
			pop hl			; pal
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_v9_init_pal), de
			ld (p_v9_init_rs), sp
			ld sp, p_v9_init
			jp ntc_xn
p_v9_init_r:		; end of init
			ld sp, (p_v9_init_rs)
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

ntc_rg54_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg55_e - ntc_rg55 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg55_e - ntc_rg55 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg55_e - ntc_rg55 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg55:
; ============================================================
; Inline assembly (#asm ... #endasm)
; ============================================================

asm_0_77_n:		; #asm, Main.bas line 77 (normal)
            ld (ntc_ip), sp         ; the upper ROM off for good (CALLed from BASIC its ROM is on): the [78]
            ld sp, (ntc_csp)        ; banks' top 16K must be RAM when C0 switches to them; a firmware [79]
            call #B903              ; call into a ROM turns it on and back off itself [80]
            di                      ; (KL U ROM DISABLE) [81]
            ld sp, (ntc_ip)		; Main.bas 82
			ret			; end of #asm

fn_kin:		; sub kin (asm keyword), Main.bas line 369
            ld bc, (var_kwp)          ; the kernel's page 3 in the window: its #EE00 at #6E00 [370]
            out (c), c		; Main.bas 371
            ld hl, 60928 - #8000		; Main.bas 372
            ld de, arr_kw		; Main.bas 373
            ld bc, 32		; Main.bas 374
            ldir		; Main.bas 375
            ld bc, (ntc_rampt)      ; the page that was in the window back [376]
            out (c), c		; Main.bas 377
			ret			; end of #asm

fn_kout:		; sub kout (asm keyword), Main.bas line 383
            ld bc, (var_kwp)		; Main.bas 384
            out (c), c		; Main.bas 385
            ld hl, arr_kw + 16		; Main.bas 386
            ld de, 60928 - #8000 + 16		; Main.bas 387
            ld bc, 16		; Main.bas 388
            ldir		; Main.bas 389
            ld bc, (ntc_rampt)		; Main.bas 390
            out (c), c		; Main.bas 391
			ret			; end of #asm

asm_0_397_n:		; #asm, Main.bas line 397 (normal)
            ld bc, (var_kwp)		; Main.bas 398
            out (c), c		; Main.bas 399
            ld hl, 60928 - #8000 + 32		; Main.bas 400
            ld de, (var_kdin_p)		; Main.bas 401
            ld bc, (var_kdin_n)		; Main.bas 402
            ld a, b		; Main.bas 403
            or c		; Main.bas 404
            jr z, asm_0_397_n_kdi_none		; Main.bas 405
            ldir		; Main.bas 406
asm_0_397_n_kdi_none:		; Main.bas 407
            xor a		; Main.bas 408
            ld (de), a		; Main.bas 409
            ld bc, (ntc_rampt)		; Main.bas 410
            out (c), c		; Main.bas 411
			ret			; end of #asm

asm_0_417_n:		; #asm, Main.bas line 417 (normal)
            ld bc, (var_kwp)		; Main.bas 418
            out (c), c		; Main.bas 419
            ld hl, (var_kdout_p)		; Main.bas 420
            ld de, 60928 - #8000 + 32		; Main.bas 421
            ld bc, (var_kdout_n)		; Main.bas 422
            ld a, b		; Main.bas 423
            or c		; Main.bas 424
            jr z, asm_0_417_n_kdo_none		; Main.bas 425
            ldir		; Main.bas 426
asm_0_417_n_kdo_none:		; Main.bas 427
            ld bc, (ntc_rampt)		; Main.bas 428
            out (c), c		; Main.bas 429
			ret			; end of #asm

asm_0_609_n:		; #asm, Main.bas line 609 (normal)
            ld a, (var_far_t)		; Main.bas 610
            add a, a		; Main.bas 611
            add a, a                ; t * 4 [612]
            ld e, a		; Main.bas 613
            ld a, (var_far_a + 1)		; Main.bas 614
            rlca		; Main.bas 615
            rlca		; Main.bas 616
            and 3                   ; + the address's 16K page [617]
            add a, e		; Main.bas 618
            ld e, a		; Main.bas 619
            ld d, 0		; Main.bas 620
            ld hl, arr_bpg		; Main.bas 621
            add hl, de		; Main.bas 622
            add hl, de		; Main.bas 623
            ld c, (hl)		; Main.bas 624
            inc hl		; Main.bas 625
            ld b, (hl)              ; BC = the page [626]
            ld hl, (var_far_a)		; Main.bas 627
            ld a, h		; Main.bas 628
            and #3F		; Main.bas 629
            or #40		; Main.bas 630
            ld h, a                 ; HL = #4000 + the low 14 bits [631]
            ld (var_far_far), hl		; Main.bas 632
            ld (var_far_far + 2), bc		; Main.bas 633
			ret			; end of #asm

fn_hyp_usepage:		; sub usepage (asm keyword), Hyp.cls line 59
            ld hl, (ntc_rampt)		; Hyp.cls 60
            ld (var_hyp_hps), hl		; Hyp.cls 61
			ret			; end of #asm

asm_1_69_n:		; #asm, Hyp.cls line 69 (normal)
            ld hl, (ntc_rampt)		; Hyp.cls 70
            ld (var_hyp_drs), hl		; Hyp.cls 71
			ret			; end of #asm

asm_1_79_n:		; #asm, Hyp.cls line 79 (normal)
            ld hl, (var_hyp_claimpage_page)		; Hyp.cls 80
            ld a, h		; Hyp.cls 81
            or l		; Hyp.cls 82
            jr z, asm_1_79_n_cp_no		; Hyp.cls 83
            ld de, (mem_count)		; Hyp.cls 84
            ex de, hl		; Hyp.cls 85
            or a		; Hyp.cls 86
            sbc hl, de              ; page - count: carry means page > count [87]
            jr c, asm_1_79_n_cp_no		; Hyp.cls 88
            ld hl, (var_hyp_claimpage_page)         ; the RAT byte: (mem_ttype) + page - 1 [89]
            ld de, (mem_ttype)		; Hyp.cls 90
            add hl, de		; Hyp.cls 91
            dec hl		; Hyp.cls 92
            ld a, (hl)		; Hyp.cls 93
            cp "-"                  ; free? [94]
            jr nz, asm_1_79_n_cp_no		; Hyp.cls 95
            ld (hl), "U"            ; TypeUser [96]
            ld hl, (var_hyp_claimpage_page)		; Hyp.cls 97
            jr asm_1_79_n_cp_done		; Hyp.cls 98
asm_1_79_n_cp_no:		; Hyp.cls 99
            ld hl, 0		; Hyp.cls 100
asm_1_79_n_cp_done:		; Hyp.cls 101
            ld (var_hyp_claimpage_claimpage), hl		; Hyp.cls 102
			ret			; end of #asm

fn_hyp_setting:		; function setting (asm keyword), Hyp.cls line 107
            ld de, (ntc_rampt)		; Hyp.cls 108
            ld a, e		; Hyp.cls 109
            and #F8		; Hyp.cls 110
            or 2		; Hyp.cls 111
            ld e, a		; Hyp.cls 112
            pop hl		; Hyp.cls 113
            ld (hl), e		; Hyp.cls 114
            inc hl		; Hyp.cls 115
            ld (hl), d		; Hyp.cls 116
			ret			; end of #asm

asm_1_127_n:		; #asm, Hyp.cls line 127 (normal)
            ld a, i                 ; (P/V = IFF2: kept in a byte - SP here is the thread, no push) [128]
            ld a, 0		; Hyp.cls 129
            jp po, asm_1_127_n_cc_s		; Hyp.cls 130
            inc a		; Hyp.cls 131
asm_1_127_n_cc_s:       ld (asm_1_127_n_cc_iff), a		; Hyp.cls 132
            di		; Hyp.cls 133
            ld bc, (var_hyp_conclear_pg)		; Hyp.cls 134
            out (c), c		; Hyp.cls 135
            ld hl, #7600		; Hyp.cls 136
            ld de, #7601		; Hyp.cls 137
            ld bc, #08FF		; Hyp.cls 138
            ld (hl), 0		; Hyp.cls 139
            ldir		; Hyp.cls 140
            ld bc, (ntc_rampt)		; Hyp.cls 141
            out (c), c		; Hyp.cls 142
            ld a, (asm_1_127_n_cc_iff)		; Hyp.cls 143
            or a		; Hyp.cls 144
            jr z, asm_1_127_n_cc_end		; Hyp.cls 145
            ei		; Hyp.cls 146
            jr asm_1_127_n_cc_end		; Hyp.cls 147
asm_1_127_n_cc_iff:     db 0		; Hyp.cls 148
asm_1_127_n_cc_end:		; Hyp.cls 149
			ret			; end of #asm

fn_hyp_farptr:		; function farptr (asm keyword), Hyp.cls line 154
            pop hl		; Hyp.cls 155
            ld c, (hl)		; Hyp.cls 156
            inc hl		; Hyp.cls 157
            ld b, (hl)              ; BC = page [158]
            pop hl		; Hyp.cls 159
            ld e, (hl)		; Hyp.cls 160
            inc hl		; Hyp.cls 161
            ld a, (hl)		; Hyp.cls 162
            and #3F		; Hyp.cls 163
            or #40		; Hyp.cls 164
            ld d, a                 ; DE = #4000 + the address's low 14 bits [165]
            pop hl		; Hyp.cls 166
            ld (hl), e		; Hyp.cls 167
            inc hl		; Hyp.cls 168
            ld (hl), d		; Hyp.cls 169
            inc hl		; Hyp.cls 170
            ld (hl), c		; Hyp.cls 171
            inc hl		; Hyp.cls 172
            ld (hl), b		; Hyp.cls 173
			ret			; end of #asm

fn_hyp_fontinit:		; sub fontinit (asm keyword), Hyp.cls line 207
            ld (var_hyp_hsp), sp		; Hyp.cls 208
            ld sp, (ntc_csp)		; Hyp.cls 209
            ld bc, (var_hyp_hps)		; Hyp.cls 210
            out (c), c		; Hyp.cls 211
            ld de, 32               ; D = 0: a table, E = its first character [212]
            ld hl, #4000 + 4096		; Hyp.cls 213
            call #BBAB              ; TXT SET M TABLE (the matrices from 32 on, copied there) [214]
            di		; Hyp.cls 215
            ld de, #FF00            ; D <> 0: no table of its own any more [216]
            call #BBAB		; Hyp.cls 217
            di		; Hyp.cls 218
            ld bc, (ntc_rampt)		; Hyp.cls 219
            out (c), c		; Hyp.cls 220
            ld sp, (var_hyp_hsp)		; Hyp.cls 221
			ret			; end of #asm

asm_1_323_n:		; #asm, Hyp.cls line 323 (normal)
; CN_SB 1: the scrollback (Shift + Up / Down: 48 rows a slot, kept in a 16K page Main gives - #If
; SCROLLBACK in Main.bas, set the two together). Off for now: 526 bytes of main RAM (2026-10-16)
asm_1_323_n_CN_SB:      equ 0		; Hyp.cls 326
            ld (var_hyp_hsp), sp		; Hyp.cls 327
            ld sp, (ntc_csp)		; Hyp.cls 328
            ld bc, (var_hyp_con_pg)		; Hyp.cls 329
            out (c), c              ; the slot's page 3 at #4000: OBUF #7600, state #7682, page #7700 [330]
            ld (asm_1_323_n_cn_pg), bc		; Hyp.cls 331
            xor a		; Hyp.cls 332
            ld (asm_1_323_n_cn_pv), a		; Hyp.cls 333
            ld a, (var_hyp_con_front)		; Hyp.cls 334
            ld (asm_1_323_n_cn_front), a		; Hyp.cls 335
            ld a, (#7687)           ; its columns and rows (MODE) [336]
            ld (asm_1_323_n_cn_c), a		; Hyp.cls 337
            ld a, (#7688)		; Hyp.cls 338
            ld (asm_1_323_n_cn_r), a		; Hyp.cls 339
            ld a, (var_hyp_ccu)           ; the cursor off first, whatever comes (it was on: cn_was) [340]
            ld (asm_1_323_n_cn_was), a		; Hyp.cls 341
            or a		; Hyp.cls 342
            call nz, asm_1_323_n_cn_cuxor		; Hyp.cls 343
            ld hl, (var_hyp_con_n)		; Hyp.cls 344
            bit 7, h		; Hyp.cls 345
            jp nz, asm_1_323_n_cn_neg		; Hyp.cls 346
            ld (asm_1_323_n_cn_left), hl		; Hyp.cls 347
            IF asm_1_323_n_CN_SB		; Hyp.cls 348
            ld a, (asm_1_323_n_cn_front)        ; in front and looking back (scrollback): the page again first [349]
            or a		; Hyp.cls 350
            jr z, asm_1_323_n_cn_live		; Hyp.cls 351
            ld a, (#7F26)		; Hyp.cls 352
            or a		; Hyp.cls 353
            jr z, asm_1_323_n_cn_live		; Hyp.cls 354
            xor a		; Hyp.cls 355
            ld (#7F26), a		; Hyp.cls 356
            call asm_1_323_n_cn_cls		; Hyp.cls 357
            call asm_1_323_n_cn_strip		; Hyp.cls 358
            call asm_1_323_n_cn_draw		; Hyp.cls 359
            ld hl, (asm_1_323_n_cn_left)		; Hyp.cls 360
asm_1_323_n_cn_live:		; Hyp.cls 361
            ENDIF		; Hyp.cls 362
            ld hl, (var_hyp_con_src)		; Hyp.cls 363
            ld a, h		; Hyp.cls 364
            or l		; Hyp.cls 365
            jr nz, asm_1_323_n_cn_src		; Hyp.cls 366
            ld hl, #7600            ; src 0: the characters the program collected (OBUF) [367]
asm_1_323_n_cn_src:		; Hyp.cls 368
            ld (asm_1_323_n_cn_ptr), hl		; Hyp.cls 369
asm_1_323_n_cn_lp:		; Hyp.cls 370
            ld hl, (asm_1_323_n_cn_left)		; Hyp.cls 371
            ld a, h		; Hyp.cls 372
            or l		; Hyp.cls 373
            jr z, asm_1_323_n_cn_done		; Hyp.cls 374
            dec hl		; Hyp.cls 375
            ld (asm_1_323_n_cn_left), hl		; Hyp.cls 376
            ld hl, (asm_1_323_n_cn_ptr)		; Hyp.cls 377
            ld a, (hl)		; Hyp.cls 378
            inc hl		; Hyp.cls 379
            ld (asm_1_323_n_cn_ptr), hl		; Hyp.cls 380
            call asm_1_323_n_cn_char		; Hyp.cls 381
            jr asm_1_323_n_cn_lp		; Hyp.cls 382
asm_1_323_n_cn_done:		; Hyp.cls 383
            ld bc, (ntc_rampt)      ; the window's page back [384]
            out (c), c		; Hyp.cls 385
            ld sp, (var_hyp_hsp)		; Hyp.cls 386
            jp asm_1_323_n_cn_end		; Hyp.cls 387

; n < 0: -1 the whole page to the screen (it was cleared: Show), not looking back any more; -2
; the scrollback (src: the key - #F4 Shift + Up a screen back, #F5 Shift + Down one on), drawn
asm_1_323_n_cn_neg:		; Hyp.cls 391
            ld a, l		; Hyp.cls 392
            cp #FD                  ; -3: the cursor flashes - on (it was off), an underline XORed [393]
            jr nz, asm_1_323_n_cn_neg1          ; where the next character goes; off (it was on: done above) [394]
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 395
            or a		; Hyp.cls 396
            jr z, asm_1_323_n_cn_done		; Hyp.cls 397
            ld a, (var_hyp_nta)           ; the network blink: advance it (0.5s) while there's traffic [398]
            or a		; Hyp.cls 399
            jr z, asm_1_323_n_cn_nt1		; Hyp.cls 400
            dec a		; Hyp.cls 401
            ld (var_hyp_nta), a		; Hyp.cls 402
            ld a, (var_hyp_ntb)		; Hyp.cls 403
            xor 1		; Hyp.cls 404
            ld (var_hyp_ntb), a		; Hyp.cls 405
asm_1_323_n_cn_nt1:		; Hyp.cls 406
            call asm_1_323_n_cn_net		; Hyp.cls 407
            ld a, (asm_1_323_n_cn_was)		; Hyp.cls 408
            or a		; Hyp.cls 409
            jr nz, asm_1_323_n_cn_done		; Hyp.cls 410
            ld a, (#7682)		; Hyp.cls 411
            ld d, a		; Hyp.cls 412
            ld a, (#7683)		; Hyp.cls 413
            ld e, a		; Hyp.cls 414
            call asm_1_323_n_cn_scr		; Hyp.cls 415
            ld a, (v9_on)           ; (the V9990: the cell itself - V9.cls) [416]
            or a		; Hyp.cls 417
            jr nz, asm_1_323_n_cn_ca_v9		; Hyp.cls 418
            ld a, h		; Hyp.cls 419
            add a, #38              ; (its cell's last pixel line) [420]
            ld h, a		; Hyp.cls 421
asm_1_323_n_cn_ca_v9:		; Hyp.cls 422
            ld (asm_1_323_n_cn_ca), hl		; Hyp.cls 423
            call asm_1_323_n_cn_cuxor		; Hyp.cls 424
            jr asm_1_323_n_cn_done		; Hyp.cls 425
asm_1_323_n_cn_neg1:		; Hyp.cls 426
            IF asm_1_323_n_CN_SB		; Hyp.cls 427
            inc hl		; Hyp.cls 428
            ld a, h		; Hyp.cls 429
            or l		; Hyp.cls 430
            jr nz, asm_1_323_n_cn_view		; Hyp.cls 431
            ld (#7F26), a		; Hyp.cls 432
            ENDIF		; Hyp.cls 433
asm_1_323_n_cn_show:		; Hyp.cls 434
            call asm_1_323_n_cn_strip		; Hyp.cls 435
            call asm_1_323_n_cn_draw		; Hyp.cls 436
            jr asm_1_323_n_cn_done		; Hyp.cls 437
            IF asm_1_323_n_CN_SB		; Hyp.cls 438
asm_1_323_n_cn_view:		; Hyp.cls 439
            ld a, (#7F21)           ; (no history page: nothing) [440]
            or a		; Hyp.cls 441
            jr z, asm_1_323_n_cn_done		; Hyp.cls 442
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 443
            dec a		; Hyp.cls 444
            ld b, a                 ; a screen: its rows - 1 [445]
            ld a, (var_hyp_con_src)		; Hyp.cls 446
            cp #F4		; Hyp.cls 447
            ld a, (#7F26)		; Hyp.cls 448
            jr nz, asm_1_323_n_cn_vw_dn		; Hyp.cls 449
            add a, b		; Hyp.cls 450
            ld hl, #7F25		; Hyp.cls 451
            cp (hl)		; Hyp.cls 452
            jr c, asm_1_323_n_cn_vw_set		; Hyp.cls 453
            ld a, (hl)              ; (not past the oldest row kept) [454]
            jr asm_1_323_n_cn_vw_set		; Hyp.cls 455
asm_1_323_n_cn_vw_dn:		; Hyp.cls 456
            sub b		; Hyp.cls 457
            jr nc, asm_1_323_n_cn_vw_set		; Hyp.cls 458
            xor a		; Hyp.cls 459
asm_1_323_n_cn_vw_set:		; Hyp.cls 460
            ld hl, #7F26		; Hyp.cls 461
            cp (hl)		; Hyp.cls 462
            jr z, asm_1_323_n_cn_done		; Hyp.cls 463
            ld (hl), a		; Hyp.cls 464
            call asm_1_323_n_cn_cls		; Hyp.cls 465
            jr asm_1_323_n_cn_show		; Hyp.cls 466

            ENDIF		; Hyp.cls 468

; the screen's rows: the page's - or, looking back (#FF26 rows), the history's first, then the
; page's. Row e shows line count + e - back of history + page (count the rows kept, #FF25)
asm_1_323_n_cn_draw:		; Hyp.cls 472
            ld e, 0		; Hyp.cls 473
            IF asm_1_323_n_CN_SB		; Hyp.cls 474
asm_1_323_n_cn_dr_row:		; Hyp.cls 475
            push de		; Hyp.cls 476
            ld a, (#7F25)		; Hyp.cls 477
            add a, e		; Hyp.cls 478
            ld hl, #7F26		; Hyp.cls 479
            sub (hl)                ; the line: count + e - back [480]
            ld hl, #7F25		; Hyp.cls 481
            sub (hl)		; Hyp.cls 482
            jr c, asm_1_323_n_cn_dr_h		; Hyp.cls 483
            call asm_1_323_n_cn_rowa            ; HL = row (line - count) of the page [484]
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 485
            jr asm_1_323_n_cn_dr_go		; Hyp.cls 486
asm_1_323_n_cn_dr_h:		; Hyp.cls 487
            add a, (hl)		; Hyp.cls 488
            call asm_1_323_n_cn_hget            ; HL = the history's row (copied in), 80 characters at most [489]
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 490
            cp asm_1_323_n_HW		; Hyp.cls 491
            jr c, asm_1_323_n_cn_dr_go		; Hyp.cls 492
            ld a, asm_1_323_n_HW		; Hyp.cls 493
asm_1_323_n_cn_dr_go:		; Hyp.cls 494
            ld b, a		; Hyp.cls 495
            pop de		; Hyp.cls 496
            push de		; Hyp.cls 497
            ld d, 0		; Hyp.cls 498
asm_1_323_n_cn_dr_col:		; Hyp.cls 499
            ld a, (hl)		; Hyp.cls 500
            inc hl		; Hyp.cls 501
            cp 33		; Hyp.cls 502
            jr c, asm_1_323_n_cn_dr_sk		; Hyp.cls 503
            push hl		; Hyp.cls 504
            push de		; Hyp.cls 505
            push bc		; Hyp.cls 506
            call asm_1_323_n_cn_glyph		; Hyp.cls 507
            pop bc		; Hyp.cls 508
            pop de		; Hyp.cls 509
            pop hl		; Hyp.cls 510
asm_1_323_n_cn_dr_sk:		; Hyp.cls 511
            inc d		; Hyp.cls 512
            djnz asm_1_323_n_cn_dr_col		; Hyp.cls 513
            pop de		; Hyp.cls 514
            inc e		; Hyp.cls 515
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 516
            dec a		; Hyp.cls 517
            cp e		; Hyp.cls 518
            jr nc, asm_1_323_n_cn_dr_row		; Hyp.cls 519
            ret		; Hyp.cls 520
            ELSE		; Hyp.cls 521
asm_1_323_n_cn_sh_row:                          ; (no scrollback: the page's rows as they are) [522]
            push de		; Hyp.cls 523
            ld a, e		; Hyp.cls 524
            call asm_1_323_n_cn_rowa            ; HL = row e of the page [525]
            pop de		; Hyp.cls 526
            ld d, 0		; Hyp.cls 527
asm_1_323_n_cn_sh_col:		; Hyp.cls 528
            ld a, (hl)		; Hyp.cls 529
            inc hl		; Hyp.cls 530
            cp 33		; Hyp.cls 531
            jr c, asm_1_323_n_cn_sh_skip		; Hyp.cls 532
            push hl		; Hyp.cls 533
            push de		; Hyp.cls 534
            call asm_1_323_n_cn_glyph		; Hyp.cls 535
            pop de		; Hyp.cls 536
            pop hl		; Hyp.cls 537
asm_1_323_n_cn_sh_skip:		; Hyp.cls 538
            inc d		; Hyp.cls 539
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 540
            dec a		; Hyp.cls 541
            cp d		; Hyp.cls 542
            jr nc, asm_1_323_n_cn_sh_col		; Hyp.cls 543
            inc e		; Hyp.cls 544
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 545
            dec a		; Hyp.cls 546
            cp e		; Hyp.cls 547
            jr nc, asm_1_323_n_cn_sh_row		; Hyp.cls 548
            ret		; Hyp.cls 549
            ENDIF		; Hyp.cls 550

            IF asm_1_323_n_CN_SB		; Hyp.cls 552
; the scrollback: each row that scrolls off the top of the page - its first HW characters - goes
; to the slot's history: HROWS rows (a ring) in a 16K page of its own that Main gave it (#FF20:
; its RAM setting, 0 none; #FF22 where in it; #FF24 the next row written, #FF25 how many, #FF26
; how far back the screen looks). Copied 8 bytes at a time through the stack - only the window
; changes, so no main RAM for a buffer
asm_1_323_n_HW:         equ 80		; Hyp.cls 558
asm_1_323_n_HROWS:      equ 48		; Hyp.cls 559
asm_1_323_n_cn_hput:                            ; HL = the row going (the page) [560]
            ld a, (#7F21)		; Hyp.cls 561
            or a		; Hyp.cls 562
            ret z		; Hyp.cls 563
            ld (asm_1_323_n_cn_hs), hl		; Hyp.cls 564
            ld hl, (asm_1_323_n_cn_pg)		; Hyp.cls 565
            ld (asm_1_323_n_cn_h1), hl		; Hyp.cls 566
            ld hl, (#7F20)		; Hyp.cls 567
            ld (asm_1_323_n_cn_h2), hl		; Hyp.cls 568
            ld a, (#7F24)		; Hyp.cls 569
            call asm_1_323_n_cn_haddr		; Hyp.cls 570
            ld (asm_1_323_n_cn_hd), hl		; Hyp.cls 571
            ld hl, #7F24            ; the next row on, one more kept [572]
            ld a, (hl)		; Hyp.cls 573
            inc a		; Hyp.cls 574
            cp asm_1_323_n_HROWS		; Hyp.cls 575
            jr c, asm_1_323_n_cn_hp_h		; Hyp.cls 576
            xor a		; Hyp.cls 577
asm_1_323_n_cn_hp_h:		; Hyp.cls 578
            ld (hl), a		; Hyp.cls 579
            inc hl		; Hyp.cls 580
            ld a, (hl)		; Hyp.cls 581
            cp asm_1_323_n_HROWS		; Hyp.cls 582
            jr nc, asm_1_323_n_cn_hcp		; Hyp.cls 583
            inc (hl)		; Hyp.cls 584
; cn_hcp: HW bytes from cn_hs in RAM setting cn_h1 to cn_hd in cn_h2, then the slot's page back
asm_1_323_n_cn_hcp:		; Hyp.cls 586
            ld a, asm_1_323_n_HW / 8		; Hyp.cls 587
asm_1_323_n_cn_hc_lp:		; Hyp.cls 588
            ld (asm_1_323_n_cn_hn), a		; Hyp.cls 589
            ld bc, (asm_1_323_n_cn_h1)		; Hyp.cls 590
            out (c), c		; Hyp.cls 591
            ld hl, (asm_1_323_n_cn_hs)		; Hyp.cls 592
            ld b, 4		; Hyp.cls 593
asm_1_323_n_cn_hc_in:		; Hyp.cls 594
            ld e, (hl)		; Hyp.cls 595
            inc hl		; Hyp.cls 596
            ld d, (hl)		; Hyp.cls 597
            inc hl		; Hyp.cls 598
            push de		; Hyp.cls 599
            djnz asm_1_323_n_cn_hc_in		; Hyp.cls 600
            ld (asm_1_323_n_cn_hs), hl		; Hyp.cls 601
            ld bc, (asm_1_323_n_cn_h2)		; Hyp.cls 602
            out (c), c		; Hyp.cls 603
            ld hl, (asm_1_323_n_cn_hd)		; Hyp.cls 604
            ld de, 8		; Hyp.cls 605
            add hl, de		; Hyp.cls 606
            ld (asm_1_323_n_cn_hd), hl		; Hyp.cls 607
            ld b, 4		; Hyp.cls 608
asm_1_323_n_cn_hc_out:		; Hyp.cls 609
            pop de		; Hyp.cls 610
            dec hl		; Hyp.cls 611
            ld (hl), d		; Hyp.cls 612
            dec hl		; Hyp.cls 613
            ld (hl), e		; Hyp.cls 614
            djnz asm_1_323_n_cn_hc_out		; Hyp.cls 615
            ld a, (asm_1_323_n_cn_hn)		; Hyp.cls 616
            dec a		; Hyp.cls 617
            jr nz, asm_1_323_n_cn_hc_lp		; Hyp.cls 618
            ld bc, (asm_1_323_n_cn_pg)		; Hyp.cls 619
            out (c), c		; Hyp.cls 620
            ret		; Hyp.cls 621
asm_1_323_n_cn_hget:                            ; A = a line of the history (0 the oldest kept): copied to [622]
            ld hl, #7F24            ; #FF30 in the slot's page (HL) [623]
            add a, (hl)		; Hyp.cls 624
            inc hl		; Hyp.cls 625
            sub (hl)		; Hyp.cls 626
            jr nc, asm_1_323_n_cn_hg_r		; Hyp.cls 627
            add a, asm_1_323_n_HROWS		; Hyp.cls 628
asm_1_323_n_cn_hg_r:		; Hyp.cls 629
            call asm_1_323_n_cn_haddr		; Hyp.cls 630
            ld (asm_1_323_n_cn_hs), hl		; Hyp.cls 631
            ld hl, (#7F20)		; Hyp.cls 632
            ld (asm_1_323_n_cn_h1), hl		; Hyp.cls 633
            ld hl, (asm_1_323_n_cn_pg)		; Hyp.cls 634
            ld (asm_1_323_n_cn_h2), hl		; Hyp.cls 635
            ld hl, #7F30		; Hyp.cls 636
            ld (asm_1_323_n_cn_hd), hl		; Hyp.cls 637
            call asm_1_323_n_cn_hcp		; Hyp.cls 638
            ld hl, #7F30		; Hyp.cls 639
            ret		; Hyp.cls 640
asm_1_323_n_cn_haddr:                           ; A = a history row: HL = its address in the history page [641]
            ld e, a		; Hyp.cls 642
            ld a, asm_1_323_n_HW		; Hyp.cls 643
            call asm_1_323_n_cn_mul		; Hyp.cls 644
            ld de, (#7F22)		; Hyp.cls 645
            add hl, de		; Hyp.cls 646
            ret		; Hyp.cls 647
; cn_cls: the screen cleared (written only: the Library: ROM build's keyword ROM may be over it)
asm_1_323_n_cn_cls:		; Hyp.cls 649
            ld hl, #C000		; Hyp.cls 650
            ld bc, #4000		; Hyp.cls 651
asm_1_323_n_cn_cl_lp:		; Hyp.cls 652
            ld (hl), 0		; Hyp.cls 653
            inc hl		; Hyp.cls 654
            dec bc		; Hyp.cls 655
            ld a, b		; Hyp.cls 656
            or c		; Hyp.cls 657
            jr nz, asm_1_323_n_cn_cl_lp		; Hyp.cls 658
            ret		; Hyp.cls 659
            ENDIF		; Hyp.cls 660

; cn_char: A = one character
asm_1_323_n_cn_char:		; Hyp.cls 663
            ld b, a		; Hyp.cls 664
            ld a, (#7685)           ; in an escape sequence? [665]
            or a		; Hyp.cls 666
            jr nz, asm_1_323_n_cn_esc0		; Hyp.cls 667
            ld a, b		; Hyp.cls 668
            cp 32		; Hyp.cls 669
            jp nc, asm_1_323_n_cn_print		; Hyp.cls 670
            ld hl, asm_1_323_n_cn_pv            ; a control code: the cursor may move (the pointers redone) [671]
            ld (hl), 0		; Hyp.cls 672
            cp 27		; Hyp.cls 673
            jr z, asm_1_323_n_cn_setesc		; Hyp.cls 674
            cp 13		; Hyp.cls 675
            jr z, asm_1_323_n_cn_cr		; Hyp.cls 676
            cp 10		; Hyp.cls 677
            jp z, asm_1_323_n_cn_nl		; Hyp.cls 678
            cp 9		; Hyp.cls 679
            jr z, asm_1_323_n_cn_tab		; Hyp.cls 680
            cp 8		; Hyp.cls 681
            ret nz                  ; other control codes: nothing [682]
            ld a, (#7682)           ; BS: back one (not past the start of the row) [683]
            or a		; Hyp.cls 684
            ret z		; Hyp.cls 685
            dec a		; Hyp.cls 686
            ld (#7682), a		; Hyp.cls 687
            ret		; Hyp.cls 688
asm_1_323_n_cn_tab:                             ; TAB: spaces to the next column of 8 [689]
            ld b, ' '		; Hyp.cls 690
            call asm_1_323_n_cn_print		; Hyp.cls 691
            ld a, (#7682)		; Hyp.cls 692
            and 7		; Hyp.cls 693
            jr nz, asm_1_323_n_cn_tab		; Hyp.cls 694
            ret		; Hyp.cls 695
asm_1_323_n_cn_setesc:		; Hyp.cls 696
            ld a, 1		; Hyp.cls 697
            ld (#7685), a		; Hyp.cls 698
            ret		; Hyp.cls 699
asm_1_323_n_cn_cr:		; Hyp.cls 700
            xor a		; Hyp.cls 701
            ld (#7682), a		; Hyp.cls 702
            ret		; Hyp.cls 703
asm_1_323_n_cn_esc0:		; Hyp.cls 704
            ld hl, asm_1_323_n_cn_pv		; Hyp.cls 705
            ld (hl), 0		; Hyp.cls 706
asm_1_323_n_cn_esc:		; Hyp.cls 707
            cp 1		; Hyp.cls 708
            jr nz, asm_1_323_n_cn_esc2		; Hyp.cls 709
            xor a                   ; ESC x [710]
            ld (#7685), a		; Hyp.cls 711
            ld a, b		; Hyp.cls 712
            cp 'E'		; Hyp.cls 713
            jp z, asm_1_323_n_cn_clear		; Hyp.cls 714
            cp 'H'		; Hyp.cls 715
            jr z, asm_1_323_n_cn_home		; Hyp.cls 716
            cp 'I'		; Hyp.cls 717
            jp z, asm_1_323_n_cn_rev		; Hyp.cls 718
            cp 'Y'		; Hyp.cls 719
            jr z, asm_1_323_n_cn_sety		; Hyp.cls 720
            cp 'A'		; Hyp.cls 721
            jr z, asm_1_323_n_cn_up		; Hyp.cls 722
            cp 'B'		; Hyp.cls 723
            jr z, asm_1_323_n_cn_down		; Hyp.cls 724
            cp 'C'		; Hyp.cls 725
            jr z, asm_1_323_n_cn_right		; Hyp.cls 726
            cp 'D'		; Hyp.cls 727
            jr z, asm_1_323_n_cn_lft		; Hyp.cls 728
            cp 'K'		; Hyp.cls 729
            jp z, asm_1_323_n_cn_eol		; Hyp.cls 730
            cp 'J'		; Hyp.cls 731
            jp z, asm_1_323_n_cn_eos		; Hyp.cls 732
            cp 'l'		; Hyp.cls 733
            jp z, asm_1_323_n_cn_eln		; Hyp.cls 734
            cp 'o'		; Hyp.cls 735
            jp z, asm_1_323_n_cn_sol		; Hyp.cls 736
            cp 'd'		; Hyp.cls 737
            jp z, asm_1_323_n_cn_sos		; Hyp.cls 738
            cp 'M'		; Hyp.cls 739
            jp z, asm_1_323_n_cn_dell		; Hyp.cls 740
            cp 'L'		; Hyp.cls 741
            jp z, asm_1_323_n_cn_insl		; Hyp.cls 742
            ret                     ; (the rest - e f j k p q ...: nothing) [743]
asm_1_323_n_cn_sety:		; Hyp.cls 744
            ld a, 2		; Hyp.cls 745
            ld (#7685), a		; Hyp.cls 746
            ret		; Hyp.cls 747
asm_1_323_n_cn_up:                              ; ESC A, B, C, D: up, down, right, left (not past the edge) [748]
            ld hl, #7683		; Hyp.cls 749
            jr asm_1_323_n_cn_dec		; Hyp.cls 750
asm_1_323_n_cn_lft:		; Hyp.cls 751
            ld hl, #7682		; Hyp.cls 752
asm_1_323_n_cn_dec:		; Hyp.cls 753
            ld a, (hl)		; Hyp.cls 754
            or a		; Hyp.cls 755
            ret z		; Hyp.cls 756
            dec (hl)		; Hyp.cls 757
            ret		; Hyp.cls 758
asm_1_323_n_cn_down:		; Hyp.cls 759
            ld de, #7683		; Hyp.cls 760
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 761
            jr asm_1_323_n_cn_inc		; Hyp.cls 762
asm_1_323_n_cn_right:		; Hyp.cls 763
            ld de, #7682		; Hyp.cls 764
            ld hl, asm_1_323_n_cn_c		; Hyp.cls 765
asm_1_323_n_cn_inc:		; Hyp.cls 766
            ld a, (de)		; Hyp.cls 767
            inc a		; Hyp.cls 768
            cp (hl)		; Hyp.cls 769
            ret nc		; Hyp.cls 770
            ld (de), a		; Hyp.cls 771
            ret		; Hyp.cls 772
asm_1_323_n_cn_home:		; Hyp.cls 773
            xor a		; Hyp.cls 774
            ld (#7682), a		; Hyp.cls 775
            ld (#7683), a		; Hyp.cls 776
            ret		; Hyp.cls 777
asm_1_323_n_cn_esc2:		; Hyp.cls 778
            cp 2		; Hyp.cls 779
            jr nz, asm_1_323_n_cn_esc3		; Hyp.cls 780
            ld a, b                 ; ESC Y row [781]
            sub 32		; Hyp.cls 782
            ld (#7686), a		; Hyp.cls 783
            ld a, 3		; Hyp.cls 784
            ld (#7685), a		; Hyp.cls 785
            ret		; Hyp.cls 786
asm_1_323_n_cn_esc3:		; Hyp.cls 787
            xor a                   ; ESC Y row col [788]
            ld (#7685), a		; Hyp.cls 789
            ld a, b		; Hyp.cls 790
            sub 32		; Hyp.cls 791
            ld hl, asm_1_323_n_cn_c		; Hyp.cls 792
            cp (hl)		; Hyp.cls 793
            jr c, asm_1_323_n_cn_e3_col		; Hyp.cls 794
            xor a		; Hyp.cls 795
asm_1_323_n_cn_e3_col:		; Hyp.cls 796
            ld (#7682), a		; Hyp.cls 797
            ld a, (#7686)		; Hyp.cls 798
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 799
            cp (hl)		; Hyp.cls 800
            jr c, asm_1_323_n_cn_e3_row		; Hyp.cls 801
            xor a		; Hyp.cls 802
asm_1_323_n_cn_e3_row:		; Hyp.cls 803
            ld (#7683), a		; Hyp.cls 804
            ret		; Hyp.cls 805

; a printable character (B): into the page, on the screen if in front, the column on. The page
; and screen pointers are worked out at the first character after the cursor moved (cn_pv 0),
; then just stepped on - a run of characters costs the 8 screen bytes each, not a sum each
asm_1_323_n_cn_print:		; Hyp.cls 810
            ld a, (asm_1_323_n_cn_pv)		; Hyp.cls 811
            or a		; Hyp.cls 812
            jr nz, asm_1_323_n_cn_pr_have		; Hyp.cls 813
            ld a, (#7683)		; Hyp.cls 814
            call asm_1_323_n_cn_rowa		; Hyp.cls 815
            ld a, (#7682)		; Hyp.cls 816
            ld e, a		; Hyp.cls 817
            ld d, 0		; Hyp.cls 818
            add hl, de		; Hyp.cls 819
            ld (asm_1_323_n_cn_pp), hl		; Hyp.cls 820
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 821
            or a		; Hyp.cls 822
            jr z, asm_1_323_n_cn_pr_set		; Hyp.cls 823
            ld a, (#7682)		; Hyp.cls 824
            ld d, a		; Hyp.cls 825
            ld a, (#7683)		; Hyp.cls 826
            ld e, a		; Hyp.cls 827
            push bc                 ; (B: the character) [828]
            call asm_1_323_n_cn_scr		; Hyp.cls 829
            pop bc		; Hyp.cls 830
            ld (asm_1_323_n_cn_sp), hl		; Hyp.cls 831
asm_1_323_n_cn_pr_set:		; Hyp.cls 832
            ld a, 1		; Hyp.cls 833
            ld (asm_1_323_n_cn_pv), a		; Hyp.cls 834
asm_1_323_n_cn_pr_have:		; Hyp.cls 835
            ld hl, (asm_1_323_n_cn_pp)          ; the page [836]
            ld (hl), b		; Hyp.cls 837
            inc hl		; Hyp.cls 838
            ld (asm_1_323_n_cn_pp), hl		; Hyp.cls 839
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 840
            or a		; Hyp.cls 841
            jr z, asm_1_323_n_cn_pr_adv		; Hyp.cls 842
            ld hl, (asm_1_323_n_cn_sp)          ; the screen [843]
            push hl		; Hyp.cls 844
            ld a, b		; Hyp.cls 845
            call asm_1_323_n_cn_glyph8		; Hyp.cls 846
            pop hl		; Hyp.cls 847
            call asm_1_323_n_cn_next		; Hyp.cls 848
            ld (asm_1_323_n_cn_sp), hl		; Hyp.cls 849
asm_1_323_n_cn_pr_adv:		; Hyp.cls 850
            ld hl, #7682		; Hyp.cls 851
            inc (hl)		; Hyp.cls 852
            ld a, (hl)		; Hyp.cls 853
            ld hl, asm_1_323_n_cn_c		; Hyp.cls 854
            cp (hl)		; Hyp.cls 855
            ret c		; Hyp.cls 856
            xor a                   ; past the last column: the next row [857]
            ld (#7682), a		; Hyp.cls 858
            ld (asm_1_323_n_cn_pv), a		; Hyp.cls 859
; a line feed: the next row, or the page (and the screen) scroll
asm_1_323_n_cn_nl:		; Hyp.cls 861
            ld a, (#7683)		; Hyp.cls 862
            inc a		; Hyp.cls 863
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 864
            cp (hl)		; Hyp.cls 865
            jr nc, asm_1_323_n_cn_scroll		; Hyp.cls 866
            ld (#7683), a		; Hyp.cls 867
            ret		; Hyp.cls 868
asm_1_323_n_cn_scroll:		; Hyp.cls 869
            ld a, (#7684)           ; the ring's top row moves on (no copy) [870]
            inc a		; Hyp.cls 871
            cp (hl)		; Hyp.cls 872
            jr c, asm_1_323_n_cn_sc_top		; Hyp.cls 873
            xor a		; Hyp.cls 874
asm_1_323_n_cn_sc_top:		; Hyp.cls 875
            ld (#7684), a		; Hyp.cls 876
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 877
            dec a		; Hyp.cls 878
            call asm_1_323_n_cn_rowa            ; the new last row cleared (the old top row: kept first) [879]
            IF asm_1_323_n_CN_SB		; Hyp.cls 880
            push hl		; Hyp.cls 881
            call asm_1_323_n_cn_hput		; Hyp.cls 882
            pop hl		; Hyp.cls 883
            ENDIF		; Hyp.cls 884
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 885
            ld b, a		; Hyp.cls 886
asm_1_323_n_cn_sc_cl:		; Hyp.cls 887
            ld (hl), ' '		; Hyp.cls 888
            inc hl		; Hyp.cls 889
            djnz asm_1_323_n_cn_sc_cl		; Hyp.cls 890
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 891
            or a		; Hyp.cls 892
            ret z		; Hyp.cls 893
            ld a, (v9_on)           ; the V9990: its top row a row on (its scroll register) [894]
            or a		; Hyp.cls 895
            jr z, asm_1_323_n_cn_sc_cpc		; Hyp.cls 896
            ld hl, v9_tr		; Hyp.cls 897
            inc (hl)		; Hyp.cls 898
            ld a, (hl)		; Hyp.cls 899
            call v9_top		; Hyp.cls 900
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 901
            dec a		; Hyp.cls 902
            ld e, a		; Hyp.cls 903
            jr asm_1_323_n_cn_sc_clr		; Hyp.cls 904
asm_1_323_n_cn_sc_cpc:		; Hyp.cls 905
            ld hl, (var_hyp_sco)          ; the screen: its start a row on (R12, R13), the new last row [906]
            ld de, (var_hyp_scc)          ; cleared, the status strip again (it went off the top) [907]
            add hl, de		; Hyp.cls 908
            ld a, h		; Hyp.cls 909
            and #07		; Hyp.cls 910
            ld h, a		; Hyp.cls 911
            ld (var_hyp_sco), hl		; Hyp.cls 912
            call asm_1_323_n_cn_crtc		; Hyp.cls 913
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 914
            dec a		; Hyp.cls 915
            ld e, a		; Hyp.cls 916
asm_1_323_n_cn_sc_clr:                          ; E = a screen row: cleared, then the status strip again [917]
            ld a, (v9_on)		; Hyp.cls 918
            or a		; Hyp.cls 919
            jr z, asm_1_323_n_cn_sc_c0		; Hyp.cls 920
            ld a, (v9_tr)           ; the V9990: that row, and those under the console to the [921]
            add a, e                ; screen's last (26: 26.5 shown) - the ring's old rows [922]
            call v9_clrow		; Hyp.cls 923
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 924
asm_1_323_n_cn_sc_v9:		; Hyp.cls 925
            cp 27		; Hyp.cls 926
            jp nc, asm_1_323_n_cn_strip		; Hyp.cls 927
            push af		; Hyp.cls 928
            ld hl, v9_tr		; Hyp.cls 929
            add a, (hl)		; Hyp.cls 930
            call v9_clrow		; Hyp.cls 931
            pop af		; Hyp.cls 932
            inc a		; Hyp.cls 933
            jr asm_1_323_n_cn_sc_v9		; Hyp.cls 934
asm_1_323_n_cn_sc_c0:		; Hyp.cls 935
            ld d, 0		; Hyp.cls 936
            call asm_1_323_n_cn_scr		; Hyp.cls 937
            ld b, 8		; Hyp.cls 938
asm_1_323_n_cn_sc_ln:		; Hyp.cls 939
            push bc		; Hyp.cls 940
            push hl		; Hyp.cls 941
            ld a, (var_hyp_scc)		; Hyp.cls 942
            ld b, a		; Hyp.cls 943
asm_1_323_n_cn_sc_b:		; Hyp.cls 944
            ld (hl), 0		; Hyp.cls 945
            call asm_1_323_n_cn_next		; Hyp.cls 946
            djnz asm_1_323_n_cn_sc_b		; Hyp.cls 947
            pop hl		; Hyp.cls 948
            ld a, h		; Hyp.cls 949
            add a, 8		; Hyp.cls 950
            ld h, a		; Hyp.cls 951
            pop bc		; Hyp.cls 952
            djnz asm_1_323_n_cn_sc_ln		; Hyp.cls 953
            jp asm_1_323_n_cn_strip		; Hyp.cls 954

; ESC I (reverse line feed): the row before, or on the top row the page (and the screen) scroll
; back: the ring's top row a row back, the new top row cleared; on the screen its start a row
; back (R12, R13) and the new top row cleared - the line feed's scroll the other way
asm_1_323_n_cn_rev:		; Hyp.cls 959
            ld a, (#7683)		; Hyp.cls 960
            or a		; Hyp.cls 961
            jr z, asm_1_323_n_cn_rv_sc		; Hyp.cls 962
            dec a		; Hyp.cls 963
            ld (#7683), a		; Hyp.cls 964
            ret		; Hyp.cls 965
asm_1_323_n_cn_rv_sc:		; Hyp.cls 966
            ld a, (#7684)		; Hyp.cls 967
            or a		; Hyp.cls 968
            jr nz, asm_1_323_n_cn_rv_top		; Hyp.cls 969
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 970
asm_1_323_n_cn_rv_top:		; Hyp.cls 971
            dec a		; Hyp.cls 972
            ld (#7684), a		; Hyp.cls 973
            xor a		; Hyp.cls 974
            call asm_1_323_n_cn_rowa            ; (row 0 of the page now) [975]
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 976
            ld b, a		; Hyp.cls 977
asm_1_323_n_cn_rv_cl:		; Hyp.cls 978
            ld (hl), ' '		; Hyp.cls 979
            inc hl		; Hyp.cls 980
            djnz asm_1_323_n_cn_rv_cl		; Hyp.cls 981
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 982
            or a		; Hyp.cls 983
            ret z		; Hyp.cls 984
            ld a, (v9_on)           ; the V9990: its top row a row back [985]
            or a		; Hyp.cls 986
            jr z, asm_1_323_n_cn_rv_cpc		; Hyp.cls 987
            ld hl, v9_tr		; Hyp.cls 988
            dec (hl)		; Hyp.cls 989
            ld a, (hl)		; Hyp.cls 990
            call v9_top		; Hyp.cls 991
            ld e, 0		; Hyp.cls 992
            jp asm_1_323_n_cn_sc_clr		; Hyp.cls 993
asm_1_323_n_cn_rv_cpc:		; Hyp.cls 994
            ld hl, (var_hyp_sco)		; Hyp.cls 995
            ld de, (var_hyp_scc)		; Hyp.cls 996
            or a		; Hyp.cls 997
            sbc hl, de		; Hyp.cls 998
            ld a, h		; Hyp.cls 999
            and #07		; Hyp.cls 1000
            ld h, a		; Hyp.cls 1001
            ld (var_hyp_sco), hl		; Hyp.cls 1002
            call asm_1_323_n_cn_crtc		; Hyp.cls 1003
            ld e, 0		; Hyp.cls 1004
            jp asm_1_323_n_cn_sc_clr		; Hyp.cls 1005

; ESC K the row from the cursor on cleared, J the rest of the page too, l the whole row, o the
; row up to the cursor, d the page up to it; M the cursor's row deleted (those below up a row, a
; blank one at the end), L a blank one put in (those below down, the last gone) - the column 0.
; The page changed first, then its rows drawn again on the screen when in front
asm_1_323_n_cn_eol:		; Hyp.cls 1011
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1012
            ld hl, #7682		; Hyp.cls 1013
            sub (hl)		; Hyp.cls 1014
            ld b, a		; Hyp.cls 1015
            ld d, (hl)		; Hyp.cls 1016
            ld a, (#7683)		; Hyp.cls 1017
            ld e, a		; Hyp.cls 1018
            jp asm_1_323_n_cn_wipen		; Hyp.cls 1019
asm_1_323_n_cn_eos:		; Hyp.cls 1020
            call asm_1_323_n_cn_eol		; Hyp.cls 1021
            ld a, (#7683)		; Hyp.cls 1022
asm_1_323_n_cn_eos_lp:		; Hyp.cls 1023
            inc a		; Hyp.cls 1024
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 1025
            cp (hl)		; Hyp.cls 1026
            ret nc		; Hyp.cls 1027
            push af		; Hyp.cls 1028
            ld e, a		; Hyp.cls 1029
            call asm_1_323_n_cn_wrow		; Hyp.cls 1030
            pop af		; Hyp.cls 1031
            jr asm_1_323_n_cn_eos_lp		; Hyp.cls 1032
asm_1_323_n_cn_eln:		; Hyp.cls 1033
            ld a, (#7683)		; Hyp.cls 1034
            ld e, a		; Hyp.cls 1035
            jp asm_1_323_n_cn_wrow		; Hyp.cls 1036
asm_1_323_n_cn_sol:		; Hyp.cls 1037
            ld a, (#7682)		; Hyp.cls 1038
            inc a		; Hyp.cls 1039
            ld b, a		; Hyp.cls 1040
            ld d, 0		; Hyp.cls 1041
            ld a, (#7683)		; Hyp.cls 1042
            ld e, a		; Hyp.cls 1043
            jp asm_1_323_n_cn_wipen		; Hyp.cls 1044
asm_1_323_n_cn_sos:		; Hyp.cls 1045
            call asm_1_323_n_cn_sol		; Hyp.cls 1046
            ld a, (#7683)		; Hyp.cls 1047
asm_1_323_n_cn_sos_lp:		; Hyp.cls 1048
            or a		; Hyp.cls 1049
            ret z		; Hyp.cls 1050
            dec a		; Hyp.cls 1051
            push af		; Hyp.cls 1052
            ld e, a		; Hyp.cls 1053
            call asm_1_323_n_cn_wrow		; Hyp.cls 1054
            pop af		; Hyp.cls 1055
            jr asm_1_323_n_cn_sos_lp		; Hyp.cls 1056
asm_1_323_n_cn_dell:		; Hyp.cls 1057
            xor a		; Hyp.cls 1058
            ld (#7682), a		; Hyp.cls 1059
            ld a, (#7683)		; Hyp.cls 1060
            ld b, a                 ; B: the row filled from the one below [1061]
asm_1_323_n_cn_dl_lp:		; Hyp.cls 1062
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1063
            dec a		; Hyp.cls 1064
            cp b		; Hyp.cls 1065
            jr z, asm_1_323_n_cn_dl_end		; Hyp.cls 1066
            ld c, b		; Hyp.cls 1067
            inc c		; Hyp.cls 1068
            ld a, b		; Hyp.cls 1069
            push bc		; Hyp.cls 1070
            call asm_1_323_n_cn_cpr		; Hyp.cls 1071
            pop bc		; Hyp.cls 1072
            inc b		; Hyp.cls 1073
            jr asm_1_323_n_cn_dl_lp		; Hyp.cls 1074
asm_1_323_n_cn_dl_end:		; Hyp.cls 1075
            ld e, b		; Hyp.cls 1076
            call asm_1_323_n_cn_wrow            ; the last row blank [1077]
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1078
            dec a		; Hyp.cls 1079
            ld c, a		; Hyp.cls 1080
            ld a, (#7683)		; Hyp.cls 1081
            jr asm_1_323_n_cn_redr		; Hyp.cls 1082
asm_1_323_n_cn_insl:		; Hyp.cls 1083
            xor a		; Hyp.cls 1084
            ld (#7682), a		; Hyp.cls 1085
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1086
            dec a		; Hyp.cls 1087
            ld b, a                 ; B: the row filled from the one above [1088]
asm_1_323_n_cn_il_lp:		; Hyp.cls 1089
            ld a, (#7683)		; Hyp.cls 1090
            cp b		; Hyp.cls 1091
            jr z, asm_1_323_n_cn_il_end		; Hyp.cls 1092
            ld c, b		; Hyp.cls 1093
            dec c		; Hyp.cls 1094
            ld a, b		; Hyp.cls 1095
            push bc		; Hyp.cls 1096
            call asm_1_323_n_cn_cpr		; Hyp.cls 1097
            pop bc		; Hyp.cls 1098
            dec b		; Hyp.cls 1099
            jr asm_1_323_n_cn_il_lp		; Hyp.cls 1100
asm_1_323_n_cn_il_end:		; Hyp.cls 1101
            ld e, b		; Hyp.cls 1102
            call asm_1_323_n_cn_wrow            ; the cursor's row blank [1103]
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1104
            ld c, a		; Hyp.cls 1105
            ld a, (#7683)		; Hyp.cls 1106
            inc a		; Hyp.cls 1107
; cn_redr: rows A to C - 1 drawn again from the page
asm_1_323_n_cn_redr:		; Hyp.cls 1109
            cp c		; Hyp.cls 1110
            ret nc		; Hyp.cls 1111
            push af		; Hyp.cls 1112
            push bc		; Hyp.cls 1113
            ld e, a		; Hyp.cls 1114
            ld d, 0		; Hyp.cls 1115
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1116
            ld b, a		; Hyp.cls 1117
            call asm_1_323_n_cn_drwn		; Hyp.cls 1118
            pop bc		; Hyp.cls 1119
            pop af		; Hyp.cls 1120
            inc a		; Hyp.cls 1121
            jr asm_1_323_n_cn_redr		; Hyp.cls 1122
; cn_cpr: the page's row C copied to its row A
asm_1_323_n_cn_cpr:		; Hyp.cls 1124
            push af		; Hyp.cls 1125
            ld a, c		; Hyp.cls 1126
            call asm_1_323_n_cn_rowa		; Hyp.cls 1127
            pop af		; Hyp.cls 1128
            push hl		; Hyp.cls 1129
            call asm_1_323_n_cn_rowa		; Hyp.cls 1130
            ex de, hl		; Hyp.cls 1131
            pop hl		; Hyp.cls 1132
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1133
            ld c, a		; Hyp.cls 1134
            ld b, 0		; Hyp.cls 1135
            ldir		; Hyp.cls 1136
            ret		; Hyp.cls 1137
; cn_wrow: row E blank; cn_wipen: B characters of row E from column D blank (B > 0) - in the page,
; then drawn (cn_drwn: B characters of row E from column D, from the page, when in front)
asm_1_323_n_cn_wrow:		; Hyp.cls 1140
            ld d, 0		; Hyp.cls 1141
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1142
            ld b, a		; Hyp.cls 1143
asm_1_323_n_cn_wipen:		; Hyp.cls 1144
            push de		; Hyp.cls 1145
            push bc		; Hyp.cls 1146
            ld a, e		; Hyp.cls 1147
            call asm_1_323_n_cn_rowa		; Hyp.cls 1148
            pop bc		; Hyp.cls 1149
            pop de		; Hyp.cls 1150
            push bc		; Hyp.cls 1151
            ld a, l		; Hyp.cls 1152
            add a, d		; Hyp.cls 1153
            ld l, a		; Hyp.cls 1154
            jr nc, asm_1_323_n_cn_wn_lp		; Hyp.cls 1155
            inc h		; Hyp.cls 1156
asm_1_323_n_cn_wn_lp:		; Hyp.cls 1157
            ld (hl), ' '		; Hyp.cls 1158
            inc hl		; Hyp.cls 1159
            djnz asm_1_323_n_cn_wn_lp		; Hyp.cls 1160
            pop bc		; Hyp.cls 1161
asm_1_323_n_cn_drwn:		; Hyp.cls 1162
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1163
            or a		; Hyp.cls 1164
            ret z		; Hyp.cls 1165
            push de		; Hyp.cls 1166
            push bc		; Hyp.cls 1167
            ld a, e		; Hyp.cls 1168
            call asm_1_323_n_cn_rowa		; Hyp.cls 1169
            pop bc		; Hyp.cls 1170
            pop de		; Hyp.cls 1171
            ld a, l		; Hyp.cls 1172
            add a, d		; Hyp.cls 1173
            ld l, a		; Hyp.cls 1174
            jr nc, asm_1_323_n_cn_dw_p		; Hyp.cls 1175
            inc h		; Hyp.cls 1176
asm_1_323_n_cn_dw_p:                            ; the screen address worked out once, then stepped on (as [1177]
            push hl                 ; cn_print: a sum each character was a fifth of the time [1178]
            push bc                 ; a screen of text took - ESC K's) [1179]
            call asm_1_323_n_cn_scr		; Hyp.cls 1180
            pop bc		; Hyp.cls 1181
            pop de                  ; DE: the page's characters, HL the screen [1182]
asm_1_323_n_cn_dw_lp:		; Hyp.cls 1183
            ld a, (de)		; Hyp.cls 1184
            inc de		; Hyp.cls 1185
            push hl		; Hyp.cls 1186
            push de		; Hyp.cls 1187
            push bc		; Hyp.cls 1188
            call asm_1_323_n_cn_glyph8		; Hyp.cls 1189
            pop bc		; Hyp.cls 1190
            pop de		; Hyp.cls 1191
            pop hl		; Hyp.cls 1192
            call asm_1_323_n_cn_next		; Hyp.cls 1193
            djnz asm_1_323_n_cn_dw_lp		; Hyp.cls 1194
            ret		; Hyp.cls 1195

; ESC E: the page cleared, column, row and ring back to 0; the screen too if in front (written,
; not copied: the Library: ROM build may have the keyword ROM over it for reads)
asm_1_323_n_cn_clear:		; Hyp.cls 1199
            ld hl, #7700		; Hyp.cls 1200
            ld de, #7701		; Hyp.cls 1201
            ld (hl), ' '		; Hyp.cls 1202
            ld bc, 2047		; Hyp.cls 1203
            ldir		; Hyp.cls 1204
            xor a		; Hyp.cls 1205
            ld (#7682), a		; Hyp.cls 1206
            ld (#7683), a		; Hyp.cls 1207
            ld (#7684), a		; Hyp.cls 1208
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1209
            or a		; Hyp.cls 1210
            ret z		; Hyp.cls 1211
            ld hl, 0		; Hyp.cls 1212
            ld (var_hyp_sco), hl		; Hyp.cls 1213
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1214]
            call asm_1_323_n_cn_crtc		; Hyp.cls 1215
            ld a, (v9_on)           ; the V9990: its top row 0, its ring cleared [1216]
            or a		; Hyp.cls 1217
            jr z, asm_1_323_n_cn_cl_cpc		; Hyp.cls 1218
            xor a		; Hyp.cls 1219
            ld (v9_tr), a		; Hyp.cls 1220
            call v9_top		; Hyp.cls 1221
            call v9_clrall		; Hyp.cls 1222
            jr asm_1_323_n_cn_strip		; Hyp.cls 1223
asm_1_323_n_cn_cl_cpc:		; Hyp.cls 1224
            xor a		; Hyp.cls 1225
            ld hl, #C000		; Hyp.cls 1226
            ld c, #40		; Hyp.cls 1227
asm_1_323_n_cn_cl_l:		; Hyp.cls 1228
            ld b, 0		; Hyp.cls 1229
asm_1_323_n_cn_cl_b:		; Hyp.cls 1230
            ld (hl), a		; Hyp.cls 1231
            inc hl		; Hyp.cls 1232
            djnz asm_1_323_n_cn_cl_b		; Hyp.cls 1233
            dec c		; Hyp.cls 1234
            jr nz, asm_1_323_n_cn_cl_l		; Hyp.cls 1235
; cn_strip: MODE S (the screen wider than the console): the status strip's 4 characters (#F68A)
; at the top of the columns right of the console
asm_1_323_n_cn_strip:		; Hyp.cls 1238
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1239
            or a		; Hyp.cls 1240
            ret z		; Hyp.cls 1241
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1242
            ld d, a		; Hyp.cls 1243
            ld a, (var_hyp_scc)		; Hyp.cls 1244
            cp d		; Hyp.cls 1245
            ret z		; Hyp.cls 1246
            ret c		; Hyp.cls 1247
            ld e, 0		; Hyp.cls 1248
            ld hl, #768A		; Hyp.cls 1249
            ld b, 4		; Hyp.cls 1250
asm_1_323_n_cn_st_lp:		; Hyp.cls 1251
            ld a, (hl)		; Hyp.cls 1252
            push hl		; Hyp.cls 1253
            push de		; Hyp.cls 1254
            push bc		; Hyp.cls 1255
            call asm_1_323_n_cn_glyph		; Hyp.cls 1256
            pop bc		; Hyp.cls 1257
            pop de		; Hyp.cls 1258
            pop hl		; Hyp.cls 1259
            inc hl		; Hyp.cls 1260
            inc d		; Hyp.cls 1261
            djnz asm_1_323_n_cn_st_lp		; Hyp.cls 1262
            jp asm_1_323_n_cn_net                       ; then the network indicator, two rows down [1263]

; cn_net: the network indicator - the status strip's row 2 (row 1 left blank under [1]). 'N' when
; the network's up and idle; it blinks N / blank while there's traffic (nta, counted down by the
; 0.5s cursor-flash tick); '-' when the network's off. The cell is system-wide (not a slot's), so
; its state is in class vars (ntu / nta / ntb), reachable from the NET service's block too
asm_1_323_n_cn_net:		; Hyp.cls 1269
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1270
            or a		; Hyp.cls 1271
            ret z		; Hyp.cls 1272
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1273
            ld d, a		; Hyp.cls 1274
            ld a, (var_hyp_scc)		; Hyp.cls 1275
            cp d		; Hyp.cls 1276
            ret z		; Hyp.cls 1277
            ret c		; Hyp.cls 1278
            ld a, (var_hyp_ntu)		; Hyp.cls 1279
            or a		; Hyp.cls 1280
            jr z, asm_1_323_n_cn_net_off                ; the network's off: '-' [1281]
            ld a, (var_hyp_nta)                   ; up: steady 'N', or blank on the odd blink while busy [1282]
            or a		; Hyp.cls 1283
            ld a, 78		; Hyp.cls 1284
            jr z, asm_1_323_n_cn_net_put		; Hyp.cls 1285
            ld a, (var_hyp_ntb)		; Hyp.cls 1286
            and 1		; Hyp.cls 1287
            ld a, 78		; Hyp.cls 1288
            jr z, asm_1_323_n_cn_net_put		; Hyp.cls 1289
            ld a, 32		; Hyp.cls 1290
            jr asm_1_323_n_cn_net_put		; Hyp.cls 1291
asm_1_323_n_cn_net_off:		; Hyp.cls 1292
            ld a, 45		; Hyp.cls 1293
asm_1_323_n_cn_net_put:		; Hyp.cls 1294
            ld (asm_1_323_n_cn_nbuf + 1), a		; Hyp.cls 1295
            ld hl, asm_1_323_n_cn_blank4                ; row 1 blanked first: a hardware scroll moves the cell [1296]
            ld e, 1                         ; up into it (the strip is drawn a character at a time, [1297]
            call asm_1_323_n_cn_net_row                 ; not as a whole) - seen as [N] on two rows [1298]
            ld hl, asm_1_323_n_cn_nbuf		; Hyp.cls 1299
            ld e, 2                         ; row 2 (row 1 blank, under [1] at row 0) [1300]
asm_1_323_n_cn_net_row:		; Hyp.cls 1301
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1302
            ld d, a                         ; the first strip column [1303]
            ld b, 4		; Hyp.cls 1304
asm_1_323_n_cn_net_lp:		; Hyp.cls 1305
            ld a, (hl)		; Hyp.cls 1306
            push hl		; Hyp.cls 1307
            push de		; Hyp.cls 1308
            push bc		; Hyp.cls 1309
            call asm_1_323_n_cn_glyph		; Hyp.cls 1310
            pop bc		; Hyp.cls 1311
            pop de		; Hyp.cls 1312
            pop hl		; Hyp.cls 1313
            inc hl		; Hyp.cls 1314
            inc d		; Hyp.cls 1315
            djnz asm_1_323_n_cn_net_lp		; Hyp.cls 1316
            ret		; Hyp.cls 1317
asm_1_323_n_cn_nbuf:    db 91, 78, 93, 32               ; "[N] "; +1 is overwritten with N / - / blank [1318]
asm_1_323_n_cn_blank4:  db 32, 32, 32, 32               ; (row 1 of the strip) [1319]

; cn_crtc: the screen's start (sco, bytes) to the CRTC: R12 = #30 + its words' high 2 bits, R13
; the low 8 (#C000, MA10 / MA11 clear: kept within 2K, never the carry into the next 16K)
asm_1_323_n_cn_crtc:		; Hyp.cls 1323
            ld hl, (var_hyp_sco)		; Hyp.cls 1324
            srl h		; Hyp.cls 1325
            rr l		; Hyp.cls 1326
            ld a, h		; Hyp.cls 1327
            and 3		; Hyp.cls 1328
            or #30		; Hyp.cls 1329
            ld bc, #BC0C		; Hyp.cls 1330
            out (c), c		; Hyp.cls 1331
            inc b		; Hyp.cls 1332
            out (c), a		; Hyp.cls 1333
            ld bc, #BC0D		; Hyp.cls 1334
            out (c), c		; Hyp.cls 1335
            inc b		; Hyp.cls 1336
            out (c), l		; Hyp.cls 1337
            ret		; Hyp.cls 1338

; cn_rowa: A = row of the screen -> HL = its row in the page ring (#7700 + ((top + A) mod rows)
; * columns)
asm_1_323_n_cn_rowa:		; Hyp.cls 1342
            ld hl, #7684		; Hyp.cls 1343
            add a, (hl)		; Hyp.cls 1344
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 1345
            cp (hl)		; Hyp.cls 1346
            jr c, asm_1_323_n_cn_ra_in		; Hyp.cls 1347
            sub (hl)		; Hyp.cls 1348
asm_1_323_n_cn_ra_in:		; Hyp.cls 1349
            ld e, a		; Hyp.cls 1350
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1351
            call asm_1_323_n_cn_mul		; Hyp.cls 1352
            ld de, #7700		; Hyp.cls 1353
            add hl, de		; Hyp.cls 1354
            ret		; Hyp.cls 1355

; cn_mul: HL = A * E (BC kept; D = 0 after)
asm_1_323_n_cn_mul:		; Hyp.cls 1358
            push bc		; Hyp.cls 1359
            ld hl, 0		; Hyp.cls 1360
            ld d, 0		; Hyp.cls 1361
            ld b, 8		; Hyp.cls 1362
asm_1_323_n_cn_mu_lp:		; Hyp.cls 1363
            add hl, hl		; Hyp.cls 1364
            rlca		; Hyp.cls 1365
            jr nc, asm_1_323_n_cn_mu_n		; Hyp.cls 1366
            add hl, de		; Hyp.cls 1367
asm_1_323_n_cn_mu_n:		; Hyp.cls 1368
            djnz asm_1_323_n_cn_mu_lp		; Hyp.cls 1369
            pop bc		; Hyp.cls 1370
            ret		; Hyp.cls 1371

; cn_next: HL = the next screen byte: + 1 within its 2K line block (BC kept)
asm_1_323_n_cn_next:		; Hyp.cls 1374
            ld a, (v9_on)           ; (the V9990: the next column) [1375]
            or a		; Hyp.cls 1376
            jr z, asm_1_323_n_cn_nx_cpc		; Hyp.cls 1377
            inc l		; Hyp.cls 1378
            ret		; Hyp.cls 1379
asm_1_323_n_cn_nx_cpc:		; Hyp.cls 1380
            inc l		; Hyp.cls 1381
            ret nz		; Hyp.cls 1382
            ld a, h		; Hyp.cls 1383
            inc a		; Hyp.cls 1384
            and #07		; Hyp.cls 1385
            push bc		; Hyp.cls 1386
            ld c, a		; Hyp.cls 1387
            ld a, h		; Hyp.cls 1388
            and #F8		; Hyp.cls 1389
            or c		; Hyp.cls 1390
            ld h, a		; Hyp.cls 1391
            pop bc		; Hyp.cls 1392
            ret		; Hyp.cls 1393

; cn_glyph: A = character, D = column, E = row: drawn (cn_show)
asm_1_323_n_cn_glyph:		; Hyp.cls 1396
            push af		; Hyp.cls 1397
            call asm_1_323_n_cn_scr		; Hyp.cls 1398
            pop af		; Hyp.cls 1399
; cn_glyph8: A = character, HL = its screen address: its 8 bytes into screen memory (mode 2, pen
; 1 on paper 0), one per pixel line (#800 apart; unrolled)
asm_1_323_n_cn_glyph8:		; Hyp.cls 1402
            ld e, a		; Hyp.cls 1403
            ld a, (v9_on)           ; (the V9990: H the ring's row, L the column - V9.cls) [1404]
            or a		; Hyp.cls 1405
            ld a, e		; Hyp.cls 1406
            jp nz, v9_cell		; Hyp.cls 1407
            cp 160		; Hyp.cls 1408
            jp nc, asm_1_323_n_cn_gl_hi         ; (160-255: the language's - HFONT2, in the hypervisor's page) [1409]
            sub 32		; Hyp.cls 1410
            cp 96		; Hyp.cls 1411
            jr c, asm_1_323_n_cn_gl_ok		; Hyp.cls 1412
            ld a, '?' - 32		; Hyp.cls 1413
asm_1_323_n_cn_gl_ok:		; Hyp.cls 1414
            push hl		; Hyp.cls 1415
            ld l, a		; Hyp.cls 1416
            ld h, 0		; Hyp.cls 1417
            add hl, hl		; Hyp.cls 1418
            add hl, hl		; Hyp.cls 1419
            add hl, hl		; Hyp.cls 1420
            ld de, 62208 - #8000   ; (the bank's page 3 in the window: FONT - #C000 + #4000) [1421]
            add hl, de		; Hyp.cls 1422
            ex de, hl               ; DE = its matrix [1423]
            pop hl		; Hyp.cls 1424
asm_1_323_n_cn_gl_dr:		; Hyp.cls 1425
            ld a, (de)		; Hyp.cls 1426
            ld (hl), a		; Hyp.cls 1427
            inc de		; Hyp.cls 1428
            ld a, h		; Hyp.cls 1429
            add a, 8		; Hyp.cls 1430
            ld h, a		; Hyp.cls 1431
            ld a, (de)		; Hyp.cls 1432
            ld (hl), a		; Hyp.cls 1433
            inc de		; Hyp.cls 1434
            ld a, h		; Hyp.cls 1435
            add a, 8		; Hyp.cls 1436
            ld h, a		; Hyp.cls 1437
            ld a, (de)		; Hyp.cls 1438
            ld (hl), a		; Hyp.cls 1439
            inc de		; Hyp.cls 1440
            ld a, h		; Hyp.cls 1441
            add a, 8		; Hyp.cls 1442
            ld h, a		; Hyp.cls 1443
            ld a, (de)		; Hyp.cls 1444
            ld (hl), a		; Hyp.cls 1445
            inc de		; Hyp.cls 1446
            ld a, h		; Hyp.cls 1447
            add a, 8		; Hyp.cls 1448
            ld h, a		; Hyp.cls 1449
            ld a, (de)		; Hyp.cls 1450
            ld (hl), a		; Hyp.cls 1451
            inc de		; Hyp.cls 1452
            ld a, h		; Hyp.cls 1453
            add a, 8		; Hyp.cls 1454
            ld h, a		; Hyp.cls 1455
            ld a, (de)		; Hyp.cls 1456
            ld (hl), a		; Hyp.cls 1457
            inc de		; Hyp.cls 1458
            ld a, h		; Hyp.cls 1459
            add a, 8		; Hyp.cls 1460
            ld h, a		; Hyp.cls 1461
            ld a, (de)		; Hyp.cls 1462
            ld (hl), a		; Hyp.cls 1463
            inc de		; Hyp.cls 1464
            ld a, h		; Hyp.cls 1465
            add a, 8		; Hyp.cls 1466
            ld h, a		; Hyp.cls 1467
            ld a, (de)		; Hyp.cls 1468
            ld (hl), a		; Hyp.cls 1469
            ret		; Hyp.cls 1470
; cn_scr: D = column, E = row -> HL = the screen address: the screen's start (sco) + row *
; columns (scc) + column, within each 2K line block, at #C000
asm_1_323_n_cn_scr:		; Hyp.cls 1473
            ld a, (v9_on)           ; the V9990: H = the ring's row (its top row on), L = the column [1474]
            or a		; Hyp.cls 1475
            jr z, asm_1_323_n_cn_scr_c		; Hyp.cls 1476
            ld a, (v9_tr)		; Hyp.cls 1477
            add a, e		; Hyp.cls 1478
            and 31		; Hyp.cls 1479
            ld h, a		; Hyp.cls 1480
            ld l, d		; Hyp.cls 1481
            ret		; Hyp.cls 1482
asm_1_323_n_cn_scr_c:		; Hyp.cls 1483
            push de		; Hyp.cls 1484
            ld a, (var_hyp_scc)		; Hyp.cls 1485
            call asm_1_323_n_cn_mul		; Hyp.cls 1486
            pop de		; Hyp.cls 1487
            ld c, d		; Hyp.cls 1488
            ld b, 0		; Hyp.cls 1489
            add hl, bc		; Hyp.cls 1490
            ld bc, (var_hyp_sco)		; Hyp.cls 1491
            add hl, bc		; Hyp.cls 1492
            ld a, h		; Hyp.cls 1493
            and #07		; Hyp.cls 1494
            or #C0		; Hyp.cls 1495
            ld h, a		; Hyp.cls 1496
            ret		; Hyp.cls 1497
asm_1_323_n_cn_cuxor:                           ; the cursor's underline XORed at cn_ca, on <-> off [1498]
            ld a, (var_hyp_ccu)		; Hyp.cls 1499
            xor 1		; Hyp.cls 1500
            ld (var_hyp_ccu), a		; Hyp.cls 1501
            ld hl, (asm_1_323_n_cn_ca)		; Hyp.cls 1502
            ld a, (v9_on)           ; (the V9990: its cell's last line XORed) [1503]
            or a		; Hyp.cls 1504
            jp nz, v9_xcur		; Hyp.cls 1505
            ld a, (hl)		; Hyp.cls 1506
            cpl		; Hyp.cls 1507
            ld (hl), a		; Hyp.cls 1508
            ret		; Hyp.cls 1509
; cn_gl_hi (from cn_glyph8): A = 160-255 - its 8 bytes copied out of the hypervisor's page (HFONT2),
; the slot's page back, then drawn as any other (here among the data: nothing falls into it)
asm_1_323_n_cn_gl_hi:		; Hyp.cls 1512
            push hl		; Hyp.cls 1513
            sub 160		; Hyp.cls 1514
            ld l, a		; Hyp.cls 1515
            ld h, 0		; Hyp.cls 1516
            add hl, hl		; Hyp.cls 1517
            add hl, hl		; Hyp.cls 1518
            add hl, hl		; Hyp.cls 1519
            ld de, #4000 + 0		; Hyp.cls 1520
            add hl, de		; Hyp.cls 1521
            ld bc, (var_hyp_hps)		; Hyp.cls 1522
            out (c), c		; Hyp.cls 1523
            ld de, asm_1_323_n_cn_gb		; Hyp.cls 1524
            ld bc, 8		; Hyp.cls 1525
            ldir		; Hyp.cls 1526
            ld bc, (asm_1_323_n_cn_pg)		; Hyp.cls 1527
            out (c), c		; Hyp.cls 1528
            ld de, asm_1_323_n_cn_gb		; Hyp.cls 1529
            pop hl		; Hyp.cls 1530
            jp asm_1_323_n_cn_gl_dr		; Hyp.cls 1531
asm_1_323_n_cn_gb:      ds 8		; Hyp.cls 1532
asm_1_323_n_cn_was:     db 0		; Hyp.cls 1533
asm_1_323_n_cn_ca:      dw 0		; Hyp.cls 1534
asm_1_323_n_cn_front:   db 0		; Hyp.cls 1535
asm_1_323_n_cn_c:       db 80                   ; the slot's columns, rows [1536]
asm_1_323_n_cn_r:       db 25		; Hyp.cls 1537
asm_1_323_n_cn_pv:      db 0                    ; cn_pp / cn_sp valid (0: the cursor moved) [1538]
asm_1_323_n_cn_pp:      dw 0                    ; the page byte for the next character [1539]
asm_1_323_n_cn_sp:      dw 0                    ; its screen address [1540]
asm_1_323_n_cn_left:    dw 0		; Hyp.cls 1541
asm_1_323_n_cn_ptr:     dw 0		; Hyp.cls 1542
asm_1_323_n_cn_pg:      dw 0                    ; the slot's page 3 setting (pg) [1543]
            IF asm_1_323_n_CN_SB		; Hyp.cls 1544
asm_1_323_n_cn_h1:      dw 0                    ; cn_hcp: from (its setting, address), to, 8-byte runs left [1545]
asm_1_323_n_cn_hs:      dw 0		; Hyp.cls 1546
asm_1_323_n_cn_h2:      dw 0		; Hyp.cls 1547
asm_1_323_n_cn_hd:      dw 0		; Hyp.cls 1548
asm_1_323_n_cn_hn:      db 0		; Hyp.cls 1549
            ENDIF		; Hyp.cls 1550
asm_1_323_n_cn_end:		; Hyp.cls 1551
			ret			; end of #asm

asm_1_1559_n:		; #asm, Hyp.cls line 1559 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 1560
            ld sp, (ntc_csp)		; Hyp.cls 1561
            ld a, (v9_on)           ; the V9990: a cell at a time (H the ring's row, L the column) [1562]
            or a		; Hyp.cls 1563
            jr z, asm_1_1559_n_sy_cpc		; Hyp.cls 1564
            ld a, (var_hyp_say_n)		; Hyp.cls 1565
            or a		; Hyp.cls 1566
            jr z, asm_1_1559_n_sy_v9e		; Hyp.cls 1567
            ld b, a		; Hyp.cls 1568
            ld a, (var_hyp_say_row)		; Hyp.cls 1569
            ld hl, v9_tr		; Hyp.cls 1570
            add a, (hl)		; Hyp.cls 1571
            and 31		; Hyp.cls 1572
            ld d, a		; Hyp.cls 1573
            ld a, (var_hyp_say_col)		; Hyp.cls 1574
            ld e, a		; Hyp.cls 1575
            ld hl, (var_hyp_say_p)		; Hyp.cls 1576
asm_1_1559_n_sy_v9lp:		; Hyp.cls 1577
            ld a, e		; Hyp.cls 1578
            cp 80		; Hyp.cls 1579
            jr nc, asm_1_1559_n_sy_v9e		; Hyp.cls 1580
            ld a, (hl)		; Hyp.cls 1581
            inc hl		; Hyp.cls 1582
            push hl		; Hyp.cls 1583
            push de		; Hyp.cls 1584
            push bc		; Hyp.cls 1585
            ex de, hl		; Hyp.cls 1586
            call v9_cell		; Hyp.cls 1587
            pop bc		; Hyp.cls 1588
            pop de		; Hyp.cls 1589
            pop hl		; Hyp.cls 1590
            inc e		; Hyp.cls 1591
            djnz asm_1_1559_n_sy_v9lp		; Hyp.cls 1592
asm_1_1559_n_sy_v9e:		; Hyp.cls 1593
            ld sp, (var_hyp_hsp)		; Hyp.cls 1594
            jp asm_1_1559_n_sy_end		; Hyp.cls 1595
asm_1_1559_n_sy_cpc:		; Hyp.cls 1596
            ld bc, (var_hyp_hps)          ; the hypervisor's page in the window: the font [1597]
            out (c), c		; Hyp.cls 1598
            ld hl, (var_hyp_sco)          ; the screen's start (TOP is shown in MODE 2: 80 columns) [1599]
            ld (asm_1_1559_n_sy_off), hl		; Hyp.cls 1600
            ld hl, (var_hyp_say_p)		; Hyp.cls 1601
            ld a, (var_hyp_say_n)		; Hyp.cls 1602
            ld b, a		; Hyp.cls 1603
            ld a, (var_hyp_say_col)		; Hyp.cls 1604
            ld d, a		; Hyp.cls 1605
            ld a, (var_hyp_say_row)		; Hyp.cls 1606
            ld e, a		; Hyp.cls 1607
            inc b		; Hyp.cls 1608
asm_1_1559_n_sy_lp:		; Hyp.cls 1609
            dec b		; Hyp.cls 1610
            jr z, asm_1_1559_n_sy_done		; Hyp.cls 1611
            ld a, d		; Hyp.cls 1612
            cp 80		; Hyp.cls 1613
            jr nc, asm_1_1559_n_sy_done		; Hyp.cls 1614
            ld a, (hl)		; Hyp.cls 1615
            inc hl		; Hyp.cls 1616
            push hl		; Hyp.cls 1617
            push bc		; Hyp.cls 1618
            push de		; Hyp.cls 1619
            sub 32                  ; the character's matrix [1620]
            cp 96		; Hyp.cls 1621
            jr c, asm_1_1559_n_sy_ok		; Hyp.cls 1622
            ld a, '?' - 32		; Hyp.cls 1623
asm_1_1559_n_sy_ok:		; Hyp.cls 1624
            ld l, a		; Hyp.cls 1625
            ld h, 0		; Hyp.cls 1626
            add hl, hl		; Hyp.cls 1627
            add hl, hl		; Hyp.cls 1628
            add hl, hl		; Hyp.cls 1629
            ld bc, #4000 + 4096  ; (the hypervisor's page in the window) [1630]
            add hl, bc		; Hyp.cls 1631
            push hl		; Hyp.cls 1632
            ld l, e                 ; its screen address: start + row * 80 + column, in 2K [1633]
            ld h, 0		; Hyp.cls 1634
            add hl, hl		; Hyp.cls 1635
            add hl, hl		; Hyp.cls 1636
            add hl, hl		; Hyp.cls 1637
            add hl, hl		; Hyp.cls 1638
            push hl		; Hyp.cls 1639
            add hl, hl		; Hyp.cls 1640
            add hl, hl		; Hyp.cls 1641
            pop bc		; Hyp.cls 1642
            add hl, bc		; Hyp.cls 1643
            ld c, d		; Hyp.cls 1644
            ld b, 0		; Hyp.cls 1645
            add hl, bc		; Hyp.cls 1646
            ld bc, (asm_1_1559_n_sy_off)		; Hyp.cls 1647
            add hl, bc		; Hyp.cls 1648
            ld a, h		; Hyp.cls 1649
            and #07		; Hyp.cls 1650
            or #C0		; Hyp.cls 1651
            ld h, a		; Hyp.cls 1652
            pop de		; Hyp.cls 1653
            ld b, 8		; Hyp.cls 1654
asm_1_1559_n_sy_ln:		; Hyp.cls 1655
            ld a, (de)		; Hyp.cls 1656
            ld (hl), a		; Hyp.cls 1657
            inc de		; Hyp.cls 1658
            ld a, h		; Hyp.cls 1659
            add a, 8		; Hyp.cls 1660
            ld h, a		; Hyp.cls 1661
            djnz asm_1_1559_n_sy_ln		; Hyp.cls 1662
            pop de		; Hyp.cls 1663
            pop bc		; Hyp.cls 1664
            pop hl		; Hyp.cls 1665
            inc d		; Hyp.cls 1666
            jr asm_1_1559_n_sy_lp		; Hyp.cls 1667
asm_1_1559_n_sy_done:		; Hyp.cls 1668
            ld bc, (ntc_rampt)		; Hyp.cls 1669
            out (c), c		; Hyp.cls 1670
            ld sp, (var_hyp_hsp)		; Hyp.cls 1671
            jr asm_1_1559_n_sy_end		; Hyp.cls 1672
asm_1_1559_n_sy_off:     dw 0		; Hyp.cls 1673
asm_1_1559_n_sy_end:		; Hyp.cls 1674
			ret			; end of #asm

asm_1_1688_n:		; #asm, Hyp.cls line 1688 (normal)
            ld (var_hyp_hsp), sp          ; (the real stack: SP is the thread) [1689]
            ld sp, (ntc_csp)		; Hyp.cls 1690
            xor a		; Hyp.cls 1691
            ld (var_hyp_ccu), a           ; (the screen cleared: no cursor on it) [1692]
            ld a, (var_hyp_scr_m)		; Hyp.cls 1693
            cp 6		; Hyp.cls 1694
            jr c, asm_1_1688_n_sm_ok		; Hyp.cls 1695
            xor a		; Hyp.cls 1696
asm_1_1688_n_sm_ok:		; Hyp.cls 1697
            ld l, a                 ; the mode's row of the table (6 bytes) [1698]
            add a, a		; Hyp.cls 1699
            add a, l		; Hyp.cls 1700
            add a, a		; Hyp.cls 1701
            ld e, a		; Hyp.cls 1702
            ld d, 0		; Hyp.cls 1703
            ld hl, asm_1_1688_n_sm_tab		; Hyp.cls 1704
            ld a, (v9_on)           ; (the V9990: its modes - 84 columns at most, 26 rows) [1705]
            or a		; Hyp.cls 1706
            jr z, asm_1_1688_n_sm_tc		; Hyp.cls 1707
            ld hl, asm_1_1688_n_sm_v9tab		; Hyp.cls 1708
asm_1_1688_n_sm_tc:		; Hyp.cls 1709
            add hl, de		; Hyp.cls 1710
            ld a, (var_hyp_scr_k)		; Hyp.cls 1711
            or a		; Hyp.cls 1712
            jr z, asm_1_1688_n_sm_cols		; Hyp.cls 1713
            dec a		; Hyp.cls 1714
            jr z, asm_1_1688_n_sm_rows		; Hyp.cls 1715
            push hl                 ; 2: the screen [1716]
            ld e, (hl)              ; its columns [1717]
            ld d, 0		; Hyp.cls 1718
            ld (var_hyp_scc), de		; Hyp.cls 1719
            srl e		; Hyp.cls 1720
            ld (var_hyp_scw), de		; Hyp.cls 1721
            ld hl, 0		; Hyp.cls 1722
            ld (var_hyp_sco), hl		; Hyp.cls 1723
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1724]
            pop hl		; Hyp.cls 1725
            inc hl		; Hyp.cls 1726
            inc hl                  ; R1, R2, R6, R7 [1727]
            di		; Hyp.cls 1728
            ld a, (v9_on)           ; the V9990: the CPC's CRTC and screen as they are (its table's [1729]
            or a                    ; R1, R2, R7 are 0s: written, the CRTC's sync stopped - no [1730]
            jr nz, asm_1_1688_n_sm_v9s           ; frame flyback, no interrupts) [1731]
            ld d, 1		; Hyp.cls 1732
            call asm_1_1688_n_sm_crtc		; Hyp.cls 1733
            ld d, 2		; Hyp.cls 1734
            call asm_1_1688_n_sm_crtc		; Hyp.cls 1735
            ld d, 6		; Hyp.cls 1736
            call asm_1_1688_n_sm_crtc		; Hyp.cls 1737
            ld d, 7		; Hyp.cls 1738
            call asm_1_1688_n_sm_crtc		; Hyp.cls 1739
            ld hl, asm_1_1688_n_sm_start         ; R12, R13: #C000 [1740]
            ld d, 12		; Hyp.cls 1741
            call asm_1_1688_n_sm_crtc		; Hyp.cls 1742
            ld d, 13		; Hyp.cls 1743
            call asm_1_1688_n_sm_crtc		; Hyp.cls 1744
            xor a                   ; cleared (written, not copied: the Library: ROM build may [1745]
            ld hl, #C000            ; have the keyword ROM over it for reads) [1746]
            ld c, #40		; Hyp.cls 1747
asm_1_1688_n_sm_cl:		; Hyp.cls 1748
            ld b, 0		; Hyp.cls 1749
asm_1_1688_n_sm_cl1:		; Hyp.cls 1750
            ld (hl), a		; Hyp.cls 1751
            inc hl		; Hyp.cls 1752
            djnz asm_1_1688_n_sm_cl1		; Hyp.cls 1753
            dec c		; Hyp.cls 1754
            jr nz, asm_1_1688_n_sm_cl		; Hyp.cls 1755
            ld a, (v9_on)           ; the V9990: the text in the middle, its top row 0, cleared [1756]
            or a		; Hyp.cls 1757
            jr z, asm_1_1688_n_sm_cl_e		; Hyp.cls 1758
asm_1_1688_n_sm_v9s:		; Hyp.cls 1759
            ld a, (var_hyp_scc)		; Hyp.cls 1760
            call v9_cols		; Hyp.cls 1761
            xor a		; Hyp.cls 1762
            ld (v9_tr), a		; Hyp.cls 1763
            call v9_top		; Hyp.cls 1764
            call v9_clrall		; Hyp.cls 1765
asm_1_1688_n_sm_cl_e:		; Hyp.cls 1766
            ld hl, 0		; Hyp.cls 1767
            jr asm_1_1688_n_sm_res		; Hyp.cls 1768
asm_1_1688_n_sm_cols:		; Hyp.cls 1769
            ld a, (hl)              ; the console's: the screen's, less the status strip's 4 (S) [1770]
            inc hl		; Hyp.cls 1771
            sub (hl)		; Hyp.cls 1772
            jr asm_1_1688_n_sm_a		; Hyp.cls 1773
asm_1_1688_n_sm_rows:		; Hyp.cls 1774
            inc hl		; Hyp.cls 1775
            inc hl		; Hyp.cls 1776
            inc hl		; Hyp.cls 1777
            inc hl		; Hyp.cls 1778
            ld a, (hl)		; Hyp.cls 1779
asm_1_1688_n_sm_a:		; Hyp.cls 1780
            ld l, a		; Hyp.cls 1781
            ld h, 0		; Hyp.cls 1782
asm_1_1688_n_sm_res:		; Hyp.cls 1783
            ld (var_hyp_scr_scr), hl		; Hyp.cls 1784
            ld sp, (var_hyp_hsp)		; Hyp.cls 1785
            ret                     ; (on with the thread) [1786]
asm_1_1688_n_sm_crtc:                            ; CRTC register D = (HL), HL on [1787]
            ld bc, #BC00		; Hyp.cls 1788
            out (c), d		; Hyp.cls 1789
            ld b, #BD		; Hyp.cls 1790
            ld a, (hl)		; Hyp.cls 1791
            out (c), a		; Hyp.cls 1792
            inc hl		; Hyp.cls 1793
            ret		; Hyp.cls 1794
asm_1_1688_n_sm_start:   db #30, 0		; Hyp.cls 1795
; columns, the status strip's, R1 (words a row), R2 (horizontal sync), R6 (rows), R7 (vertical sync)
asm_1_1688_n_sm_tab:     db 80, 0, 40, 46, 25, 30		; Hyp.cls 1797
            db 84, 4, 42, 47, 24, 30		; Hyp.cls 1798
            db 88, 0, 44, 48, 23, 29		; Hyp.cls 1799
            db 96, 0, 48, 50, 21, 28		; Hyp.cls 1800
            db 64, 0, 32, 42, 32, 34		; Hyp.cls 1801
            db 84, 0, 42, 47, 24, 30		; Hyp.cls 1802
; the V9990's (V9.cls: 512 pixels, 26 rows shown): the columns, the strip's, (R1, R2 unused), rows
asm_1_1688_n_sm_v9tab:   db 80, 0, 0, 0, 25, 0   ; MODE 2 [1804]
            db 84, 4, 0, 0, 24, 0   ; MODE S [1805]
            db 80, 0, 0, 0, 23, 0   ; MODE W (88 x 23 on the CPC's screen) [1806]
            db 80, 0, 0, 0, 21, 0   ; MODE UW (96 x 21) [1807]
            db 64, 0, 0, 0, 26, 0   ; MODE P (64 x 32) [1808]
            db 84, 0, 0, 0, 24, 0   ; MODE F [1809]
			ret			; end of #asm

asm_1_1818_n:		; #asm, Hyp.cls line 1818 (normal)
            ld a, (v9_on)           ; the V9990: its palette 0 and 1 too (its border is palette 0) [1819]
            or a		; Hyp.cls 1820
            jr z, asm_1_1818_n_ik_v9n		; Hyp.cls 1821
            ld (var_hyp_hsp), sp		; Hyp.cls 1822
            ld sp, (ntc_csp)		; Hyp.cls 1823
            ld a, (var_hyp_inks_p)		; Hyp.cls 1824
            or a		; Hyp.cls 1825
            jr nz, asm_1_1818_n_ik_vp		; Hyp.cls 1826
            ld a, 2                 ; (blue + 1) [1827]
asm_1_1818_n_ik_vp:      dec a		; Hyp.cls 1828
            ld d, a		; Hyp.cls 1829
            ld a, (var_hyp_inks_q)		; Hyp.cls 1830
            or a		; Hyp.cls 1831
            jr nz, asm_1_1818_n_ik_vq		; Hyp.cls 1832
            ld a, 25                ; (bright yellow + 1) [1833]
asm_1_1818_n_ik_vq:      dec a		; Hyp.cls 1834
            ld e, a		; Hyp.cls 1835
            call v9_pal		; Hyp.cls 1836
            ld sp, (var_hyp_hsp)		; Hyp.cls 1837
asm_1_1818_n_ik_v9n:		; Hyp.cls 1838
    IFNDEF NTC_ZXN		; Hyp.cls 1839
            ld (var_hyp_hsp), sp		; Hyp.cls 1840
            ld sp, (ntc_csp)		; Hyp.cls 1841
            ld a, (var_hyp_inks_p)		; Hyp.cls 1842
            or a		; Hyp.cls 1843
            jr nz, asm_1_1818_n_ik_p		; Hyp.cls 1844
            ld a, 2                 ; (blue + 1) [1845]
asm_1_1818_n_ik_p:       dec a		; Hyp.cls 1846
            ld b, a		; Hyp.cls 1847
            ld c, a		; Hyp.cls 1848
            xor a                   ; ink 0 [1849]
            call #BC32              ; SCR SET INK [1850]
            di		; Hyp.cls 1851
            ld a, (var_hyp_inks_q)		; Hyp.cls 1852
            or a		; Hyp.cls 1853
            jr nz, asm_1_1818_n_ik_q		; Hyp.cls 1854
            ld a, 25                ; (bright yellow + 1) [1855]
asm_1_1818_n_ik_q:       dec a		; Hyp.cls 1856
            ld b, a		; Hyp.cls 1857
            ld c, a		; Hyp.cls 1858
            ld a, 1                 ; ink 1 [1859]
            call #BC32		; Hyp.cls 1860
            di		; Hyp.cls 1861
            ld a, (var_hyp_inks_b)		; Hyp.cls 1862
            or a		; Hyp.cls 1863
            jr nz, asm_1_1818_n_ik_b		; Hyp.cls 1864
            ld a, 2		; Hyp.cls 1865
asm_1_1818_n_ik_b:       dec a		; Hyp.cls 1866
            ld b, a		; Hyp.cls 1867
            ld c, a		; Hyp.cls 1868
            call #BC38              ; SCR SET BORDER [1869]
            di		; Hyp.cls 1870
            ld sp, (var_hyp_hsp)		; Hyp.cls 1871
    ENDIF		; Hyp.cls 1872
			ret			; end of #asm

asm_1_1879_n:		; #asm, Hyp.cls line 1879 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 1880
            ld sp, (ntc_csp)		; Hyp.cls 1881
            call #BB42              ; KM GET DELAY: H the start delay, L the repeat [1882]
            di		; Hyp.cls 1883
            ld a, h		; Hyp.cls 1884
            call asm_1_1879_n_kr_mul		; Hyp.cls 1885
            ld h, a		; Hyp.cls 1886
            ld a, l		; Hyp.cls 1887
            call asm_1_1879_n_kr_mul		; Hyp.cls 1888
            ld l, a		; Hyp.cls 1889
            call #BB3F              ; KM SET DELAY [1890]
            di		; Hyp.cls 1891
            ld sp, (var_hyp_hsp)		; Hyp.cls 1892
            jr asm_1_1879_n_kr_end		; Hyp.cls 1893
asm_1_1879_n_kr_mul:                             ; A = A x f, 255 at most (0: 256 to the firmware - kept) [1894]
            or a		; Hyp.cls 1895
            ret z		; Hyp.cls 1896
            push hl		; Hyp.cls 1897
            ld e, a		; Hyp.cls 1898
            ld d, 0		; Hyp.cls 1899
            ld hl, 0		; Hyp.cls 1900
            ld a, (var_hyp_keyrep_f)		; Hyp.cls 1901
            ld b, a		; Hyp.cls 1902
asm_1_1879_n_kr_lp:		; Hyp.cls 1903
            add hl, de		; Hyp.cls 1904
            djnz asm_1_1879_n_kr_lp		; Hyp.cls 1905
            ld a, h		; Hyp.cls 1906
            or a		; Hyp.cls 1907
            ld a, l		; Hyp.cls 1908
            pop hl		; Hyp.cls 1909
            ret z		; Hyp.cls 1910
            ld a, 255		; Hyp.cls 1911
            ret		; Hyp.cls 1912
asm_1_1879_n_kr_end:		; Hyp.cls 1913
			ret			; end of #asm

asm_1_2028_n:		; #asm, Hyp.cls line 2028 (normal)
            ld (var_hyp_sps), sp		; Hyp.cls 2029
            ld sp, (ntc_csp)		; Hyp.cls 2030
            di		; Hyp.cls 2031
            ld hl, (var_hyp_go_setting)		; Hyp.cls 2032
            ld (var_hyp_gset), hl		; Hyp.cls 2033
asm_1_2028_n_go_again:		; Hyp.cls 2034
            push ix		; Hyp.cls 2035
            push iy		; Hyp.cls 2036
            db #08                  ; ex af, af': the alternate registers kept - the [2037]
            exx                     ; firmware's (BC' = its ROM / mode setting) [2038]
            push af		; Hyp.cls 2039
            push bc		; Hyp.cls 2040
            push de		; Hyp.cls 2041
            push hl		; Hyp.cls 2042
            exx		; Hyp.cls 2043
            db #08		; Hyp.cls 2044
            ld hl, asm_1_2028_n_go_back		; Hyp.cls 2045
            push hl		; Hyp.cls 2046
            ld (ntc_bk_sp), sp		; Hyp.cls 2047
            ld a, (var_hyp_rclr)		; Hyp.cls 2048
            ld e, a		; Hyp.cls 2049
            ld a, (var_hyp_ra)		; Hyp.cls 2050
            ld hl, (var_hyp_rhl)		; Hyp.cls 2051
            ld bc, (var_hyp_gset)		; Hyp.cls 2052
            jp ntc_bk_out		; Hyp.cls 2053
asm_1_2028_n_go_back:		; Hyp.cls 2054
            ld (var_hyp_rcnt), ix         ; the characters it collected (a slot: IX) [2055]
            ld (var_hyp_rsrc), hl         ; who called: its slot (0: the kernel) [2056]
            db #08		; Hyp.cls 2057
            exx		; Hyp.cls 2058
            pop hl		; Hyp.cls 2059
            pop de		; Hyp.cls 2060
            pop bc		; Hyp.cls 2061
            pop af		; Hyp.cls 2062
            exx		; Hyp.cls 2063
            db #08		; Hyp.cls 2064
            pop iy		; Hyp.cls 2065
            pop ix		; Hyp.cls 2066
            push af		; Hyp.cls 2067
            push bc		; Hyp.cls 2068
            ld bc, (ntc_rampt)      ; the window's page back [2069]
            out (c), c		; Hyp.cls 2070
            pop bc		; Hyp.cls 2071
            pop af		; Hyp.cls 2072
            jr c, asm_1_2028_n_go_far		; Hyp.cls 2073
            push de                 ; a visit: the firmware's interrupt handler (the keys, the [2074]
            rst #38                 ; frame's events, the clock) [2075]
            di		; Hyp.cls 2076
            pop de		; Hyp.cls 2077
            dec d                   ; the interrupts it didn't see (the kernel counted D) [2078]
            jr z, asm_1_2028_n_go_vis		; Hyp.cls 2079
            jp m, asm_1_2028_n_go_vis		; Hyp.cls 2080
            push de		; Hyp.cls 2081
            call #BD0D              ; KL TIME PLEASE: DEHL [2082]
            di		; Hyp.cls 2083
            pop bc		; Hyp.cls 2084
            ld c, b		; Hyp.cls 2085
            ld b, 0		; Hyp.cls 2086
            add hl, bc		; Hyp.cls 2087
            jr nc, asm_1_2028_n_go_tm		; Hyp.cls 2088
            inc de		; Hyp.cls 2089
asm_1_2028_n_go_tm:		; Hyp.cls 2090
            call #BD10              ; KL TIME SET [2091]
            di		; Hyp.cls 2092
asm_1_2028_n_go_vis:		; Hyp.cls 2093
            xor a		; Hyp.cls 2094
            ld (var_hyp_rclr), a		; Hyp.cls 2095
            ld hl, (var_hyp_rsrc)         ; back to the visitor - unless an interrupt class is due (BASIC [2096]
            ld a, (ntc_isldue)      ; runs it, then Go again) [2097]
            or a		; Hyp.cls 2098
            jr nz, asm_1_2028_n_go_int		; Hyp.cls 2099
            add hl, hl		; Hyp.cls 2100
            ld de, (var_hyp_gsg)		; Hyp.cls 2101
            add hl, de		; Hyp.cls 2102
            ld a, (hl)		; Hyp.cls 2103
            inc hl		; Hyp.cls 2104
            ld h, (hl)		; Hyp.cls 2105
            ld l, a		; Hyp.cls 2106
            ld (var_hyp_gset), hl		; Hyp.cls 2107
            jp asm_1_2028_n_go_again		; Hyp.cls 2108
asm_1_2028_n_go_int:		; Hyp.cls 2109
            ld hl, 0		; Hyp.cls 2110
            jr asm_1_2028_n_go_end		; Hyp.cls 2111
asm_1_2028_n_go_far:		; Hyp.cls 2112
            ld (var_hyp_rfn), a		; Hyp.cls 2113
            ld (var_hyp_rde), de		; Hyp.cls 2114
            ld hl, 1		; Hyp.cls 2115
asm_1_2028_n_go_end:		; Hyp.cls 2116
            ld (var_hyp_go_go), hl		; Hyp.cls 2117
            di		; Hyp.cls 2118
            ld sp, (var_hyp_sps)		; Hyp.cls 2119
			ret			; end of #asm

fn_hyp_info:		; function info (asm keyword), Hyp.cls line 2144
            pop hl		; Hyp.cls 2145
            ld a, (hl)		; Hyp.cls 2146
            ld hl, fn_hyp_info_hi_p0		; Hyp.cls 2147
            or a		; Hyp.cls 2148
            jr z, fn_hyp_info_in_e		; Hyp.cls 2149
            ld hl, fn_hyp_info_hi_p0e - fn_hyp_info_hi_p0		; Hyp.cls 2150
            dec a		; Hyp.cls 2151
            jr z, fn_hyp_info_in_e		; Hyp.cls 2152
            ld hl, fn_hyp_info_sb_img		; Hyp.cls 2153
            dec a		; Hyp.cls 2154
            jr z, fn_hyp_info_in_e		; Hyp.cls 2155
            ld hl, fn_hyp_info_sb_end - fn_hyp_info_sb_start		; Hyp.cls 2156
            dec a		; Hyp.cls 2157
            jr z, fn_hyp_info_in_e		; Hyp.cls 2158
            ld hl, fn_hyp_info_sb_init		; Hyp.cls 2159
            dec a		; Hyp.cls 2160
            jr z, fn_hyp_info_in_e		; Hyp.cls 2161
            ld hl, fn_hyp_info_sb_rest                      ; 5: an interrupt frame's resume point (SlotFrame) [2162]
            dec a		; Hyp.cls 2163
            jr z, fn_hyp_info_in_e		; Hyp.cls 2164
            ld hl, fn_hyp_info_sb_far                       ; 6: a call frame's [2165]
fn_hyp_info_in_e:		; Hyp.cls 2166
            ex de, hl		; Hyp.cls 2167
            pop hl		; Hyp.cls 2168
            ld (hl), e		; Hyp.cls 2169
            inc hl		; Hyp.cls 2170
            ld (hl), d		; Hyp.cls 2171
            ret		; Hyp.cls 2172

			ret			; end of #asm

asm_1_2874_n:		; #asm, Hyp.cls line 2874 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 2875
            ld sp, (ntc_csp)		; Hyp.cls 2876
            ld a, (var_hyp_vdu_on)		; Hyp.cls 2877
            or a		; Hyp.cls 2878
            jr z, asm_1_2874_n_vd_off		; Hyp.cls 2879
            ld a, (v9_on)           ; (the V9990's picture off: the CPC's screen has the words now) [2880]
            or a		; Hyp.cls 2881
            call nz, v9_off		; Hyp.cls 2882
            call #BB54              ; TXT VDU ENABLE [2883]
            jr asm_1_2874_n_vd_done		; Hyp.cls 2884
asm_1_2874_n_vd_off:		; Hyp.cls 2885
            call #BB57              ; TXT VDU DISABLE [2886]
asm_1_2874_n_vd_done:		; Hyp.cls 2887
            di		; Hyp.cls 2888
            ld sp, (var_hyp_hsp)		; Hyp.cls 2889
			ret			; end of #asm

asm_1_2910_n:		; #asm, Hyp.cls line 2910 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 2911
            ld sp, (ntc_csp)		; Hyp.cls 2912
            ld (asm_1_2910_n_fl_ix), ix		; Hyp.cls 2913
            ld (asm_1_2910_n_fl_iy), iy		; Hyp.cls 2914
            ld a, 255		; Hyp.cls 2915
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 2916
            ld a, (var_hyp_filecall_slot)		; Hyp.cls 2917
            ld (asm_1_2910_n_fl_slot), a		; Hyp.cls 2918
            ld a, (var_hyp_filecall_f)		; Hyp.cls 2919
            cp 99		; Hyp.cls 2920
            jp z, asm_1_2910_n_fl_inst		; Hyp.cls 2921
            IF NTC_ROMLIB = 0		; Hyp.cls 2922
; the RAM discs' driver (RAMDISC.CYB's, in a page of its own at #4000) sees the call first:
; carry - it was one of its drives' (HL the answer), else on to the disc ROM. It gets IX = the
; call (f, fcb, slot, setting, dma, drive, buf; 100-105: drive = the hypervisor's drive), at
; #4003 a jump to fl_dx (its copies: it runs in the window, so can't switch it itself), at
; #4006 its page's RAM setting
            ASSERT var_hyp_filecall_buf - var_hyp_filecall_f = 12, "FileCall's parameters, one after another"		; Hyp.cls 2928
            ld a, (var_hyp_drs + 1)		; Hyp.cls 2929
            or a		; Hyp.cls 2930
            jr z, asm_1_2910_n_fl_nodrv		; Hyp.cls 2931
            di		; Hyp.cls 2932
            ld a, (var_hyp_filecall_f)		; Hyp.cls 2933
            cp 100		; Hyp.cls 2934
            jr c, asm_1_2910_n_fl_dr_go		; Hyp.cls 2935
            cp 106		; Hyp.cls 2936
            jr nc, asm_1_2910_n_fl_dr_go		; Hyp.cls 2937
            ld hl, (var_hyp_hdr)		; Hyp.cls 2938
            ld (var_hyp_filecall_drive), hl		; Hyp.cls 2939
asm_1_2910_n_fl_dr_go:		; Hyp.cls 2940
            ld bc, (var_hyp_drs)		; Hyp.cls 2941
            out (c), c		; Hyp.cls 2942
            ld hl, asm_1_2910_n_fl_dx		; Hyp.cls 2943
            ld (#4004), hl		; Hyp.cls 2944
            ld hl, (var_hyp_drs)		; Hyp.cls 2945
            ld (#4006), hl		; Hyp.cls 2946
            ld ix, var_hyp_filecall_f		; Hyp.cls 2947
            call #4000		; Hyp.cls 2948
            jr nc, asm_1_2910_n_fl_nodrv		; Hyp.cls 2949
            ld (asm_1_2910_n_fl_res16), hl		; Hyp.cls 2950
            ld a, 1		; Hyp.cls 2951
            ld (asm_1_2910_n_fl_r16), a		; Hyp.cls 2952
            jp asm_1_2910_n_fl_done		; Hyp.cls 2953
; fl_dx - A bytes (1-128) from HL to DE through dxb: IX = HL's RAM setting, IY = DE's (0:
; main RAM, no switch); the driver's page back in the window after. HL, DE on past them
asm_1_2910_n_fl_dx:		; Hyp.cls 2956
            ld (asm_1_2910_n_fl_dxn), a		; Hyp.cls 2957
            push de		; Hyp.cls 2958
            ld de, (var_hyp_dxb)		; Hyp.cls 2959
            push ix		; Hyp.cls 2960
            pop bc		; Hyp.cls 2961
            inc b		; Hyp.cls 2962
            dec b		; Hyp.cls 2963
            jr z, asm_1_2910_n_fl_dx1		; Hyp.cls 2964
            out (c), c		; Hyp.cls 2965
asm_1_2910_n_fl_dx1:		; Hyp.cls 2966
            ld c, a		; Hyp.cls 2967
            ld b, 0		; Hyp.cls 2968
            ldir		; Hyp.cls 2969
            pop de		; Hyp.cls 2970
            push hl		; Hyp.cls 2971
            push iy		; Hyp.cls 2972
            pop bc		; Hyp.cls 2973
            inc b		; Hyp.cls 2974
            dec b		; Hyp.cls 2975
            jr z, asm_1_2910_n_fl_dx2		; Hyp.cls 2976
            out (c), c		; Hyp.cls 2977
asm_1_2910_n_fl_dx2:		; Hyp.cls 2978
            ld hl, (var_hyp_dxb)		; Hyp.cls 2979
            ld a, (asm_1_2910_n_fl_dxn)		; Hyp.cls 2980
            ld c, a		; Hyp.cls 2981
            ld b, 0		; Hyp.cls 2982
            ldir		; Hyp.cls 2983
            pop hl		; Hyp.cls 2984
            ld bc, (var_hyp_drs)		; Hyp.cls 2985
            out (c), c		; Hyp.cls 2986
            ret		; Hyp.cls 2987
asm_1_2910_n_fl_dxn:     db 0		; Hyp.cls 2988
asm_1_2910_n_fl_nodrv:		; Hyp.cls 2989
            ENDIF		; Hyp.cls 2990
            di		; Hyp.cls 2991
            ld bc, (var_hyp_hps)          ; the rest runs in the hypervisor's page (window data from [2992]
            out (c), c              ; #5300: fp_go) [2993]
            call asm_1_2910_n_fp_go		; Hyp.cls 2994
            jp asm_1_2910_n_fl_done		; Hyp.cls 2995
; 99: the window data (#5300 to fp_end: the bank image, the page code) copied from main RAM's
; own #4000-#7FFF (where the file put it) into the hypervisor's page, through buf; once, at the
; start, before anything else uses main RAM's #4000-#7FFF
asm_1_2910_n_fl_inst:		; Hyp.cls 2999
            ld hl, #5300		; Hyp.cls 3000
asm_1_2910_n_fl_in_lp:		; Hyp.cls 3001
            push hl		; Hyp.cls 3002
            ld bc, #7FC0            ; main RAM's own [3003]
            out (c), c		; Hyp.cls 3004
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 3005
            ld bc, 128		; Hyp.cls 3006
            ldir		; Hyp.cls 3007
            ld bc, (var_hyp_hps)		; Hyp.cls 3008
            out (c), c		; Hyp.cls 3009
            pop de		; Hyp.cls 3010
            push de		; Hyp.cls 3011
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 3012
            ld bc, 128		; Hyp.cls 3013
            ldir		; Hyp.cls 3014
            pop hl		; Hyp.cls 3015
            ld bc, 128		; Hyp.cls 3016
            add hl, bc		; Hyp.cls 3017
            ld de, asm_1_2910_n_fp_end		; Hyp.cls 3018
            or a		; Hyp.cls 3019
            sbc hl, de		; Hyp.cls 3020
            add hl, de		; Hyp.cls 3021
            jr c, asm_1_2910_n_fl_in_lp		; Hyp.cls 3022
            xor a		; Hyp.cls 3023
            ld (asm_1_2910_n_fl_res), a		; Hyp.cls 3024
            jp asm_1_2910_n_fl_done		; Hyp.cls 3025
; ---- what the page code can't do itself (it runs in the window): switch the window to a slot's
; page and back. Each puts the hypervisor's page back in the window
asm_1_2910_n_fl_sel:                             ; the slot's page holding HL in the window: HL = there [3028]
            push de		; Hyp.cls 3029
            ld a, h		; Hyp.cls 3030
            rlca		; Hyp.cls 3031
            rlca		; Hyp.cls 3032
            and 3		; Hyp.cls 3033
            add a, 4		; Hyp.cls 3034
            ld e, a		; Hyp.cls 3035
            ld bc, (var_hyp_filecall_setting)		; Hyp.cls 3036
            ld a, c		; Hyp.cls 3037
            and #F8		; Hyp.cls 3038
            or e		; Hyp.cls 3039
            ld c, a		; Hyp.cls 3040
            out (c), c		; Hyp.cls 3041
            ld a, h		; Hyp.cls 3042
            and #3F		; Hyp.cls 3043
            or #40		; Hyp.cls 3044
            ld h, a		; Hyp.cls 3045
            pop de		; Hyp.cls 3046
            ret		; Hyp.cls 3047
asm_1_2910_n_fl_peek:                            ; A = the slot's byte at HL (BC, DE, HL kept) [3048]
            push bc		; Hyp.cls 3049
            push hl		; Hyp.cls 3050
            call asm_1_2910_n_fl_sel		; Hyp.cls 3051
            ld a, (hl)		; Hyp.cls 3052
asm_1_2910_n_fl_pk_back:		; Hyp.cls 3053
            ld bc, (var_hyp_hps)		; Hyp.cls 3054
            out (c), c		; Hyp.cls 3055
            pop hl		; Hyp.cls 3056
            pop bc		; Hyp.cls 3057
            ret		; Hyp.cls 3058
asm_1_2910_n_fl_poke:                            ; the slot's byte at HL = A (BC, DE, HL kept) [3059]
            push bc		; Hyp.cls 3060
            push hl		; Hyp.cls 3061
            push af		; Hyp.cls 3062
            call asm_1_2910_n_fl_sel		; Hyp.cls 3063
            pop af		; Hyp.cls 3064
            ld (hl), a		; Hyp.cls 3065
            jr asm_1_2910_n_fl_pk_back		; Hyp.cls 3066
asm_1_2910_n_fl_toslot:                          ; BC bytes from DE (main RAM) to the slot's HL (all in one of [3067]
            push bc                 ; its pages: fl_fits) [3068]
            call asm_1_2910_n_fl_sel		; Hyp.cls 3069
            pop bc		; Hyp.cls 3070
            ex de, hl		; Hyp.cls 3071
            ldir		; Hyp.cls 3072
            jr asm_1_2910_n_fl_blk_back		; Hyp.cls 3073
asm_1_2910_n_fl_fromslot:                        ; BC bytes from the slot's HL (in one page) to DE (main RAM) [3074]
            push bc		; Hyp.cls 3075
            call asm_1_2910_n_fl_sel		; Hyp.cls 3076
            pop bc		; Hyp.cls 3077
            ldir		; Hyp.cls 3078
asm_1_2910_n_fl_blk_back:		; Hyp.cls 3079
            ld bc, (var_hyp_hps)		; Hyp.cls 3080
            out (c), c		; Hyp.cls 3081
            ret		; Hyp.cls 3082
asm_1_2910_n_fl_done:		; Hyp.cls 3083
            di		; Hyp.cls 3084
            ld bc, (ntc_rampt)      ; the page that was in the window back [3085]
            out (c), c		; Hyp.cls 3086
            ld a, (asm_1_2910_n_fl_res)		; Hyp.cls 3087
            ld l, a		; Hyp.cls 3088
            ld h, 0		; Hyp.cls 3089
            ld a, (asm_1_2910_n_fl_r16)		; Hyp.cls 3090
            or a		; Hyp.cls 3091
            jr z, asm_1_2910_n_fl_d8		; Hyp.cls 3092
            ld hl, (asm_1_2910_n_fl_res16)		; Hyp.cls 3093
            xor a		; Hyp.cls 3094
            ld (asm_1_2910_n_fl_r16), a		; Hyp.cls 3095
asm_1_2910_n_fl_d8:		; Hyp.cls 3096
            ld (var_hyp_filecall_filecall), hl		; Hyp.cls 3097
            ld ix, (asm_1_2910_n_fl_ix)		; Hyp.cls 3098
            ld iy, (asm_1_2910_n_fl_iy)		; Hyp.cls 3099
            ld sp, (var_hyp_hsp)		; Hyp.cls 3100
            jp asm_1_2910_n_fl_exit		; Hyp.cls 3101
asm_1_2910_n_fl_ix:      dw 0		; Hyp.cls 3102
asm_1_2910_n_fl_iy:      dw 0		; Hyp.cls 3103
asm_1_2910_n_fl_res:     db 0		; Hyp.cls 3104
asm_1_2910_n_fl_r16:     db 0                    ; 1: the result is fl_res16 [3105]
asm_1_2910_n_fl_res16:   dw 0		; Hyp.cls 3106
asm_1_2910_n_fl_slot:    db 0		; Hyp.cls 3107
; (main RAM: the page code calls them - no room left in the page)
asm_1_2910_n_fl_isin:                            ; Z: the file being read is this slot's, this FCB [3109]
            ld a, (var_hyp_fin)		; Hyp.cls 3110
            ld hl, asm_1_2910_n_fl_infcb		; Hyp.cls 3111
            jr asm_1_2910_n_fl_is		; Hyp.cls 3112
asm_1_2910_n_fl_isout:		; Hyp.cls 3113
            ld a, (var_hyp_fout)		; Hyp.cls 3114
            ld hl, asm_1_2910_n_fl_outfcb		; Hyp.cls 3115
asm_1_2910_n_fl_is:                              ; (its FCB: the one it was opened with - or, the first [3116]
            ld b, a                 ; call after with another, that one: a program's own copy [3117]
            ld a, (asm_1_2910_n_fl_slot)         ; of it, BBC BASIC's channels) [3118]
            cp b		; Hyp.cls 3119
            ret nz		; Hyp.cls 3120
            ld e, (hl)		; Hyp.cls 3121
            inc hl		; Hyp.cls 3122
            ld d, (hl)		; Hyp.cls 3123
            inc hl		; Hyp.cls 3124
            push hl		; Hyp.cls 3125
            call asm_1_2910_n_fl_cmpf		; Hyp.cls 3126
            pop de		; Hyp.cls 3127
            ret z		; Hyp.cls 3128
            ld a, (de)              ; (the open's FCB still: this one from now on - unless it [3129]
            xor 1                   ; is the other file's: a program reading the record it [3130]
            ret nz                  ; writes, through that file's FCB) [3131]
            push de		; Hyp.cls 3132
            ld a, (var_hyp_fin)		; Hyp.cls 3133
            ld de, (asm_1_2910_n_fl_infcb)		; Hyp.cls 3134
            call asm_1_2910_n_fl_oth		; Hyp.cls 3135
            jr z, asm_1_2910_n_fl_is_no		; Hyp.cls 3136
            ld a, (var_hyp_fout)		; Hyp.cls 3137
            ld de, (asm_1_2910_n_fl_outfcb)		; Hyp.cls 3138
            call asm_1_2910_n_fl_oth		; Hyp.cls 3139
asm_1_2910_n_fl_is_no:		; Hyp.cls 3140
            pop de		; Hyp.cls 3141
            jr nz, asm_1_2910_n_fl_is_re		; Hyp.cls 3142
            inc a                   ; (NZ: not this one) [3143]
            ret		; Hyp.cls 3144
asm_1_2910_n_fl_is_re:		; Hyp.cls 3145
            xor a		; Hyp.cls 3146
            ld (de), a		; Hyp.cls 3147
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3148
            ex de, hl		; Hyp.cls 3149
            dec hl		; Hyp.cls 3150
            ld (hl), d		; Hyp.cls 3151
            dec hl		; Hyp.cls 3152
            ld (hl), e		; Hyp.cls 3153
            ret		; Hyp.cls 3154
asm_1_2910_n_fl_oth:                             ; Z: the slot's file (A: fin / fout), its FCB DE the call's [3155]
            ld b, a		; Hyp.cls 3156
            ld a, (asm_1_2910_n_fl_slot)		; Hyp.cls 3157
            cp b		; Hyp.cls 3158
            ret nz		; Hyp.cls 3159
asm_1_2910_n_fl_cmpf:                            ; Z: the call's FCB is DE [3160]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 3161
            or a		; Hyp.cls 3162
            sbc hl, de		; Hyp.cls 3163
            ret		; Hyp.cls 3164
; fl_fcj: UniDOS's Ctrl J (the command named #8A) in the background ROMs 0-15, as KL FIND
; COMMAND looks, but a ROM named "M4 BOARD" passed over: the M4's ROM has a Ctrl J of its own
; (CALL #B906, LD HL,0, JP #0077: a restart) and, in slot 6, comes before UniDOS's in 7.
; Carry: found - C its ROM, HL its address. A, BC, DE, HL. In main RAM (not the page code: its
; page must end by #6000, where the service page's code is in the file)
asm_1_2910_n_fl_fcj:		; Hyp.cls 3170
            ld c, 0		; Hyp.cls 3171
asm_1_2910_n_fl_fj_r:		; Hyp.cls 3172
            push bc		; Hyp.cls 3173
            call #B90F              ; KL ROM SELECT: C's ROM in (B, C the old) [3174]
            di		; Hyp.cls 3175
            ld (asm_1_2910_n_fl_fj_o), bc		; Hyp.cls 3176
            pop bc		; Hyp.cls 3177
            ld a, (#C000)		; Hyp.cls 3178
            and 3		; Hyp.cls 3179
            cp 1                    ; a background ROM [3180]
            jr nz, asm_1_2910_n_fl_fj_n		; Hyp.cls 3181
            ld hl, (#C004)          ; its names [3182]
            push hl		; Hyp.cls 3183
            ld de, asm_1_2910_n_fl_m4n		; Hyp.cls 3184
            ld b, 8		; Hyp.cls 3185
asm_1_2910_n_fl_fj_m:		; Hyp.cls 3186
            ld a, (de)		; Hyp.cls 3187
            cp (hl)		; Hyp.cls 3188
            jr nz, asm_1_2910_n_fl_fj_nm		; Hyp.cls 3189
            inc hl		; Hyp.cls 3190
            inc de		; Hyp.cls 3191
            djnz asm_1_2910_n_fl_fj_m		; Hyp.cls 3192
            pop hl                  ; the M4's: passed over [3193]
            jr asm_1_2910_n_fl_fj_n		; Hyp.cls 3194
asm_1_2910_n_fl_fj_nm:		; Hyp.cls 3195
            pop hl		; Hyp.cls 3196
            ld de, #C006            ; the first name's jump [3197]
asm_1_2910_n_fl_fj_s:		; Hyp.cls 3198
            ld a, (hl)		; Hyp.cls 3199
            or a		; Hyp.cls 3200
            jr z, asm_1_2910_n_fl_fj_n           ; (the names' end) [3201]
            cp #8A		; Hyp.cls 3202
            jr z, asm_1_2910_n_fl_fj_y		; Hyp.cls 3203
asm_1_2910_n_fl_fj_k:		; Hyp.cls 3204
            ld a, (hl)              ; past this name (its last letter + #80) [3205]
            inc hl		; Hyp.cls 3206
            add a, a		; Hyp.cls 3207
            jr nc, asm_1_2910_n_fl_fj_k		; Hyp.cls 3208
            inc de		; Hyp.cls 3209
            inc de		; Hyp.cls 3210
            inc de		; Hyp.cls 3211
            jr asm_1_2910_n_fl_fj_s		; Hyp.cls 3212
asm_1_2910_n_fl_fj_y:		; Hyp.cls 3213
            push de		; Hyp.cls 3214
            push bc		; Hyp.cls 3215
            ld bc, (asm_1_2910_n_fl_fj_o)		; Hyp.cls 3216
            call #B918              ; KL ROM DESELECT [3217]
            pop bc		; Hyp.cls 3218
            pop hl		; Hyp.cls 3219
            scf		; Hyp.cls 3220
            ret		; Hyp.cls 3221
asm_1_2910_n_fl_fj_n:		; Hyp.cls 3222
            push bc		; Hyp.cls 3223
            ld bc, (asm_1_2910_n_fl_fj_o)		; Hyp.cls 3224
            call #B918		; Hyp.cls 3225
            pop bc		; Hyp.cls 3226
            inc c		; Hyp.cls 3227
            ld a, c		; Hyp.cls 3228
            cp 16		; Hyp.cls 3229
            jr c, asm_1_2910_n_fl_fj_r		; Hyp.cls 3230
            or a                    ; (NC: none) [3231]
            ret		; Hyp.cls 3232
asm_1_2910_n_fl_fj_o:    dw 0		; Hyp.cls 3233
asm_1_2910_n_fl_m4n:     db "M4 BOAR", 'D' + #80		; Hyp.cls 3234
; UniDOS's Ctrl J called from main RAM, the hypervisor's page put back in the window after it
; (fl_cjc jumps here): UniDOS switches the RAM itself - C7 for its data at #7800, then C0, not
; the setting it was called with - so the return can't be to the page code until the page is
; back. Keeps A, BC, DE, HL, IX and the flags UniDOS gives
asm_1_2910_n_fl_cjm:		; Hyp.cls 3239
            rst #18                 ; (RST 3: a far call) [3240]
            dw asm_1_2910_n_fl_cjfa		; Hyp.cls 3241
            di		; Hyp.cls 3242
            push bc		; Hyp.cls 3243
            ld bc, (var_hyp_hps)		; Hyp.cls 3244
            out (c), c		; Hyp.cls 3245
            pop bc		; Hyp.cls 3246
            ret		; Hyp.cls 3247
asm_1_2910_n_fl_cjfa:    dw 0                    ; Ctrl J's far address (fl_uni puts it here too) [3248]
            db 0		; Hyp.cls 3249
asm_1_2910_n_fl_exit:		; Hyp.cls 4571
			ret			; end of #asm

asm_1_4583_n:		; #asm, Hyp.cls line 4583 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 4584
            ld sp, (ntc_csp)		; Hyp.cls 4585
            ld bc, (var_hyp_hps)          ; (the buffers: the hypervisor's page) [4586]
            out (c), c		; Hyp.cls 4587
            ld a, (var_hyp_fileshut_slot)		; Hyp.cls 4588
            ld b, a		; Hyp.cls 4589
            ld a, (var_hyp_fin)		; Hyp.cls 4590
            cp b		; Hyp.cls 4591
            jr nz, asm_1_4583_n_fs_out		; Hyp.cls 4592
            xor a		; Hyp.cls 4593
            ld (var_hyp_fin), a		; Hyp.cls 4594
            push bc		; Hyp.cls 4595
            call #BC7A              ; CAS IN CLOSE [4596]
            di		; Hyp.cls 4597
            pop bc		; Hyp.cls 4598
asm_1_4583_n_fs_out:		; Hyp.cls 4599
            ld a, (var_hyp_fout)		; Hyp.cls 4600
            cp b		; Hyp.cls 4601
            jr nz, asm_1_4583_n_fs_done		; Hyp.cls 4602
            xor a		; Hyp.cls 4603
            ld (var_hyp_fout), a		; Hyp.cls 4604
            call #BC8F              ; CAS OUT CLOSE [4605]
            di		; Hyp.cls 4606
asm_1_4583_n_fs_done:		; Hyp.cls 4607
            ld bc, (ntc_rampt)		; Hyp.cls 4608
            out (c), c		; Hyp.cls 4609
            ld sp, (var_hyp_hsp)		; Hyp.cls 4610
            jp asm_1_4583_n_fh_end		; Hyp.cls 4611
; ---- the fast way of reading a file (FileCall's page code calls these: there is no room there).
; CAS IN CHAR is a byte a call; the disc ROM reads 2K at a time into its buffer (fib) and hands
; them out one by one. Where AMSDOS keeps that buffer's state - 4 bytes under the header CAS IN
; OPEN gave (the buffer's start, its pointer) and the bytes left at the header's 19-20 - the bytes
; are taken straight out of it, the pointer and the count kept as CAS IN CHAR keeps them (so the
; disc ROM stays as it would be, and CAS IN CHAR fills the buffer again when it is empty). Checked
; at the first byte (the start fib, the pointer fib + 1); a disc ROM that keeps it elsewhere (UniDOS,
; the M4 ...) is read a byte at a time, as before
@g_fl_open:                         ; (CAS IN OPEN done: HL its header, A and the carry kept) [4620]
            ld (@g_fl_hdr), hl		; Hyp.cls 4621
            ld (asm_1_4583_n_fh_hdr), hl		; Hyp.cls 4622
            push af		; Hyp.cls 4623
            ld a, 2                 ; (checked at its first byte) [4624]
            ld (asm_1_4583_n_fh_st), a		; Hyp.cls 4625
            pop af		; Hyp.cls 4626
            ret		; Hyp.cls 4627
@g_fl_fast:                         ; HL = where in buf, B = bytes still to read: as many as the [4628]
            ld a, (asm_1_4583_n_fh_st)           ; buffer has (the fast way), HL, B on - Z: B is 0 now (or was) [4629]
            dec a		; Hyp.cls 4630
            jr nz, asm_1_4583_n_fh_none		; Hyp.cls 4631
            push hl		; Hyp.cls 4632
            ld hl, (asm_1_4583_n_fh_hdr)		; Hyp.cls 4633
            ld de, 19		; Hyp.cls 4634
            add hl, de		; Hyp.cls 4635
            ld e, (hl)		; Hyp.cls 4636
            inc hl		; Hyp.cls 4637
            ld d, (hl)              ; DE = the bytes left in its buffer (HL at the header's 20) [4638]
            ld a, d		; Hyp.cls 4639
            or e		; Hyp.cls 4640
            jr z, asm_1_4583_n_fh_empty		; Hyp.cls 4641
            ld c, b                 ; C = how many now: B, or fewer when fewer are left [4642]
            ld a, d		; Hyp.cls 4643
            or a		; Hyp.cls 4644
            jr nz, asm_1_4583_n_fh_k		; Hyp.cls 4645
            ld a, e		; Hyp.cls 4646
            cp b		; Hyp.cls 4647
            jr nc, asm_1_4583_n_fh_k		; Hyp.cls 4648
            ld c, e		; Hyp.cls 4649
asm_1_4583_n_fh_k:		; Hyp.cls 4650
            ld a, e                 ; its count - C [4651]
            sub c		; Hyp.cls 4652
            ld e, a		; Hyp.cls 4653
            ld a, d		; Hyp.cls 4654
            sbc a, 0		; Hyp.cls 4655
            ld (hl), a		; Hyp.cls 4656
            dec hl		; Hyp.cls 4657
            ld (hl), e		; Hyp.cls 4658
            ld de, -21              ; (HL: the header - 2, its pointer) [4659]
            add hl, de		; Hyp.cls 4660
            ld e, (hl)		; Hyp.cls 4661
            inc hl		; Hyp.cls 4662
            ld d, (hl)              ; DE = from [4663]
            push de		; Hyp.cls 4664
            ex de, hl		; Hyp.cls 4665
            ld a, c                 ; its pointer + C [4666]
            add a, l		; Hyp.cls 4667
            ld l, a		; Hyp.cls 4668
            ld a, h		; Hyp.cls 4669
            adc a, 0		; Hyp.cls 4670
            ld h, a		; Hyp.cls 4671
            ex de, hl		; Hyp.cls 4672
            ld (hl), d		; Hyp.cls 4673
            dec hl		; Hyp.cls 4674
            ld (hl), e		; Hyp.cls 4675
            pop hl                  ; (from) [4676]
            pop de                  ; (to: buf) [4677]
            ld a, b		; Hyp.cls 4678
            sub c		; Hyp.cls 4679
            ld b, a		; Hyp.cls 4680
            push bc		; Hyp.cls 4681
            ld b, 0		; Hyp.cls 4682
            ldir		; Hyp.cls 4683
            pop bc		; Hyp.cls 4684
            ex de, hl		; Hyp.cls 4685
            ld a, b		; Hyp.cls 4686
            or a		; Hyp.cls 4687
            ret		; Hyp.cls 4688
asm_1_4583_n_fh_empty:		; Hyp.cls 4689
            pop hl		; Hyp.cls 4690
asm_1_4583_n_fh_none:		; Hyp.cls 4691
            ld a, b		; Hyp.cls 4692
            or a                    ; (NZ: still some to read - CAS IN CHAR) [4693]
            ret		; Hyp.cls 4694
@g_fl_vfy:                          ; a byte from CAS IN CHAR: just opened (fh_st 2) - its buffer [4695]
            ld a, (asm_1_4583_n_fh_st)           ; where AMSDOS keeps it (start fib, pointer fib + 1): 1, else 0. [4696]
            cp 2                    ; Keeps BC, DE, HL [4697]
            ret nz		; Hyp.cls 4698
            push hl		; Hyp.cls 4699
            push de		; Hyp.cls 4700
            ld hl, (asm_1_4583_n_fh_hdr)		; Hyp.cls 4701
            dec hl		; Hyp.cls 4702
            ld d, (hl)		; Hyp.cls 4703
            dec hl		; Hyp.cls 4704
            ld e, (hl)              ; DE = its pointer [4705]
            dec hl		; Hyp.cls 4706
            ld a, (hl)		; Hyp.cls 4707
            dec hl		; Hyp.cls 4708
            ld l, (hl)		; Hyp.cls 4709
            ld h, a                 ; HL = its buffer's start [4710]
            push de		; Hyp.cls 4711
            ld de, arr_hyp_fib		; Hyp.cls 4712
            or a		; Hyp.cls 4713
            sbc hl, de		; Hyp.cls 4714
            pop hl		; Hyp.cls 4715
            ld a, 0		; Hyp.cls 4716
            jr nz, asm_1_4583_n_fh_set		; Hyp.cls 4717
            ld de, arr_hyp_fib + 1		; Hyp.cls 4718
            or a		; Hyp.cls 4719
            sbc hl, de		; Hyp.cls 4720
            ld a, 0		; Hyp.cls 4721
            jr nz, asm_1_4583_n_fh_set		; Hyp.cls 4722
            inc a		; Hyp.cls 4723
asm_1_4583_n_fh_set:		; Hyp.cls 4724
            ld (asm_1_4583_n_fh_st), a		; Hyp.cls 4725
            pop de		; Hyp.cls 4726
            pop hl		; Hyp.cls 4727
            ret		; Hyp.cls 4728
asm_1_4583_n_fh_hdr:     dw 0		; Hyp.cls 4729
asm_1_4583_n_fh_st:      db 0                    ; the file read: 0 a byte at a time, 2 just opened, 1 the fast way [4730]
asm_1_4583_n_fh_end:		; Hyp.cls 4731
			ret			; end of #asm

fn_hyp_usesvc:		; sub usesvc (asm keyword), Hyp.cls line 4757
            ld hl, (ntc_rampt)		; Hyp.cls 4758
            ld (var_hyp_svp), hl		; Hyp.cls 4759
			ret			; end of #asm

asm_1_4776_n:		; #asm, Hyp.cls line 4776 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 4777
            ld sp, (ntc_csp)		; Hyp.cls 4778
            ld (asm_1_4776_n_sv_ix), ix		; Hyp.cls 4779
            ld (asm_1_4776_n_sv_iy), iy		; Hyp.cls 4780
            di		; Hyp.cls 4781
            ld a, (var_hyp_svc_t)		; Hyp.cls 4782
            or a		; Hyp.cls 4783
            jr z, asm_1_4776_n_sv_inst		; Hyp.cls 4784
            ld bc, (var_hyp_svp)		; Hyp.cls 4785
            out (c), c		; Hyp.cls 4786
            call asm_1_4776_n_sv_go              ; (in the service page) A = the answer [4787]
asm_1_4776_n_sv_back:		; Hyp.cls 4788
            di		; Hyp.cls 4789
            ld l, a		; Hyp.cls 4790
            ld h, 0		; Hyp.cls 4791
            ld (var_hyp_svc_svc), hl		; Hyp.cls 4792
            ld bc, (ntc_rampt)      ; the page that was in the window back [4793]
            out (c), c		; Hyp.cls 4794
            ld ix, (asm_1_4776_n_sv_ix)		; Hyp.cls 4795
            ld iy, (asm_1_4776_n_sv_iy)		; Hyp.cls 4796
            ld sp, (var_hyp_hsp)		; Hyp.cls 4797
            jp asm_1_4776_n_sv_exit		; Hyp.cls 4798
asm_1_4776_n_sv_inst:		; Hyp.cls 4799
            ld hl, #6000		; Hyp.cls 4800
asm_1_4776_n_sv_in_lp:		; Hyp.cls 4801
            push hl		; Hyp.cls 4802
            ld bc, #7FC0            ; main RAM's own [4803]
            out (c), c		; Hyp.cls 4804
            ld de, (var_hyp_svc_buf)		; Hyp.cls 4805
            ld bc, 128		; Hyp.cls 4806
            ldir		; Hyp.cls 4807
            ld bc, (var_hyp_svp)		; Hyp.cls 4808
            out (c), c		; Hyp.cls 4809
            pop de		; Hyp.cls 4810
            push de		; Hyp.cls 4811
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 4812
            ld bc, 128		; Hyp.cls 4813
            ldir		; Hyp.cls 4814
            pop hl		; Hyp.cls 4815
            ld bc, 128		; Hyp.cls 4816
            add hl, bc		; Hyp.cls 4817
            ld de, asm_1_4776_n_sv_end		; Hyp.cls 4818
            or a		; Hyp.cls 4819
            sbc hl, de		; Hyp.cls 4820
            add hl, de		; Hyp.cls 4821
            jr c, asm_1_4776_n_sv_in_lp		; Hyp.cls 4822
            xor a		; Hyp.cls 4823
            jr asm_1_4776_n_sv_back		; Hyp.cls 4824
asm_1_4776_n_sv_ix:      dw 0		; Hyp.cls 4825
asm_1_4776_n_sv_iy:      dw 0		; Hyp.cls 4826
; sv_dx - A bytes (1-128) from HL to DE through buf: IX = HL's RAM setting, IY = DE's (0: none -
; main RAM outside the window); the service page back in the window after. HL, DE on past them
asm_1_4776_n_sv_dx:		; Hyp.cls 4829
            ld (asm_1_4776_n_sv_dxn), a		; Hyp.cls 4830
            push de		; Hyp.cls 4831
            ld de, (var_hyp_svc_buf)		; Hyp.cls 4832
            push ix		; Hyp.cls 4833
            pop bc		; Hyp.cls 4834
            inc b		; Hyp.cls 4835
            dec b		; Hyp.cls 4836
            jr z, asm_1_4776_n_sv_dx1		; Hyp.cls 4837
            out (c), c		; Hyp.cls 4838
asm_1_4776_n_sv_dx1:		; Hyp.cls 4839
            ld c, a		; Hyp.cls 4840
            ld b, 0		; Hyp.cls 4841
            ldir		; Hyp.cls 4842
            pop de		; Hyp.cls 4843
            push hl		; Hyp.cls 4844
            push iy		; Hyp.cls 4845
            pop bc		; Hyp.cls 4846
            inc b		; Hyp.cls 4847
            dec b		; Hyp.cls 4848
            jr z, asm_1_4776_n_sv_dx2		; Hyp.cls 4849
            out (c), c		; Hyp.cls 4850
asm_1_4776_n_sv_dx2:		; Hyp.cls 4851
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 4852
            ld a, (asm_1_4776_n_sv_dxn)		; Hyp.cls 4853
            ld c, a		; Hyp.cls 4854
            ld b, 0		; Hyp.cls 4855
            ldir		; Hyp.cls 4856
            pop hl		; Hyp.cls 4857
            ld bc, (var_hyp_svp)		; Hyp.cls 4858
            out (c), c		; Hyp.cls 4859
            ret		; Hyp.cls 4860
asm_1_4776_n_sv_dxn:     db 0		; Hyp.cls 4861
asm_1_4776_n_sv_exit:		; Hyp.cls 6878
			ret			; end of #asm

asm_1_6890_n:		; #asm, Hyp.cls line 6890 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 6891
            ld sp, (ntc_csp)		; Hyp.cls 6892
            ld (asm_1_6890_n_dv_ix), ix		; Hyp.cls 6893
            ld (asm_1_6890_n_dv_iy), iy		; Hyp.cls 6894
            ld hl, 0		; Hyp.cls 6895
            ld (var_hyp_drive_drive), hl		; Hyp.cls 6896
            ld hl, (var_hyp_drive_letter)		; Hyp.cls 6897
            ld (var_hyp_hdr), hl		; Hyp.cls 6898
            IF NTC_ROMLIB = 0		; Hyp.cls 6899
            ld a, (var_hyp_drs + 1)		; Hyp.cls 6900
            or a		; Hyp.cls 6901
            jr z, asm_1_6890_n_dv_rsx		; Hyp.cls 6902
            ld (asm_1_6890_n_dv_blk + 2), hl		; Hyp.cls 6903
            di		; Hyp.cls 6904
            ld bc, (var_hyp_drs)		; Hyp.cls 6905
            out (c), c		; Hyp.cls 6906
            ld ix, asm_1_6890_n_dv_blk		; Hyp.cls 6907
            call #4000		; Hyp.cls 6908
            ld bc, (ntc_rampt)		; Hyp.cls 6909
            out (c), c		; Hyp.cls 6910
            jr nc, asm_1_6890_n_dv_rsx		; Hyp.cls 6911
            ld hl, -1		; Hyp.cls 6912
            ld (var_hyp_drive_drive), hl		; Hyp.cls 6913
            jr asm_1_6890_n_dv_done		; Hyp.cls 6914
asm_1_6890_n_dv_blk:     dw 114, 0, 0, 0, 0, 0, 0		; Hyp.cls 6915
            ENDIF		; Hyp.cls 6916
asm_1_6890_n_dv_rsx:		; Hyp.cls 6917
            ld a, (var_hyp_drive_letter)		; Hyp.cls 6918
            or #80                  ; a one letter command name: its last letter + #80 [6919]
            ld (asm_1_6890_n_dv_nm), a		; Hyp.cls 6920
            ld hl, asm_1_6890_n_dv_nm		; Hyp.cls 6921
            call #BCD4              ; KL FIND COMMAND: carry = found, C = its ROM, HL = its address [6922]
            di		; Hyp.cls 6923
            jr nc, asm_1_6890_n_dv_done		; Hyp.cls 6924
            xor a                   ; no parameters [6925]
            call #001B              ; KL FAR PCALL [6926]
            di		; Hyp.cls 6927
            ld hl, -1		; Hyp.cls 6928
            ld (var_hyp_drive_drive), hl		; Hyp.cls 6929
            jr asm_1_6890_n_dv_done		; Hyp.cls 6930
asm_1_6890_n_dv_nm:      db 0		; Hyp.cls 6931
asm_1_6890_n_dv_ix:      dw 0		; Hyp.cls 6932
asm_1_6890_n_dv_iy:      dw 0		; Hyp.cls 6933
asm_1_6890_n_dv_done:		; Hyp.cls 6934
            ld ix, (asm_1_6890_n_dv_ix)		; Hyp.cls 6935
            ld iy, (asm_1_6890_n_dv_iy)		; Hyp.cls 6936
            ld sp, (var_hyp_hsp)		; Hyp.cls 6937
			ret			; end of #asm

asm_5_30_n:		; #asm, V9.cls line 30 (normal)
            ld (var_v9_vsp), sp		; V9.cls 31
            ld sp, (ntc_csp)		; V9.cls 32
            ld hl, 0		; V9.cls 33
            ld a, #15		; V9.cls 34
            call asm_5_30_n_v9_pr1		; V9.cls 35
            jr nz, asm_5_30_n_v9pb_no		; V9.cls 36
            ld a, #2A		; V9.cls 37
            call asm_5_30_n_v9_pr1		; V9.cls 38
            jr nz, asm_5_30_n_v9pb_no		; V9.cls 39
            dec hl                  ; True [40]
asm_5_30_n_v9pb_no:		; V9.cls 41
            ld (var_v9_probe_probe), hl		; V9.cls 42
            xor a                   ; the backdrop 0 again [43]
            ld e, 15		; V9.cls 44
            call v9_reg		; V9.cls 45
            ld sp, (var_v9_vsp)		; V9.cls 46
            jr asm_5_30_n_v9pb_end		; V9.cls 47
asm_5_30_n_v9_pr1:                             ; A to R#15 and read back: Z when it is the same [48]
            ld d, a		; V9.cls 49
            ld e, 15		; V9.cls 50
            call v9_reg		; V9.cls 51
            ld bc, #FF64		; V9.cls 52
            ld a, 15		; V9.cls 53
            out (c), a		; V9.cls 54
            dec c		; V9.cls 55
            in a, (c)		; V9.cls 56
            cp d		; V9.cls 57
            ret		; V9.cls 58
asm_5_30_n_v9pb_end:		; V9.cls 59
			ret			; end of #asm

asm_5_68_n:		; #asm, V9.cls line 68 (normal)
            ld (var_v9_vsp), sp		; V9.cls 69
            ld sp, (ntc_csp)		; V9.cls 70
            ld a, (var_v9_init_pal)		; V9.cls 71
            call v9_init		; V9.cls 72
    IFDEF NTC_MSXDOS		; V9.cls 73
            ld a, 32                ; the main ROM's font (CGTABL), a character at a time [74]
asm_5_68_n_v9in_ch:		; V9.cls 75
            push af		; V9.cls 76
            ld l, a		; V9.cls 77
            ld h, 0		; V9.cls 78
            add hl, hl		; V9.cls 79
            add hl, hl		; V9.cls 80
            add hl, hl		; V9.cls 81
            ex de, hl               ; DE = the character * 8 [82]
            ld a, (#FCC1)		; V9.cls 83
            ld hl, 4		; V9.cls 84
            push de		; V9.cls 85
            push af		; V9.cls 86
            call #000C              ; RDSLT: CGTABL's low byte [87]
            ld e, a		; V9.cls 88
            pop af		; V9.cls 89
            push de		; V9.cls 90
            inc hl		; V9.cls 91
            call #000C              ; its high byte [92]
            pop de		; V9.cls 93
            ld d, a		; V9.cls 94
            pop hl		; V9.cls 95
            add hl, de              ; the character's 8 bytes there [96]
            ld de, asm_5_68_n_v9_gb		; V9.cls 97
            ld b, 8		; V9.cls 98
asm_5_68_n_v9in_b:		; V9.cls 99
            push bc		; V9.cls 100
            push de		; V9.cls 101
            ld a, (#FCC1)		; V9.cls 102
            push hl		; V9.cls 103
            call #000C              ; RDSLT [104]
            pop hl		; V9.cls 105
            pop de		; V9.cls 106
            pop bc		; V9.cls 107
            ld (de), a		; V9.cls 108
            inc de		; V9.cls 109
            inc hl		; V9.cls 110
            djnz asm_5_68_n_v9in_b		; V9.cls 111
            di		; V9.cls 112
            pop af		; V9.cls 113
            push af		; V9.cls 114
            ld hl, asm_5_68_n_v9_gb		; V9.cls 115
            call asm_5_68_n_v9_glyph		; V9.cls 116
            pop af		; V9.cls 117
            inc a		; V9.cls 118
            cp 128		; V9.cls 119
            jr nz, asm_5_68_n_v9in_ch		; V9.cls 120
    ELSE		; V9.cls 121
            ld bc, #7FC0            ; main RAM's own #4000-#7FFF: v9_f6 (window data) [122]
            out (c), c		; V9.cls 123
            ld a, 32		; V9.cls 124
            ld hl, v9_f6		; V9.cls 125
asm_5_68_n_v9in_ch:		; V9.cls 126
            push af		; V9.cls 127
            push hl		; V9.cls 128
            call asm_5_68_n_v9_glyph		; V9.cls 129
            pop hl		; V9.cls 130
            ld de, 8		; V9.cls 131
            add hl, de		; V9.cls 132
            pop af		; V9.cls 133
            inc a		; V9.cls 134
            cp 127		; V9.cls 135
            jr nz, asm_5_68_n_v9in_ch		; V9.cls 136
            ld bc, (ntc_rampt)      ; the window's page back [137]
            out (c), c		; V9.cls 138
    ENDIF		; V9.cls 139
            call v9_wait		; V9.cls 140
            ld a, #C2               ; R#8: the picture on (sprites off, 512K) [141]
            ld e, 8		; V9.cls 142
            call v9_reg		; V9.cls 143
            ld a, 1		; V9.cls 144
            ld (v9_on), a		; V9.cls 145
            ld sp, (var_v9_vsp)		; V9.cls 146
            jp asm_5_68_n_v9_end		; V9.cls 147

; ---- the routines (Hyp's Con, Say, Scr, Inks; real stack)
@v9_on:     db 0                    ; 1: the V9990 is the console [150]
@v9_tr:     db 0                    ; the ring's row at the screen's top (the CPC's Con) [151]
asm_5_68_n_v9_x0:      dw 16                   ; the left margin, pixels (v9_cols) [152]
asm_5_68_n_v9_gb:      ds 8                    ; (Init on the MSX: a character's 8 bytes) [153]
asm_5_68_n_v9_gx:      db 0                    ; v9_glyph: its byte in the font's line, the font's line [154]
asm_5_68_n_v9_gy:      db 0		; V9.cls 155
asm_5_68_n_v9_cb:      ds 21                   ; a block command's R#32-R#52 [156]
asm_5_68_n_v9_rs:      db 6, #95, 8, #42, 9, 0, 13, 0, 15, 0, 16, 0, 17, 0, 18, #40, 19, 0, 20, 0		; V9.cls 157
            db 21, 0, 22, 0, 23, 0, 24, 0, 25, 0, 26, 0, 27, 0, 28, 0, #FF		; V9.cls 158
; v9_reg - E = a register, A = its value. HL, DE kept
@v9_reg:		; V9.cls 160
            ld bc, #FF64		; V9.cls 161
            out (c), e		; V9.cls 162
            dec c		; V9.cls 163
            out (c), a		; V9.cls 164
            ret		; V9.cls 165
; v9_wait - until the command running has ended (P#5 bit 0: CE)
@v9_wait:		; V9.cls 167
            ld bc, #FF65		; V9.cls 168
asm_5_68_n_v9wt_lp:		; V9.cls 169
            in a, (c)		; V9.cls 170
            rra		; V9.cls 171
            jr c, asm_5_68_n_v9wt_lp		; V9.cls 172
            ret		; V9.cls 173
; v9_cmd - v9_cb to R#32-R#52 (the last: the command), once the one before has ended
asm_5_68_n_v9_cmd:		; V9.cls 175
            call v9_wait		; V9.cls 176
            ld bc, #FF64		; V9.cls 177
            ld a, 32		; V9.cls 178
            out (c), a		; V9.cls 179
            dec c		; V9.cls 180
            ld hl, asm_5_68_n_v9_cb		; V9.cls 181
            ld e, 21		; V9.cls 182
asm_5_68_n_v9cm_lp:		; V9.cls 183
            ld a, (hl)		; V9.cls 184
            out (c), a		; V9.cls 185
            inc hl		; V9.cls 186
            dec e		; V9.cls 187
            jr nz, asm_5_68_n_v9cm_lp		; V9.cls 188
            ret		; V9.cls 189
; v9_init - A = 1 PAL, 0 NTSC: the chip reset, B3, the palette, lines 0-511 cleared (the picture off)
@v9_init:		; V9.cls 191
            and 1		; V9.cls 192
            rlca		; V9.cls 193
            rlca		; V9.cls 194
            rlca		; V9.cls 195
            push af                 ; R#7: bit 3 PAL [196]
            ld bc, #FF67		; V9.cls 197
            ld a, 2                 ; P#7: reset, then on (XTAL1) [198]
            out (c), a		; V9.cls 199
            xor a		; V9.cls 200
            out (c), a		; V9.cls 201
            ld hl, asm_5_68_n_v9_rs		; V9.cls 202
asm_5_68_n_v9i_lp:		; V9.cls 203
            ld e, (hl)		; V9.cls 204
            inc hl		; V9.cls 205
            ld a, e		; V9.cls 206
            cp #FF		; V9.cls 207
            jr z, asm_5_68_n_v9i_rd		; V9.cls 208
            ld a, (hl)		; V9.cls 209
            inc hl		; V9.cls 210
            call v9_reg		; V9.cls 211
            jr asm_5_68_n_v9i_lp		; V9.cls 212
asm_5_68_n_v9i_rd:		; V9.cls 213
            pop af		; V9.cls 214
            ld e, 7		; V9.cls 215
            call v9_reg		; V9.cls 216
            ld de, 1 * 256 + 24     ; blue paper, bright yellow pen (the CPC's) [217]
            call v9_pal		; V9.cls 218
            ld a, 80		; V9.cls 219
            call v9_cols		; V9.cls 220
            xor a		; V9.cls 221
            ld (v9_tr), a		; V9.cls 222
            call v9_top		; V9.cls 223
            ld hl, 0		; V9.cls 224
            ld de, 512		; V9.cls 225
            jp asm_5_68_n_v9_box0		; V9.cls 226
; v9_glyph - A = a character (32-127), HL = its 8 bytes (the left 6 pixels: bits 7-2): into the
; font's lines (256 + its line of 64 * 8), its 6 pixels 3 bytes (palette 1 the pen, 0 the paper)
asm_5_68_n_v9_glyph:		; V9.cls 229
            sub 32		; V9.cls 230
            ld c, a		; V9.cls 231
            and 63		; V9.cls 232
            ld b, a		; V9.cls 233
            add a, a		; V9.cls 234
            add a, b		; V9.cls 235
            ld (asm_5_68_n_v9_gx), a           ; its byte: (character and 63) * 3 [236]
            ld a, c		; V9.cls 237
            and 64		; V9.cls 238
            rrca		; V9.cls 239
            rrca		; V9.cls 240
            rrca		; V9.cls 241
            ld (asm_5_68_n_v9_gy), a           ; its line: 0 or 8 (+ 256) [242]
            ex de, hl		; V9.cls 243
            ld a, 0		; V9.cls 244
asm_5_68_n_v9g_lp:		; V9.cls 245
            push af		; V9.cls 246
            ld hl, asm_5_68_n_v9_gy		; V9.cls 247
            add a, (hl)		; V9.cls 248
            ld h, a		; V9.cls 249
            ld a, (asm_5_68_n_v9_gx)		; V9.cls 250
            ld l, a		; V9.cls 251
            ld bc, #FF64		; V9.cls 252
            xor a		; V9.cls 253
            out (c), a              ; R#0 on: the address to write at (+ #10000: line 256 on) [254]
            dec c		; V9.cls 255
            out (c), l		; V9.cls 256
            out (c), h		; V9.cls 257
            ld a, 1		; V9.cls 258
            out (c), a		; V9.cls 259
            ld a, (de)		; V9.cls 260
            inc de		; V9.cls 261
            ld h, a		; V9.cls 262
            ld bc, #FF60		; V9.cls 263
            ld l, 3		; V9.cls 264
asm_5_68_n_v9g_b:		; V9.cls 265
            xor a		; V9.cls 266
            rlc h		; V9.cls 267
            jr nc, asm_5_68_n_v9g_b1		; V9.cls 268
            ld a, #10		; V9.cls 269
asm_5_68_n_v9g_b1:		; V9.cls 270
            rlc h		; V9.cls 271
            jr nc, asm_5_68_n_v9g_b2		; V9.cls 272
            or #01		; V9.cls 273
asm_5_68_n_v9g_b2:		; V9.cls 274
            out (c), a		; V9.cls 275
            dec l		; V9.cls 276
            jr nz, asm_5_68_n_v9g_b		; V9.cls 277
            pop af		; V9.cls 278
            inc a		; V9.cls 279
            cp 8		; V9.cls 280
            jr nz, asm_5_68_n_v9g_lp		; V9.cls 281
            ret		; V9.cls 282
; v9_cell - A = a character, H = the ring's row, L = its column: copied from the font (LMMM)
@v9_cell:		; V9.cls 284
            sub 32		; V9.cls 285
            cp 96		; V9.cls 286
            jr c, asm_5_68_n_v9c_ok		; V9.cls 287
            ld a, '?' - 32		; V9.cls 288
asm_5_68_n_v9c_ok:		; V9.cls 289
            ld c, a		; V9.cls 290
            push hl		; V9.cls 291
            and 63		; V9.cls 292
            ld e, a		; V9.cls 293
            ld d, 0		; V9.cls 294
            ld h, d		; V9.cls 295
            ld l, e		; V9.cls 296
            add hl, hl		; V9.cls 297
            add hl, de		; V9.cls 298
            add hl, hl		; V9.cls 299
            ld (asm_5_68_n_v9_cb), hl          ; SX = (character and 63) * 6 [300]
            ld a, c		; V9.cls 301
            and 64		; V9.cls 302
            rrca		; V9.cls 303
            rrca		; V9.cls 304
            rrca		; V9.cls 305
            ld l, a		; V9.cls 306
            ld h, 1		; V9.cls 307
            ld (asm_5_68_n_v9_cb + 2), hl      ; SY = 256 + 0 / 8 [308]
            pop hl		; V9.cls 309
            call asm_5_68_n_v9_dxy             ; DX, DY: the cell [310]
            ld hl, 6		; V9.cls 311
            ld (asm_5_68_n_v9_cb + 8), hl      ; NX [312]
            ld l, 8		; V9.cls 313
            ld (asm_5_68_n_v9_cb + 10), hl     ; NY [314]
            ld hl, #0C00            ; ARG 0, LOP: WC = SC [315]
            ld (asm_5_68_n_v9_cb + 12), hl		; V9.cls 316
            ld hl, #FFFF		; V9.cls 317
            ld (asm_5_68_n_v9_cb + 14), hl     ; the write mask [318]
            ld a, #40               ; LMMM [319]
            ld (asm_5_68_n_v9_cb + 20), a		; V9.cls 320
            jp asm_5_68_n_v9_cmd		; V9.cls 321
; v9_dxy - H = ring row, L = column: DX = the margin + L * 6, DY = H * 8
asm_5_68_n_v9_dxy:		; V9.cls 323
            ld a, h		; V9.cls 324
            add a, a		; V9.cls 325
            add a, a		; V9.cls 326
            add a, a		; V9.cls 327
            ld (asm_5_68_n_v9_cb + 6), a		; V9.cls 328
            xor a		; V9.cls 329
            ld (asm_5_68_n_v9_cb + 7), a		; V9.cls 330
            ld e, l		; V9.cls 331
            ld d, 0		; V9.cls 332
            ld h, d		; V9.cls 333
            ld l, e		; V9.cls 334
            add hl, hl		; V9.cls 335
            add hl, de		; V9.cls 336
            add hl, hl		; V9.cls 337
            ld de, (asm_5_68_n_v9_x0)		; V9.cls 338
            add hl, de		; V9.cls 339
            ld (asm_5_68_n_v9_cb + 4), hl		; V9.cls 340
            ret		; V9.cls 341
; v9_xcur - H = ring row, L = column: the cell's last line XORed (palette 0 <-> 1: the cursor)
@v9_xcur:		; V9.cls 343
            call asm_5_68_n_v9_dxy		; V9.cls 344
            ld a, (asm_5_68_n_v9_cb + 6)		; V9.cls 345
            add a, 7		; V9.cls 346
            ld (asm_5_68_n_v9_cb + 6), a		; V9.cls 347
            ld hl, 6		; V9.cls 348
            ld (asm_5_68_n_v9_cb + 8), hl		; V9.cls 349
            ld l, 1		; V9.cls 350
            ld (asm_5_68_n_v9_cb + 10), hl		; V9.cls 351
            ld hl, #0600            ; ARG 0, LOP: WC = SC XOR DC [352]
            ld (asm_5_68_n_v9_cb + 12), hl		; V9.cls 353
            ld a, #11		; V9.cls 354
            jr asm_5_68_n_v9_lmmv		; V9.cls 355
; v9_clrow - A = a ring row: its 8 lines the paper, the whole width
@v9_clrow:		; V9.cls 357
            add a, a		; V9.cls 358
            add a, a		; V9.cls 359
            add a, a		; V9.cls 360
            ld l, a		; V9.cls 361
            ld h, 0		; V9.cls 362
            ld de, 8		; V9.cls 363
; v9_box0 - HL = the first line, DE = lines: the paper, the whole width (512)
asm_5_68_n_v9_box0:		; V9.cls 365
            ld (asm_5_68_n_v9_cb + 6), hl		; V9.cls 366
            ld (asm_5_68_n_v9_cb + 10), de		; V9.cls 367
            ld hl, 0		; V9.cls 368
            ld (asm_5_68_n_v9_cb + 4), hl		; V9.cls 369
            ld hl, 512		; V9.cls 370
            ld (asm_5_68_n_v9_cb + 8), hl		; V9.cls 371
            ld hl, #0C00		; V9.cls 372
            ld (asm_5_68_n_v9_cb + 12), hl		; V9.cls 373
            xor a		; V9.cls 374
; v9_lmmv - A = FC's byte (the colour in both pixels): LMMV with the rest of v9_cb as set
asm_5_68_n_v9_lmmv:		; V9.cls 376
            ld (asm_5_68_n_v9_cb + 16), a		; V9.cls 377
            ld (asm_5_68_n_v9_cb + 17), a		; V9.cls 378
            ld hl, #FFFF		; V9.cls 379
            ld (asm_5_68_n_v9_cb + 14), hl		; V9.cls 380
            ld a, #20               ; LMMV [381]
            ld (asm_5_68_n_v9_cb + 20), a		; V9.cls 382
            jp asm_5_68_n_v9_cmd		; V9.cls 383
; v9_clrall - the ring (lines 0-255) the paper
@v9_clrall:		; V9.cls 385
            ld hl, 0		; V9.cls 386
            ld de, 256		; V9.cls 387
            jr asm_5_68_n_v9_box0		; V9.cls 388
; v9_top - A = the ring row at the screen's top: SCAY = A * 8 (R#17, then R#18: rolled at 256)
@v9_top:		; V9.cls 390
            and 31		; V9.cls 391
            add a, a		; V9.cls 392
            add a, a		; V9.cls 393
            add a, a		; V9.cls 394
            ld e, 17		; V9.cls 395
            call v9_reg		; V9.cls 396
            ld a, #40		; V9.cls 397
            ld e, 18		; V9.cls 398
            jp v9_reg		; V9.cls 399
; v9_cols - A = the screen's columns: the left margin (512 - A * 6) / 2
@v9_cols:		; V9.cls 401
            ld e, a		; V9.cls 402
            ld d, 0		; V9.cls 403
            ld h, d		; V9.cls 404
            ld l, e		; V9.cls 405
            add hl, hl		; V9.cls 406
            add hl, de		; V9.cls 407
            ex de, hl		; V9.cls 408
            ld hl, 256		; V9.cls 409
            or a		; V9.cls 410
            sbc hl, de		; V9.cls 411
            jr nc, asm_5_68_n_v9co_ok		; V9.cls 412
            ld hl, 0		; V9.cls 413
asm_5_68_n_v9co_ok:		; V9.cls 414
            ld (asm_5_68_n_v9_x0), hl		; V9.cls 415
            ret		; V9.cls 416
; v9_pal - D = the paper, E = the pen: CPC firmware colours (0-26: 9 * green + 3 * red + blue,
; each 0-2) into palette 0 and 1
@v9_pal:		; V9.cls 419
            push de		; V9.cls 420
            xor a		; V9.cls 421
            ld e, 14		; V9.cls 422
            call v9_reg             ; R#14: palette 0, its red first [423]
            pop de		; V9.cls 424
            push de		; V9.cls 425
            ld a, d		; V9.cls 426
            call asm_5_68_n_v9_rgb		; V9.cls 427
            pop de		; V9.cls 428
            ld a, e		; V9.cls 429
asm_5_68_n_v9_rgb:                             ; A = a firmware colour: its red, green, blue to P#1 [430]
            ld d, 0		; V9.cls 431
asm_5_68_n_v9rg_9:		; V9.cls 432
            cp 9		; V9.cls 433
            jr c, asm_5_68_n_v9rg_3		; V9.cls 434
            sub 9		; V9.cls 435
            inc d                   ; D = green [436]
            jr asm_5_68_n_v9rg_9		; V9.cls 437
asm_5_68_n_v9rg_3:		; V9.cls 438
            ld e, 0		; V9.cls 439
asm_5_68_n_v9rg_3l:		; V9.cls 440
            cp 3		; V9.cls 441
            jr c, asm_5_68_n_v9rg_b		; V9.cls 442
            sub 3		; V9.cls 443
            inc e                   ; E = red, A = blue [444]
            jr asm_5_68_n_v9rg_3l		; V9.cls 445
asm_5_68_n_v9rg_b:		; V9.cls 446
            ld bc, #FF61		; V9.cls 447
            push af		; V9.cls 448
            ld a, e		; V9.cls 449
            call asm_5_68_n_v9_lvl		; V9.cls 450
            out (c), a		; V9.cls 451
            ld a, d		; V9.cls 452
            call asm_5_68_n_v9_lvl		; V9.cls 453
            out (c), a		; V9.cls 454
            pop af		; V9.cls 455
            call asm_5_68_n_v9_lvl		; V9.cls 456
            out (c), a		; V9.cls 457
            ret		; V9.cls 458
asm_5_68_n_v9_lvl:                             ; 0, 1, 2 -> 0, 15, 31 (5 bits) [459]
            or a		; V9.cls 460
            ret z		; V9.cls 461
            dec a		; V9.cls 462
            ld a, 15		; V9.cls 463
            ret z		; V9.cls 464
            ld a, 31		; V9.cls 465
            ret		; V9.cls 466
; v9_off - the picture off (R#8: DISP 0 - the backdrop only)
@v9_off:		; V9.cls 468
            call v9_wait		; V9.cls 469
            ld a, #42		; V9.cls 470
            ld e, 8		; V9.cls 471
            jp v9_reg		; V9.cls 472
asm_5_68_n_v9_end:		; V9.cls 473
			ret			; end of #asm

fn_keys_down:		; function down (asm keyword), Keys.cls line 44
            pop hl		; Keys.cls 45
            ld e, (hl)		; Keys.cls 46
            inc hl		; Keys.cls 47
            ld d, (hl)		; Keys.cls 48
            ex de, hl		; Keys.cls 49
            jp ntc_kdown		; Keys.cls 50
			ret			; end of #asm

fn_memory_pages:		; function pages (asm keyword), Memory.cls line 70
            pop hl		; Memory.cls 71
            ld (mem_res), hl		; Memory.cls 72
            ld hl, mem_pages		; Memory.cls 73
            jp mem_go		; Memory.cls 74
			ret			; end of #asm

fn_memory_freepages:		; function freepages (asm keyword), Memory.cls line 80
            pop hl		; Memory.cls 81
            ld (mem_res), hl		; Memory.cls 82
            ld hl, mem_freepages		; Memory.cls 83
            jp mem_go		; Memory.cls 84
			ret			; end of #asm

fn_memory_ramsize:		; function ramsize (asm keyword), Memory.cls line 90
            pop hl		; Memory.cls 91
            ld (mem_res), hl		; Memory.cls 92
            ld hl, mem_ramsize		; Memory.cls 93
            jp mem_go		; Memory.cls 94
			ret			; end of #asm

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

fn_memory_tableend:		; function tableend (asm keyword), Memory.cls line 160
            pop hl		; Memory.cls 161
            ld (mem_res), hl		; Memory.cls 162
            ld hl, mem_tableend		; Memory.cls 163
            jp mem_go		; Memory.cls 164
			ret			; end of #asm

fn_memory_top:		; function top (asm keyword), Memory.cls line 190
            pop hl		; Memory.cls 191
            ld (mem_res), hl		; Memory.cls 192
            ld hl, mem_top		; Memory.cls 193
            jp mem_go		; Memory.cls 194
			ret			; end of #asm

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

fn_memory_readbyte:		; function readbyte (asm keyword), Memory.cls line 354
            pop hl		; Memory.cls 355
            ld (mem_a1), hl		; Memory.cls 356
            pop hl		; Memory.cls 357
            ld (mem_res), hl		; Memory.cls 358
            ld hl, mem_readbyte		; Memory.cls 359
            jp mem_go		; Memory.cls 360
			ret			; end of #asm

fn_memory_readword:		; function readword (asm keyword), Memory.cls line 365
            pop hl		; Memory.cls 366
            ld (mem_a1), hl		; Memory.cls 367
            pop hl		; Memory.cls 368
            ld (mem_res), hl		; Memory.cls 369
            ld hl, mem_readword		; Memory.cls 370
            jp mem_go		; Memory.cls 371
			ret			; end of #asm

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

fn_memory_banks:		; function banks (asm keyword), Memory.cls line 428
            pop hl		; Memory.cls 429
            ld (mem_res), hl		; Memory.cls 430
            ld hl, mem_bankcount		; Memory.cls 431
            jp mem_go		; Memory.cls 432
			ret			; end of #asm

fn_memory_allocbank:		; function allocbank (asm keyword), Memory.cls line 438
            pop hl		; Memory.cls 439
            ld (mem_res), hl		; Memory.cls 440
            ld hl, mem_allocbank		; Memory.cls 441
            jp mem_go		; Memory.cls 442
			ret			; end of #asm


ntc_rg55_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg56_e - ntc_rg56 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg56_e - ntc_rg56 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg56_e - ntc_rg56 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg56:
; ============================================================
; Variables
; ============================================================

ntc_rg56_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg57_e - ntc_rg57 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg57_e - ntc_rg57 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg57_e - ntc_rg57 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg57:
var_k:			dw 0
ntc_rg57_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg58_e - ntc_rg58 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg58_e - ntc_rg58 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg58_e - ntc_rg58 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg58:
var_ns:			dw 0
ntc_rg58_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg59_e - ntc_rg59 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg59_e - ntc_rg59 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg59_e - ntc_rg59 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg59:
var_i:			dw 0
ntc_rg59_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg60_e - ntc_rg60 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg60_e - ntc_rg60 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg60_e - ntc_rg60 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg60:
var_hp:			dw 0
ntc_rg60_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg61_e - ntc_rg61 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg61_e - ntc_rg61 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg61_e - ntc_rg61 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg61:
var_memory_selectpage_selectpage:			dw 0
ntc_rg61_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg62_e - ntc_rg62 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg62_e - ntc_rg62 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg62_e - ntc_rg62 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg62:
var_hyp_farptr_farptr:			dw 0, 0
ntc_rg62_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg63_e - ntc_rg63 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg63_e - ntc_rg63 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg63_e - ntc_rg63 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg63:
var_front:			dw 0
ntc_rg63_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg64_e - ntc_rg64 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg64_e - ntc_rg64 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg64_e - ntc_rg64 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg64:
var_dp:			dw 0
ntc_rg64_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg65_e - ntc_rg65 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg65_e - ntc_rg65 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg65_e - ntc_rg65 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg65:
var_hyp_filecall_filecall:			dw 0
ntc_rg65_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg66_e - ntc_rg66 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg66_e - ntc_rg66 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg66_e - ntc_rg66 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg66:
var_hyp_svc_svc:			dw 0
ntc_rg66_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg67_e - ntc_rg67 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg67_e - ntc_rg67 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg67_e - ntc_rg67 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg67:
var_mz:			dw 0
ntc_rg67_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg68_e - ntc_rg68 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg68_e - ntc_rg68 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg68_e - ntc_rg68 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg68:
var_probediscs_probediscs:			dw 0
ntc_rg68_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg69_e - ntc_rg69 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg69_e - ntc_rg69 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg69_e - ntc_rg69 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg69:
var_memory_banks_banks:			dw 0
ntc_rg69_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg70_e - ntc_rg70 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg70_e - ntc_rg70 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg70_e - ntc_rg70 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg70:
for5_l:			dw 0
ntc_rg70_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg71_e - ntc_rg71 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg71_e - ntc_rg71 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg71_e - ntc_rg71 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg71:
var_memory_allocbank_allocbank:			dw 0
ntc_rg71_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg72_e - ntc_rg72 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg72_e - ntc_rg72 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg72_e - ntc_rg72 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg72:
var_memory_bankpage_bankpage:			dw 0
ntc_rg72_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg73_e - ntc_rg73 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg73_e - ntc_rg73 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg73_e - ntc_rg73 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg73:
var_hyp_setting_setting:			dw 0
ntc_rg73_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg74_e - ntc_rg74 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg74_e - ntc_rg74 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg74_e - ntc_rg74 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg74:
var_kwp:			dw 0
ntc_rg74_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg75_e - ntc_rg75 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg75_e - ntc_rg75 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg75_e - ntc_rg75 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg75:
			db 72			; capacity
var_a:			ds 73
ntc_rg75_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg76_e - ntc_rg76 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg76_e - ntc_rg76 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg76_e - ntc_rg76 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg76:
var_v9_probe_probe:			dw 0
ntc_rg76_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg77_e - ntc_rg77 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg77_e - ntc_rg77 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg77_e - ntc_rg77 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg77:
var_bd:			dw 0
ntc_rg77_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg78_e - ntc_rg78 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg78_e - ntc_rg78 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg78_e - ntc_rg78 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg78:
var_hyp_drive_drive:			dw 0
ntc_rg78_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg79_e - ntc_rg79 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg79_e - ntc_rg79 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg79_e - ntc_rg79 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg79:
			db 16			; capacity
var_dn:			ds 17
ntc_rg79_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg80_e - ntc_rg80 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg80_e - ntc_rg80 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg80_e - ntc_rg80 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg80:
var_stamp:			dw 0
ntc_rg80_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg81_e - ntc_rg81 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg81_e - ntc_rg81 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg81_e - ntc_rg81 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg81:
var_bankstamp_bankstamp:			dw 0
ntc_rg81_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg82_e - ntc_rg82 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg82_e - ntc_rg82 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg82_e - ntc_rg82 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg82:
var_far_far:			dw 0, 0
ntc_rg82_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg83_e - ntc_rg83 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg83_e - ntc_rg83 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg83_e - ntc_rg83 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg83:
var_hyp_go_go:			dw 0
ntc_rg83_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg84_e - ntc_rg84 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg84_e - ntc_rg84 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg84_e - ntc_rg84 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg84:
var_hyp_src_src:			dw 0
ntc_rg84_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg85_e - ntc_rg85 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg85_e - ntc_rg85 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg85_e - ntc_rg85 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg85:
p_kcall_rs:			dw 0
ntc_rg85_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg86_e - ntc_rg86 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg86_e - ntc_rg86 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg86_e - ntc_rg86 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg86:
var_kcall_c:			dw 0
ntc_rg86_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg87_e - ntc_rg87 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg87_e - ntc_rg87 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg87_e - ntc_rg87 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg87:
var_hyp_count_count:			dw 0
ntc_rg87_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg88_e - ntc_rg88 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg88_e - ntc_rg88 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg88_e - ntc_rg88 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg88:
var_hyp_fn_fn:			dw 0
ntc_rg88_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg89_e - ntc_rg89 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg89_e - ntc_rg89 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg89_e - ntc_rg89 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg89:
p_slotcall_rs:			dw 0
ntc_rg89_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg90_e - ntc_rg90 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg90_e - ntc_rg90 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg90_e - ntc_rg90 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg90:
var_slotcall_t:			dw 0
ntc_rg90_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg91_e - ntc_rg91 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg91_e - ntc_rg91 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg91_e - ntc_rg91 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg91:
var_slotcall_c:			dw 0
ntc_rg91_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg92_e - ntc_rg92 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg92_e - ntc_rg92 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg92_e - ntc_rg92 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg92:
var_cw:			dw 0
ntc_rg92_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg93_e - ntc_rg93 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg93_e - ntc_rg93 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg93_e - ntc_rg93 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg93:
var_ca:			dw 0
ntc_rg93_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg94_e - ntc_rg94 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg94_e - ntc_rg94 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg94_e - ntc_rg94 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg94:
p_serve_rs:			dw 0
ntc_rg94_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg95_e - ntc_rg95 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg95_e - ntc_rg95 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg95_e - ntc_rg95 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg95:
var_serve_t:			dw 0
ntc_rg95_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg96_e - ntc_rg96 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg96_e - ntc_rg96 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg96_e - ntc_rg96 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg96:
var_serve_c:			dw 0
ntc_rg96_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg97_e - ntc_rg97 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg97_e - ntc_rg97 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg97_e - ntc_rg97 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg97:
var_serve___sel25:			dw 0
ntc_rg97_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg98_e - ntc_rg98 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg98_e - ntc_rg98 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg98_e - ntc_rg98 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg98:
var_hot_take_take:			dw 0
ntc_rg98_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg99_e - ntc_rg99 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg99_e - ntc_rg99 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg99_e - ntc_rg99 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg99:
var_hot_control_control:			dw 0
ntc_rg99_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg100_e - ntc_rg100 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg100_e - ntc_rg100 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg100_e - ntc_rg100 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg100:
var_hot_held_held:			dw 0
ntc_rg100_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg101_e - ntc_rg101 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg101_e - ntc_rg101 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg101_e - ntc_rg101 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg101:
var_nearp_nearp:			dw 0, 0
ntc_rg101_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg102_e - ntc_rg102 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg102_e - ntc_rg102 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg102_e - ntc_rg102 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg102:
var_memory_copy_copy:			dw 0
ntc_rg102_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg103_e - ntc_rg103 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg103_e - ntc_rg103 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg103_e - ntc_rg103 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg103:
var_hyp_scr_scr:			dw 0
ntc_rg103_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg104_e - ntc_rg104 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg104_e - ntc_rg104 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg104_e - ntc_rg104 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg104:
var_ramdisc_ramdisc:			dw 0
ntc_rg104_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg105_e - ntc_rg105 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg105_e - ntc_rg105 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg105_e - ntc_rg105 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg105:
var_storesize_storesize:			dw 0
ntc_rg105_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg106_e - ntc_rg106 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg106_e - ntc_rg106 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg106_e - ntc_rg106 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg106:
var_memory_pagescut_pagescut:			dw 0
ntc_rg106_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg107_e - ntc_rg107 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg107_e - ntc_rg107 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg107_e - ntc_rg107 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg107:
			db 60			; capacity
var_en:			ds 61
ntc_rg107_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg108_e - ntc_rg108 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg108_e - ntc_rg108 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg108_e - ntc_rg108 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg108:
			db 72			; capacity
var_memory_map_map:			ds 73
ntc_rg108_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg109_e - ntc_rg109 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg109_e - ntc_rg109 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg109_e - ntc_rg109 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg109:
var_keys_down_down:			dw 0
ntc_rg109_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg110_e - ntc_rg110 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg110_e - ntc_rg110 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg110_e - ntc_rg110 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg110:
var_hyp_fileowns_fileowns:			dw 0
ntc_rg110_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg111_e - ntc_rg111 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg111_e - ntc_rg111 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg111_e - ntc_rg111 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg111:
p_kdin_rs:			dw 0
ntc_rg111_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg112_e - ntc_rg112 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg112_e - ntc_rg112 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg112_e - ntc_rg112 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg112:
var_kdin_p:			dw 0, 0		; parameters, one block
ntc_rg112_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg113_e - ntc_rg113 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg113_e - ntc_rg113 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg113_e - ntc_rg113 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg113:
p_kdout_rs:			dw 0
ntc_rg113_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg114_e - ntc_rg114 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg114_e - ntc_rg114 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg114_e - ntc_rg114 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg114:
var_kdout_p:			dw 0, 0		; parameters, one block
ntc_rg114_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg115_e - ntc_rg115 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg115_e - ntc_rg115 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg115_e - ntc_rg115 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg115:
p_kshow_rs:			dw 0
ntc_rg115_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg116_e - ntc_rg116 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg116_e - ntc_rg116 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg116_e - ntc_rg116 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg116:
var_kshow_t:			dw 0
ntc_rg116_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg117_e - ntc_rg117 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg117_e - ntc_rg117 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg117_e - ntc_rg117 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg117:
p_quit_rs:			dw 0
ntc_rg117_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg118_e - ntc_rg118 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg118_e - ntc_rg118 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg118_e - ntc_rg118 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg118:
p_owncall_rs:			dw 0
ntc_rg118_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg119_e - ntc_rg119 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg119_e - ntc_rg119 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg119_e - ntc_rg119 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg119:
var_owncall_t:			dw 0
ntc_rg119_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg120_e - ntc_rg120 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg120_e - ntc_rg120 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg120_e - ntc_rg120 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg120:
var_owncall_f:			dw 0
ntc_rg120_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg121_e - ntc_rg121 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg121_e - ntc_rg121 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg121_e - ntc_rg121 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg121:
var_owncall_e:			dw 0
ntc_rg121_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg122_e - ntc_rg122 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg122_e - ntc_rg122 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg122_e - ntc_rg122 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg122:
var_owncall_j:			dw 0
ntc_rg122_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg123_e - ntc_rg123 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg123_e - ntc_rg123 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg123_e - ntc_rg123 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg123:
var_owncall_o:			dw 0
ntc_rg123_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg124_e - ntc_rg124 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg124_e - ntc_rg124 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg124_e - ntc_rg124 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg124:
var_hyp_arg_arg:			dw 0
ntc_rg124_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg125_e - ntc_rg125 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg125_e - ntc_rg125 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg125_e - ntc_rg125 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg125:
var_owncall___sel40:			dw 0
ntc_rg125_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg126_e - ntc_rg126 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg126_e - ntc_rg126 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg126_e - ntc_rg126 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg126:
for43_l:			dw 0
ntc_rg126_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg127_e - ntc_rg127 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg127_e - ntc_rg127 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg127_e - ntc_rg127 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg127:
var_hyp_info_info:			dw 0
ntc_rg127_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg128_e - ntc_rg128 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg128_e - ntc_rg128 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg128_e - ntc_rg128 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg128:
var_memory_readword_readword:			dw 0
ntc_rg128_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg129_e - ntc_rg129 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg129_e - ntc_rg129 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg129_e - ntc_rg129 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg129:
p_ramdisc_rs:			dw 0
ntc_rg129_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg130_e - ntc_rg130 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg130_e - ntc_rg130 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg130_e - ntc_rg130 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg130:
var_ramdisc_t:			dw 0, 0		; parameters, one block
ntc_rg130_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg131_e - ntc_rg131 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg131_e - ntc_rg131 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg131_e - ntc_rg131 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg131:
var_ramdisc_g:			dw 0
ntc_rg131_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg132_e - ntc_rg132 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg132_e - ntc_rg132 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg132_e - ntc_rg132 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg132:
var_ramdisc_o:			dw 0
ntc_rg132_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg133_e - ntc_rg133 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg133_e - ntc_rg133 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg133_e - ntc_rg133 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg133:
var_ramdisc_f:			dw 0, 0
ntc_rg133_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg134_e - ntc_rg134 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg134_e - ntc_rg134 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg134_e - ntc_rg134 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg134:
p_storesize_rs:			dw 0
ntc_rg134_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg135_e - ntc_rg135 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg135_e - ntc_rg135 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg135_e - ntc_rg135 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg135:
var_storesize_kb:			dw 0
ntc_rg135_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg136_e - ntc_rg136 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg136_e - ntc_rg136 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg136_e - ntc_rg136 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg136:
var_storesize_n:			dw 0
ntc_rg136_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg137_e - ntc_rg137 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg137_e - ntc_rg137 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg137_e - ntc_rg137 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg137:
var_storesize_j:			dw 0
ntc_rg137_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg138_e - ntc_rg138 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg138_e - ntc_rg138 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg138_e - ntc_rg138 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg138:
var_storesize_g:			dw 0
ntc_rg138_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg139_e - ntc_rg139 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg139_e - ntc_rg139 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg139_e - ntc_rg139 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg139:
var_memory_freepage_freepage:			dw 0
ntc_rg139_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg140_e - ntc_rg140 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg140_e - ntc_rg140 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg140_e - ntc_rg140 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg140:
p_probediscs_rs:			dw 0
ntc_rg140_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg141_e - ntc_rg141 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg141_e - ntc_rg141 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg141_e - ntc_rg141 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg141:
var_probediscs_p:			dw 0
ntc_rg141_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg142_e - ntc_rg142 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg142_e - ntc_rg142 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg142_e - ntc_rg142 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg142:
var_probediscs_su:			dw 0
ntc_rg142_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg143_e - ntc_rg143 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg143_e - ntc_rg143 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg143_e - ntc_rg143 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg143:
var_probediscs_j:			dw 0
ntc_rg143_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg144_e - ntc_rg144 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg144_e - ntc_rg144 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg144_e - ntc_rg144 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg144:
var_probediscs_a:			dw 0
ntc_rg144_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg145_e - ntc_rg145 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg145_e - ntc_rg145 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg145_e - ntc_rg145 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg145:
var_probediscs_pg:			dw 0
ntc_rg145_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg146_e - ntc_rg146 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg146_e - ntc_rg146 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg146_e - ntc_rg146 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg146:
var_probediscs_r:			dw 0
ntc_rg146_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg147_e - ntc_rg147 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg147_e - ntc_rg147 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg147_e - ntc_rg147 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg147:
for58_l:			dw 0
ntc_rg147_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg148_e - ntc_rg148 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg148_e - ntc_rg148 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg148_e - ntc_rg148 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg148:
var_memory_pagetype_pagetype:			dw 0
ntc_rg148_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg149_e - ntc_rg149 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg149_e - ntc_rg149 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg149_e - ntc_rg149 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg149:
var_hyp_claimpage_claimpage:			dw 0
ntc_rg149_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg150_e - ntc_rg150 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg150_e - ntc_rg150 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg150_e - ntc_rg150 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg150:
p_nearp_rs:			dw 0
ntc_rg150_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg151_e - ntc_rg151 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg151_e - ntc_rg151 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg151_e - ntc_rg151 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg151:
var_nearp_p:			dw 0
ntc_rg151_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg152_e - ntc_rg152 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg152_e - ntc_rg152 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg152_e - ntc_rg152 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg152:
p_far_rs:			dw 0
ntc_rg152_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg153_e - ntc_rg153 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg153_e - ntc_rg153 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg153_e - ntc_rg153 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg153:
var_far_t:			dw 0, 0		; parameters, one block
ntc_rg153_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg154_e - ntc_rg154 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg154_e - ntc_rg154 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg154_e - ntc_rg154 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg154:
p_install_rs:			dw 0
ntc_rg154_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg155_e - ntc_rg155 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg155_e - ntc_rg155 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg155_e - ntc_rg155 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg155:
var_install_t:			dw 0
ntc_rg155_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg156_e - ntc_rg156 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg156_e - ntc_rg156 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg156_e - ntc_rg156 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg156:
var_install_p:			dw 0
ntc_rg156_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg157_e - ntc_rg157 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg157_e - ntc_rg157 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg157_e - ntc_rg157 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg157:
var_install_n:			dw 0
ntc_rg157_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg158_e - ntc_rg158 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg158_e - ntc_rg158 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg158_e - ntc_rg158 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg158:
p_slotkeep_rs:			dw 0
ntc_rg158_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg159_e - ntc_rg159 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg159_e - ntc_rg159 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg159_e - ntc_rg159 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg159:
var_slotkeep_n:			dw 0
ntc_rg159_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg160_e - ntc_rg160 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg160_e - ntc_rg160 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg160_e - ntc_rg160 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg160:
var_memory_readbyte_readbyte:			dw 0
ntc_rg160_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg161_e - ntc_rg161 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg161_e - ntc_rg161 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg161_e - ntc_rg161 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg161:
p_slotback_rs:			dw 0
ntc_rg161_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg162_e - ntc_rg162 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg162_e - ntc_rg162 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg162_e - ntc_rg162 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg162:
var_slotback_t:			dw 0
ntc_rg162_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg163_e - ntc_rg163 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg163_e - ntc_rg163 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg163_e - ntc_rg163 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg163:
var_slotback_n:			dw 0
ntc_rg163_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg164_e - ntc_rg164 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg164_e - ntc_rg164 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg164_e - ntc_rg164 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg164:
var_slotback_p:			dw 0
ntc_rg164_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg165_e - ntc_rg165 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg165_e - ntc_rg165 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg165_e - ntc_rg165 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg165:
p_bankstamp_rs:			dw 0
ntc_rg165_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg166_e - ntc_rg166 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg166_e - ntc_rg166 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg166_e - ntc_rg166 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg166:
var_bankstamp_p:			dw 0
ntc_rg166_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg167_e - ntc_rg167 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg167_e - ntc_rg167 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg167_e - ntc_rg167 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg167:
var_bankstamp_n:			dw 0
ntc_rg167_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg168_e - ntc_rg168 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg168_e - ntc_rg168 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg168_e - ntc_rg168 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg168:
var_bankstamp_i:			dw 0
ntc_rg168_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg169_e - ntc_rg169 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg169_e - ntc_rg169 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg169_e - ntc_rg169 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg169:
var_bankstamp_s:			dw 0
ntc_rg169_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg170_e - ntc_rg170 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg170_e - ntc_rg170 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg170_e - ntc_rg170 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg170:
for72_l:			dw 0
ntc_rg170_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg171_e - ntc_rg171 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg171_e - ntc_rg171 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg171_e - ntc_rg171 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg171:
for73_l:			dw 0
ntc_rg171_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg172_e - ntc_rg172 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg172_e - ntc_rg172 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg172_e - ntc_rg172 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg172:
p_launch_rs:			dw 0
ntc_rg172_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg173_e - ntc_rg173 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg173_e - ntc_rg173 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg173_e - ntc_rg173 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg173:
var_launch_s:			dw 0
ntc_rg173_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg174_e - ntc_rg174 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg174_e - ntc_rg174 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg174_e - ntc_rg174 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg174:
var_hyp_hps:			dw 0
ntc_rg174_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg175_e - ntc_rg175 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg175_e - ntc_rg175 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg175_e - ntc_rg175 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg175:
p_hyp_usedriver_rs:			dw 0
ntc_rg175_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg176_e - ntc_rg176 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg176_e - ntc_rg176 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg176_e - ntc_rg176 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg176:
var_hyp_usedriver_b:			dw 0
ntc_rg176_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg177_e - ntc_rg177 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg177_e - ntc_rg177 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg177_e - ntc_rg177 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg177:
var_hyp_dxb:			dw 0
ntc_rg177_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg178_e - ntc_rg178 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg178_e - ntc_rg178 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg178_e - ntc_rg178 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg178:
var_hyp_drs:			dw 0
ntc_rg178_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg179_e - ntc_rg179 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg179_e - ntc_rg179 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg179_e - ntc_rg179 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg179:
p_hyp_claimpage_rs:			dw 0
ntc_rg179_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg180_e - ntc_rg180 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg180_e - ntc_rg180 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg180_e - ntc_rg180 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg180:
var_hyp_claimpage_page:			dw 0
ntc_rg180_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg181_e - ntc_rg181 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg181_e - ntc_rg181 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg181_e - ntc_rg181 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg181:
p_hyp_conclear_rs:			dw 0
ntc_rg181_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg182_e - ntc_rg182 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg182_e - ntc_rg182 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg182_e - ntc_rg182 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg182:
var_hyp_conclear_pg:			dw 0
ntc_rg182_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg183_e - ntc_rg183 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg183_e - ntc_rg183 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg183_e - ntc_rg183 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg183:
var_hyp_hsp:			dw 0
ntc_rg183_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg184_e - ntc_rg184 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg184_e - ntc_rg184 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg184_e - ntc_rg184 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg184:
p_hyp_con_rs:			dw 0
ntc_rg184_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg185_e - ntc_rg185 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg185_e - ntc_rg185 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg185_e - ntc_rg185 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg185:
var_hyp_con_pg:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg185_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg186_e - ntc_rg186 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg186_e - ntc_rg186 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg186_e - ntc_rg186 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg186:
var_hyp_ccu:			dw 0
ntc_rg186_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg187_e - ntc_rg187 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg187_e - ntc_rg187 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg187_e - ntc_rg187 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg187:
var_hyp_nta:			dw 0
ntc_rg187_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg188_e - ntc_rg188 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg188_e - ntc_rg188 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg188_e - ntc_rg188 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg188:
var_hyp_ntb:			dw 0
ntc_rg188_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg189_e - ntc_rg189 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg189_e - ntc_rg189 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg189_e - ntc_rg189 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg189:
var_hyp_sco:			dw 0
ntc_rg189_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg190_e - ntc_rg190 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg190_e - ntc_rg190 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg190_e - ntc_rg190 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg190:
var_hyp_scc:			dw 0
ntc_rg190_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg191_e - ntc_rg191 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg191_e - ntc_rg191 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg191_e - ntc_rg191 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg191:
var_hyp_pon:			dw 0
ntc_rg191_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg192_e - ntc_rg192 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg192_e - ntc_rg192 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg192_e - ntc_rg192 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg192:
var_hyp_ntu:			dw 0
ntc_rg192_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg193_e - ntc_rg193 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg193_e - ntc_rg193 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg193_e - ntc_rg193 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg193:
p_hyp_say_rs:			dw 0
ntc_rg193_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg194_e - ntc_rg194 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg194_e - ntc_rg194 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg194_e - ntc_rg194 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg194:
var_hyp_say_p:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg194_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg195_e - ntc_rg195 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg195_e - ntc_rg195 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg195_e - ntc_rg195 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg195:
p_hyp_scr_rs:			dw 0
ntc_rg195_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg196_e - ntc_rg196 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg196_e - ntc_rg196 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg196_e - ntc_rg196 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg196:
var_hyp_scr_m:			dw 0, 0		; parameters, one block
ntc_rg196_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg197_e - ntc_rg197 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg197_e - ntc_rg197 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg197_e - ntc_rg197 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg197:
var_hyp_scw:			dw 0
ntc_rg197_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg198_e - ntc_rg198 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg198_e - ntc_rg198 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg198_e - ntc_rg198 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg198:
p_hyp_inks_rs:			dw 0
ntc_rg198_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg199_e - ntc_rg199 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg199_e - ntc_rg199 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg199_e - ntc_rg199 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg199:
var_hyp_inks_p:			dw 0, 0, 0		; parameters, one block
ntc_rg199_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg200_e - ntc_rg200 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg200_e - ntc_rg200 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg200_e - ntc_rg200 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg200:
p_hyp_keyrep_rs:			dw 0
ntc_rg200_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg201_e - ntc_rg201 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg201_e - ntc_rg201 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg201_e - ntc_rg201 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg201:
var_hyp_keyrep_f:			dw 0
ntc_rg201_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg202_e - ntc_rg202 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg202_e - ntc_rg202 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg202_e - ntc_rg202 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg202:
p_hyp_reply_rs:			dw 0
ntc_rg202_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg203_e - ntc_rg203 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg203_e - ntc_rg203 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg203_e - ntc_rg203 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg203:
var_hyp_reply_a:			dw 0, 0		; parameters, one block
ntc_rg203_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg204_e - ntc_rg204 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg204_e - ntc_rg204 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg204_e - ntc_rg204 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg204:
var_hyp_ra:			dw 0
ntc_rg204_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg205_e - ntc_rg205 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg205_e - ntc_rg205 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg205_e - ntc_rg205 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg205:
var_hyp_rhl:			dw 0
ntc_rg205_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg206_e - ntc_rg206 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg206_e - ntc_rg206 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg206_e - ntc_rg206 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg206:
p_hyp_fn_rs:			dw 0
ntc_rg206_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg207_e - ntc_rg207 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg207_e - ntc_rg207 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg207_e - ntc_rg207 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg207:
var_hyp_rfn:			dw 0
ntc_rg207_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg208_e - ntc_rg208 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg208_e - ntc_rg208 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg208_e - ntc_rg208 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg208:
p_hyp_arg_rs:			dw 0
ntc_rg208_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg209_e - ntc_rg209 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg209_e - ntc_rg209 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg209_e - ntc_rg209 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg209:
var_hyp_rde:			dw 0
ntc_rg209_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg210_e - ntc_rg210 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg210_e - ntc_rg210 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg210_e - ntc_rg210 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg210:
p_hyp_count_rs:			dw 0
ntc_rg210_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg211_e - ntc_rg211 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg211_e - ntc_rg211 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg211_e - ntc_rg211 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg211:
var_hyp_rcnt:			dw 0
ntc_rg211_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg212_e - ntc_rg212 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg212_e - ntc_rg212 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg212_e - ntc_rg212 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg212:
p_hyp_go_rs:			dw 0
ntc_rg212_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg213_e - ntc_rg213 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg213_e - ntc_rg213 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg213_e - ntc_rg213 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg213:
var_hyp_go_setting:			dw 0
ntc_rg213_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg214_e - ntc_rg214 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg214_e - ntc_rg214 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg214_e - ntc_rg214 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg214:
var_hyp_sps:			dw 0
ntc_rg214_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg215_e - ntc_rg215 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg215_e - ntc_rg215 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg215_e - ntc_rg215 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg215:
var_hyp_gset:			dw 0
ntc_rg215_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg216_e - ntc_rg216 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg216_e - ntc_rg216 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg216_e - ntc_rg216 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg216:
var_hyp_rclr:			dw 0
ntc_rg216_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg217_e - ntc_rg217 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg217_e - ntc_rg217 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg217_e - ntc_rg217 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg217:
var_hyp_rsrc:			dw 0
ntc_rg217_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg218_e - ntc_rg218 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg218_e - ntc_rg218 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg218_e - ntc_rg218 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg218:
var_hyp_gsg:			dw 0
ntc_rg218_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg219_e - ntc_rg219 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg219_e - ntc_rg219 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg219_e - ntc_rg219 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg219:
p_hyp_goinit_rs:			dw 0
ntc_rg219_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg220_e - ntc_rg220 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg220_e - ntc_rg220 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg220_e - ntc_rg220 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg220:
var_hyp_goinit_v:			dw 0
ntc_rg220_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg221_e - ntc_rg221 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg221_e - ntc_rg221 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg221_e - ntc_rg221 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg221:
p_hyp_src_rs:			dw 0
ntc_rg221_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg222_e - ntc_rg222 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg222_e - ntc_rg222 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg222_e - ntc_rg222 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg222:
p_hyp_replye_rs:			dw 0
ntc_rg222_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg223_e - ntc_rg223 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg223_e - ntc_rg223 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg223_e - ntc_rg223 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg223:
var_hyp_replye_e:			dw 0
ntc_rg223_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg224_e - ntc_rg224 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg224_e - ntc_rg224 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg224_e - ntc_rg224 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg224:
p_hyp_vdu_rs:			dw 0
ntc_rg224_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg225_e - ntc_rg225 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg225_e - ntc_rg225 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg225_e - ntc_rg225 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg225:
var_hyp_vdu_on:			dw 0
ntc_rg225_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg226_e - ntc_rg226 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg226_e - ntc_rg226 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg226_e - ntc_rg226 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg226:
p_hyp_filecall_rs:			dw 0
ntc_rg226_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg227_e - ntc_rg227 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg227_e - ntc_rg227 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg227_e - ntc_rg227 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg227:
var_hyp_filecall_f:			dw 0, 0, 0, 0, 0, 0, 0		; parameters, one block
ntc_rg227_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg228_e - ntc_rg228 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg228_e - ntc_rg228 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg228_e - ntc_rg228 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg228:
var_hyp_hdr:			dw 0
ntc_rg228_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg229_e - ntc_rg229 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg229_e - ntc_rg229 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg229_e - ntc_rg229 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg229:
var_hyp_fin:			dw 0
ntc_rg229_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg230_e - ntc_rg230 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg230_e - ntc_rg230 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg230_e - ntc_rg230 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg230:
var_hyp_fout:			dw 0
ntc_rg230_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg231_e - ntc_rg231 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg231_e - ntc_rg231 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg231_e - ntc_rg231 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg231:
var_hyp_svbd:			dw 0
ntc_rg231_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg232_e - ntc_rg232 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg232_e - ntc_rg232 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg232_e - ntc_rg232 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg232:
p_hyp_fileowns_rs:			dw 0
ntc_rg232_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg233_e - ntc_rg233 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg233_e - ntc_rg233 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg233_e - ntc_rg233 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg233:
var_hyp_fileowns_slot:			dw 0
ntc_rg233_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg234_e - ntc_rg234 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg234_e - ntc_rg234 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg234_e - ntc_rg234 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg234:
p_hyp_fileshut_rs:			dw 0
ntc_rg234_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg235_e - ntc_rg235 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg235_e - ntc_rg235 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg235_e - ntc_rg235 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg235:
var_hyp_fileshut_slot:			dw 0
ntc_rg235_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg236_e - ntc_rg236 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg236_e - ntc_rg236 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg236_e - ntc_rg236 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg236:
var_hyp_svp:			dw 0
ntc_rg236_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg237_e - ntc_rg237 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg237_e - ntc_rg237 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg237_e - ntc_rg237 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg237:
p_hyp_svcvars_rs:			dw 0
ntc_rg237_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg238_e - ntc_rg238 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg238_e - ntc_rg238 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg238_e - ntc_rg238 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg238:
var_hyp_svcvars_vst:			dw 0, 0, 0, 0, 0		; parameters, one block
ntc_rg238_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg239_e - ntc_rg239 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg239_e - ntc_rg239 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg239_e - ntc_rg239 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg239:
var_hyp_svst:			dw 0
ntc_rg239_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg240_e - ntc_rg240 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg240_e - ntc_rg240 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg240_e - ntc_rg240 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg240:
var_hyp_svsg:			dw 0
ntc_rg240_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg241_e - ntc_rg241 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg241_e - ntc_rg241 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg241_e - ntc_rg241 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg241:
var_hyp_svns:			dw 0
ntc_rg241_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg242_e - ntc_rg242 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg242_e - ntc_rg242 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg242_e - ntc_rg242 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg242:
var_hyp_svfr:			dw 0
ntc_rg242_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg243_e - ntc_rg243 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg243_e - ntc_rg243 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg243_e - ntc_rg243 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg243:
var_hyp_svdp:			dw 0
ntc_rg243_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg244_e - ntc_rg244 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg244_e - ntc_rg244 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg244_e - ntc_rg244 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg244:
p_hyp_bootdrive_rs:			dw 0
ntc_rg244_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg245_e - ntc_rg245 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg245_e - ntc_rg245 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg245_e - ntc_rg245 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg245:
var_hyp_bootdrive_d:			dw 0, 0		; parameters, one block
ntc_rg245_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg246_e - ntc_rg246 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg246_e - ntc_rg246 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg246_e - ntc_rg246 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg246:
var_hyp_svdv:			dw 0
ntc_rg246_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg247_e - ntc_rg247 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg247_e - ntc_rg247 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg247_e - ntc_rg247 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg247:
p_hyp_svc_rs:			dw 0
ntc_rg247_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg248_e - ntc_rg248 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg248_e - ntc_rg248 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg248_e - ntc_rg248 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg248:
var_hyp_svc_t:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg248_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg249_e - ntc_rg249 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg249_e - ntc_rg249 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg249_e - ntc_rg249 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg249:
var_hyp_pox:			dw 0
ntc_rg249_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg250_e - ntc_rg250 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg250_e - ntc_rg250 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg250_e - ntc_rg250 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg250:
var_hyp_poy:			dw 0
ntc_rg250_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg251_e - ntc_rg251 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg251_e - ntc_rg251 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg251_e - ntc_rg251 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg251:
p_hyp_drive_rs:			dw 0
ntc_rg251_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg252_e - ntc_rg252 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg252_e - ntc_rg252 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg252_e - ntc_rg252 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg252:
var_hyp_drive_letter:			dw 0
ntc_rg252_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg253_e - ntc_rg253 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg253_e - ntc_rg253 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg253_e - ntc_rg253 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg253:
p_hot_speed_rs:			dw 0
ntc_rg253_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg254_e - ntc_rg254 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg254_e - ntc_rg254 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg254_e - ntc_rg254 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg254:
var_hot_speed_f:			dw 0
ntc_rg254_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg255_e - ntc_rg255 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg255_e - ntc_rg255 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg255_e - ntc_rg255 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg255:
var_hot_dbl:			dw 0
ntc_rg255_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg256_e - ntc_rg256 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg256_e - ntc_rg256 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg256_e - ntc_rg256 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg256:
p_hot_slots_rs:			dw 0
ntc_rg256_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg257_e - ntc_rg257 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg257_e - ntc_rg257 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg257_e - ntc_rg257 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg257:
var_hot_ns:			dw 0
ntc_rg257_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg258_e - ntc_rg258 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg258_e - ntc_rg258 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg258_e - ntc_rg258 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg258:
p_hot_tick_rs:			dw 0
ntc_rg258_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg259_e - ntc_rg259 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg259_e - ntc_rg259 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg259_e - ntc_rg259 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg259:
var_hot_tick_k:			dw 0
ntc_rg259_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg260_e - ntc_rg260 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg260_e - ntc_rg260 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg260_e - ntc_rg260 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg260:
var_hot_ctl:			dw 0
ntc_rg260_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg261_e - ntc_rg261 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg261_e - ntc_rg261 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg261_e - ntc_rg261 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg261:
var_hot_last:			dw 0
ntc_rg261_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg262_e - ntc_rg262 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg262_e - ntc_rg262 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg262_e - ntc_rg262 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg262:
var_hot_one:			dw 0
ntc_rg262_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg263_e - ntc_rg263 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg263_e - ntc_rg263 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg263_e - ntc_rg263 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg263:
var_hot_pend:			dw 0
ntc_rg263_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg264_e - ntc_rg264 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg264_e - ntc_rg264 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg264_e - ntc_rg264 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg264:
var_hot_age:			dw 0
ntc_rg264_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg265_e - ntc_rg265 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg265_e - ntc_rg265 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg265_e - ntc_rg265 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg265:
p_hot_take_rs:			dw 0
ntc_rg265_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg266_e - ntc_rg266 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg266_e - ntc_rg266 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg266_e - ntc_rg266 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg266:
p_hot_control_rs:			dw 0
ntc_rg266_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg267_e - ntc_rg267 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg267_e - ntc_rg267 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg267_e - ntc_rg267 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg267:
p_hot_held_rs:			dw 0
ntc_rg267_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg268_e - ntc_rg268 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg268_e - ntc_rg268 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg268_e - ntc_rg268 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg268:
p_v9_probe_rs:			dw 0
ntc_rg268_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg269_e - ntc_rg269 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg269_e - ntc_rg269 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg269_e - ntc_rg269 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg269:
var_v9_vsp:			dw 0
ntc_rg269_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg270_e - ntc_rg270 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg270_e - ntc_rg270 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg270_e - ntc_rg270 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg270:
p_v9_init_rs:			dw 0
ntc_rg270_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg271_e - ntc_rg271 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg271_e - ntc_rg271 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg271_e - ntc_rg271 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg271:
var_v9_init_pal:			dw 0
ntc_rg271_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg272_e - ntc_rg272 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg272_e - ntc_rg272 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg272_e - ntc_rg272 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg272:
p_memory_pagescut_rs:			dw 0
ntc_rg272_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg273_e - ntc_rg273 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg273_e - ntc_rg273 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg273_e - ntc_rg273 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg273:
var_memory_pagescut_k:			dw 0
ntc_rg273_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg274_e - ntc_rg274 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg274_e - ntc_rg274 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg274_e - ntc_rg274 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg274:
var_memory_pages_pages:			dw 0
ntc_rg274_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg275_e - ntc_rg275 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg275_e - ntc_rg275 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg275_e - ntc_rg275 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg275:
p_memory_bankpage_rs:			dw 0
ntc_rg275_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg276_e - ntc_rg276 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg276_e - ntc_rg276 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg276_e - ntc_rg276 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg276:
var_memory_bankpage_bank:			dw 0, 0		; parameters, one block
ntc_rg276_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg277_e - ntc_rg277 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg277_e - ntc_rg277 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg277_e - ntc_rg277 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg277:
tmp0:			dw 0
ntc_rg277_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg278_e - ntc_rg278 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg278_e - ntc_rg278 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg278_e - ntc_rg278 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg278:
tmp1:			dw 0
ntc_rg278_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg279_e - ntc_rg279 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg279_e - ntc_rg279 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg279_e - ntc_rg279 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg279:
tmp2:			dw 0
ntc_rg279_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg280_e - ntc_rg280 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg280_e - ntc_rg280 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg280_e - ntc_rg280 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg280:
tmp3:			dw 0
ntc_rg280_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg281_e - ntc_rg281 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg281_e - ntc_rg281 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg281_e - ntc_rg281 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg281:
tmp4:			dw 0
ntc_rg281_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg282_e - ntc_rg282 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg282_e - ntc_rg282 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg282_e - ntc_rg282 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg282:
tmp5:			dw 0
ntc_rg282_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg283_e - ntc_rg283 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg283_e - ntc_rg283 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg283_e - ntc_rg283 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg283:
tmp6:			dw 0
ntc_rg283_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg284_e - ntc_rg284 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg284_e - ntc_rg284 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg284_e - ntc_rg284 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg284:
tmp7:			dw 0
ntc_rg284_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg285_e - ntc_rg285 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg285_e - ntc_rg285 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg285_e - ntc_rg285 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg285:
			db 72			; capacity
stmp0:			ds 73
ntc_rg285_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg286_e - ntc_rg286 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg286_e - ntc_rg286 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg286_e - ntc_rg286 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg286:
			db 72			; capacity
stmp1:			ds 73
ntc_rg286_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg287_e - ntc_rg287 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg287_e - ntc_rg287 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg287_e - ntc_rg287 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg287:
ltmp0:			dw 0, 0
ntc_rg287_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg288_e - ntc_rg288 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg288_e - ntc_rg288 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg288_e - ntc_rg288 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg288:
ltmp1:			dw 0, 0
ntc_rg288_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg289_e - ntc_rg289 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg289_e - ntc_rg289 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg289_e - ntc_rg289 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg289:
ltmp2:			dw 0, 0

; numbers passed by address (read only)
ntc_rg289_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg290_e - ntc_rg290 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg290_e - ntc_rg290 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg290_e - ntc_rg290 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg290:
lit_0:			dw 0
ntc_rg290_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg291_e - ntc_rg291 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg291_e - ntc_rg291 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg291_e - ntc_rg291 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg291:
lit_1:			dw 1
ntc_rg291_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg292_e - ntc_rg292 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg292_e - ntc_rg292 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg292_e - ntc_rg292 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg292:
lit_85:			dw 85
ntc_rg292_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg293_e - ntc_rg293 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg293_e - ntc_rg293 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg293_e - ntc_rg293 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg293:
vp_arr_st:			dw arr_st
ntc_rg293_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg294_e - ntc_rg294 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg294_e - ntc_rg294 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg294_e - ntc_rg294 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg294:
vp_arr_sg:			dw arr_sg
ntc_rg294_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg295_e - ntc_rg295 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg295_e - ntc_rg295 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg295_e - ntc_rg295 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg295:
vp_var_ns:			dw var_ns
ntc_rg295_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg296_e - ntc_rg296 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg296_e - ntc_rg296 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg296_e - ntc_rg296 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg296:
vp_var_front:			dw var_front
ntc_rg296_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg297_e - ntc_rg297 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg297_e - ntc_rg297 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg297_e - ntc_rg297 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg297:
vp_var_dp:			dw var_dp
ntc_rg297_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg298_e - ntc_rg298 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg298_e - ntc_rg298 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg298_e - ntc_rg298 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg298:
vp_arr_rb:			dw arr_rb
ntc_rg298_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg299_e - ntc_rg299 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg299_e - ntc_rg299 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg299_e - ntc_rg299 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg299:
lit_99:			dw 99
ntc_rg299_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg300_e - ntc_rg300 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg300_e - ntc_rg300 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg300_e - ntc_rg300 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg300:
lit_255:			dw 255
ntc_rg300_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg301_e - ntc_rg301 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg301_e - ntc_rg301 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg301_e - ntc_rg301 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg301:
vp_arr_dv:			dw arr_dv
ntc_rg301_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg302_e - ntc_rg302 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg302_e - ntc_rg302 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg302_e - ntc_rg302 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg302:
vp_var_dn:			dw var_dn
ntc_rg302_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg303_e - ntc_rg303 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg303_e - ntc_rg303 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg303_e - ntc_rg303 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg303:
lit_100:			dw 100
ntc_rg303_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg304_e - ntc_rg304 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg304_e - ntc_rg304 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg304_e - ntc_rg304 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg304:
lit_103:			dw 103
ntc_rg304_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg305_e - ntc_rg305 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg305_e - ntc_rg305 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg305_e - ntc_rg305 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg305:
lit_m4864:			dw -4864
ntc_rg305_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg306_e - ntc_rg306 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg306_e - ntc_rg306 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg306_e - ntc_rg306 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg306:
lit_256:			dw 256
ntc_rg306_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg307_e - ntc_rg307 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg307_e - ntc_rg307 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg307_e - ntc_rg307 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg307:
lit_102:			dw 102
ntc_rg307_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg308_e - ntc_rg308 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg308_e - ntc_rg308 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg308_e - ntc_rg308 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg308:
lit_128:			dw 128
ntc_rg308_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg309_e - ntc_rg309 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg309_e - ntc_rg309 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg309_e - ntc_rg309 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg309:
lit_m1:			dw -1
ntc_rg309_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg310_e - ntc_rg310 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg310_e - ntc_rg310 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg310_e - ntc_rg310 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg310:
vp_arr_kd:			dw arr_kd
ntc_rg310_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg311_e - ntc_rg311 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg311_e - ntc_rg311 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg311_e - ntc_rg311 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg311:
lit_32:			dw 32
ntc_rg311_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg312_e - ntc_rg312 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg312_e - ntc_rg312 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg312_e - ntc_rg312 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg312:
vp_var_en:			dw var_en
ntc_rg312_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg313_e - ntc_rg313 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg313_e - ntc_rg313 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg313_e - ntc_rg313 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg313:
lit_21:			dw 21
ntc_rg313_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg314_e - ntc_rg314 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg314_e - ntc_rg314 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg314_e - ntc_rg314 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg314:
lit_m2560:			dw -2560
ntc_rg314_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg315_e - ntc_rg315 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg315_e - ntc_rg315 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg315_e - ntc_rg315 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg315:
lit_2:			dw 2
ntc_rg315_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg316_e - ntc_rg316 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg316_e - ntc_rg316 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg316_e - ntc_rg316 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg316:
lit_5:			dw 5
ntc_rg316_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg317_e - ntc_rg317 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg317_e - ntc_rg317 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg317_e - ntc_rg317 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg317:
lit_6:			dw 6
ntc_rg317_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg318_e - ntc_rg318 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg318_e - ntc_rg318 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg318_e - ntc_rg318 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg318:
lit_768:			dw 768
ntc_rg318_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg319_e - ntc_rg319 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg319_e - ntc_rg319 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg319_e - ntc_rg319 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg319:
lit_34:			dw 34
ntc_rg319_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg320_e - ntc_rg320 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg320_e - ntc_rg320 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg320_e - ntc_rg320 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg320:
lit_110:			dw 110
ntc_rg320_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg321_e - ntc_rg321 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg321_e - ntc_rg321 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg321_e - ntc_rg321 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg321:
lit_116:			dw 116
ntc_rg321_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg322_e - ntc_rg322 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg322_e - ntc_rg322 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg322_e - ntc_rg322 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg322:
llit_65536:			dw 0, 1
ntc_rg322_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg323_e - ntc_rg323 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg323_e - ntc_rg323 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg323_e - ntc_rg323 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg323:
lit_3:			dw 3
ntc_rg323_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg324_e - ntc_rg324 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg324_e - ntc_rg324 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg324_e - ntc_rg324 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg324:
lit_m4352:			dw -4352
ntc_rg324_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg325_e - ntc_rg325 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg325_e - ntc_rg325 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg325_e - ntc_rg325 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg325:
lit_4096:			dw 4096
ntc_rg325_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg326_e - ntc_rg326 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg326_e - ntc_rg326 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg326_e - ntc_rg326 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg326:
lit_m3328:			dw -3328
ntc_rg326_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg327_e - ntc_rg327 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg327_e - ntc_rg327 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg327_e - ntc_rg327 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg327:
lit_m2432:			dw -2432
ntc_rg327_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg328_e - ntc_rg328 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg328_e - ntc_rg328 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg328_e - ntc_rg328 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg328:
lit_m2431:			dw -2431
ntc_rg328_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg329_e - ntc_rg329 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg329_e - ntc_rg329 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg329_e - ntc_rg329 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg329:
lit_59:			dw 59
ntc_rg329_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg330_e - ntc_rg330 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg330_e - ntc_rg330 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg330_e - ntc_rg330 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg330:
lit_32704:			dw 32704
ntc_rg330_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg331_e - ntc_rg331 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg331_e - ntc_rg331 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg331_e - ntc_rg331 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg331:
lit_61:			dw 61
ntc_rg331_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg332_e - ntc_rg332 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg332_e - ntc_rg332 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg332_e - ntc_rg332 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg332:
lit_m2427:			dw -2427
ntc_rg332_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg333_e - ntc_rg333 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg333_e - ntc_rg333 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg333_e - ntc_rg333 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg333:
lit_m3332:			dw -3332
ntc_rg333_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg334_e - ntc_rg334 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg334_e - ntc_rg334 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg334_e - ntc_rg334 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg334:
lit_4:			dw 4
ntc_rg334_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg335_e - ntc_rg335 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg335_e - ntc_rg335 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg335_e - ntc_rg335 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg335:
lit_m3330:			dw -3330
ntc_rg335_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg336_e - ntc_rg336 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg336_e - ntc_rg336 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg336_e - ntc_rg336 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg336:
lit_m2:			dw -2
ntc_rg336_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg337_e - ntc_rg337 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg337_e - ntc_rg337 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg337_e - ntc_rg337 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg337:
lit_23:			dw 23
ntc_rg337_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg338_e - ntc_rg338 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg338_e - ntc_rg338 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg338_e - ntc_rg338 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg338:
lit_64:			dw 64
ntc_rg338_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg339_e - ntc_rg339 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg339_e - ntc_rg339 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg339_e - ntc_rg339 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg339:
lit_65:			dw 65
ntc_rg339_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg340_e - ntc_rg340 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg340_e - ntc_rg340 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg340_e - ntc_rg340 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg340:
lit_57:			dw 57
ntc_rg340_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg341_e - ntc_rg341 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg341_e - ntc_rg341 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg341_e - ntc_rg341 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg341:
lit_56:			dw 56
ntc_rg341_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg342_e - ntc_rg342 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg342_e - ntc_rg342 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg342_e - ntc_rg342 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg342:
lit_49:			dw 49
ntc_rg342_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg343_e - ntc_rg343 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg343_e - ntc_rg343 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg343_e - ntc_rg343 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg343:
lit_48:			dw 48
ntc_rg343_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg344_e - ntc_rg344 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg344_e - ntc_rg344 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg344_e - ntc_rg344 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg344:
lit_41:			dw 41
ntc_rg344_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg345_e - ntc_rg345 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg345_e - ntc_rg345 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg345_e - ntc_rg345 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg345:
lit_40:			dw 40
ntc_rg345_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg346_e - ntc_rg346 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg346_e - ntc_rg346 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg346_e - ntc_rg346 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg346:
lit_33:			dw 33
ntc_rg346_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg347_e - ntc_rg347 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg347_e - ntc_rg347 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg347_e - ntc_rg347 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg347:
lit_66:			dw 66
ntc_rg347_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg348_e - ntc_rg348 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg348_e - ntc_rg348 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg348_e - ntc_rg348 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg348:
vp_arr_cybsys_b:			dw arr_cybsys_b
ntc_rg348_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg349_e - ntc_rg349 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg349_e - ntc_rg349 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg349_e - ntc_rg349 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg349:
lit_131:			dw 131
ntc_rg349_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg350_e - ntc_rg350 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg350_e - ntc_rg350 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg350_e - ntc_rg350 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg350:
vp_arr_cybsys_rn:			dw arr_cybsys_rn
ntc_rg350_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg351_e - ntc_rg351 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg351_e - ntc_rg351 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg351_e - ntc_rg351 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg351:
lit_35:			dw 35
ntc_rg351_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg352_e - ntc_rg352 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg352_e - ntc_rg352 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg352_e - ntc_rg352 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg352:
lit_36:			dw 36
ntc_rg352_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg353_e - ntc_rg353 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg353_e - ntc_rg353 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg353_e - ntc_rg353 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg353:
lit_20:			dw 20
ntc_rg353_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg354_e - ntc_rg354 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg354_e - ntc_rg354 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg354_e - ntc_rg354 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg354:
lit_7:			dw 7
ntc_rg354_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg355_e - ntc_rg355 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg355_e - ntc_rg355 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg355_e - ntc_rg355 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg355:
llit_256:			dw 256, 0
ntc_rg355_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg356_e - ntc_rg356 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg356_e - ntc_rg356 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg356_e - ntc_rg356 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg356:
lit_16:			dw 16
ntc_rg356_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg357_e - ntc_rg357 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg357_e - ntc_rg357 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg357_e - ntc_rg357 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg357:
lit_17:			dw 17
ntc_rg357_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg358_e - ntc_rg358 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg358_e - ntc_rg358 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg358_e - ntc_rg358 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg358:
lit_18:			dw 18
ntc_rg358_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg359_e - ntc_rg359 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg359_e - ntc_rg359 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg359_e - ntc_rg359 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg359:
lit_19:			dw 19
ntc_rg359_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg360_e - ntc_rg360 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg360_e - ntc_rg360 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg360_e - ntc_rg360 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg360:
lit_28:			dw 28
ntc_rg360_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg361_e - ntc_rg361 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg361_e - ntc_rg361 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg361_e - ntc_rg361 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg361:
lit_29:			dw 29
ntc_rg361_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg362_e - ntc_rg362 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg362_e - ntc_rg362 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg362_e - ntc_rg362 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg362:
lit_30:			dw 30
ntc_rg362_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg363_e - ntc_rg363 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg363_e - ntc_rg363 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg363_e - ntc_rg363 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg363:
lit_31:			dw 31
ntc_rg363_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg364_e - ntc_rg364 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg364_e - ntc_rg364 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg364_e - ntc_rg364 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg364:
vp_arr_cybsys_pm:			dw arr_cybsys_pm

ntc_rg364_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg365_e - ntc_rg365 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg365_e - ntc_rg365 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg365_e - ntc_rg365 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg365:
; ============================================================
; Strings
; ============================================================

ntc_rg365_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg366_e - ntc_rg366 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg366_e - ntc_rg366 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg366_e - ntc_rg366 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg366:
str0:			db "CyborgOS needs 320K (a 256K expansion) or more", 0
ntc_rg366_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg367_e - ntc_rg367 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg367_e - ntc_rg367 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg367_e - ntc_rg367 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg367:
str1:			db "Press a key", 0
ntc_rg367_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg368_e - ntc_rg368 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg368_e - ntc_rg368 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg368_e - ntc_rg368 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg368:
str2:			db 0
ntc_rg368_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg369_e - ntc_rg369 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg369_e - ntc_rg369 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg369_e - ntc_rg369 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg369:
str3:			db " KEYREP ", 0
ntc_rg369_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg370_e - ntc_rg370 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg370_e - ntc_rg370 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg370_e - ntc_rg370 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg370:
str4:			db " NOV9990", 0
ntc_rg370_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg371_e - ntc_rg371 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg371_e - ntc_rg371 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg371_e - ntc_rg371 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg371:
str5:			db "KERNEL.CYB", 0
ntc_rg371_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg372_e - ntc_rg372 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg372_e - ntc_rg372 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg372_e - ntc_rg372 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg372:
str6:			db "CyborgOS: no KERNEL.CYB on ", 0
ntc_rg372_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg373_e - ntc_rg373 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg373_e - ntc_rg373 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg373_e - ntc_rg373 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg373:
str7:			db ":", 0
ntc_rg373_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg374_e - ntc_rg374 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg374_e - ntc_rg374 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg374_e - ntc_rg374 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg374:
str8:			db "CyborgOS: the kernel ended", 0
ntc_rg374_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg375_e - ntc_rg375 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg375_e - ntc_rg375 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg375_e - ntc_rg375 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg375:
str9:			db "CyborgOS ended, ", 0
ntc_rg375_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg376_e - ntc_rg376 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg376_e - ntc_rg376 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg376_e - ntc_rg376 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg376:
str10:			db " programs ran", 0
ntc_rg376_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg377_e - ntc_rg377 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg377_e - ntc_rg377 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg377_e - ntc_rg377 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg377:
str11:			db "esxDOS", 0
ntc_rg377_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg378_e - ntc_rg378 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg378_e - ntc_rg378 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg378_e - ntc_rg378 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg378:
str12:			db "UniDOS", 0

ntc_rg378_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg379_e - ntc_rg379 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg379_e - ntc_rg379 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg379_e - ntc_rg379 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg379:
; ============================================================
; Keyword library (used)
; ============================================================

ntc_rg379_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg380_e - ntc_rg380 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg380_e - ntc_rg380 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg380_e - ntc_rg380 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg380:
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

ntc_rg380_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg381_e - ntc_rg381 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg381_e - ntc_rg381 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg381_e - ntc_rg381 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg381:
;## ntc_d_gnlo @data
ntc_gnlo:		db 0			; ntc_getn: low byte

ntc_rg381_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg382_e - ntc_rg382 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg382_e - ntc_rg382 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg382_e - ntc_rg382 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg382:
;## ntc_d_nmode @data
ntc_nmode:		db 0			; 1 = running in normal mode (waits let interrupts in)

ntc_rg382_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg383_e - ntc_rg383 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg383_e - ntc_rg383 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg383_e - ntc_rg383 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg383:
;## ntc_d_div @data
ntc_mode:		db 0			; div mode 0=quotient 1=remainder
ntc_sgnq:		db 0			; quotient sign (bit 7)
ntc_sgnr:		db 0			; remainder sign (bit 7)

ntc_rg383_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg384_e - ntc_rg384 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg384_e - ntc_rg384 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg384_e - ntc_rg384 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg384:
;## ntc_d_lead @data
ntc_lead:		db 0			; printint: digit seen

ntc_rg384_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg385_e - ntc_rg385 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg385_e - ntc_rg385 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg385_e - ntc_rg385 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg385:
;## ntc_d_sptr @data
ntc_sptr:		dw 0			; printbuf: text pointer

ntc_rg385_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg386_e - ntc_rg386 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg386_e - ntc_rg386 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg386_e - ntc_rg386 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg386:
;## ntc_d_iptr @data
ntc_iptr:		dw 0			; gets: buffer pointer
ntc_ilink:		dw 0			; gets: where to go when done

ntc_rg386_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg387_e - ntc_rg387 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg387_e - ntc_rg387 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg387_e - ntc_rg387 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg387:
;## ntc_d_ivar @data
ntc_ivar:		dw 0			; inputint / inkey: dest var

ntc_rg387_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg388_e - ntc_rg388 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg388_e - ntc_rg388 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg388_e - ntc_rg388 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg388:
;## ntc_d_aptr @data
ntc_aptr:		dw 0			; atoi: text pointer

ntc_rg388_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg389_e - ntc_rg389 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg389_e - ntc_rg389 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg389_e - ntc_rg389 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg389:
;## ntc_d_hook @data
ntc_hookon:		db 0			; 1 = the Interrupt hook may run (set, and not running now)
ntc_hookset:	db 0			; 1 = an Interrupt hook is set
ntc_hookpend:	db 0			; 1 = an interrupt came, the hook runs at the next safe point
ntc_hook:		dw 0			; the hook Sub's call stub

ntc_rg389_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg390_e - ntc_rg390 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg390_e - ntc_rg390 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg390_e - ntc_rg390 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg390:
;## ntc_d_hostix @data
ntc_hostix:		dw 0			; host platforms: IX kept over a firmware / BDOS call

ntc_rg390_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg391_e - ntc_rg391 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg391_e - ntc_rg391 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg391_e - ntc_rg391 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg391:
;## ntc_d_rampt @data
ntc_rampt:		dw #7FC0		; the gate array's RAM setting now (B = port, C = value): the
								; Memory class keeps it, Graphics puts it back after drawing

ntc_rg391_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg392_e - ntc_rg392 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg392_e - ntc_rg392 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg392_e - ntc_rg392 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg392:
;## ntc_d_numbuf @data
ntc_numbuf:		ds 14			; printint / long print: digits (+ spaces for Option VBPrint)

ntc_rg392_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg393_e - ntc_rg393 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg393_e - ntc_rg393 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg393_e - ntc_rg393 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg393:
;## ntc_d_inbuf @data
				db 40			; ntc_inbuf's capacity (as every string variable has)
ntc_inbuf:		ds 41			; inputint: typed text

ntc_rg393_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg394_e - ntc_rg394 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg394_e - ntc_rg394 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg394_e - ntc_rg394 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg394:
;## kw_stop ntc_data ntc_plat_exit @shared
kw_stop:
			ld ix, ntc_stop_back
			jp ntc_plat_exit
ntc_stop_back:
			ld sp, (ntc_csp)
			ei
			ret

ntc_rg394_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg395_e - ntc_rg395 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg395_e - ntc_rg395 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg395_e - ntc_rg395 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg395:
;## kw_waitkey ntc_data ntc_plat_key
; kw_waitkey - wait for a key (Option PressAnyKeyOnEnd, before kw_stop)
kw_waitkey:
			ld ix, ntc_next
			jp ntc_plat_getkey

ntc_rg395_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg396_e - ntc_rg396 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg396_e - ntc_rg396 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg396_e - ntc_rg396 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg396:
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

ntc_rg396_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg397_e - ntc_rg397 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg397_e - ntc_rg397 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg397_e - ntc_rg397 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg397:
;## kw_goto_iffalse (normal mode copy)
;kw_goto_iffalse, <label>  - branch if NZ (false)
kw_goto_iffalse_n:
			pop hl
			jp z, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg397_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg398_e - ntc_rg398 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg398_e - ntc_rg398 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg398_e - ntc_rg398 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg398:
;## kw_goto_iftrue (normal mode copy)
;kw_goto_iftrue, <label>  - branch if Z (true)
kw_goto_iftrue_n:
			pop hl
			jp nz, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg398_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg399_e - ntc_rg399 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg399_e - ntc_rg399 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg399_e - ntc_rg399 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg399:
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

ntc_rg399_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg400_e - ntc_rg400 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg400_e - ntc_rg400 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg400_e - ntc_rg400 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg400:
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

ntc_rg400_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg401_e - ntc_rg401 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg401_e - ntc_rg401 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg401_e - ntc_rg401 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg401:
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

ntc_rg401_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg402_e - ntc_rg402 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg402_e - ntc_rg402 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg402_e - ntc_rg402 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg402:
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

ntc_rg402_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg403_e - ntc_rg403 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg403_e - ntc_rg403 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg403_e - ntc_rg403 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg403:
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

ntc_rg403_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg404_e - ntc_rg404 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg404_e - ntc_rg404 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg404_e - ntc_rg404 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg404:
;## kw_ltov
;kw_ltov, <literal>, <destvar>
kw_ltov:
			pop de
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

ntc_rg404_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg405_e - ntc_rg405 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg405_e - ntc_rg405 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg405_e - ntc_rg405 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg405:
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

ntc_rg405_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg406_e - ntc_rg406 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg406_e - ntc_rg406 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg406_e - ntc_rg406 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg406:
;## kw_ztov
;kw_ztov, <destvar>
kw_ztov:
			xor a
			pop hl
			ld (hl), a
			inc hl
			ld (hl), a
			ret

ntc_rg406_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg407_e - ntc_rg407 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg407_e - ntc_rg407 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg407_e - ntc_rg407 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg407:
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

ntc_rg407_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg408_e - ntc_rg408 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg408_e - ntc_rg408 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg408_e - ntc_rg408 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg408:
;## kw_inc
;kw_inc, <var>
kw_inc:
			pop hl
			inc (hl)
			ret nz
			inc hl
			inc (hl)
			ret

ntc_rg408_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg409_e - ntc_rg409 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg409_e - ntc_rg409 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg409_e - ntc_rg409 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg409:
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

ntc_rg409_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg410_e - ntc_rg410 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg410_e - ntc_rg410 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg410_e - ntc_rg410 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg410:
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

ntc_rg410_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg411_e - ntc_rg411 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg411_e - ntc_rg411 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg411_e - ntc_rg411 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg411:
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

ntc_rg411_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg412_e - ntc_rg412 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg412_e - ntc_rg412 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg412_e - ntc_rg412 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg412:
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

ntc_rg412_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg413_e - ntc_rg413 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg413_e - ntc_rg413 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg413_e - ntc_rg413 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg413:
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

ntc_rg413_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg414_e - ntc_rg414 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg414_e - ntc_rg414 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg414_e - ntc_rg414 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg414:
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

ntc_rg414_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg415_e - ntc_rg415 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg415_e - ntc_rg415 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg415_e - ntc_rg415 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg415:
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

ntc_rg415_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg416_e - ntc_rg416 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg416_e - ntc_rg416 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg416_e - ntc_rg416 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg416:
;## kw_mulvl ntc_mul
;kw_mulvl, <var>, <literal>, <destvar>
kw_mulvl:
			pop hl
			ld c, (hl)
			inc hl
			ld b, (hl)
			pop de
			jp ntc_mul

ntc_rg416_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg417_e - ntc_rg417 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg417_e - ntc_rg417 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg417_e - ntc_rg417 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg417:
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

ntc_rg417_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg418_e - ntc_rg418 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg418_e - ntc_rg418 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg418_e - ntc_rg418 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg418:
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

ntc_rg418_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg419_e - ntc_rg419 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg419_e - ntc_rg419 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg419_e - ntc_rg419 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg419:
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

ntc_rg419_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg420_e - ntc_rg420 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg420_e - ntc_rg420 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg420_e - ntc_rg420 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg420:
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

ntc_rg420_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg421_e - ntc_rg421 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg421_e - ntc_rg421 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg421_e - ntc_rg421 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg421:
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

ntc_rg421_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg422_e - ntc_rg422 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg422_e - ntc_rg422 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg422_e - ntc_rg422 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg422:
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

ntc_rg422_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg423_e - ntc_rg423 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg423_e - ntc_rg423 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg423_e - ntc_rg423 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg423:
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

ntc_rg423_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg424_e - ntc_rg424 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg424_e - ntc_rg424 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg424_e - ntc_rg424 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg424:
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

ntc_rg424_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg425_e - ntc_rg425 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg425_e - ntc_rg425 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg425_e - ntc_rg425 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg425:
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

ntc_rg425_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg426_e - ntc_rg426 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg426_e - ntc_rg426 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg426_e - ntc_rg426 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg426:
;## kw_scpltvl ntc_cmp
;kw_scpltvl, <var>, <literal>
kw_scpltvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_slt

ntc_rg426_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg427_e - ntc_rg427 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg427_e - ntc_rg427 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg427_e - ntc_rg427 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg427:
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

ntc_rg427_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg428_e - ntc_rg428 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg428_e - ntc_rg428 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg428_e - ntc_rg428 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg428:
;## kw_scplevl ntc_cmp
kw_scplevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sle

ntc_rg428_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg429_e - ntc_rg429 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg429_e - ntc_rg429 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg429_e - ntc_rg429 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg429:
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

ntc_rg429_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg430_e - ntc_rg430 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg430_e - ntc_rg430 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg430_e - ntc_rg430 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg430:
;## kw_scpgtvl ntc_cmp
kw_scpgtvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sgt

ntc_rg430_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg431_e - ntc_rg431 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg431_e - ntc_rg431 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg431_e - ntc_rg431 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg431:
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

ntc_rg431_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg432_e - ntc_rg432 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg432_e - ntc_rg432 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg432_e - ntc_rg432 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg432:
;## kw_scpgevl ntc_cmp
kw_scpgevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sge

ntc_rg432_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg433_e - ntc_rg433 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg433_e - ntc_rg433 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg433_e - ntc_rg433 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg433:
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

ntc_rg433_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg434_e - ntc_rg434 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg434_e - ntc_rg434 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg434_e - ntc_rg434 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg434:
;## kw_cpeqvl ntc_cmp
kw_cpeqvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_eq

ntc_rg434_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg435_e - ntc_rg435 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg435_e - ntc_rg435 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg435_e - ntc_rg435 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg435:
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

ntc_rg435_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg436_e - ntc_rg436 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg436_e - ntc_rg436 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg436_e - ntc_rg436 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg436:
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

ntc_rg436_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg437_e - ntc_rg437 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg437_e - ntc_rg437 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg437_e - ntc_rg437 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg437:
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

ntc_rg437_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg438_e - ntc_rg438 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg438_e - ntc_rg438 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg438_e - ntc_rg438 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg438:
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

ntc_rg438_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg439_e - ntc_rg439 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg439_e - ntc_rg439 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg439_e - ntc_rg439 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg439:
;## kw_ltolptr8
;kw_ltolptr8, <literal>, <literaladdr>  - POKE literal, literal
kw_ltolptr8:
			pop bc
			pop hl
			ld (hl), c
			ret

ntc_rg439_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg440_e - ntc_rg440 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg440_e - ntc_rg440 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg440_e - ntc_rg440 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg440:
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

ntc_rg440_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg441_e - ntc_rg441 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg441_e - ntc_rg441 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg441_e - ntc_rg441 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg441:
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

ntc_rg441_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg442_e - ntc_rg442 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg442_e - ntc_rg442 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg442_e - ntc_rg442 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg442:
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

ntc_rg442_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg443_e - ntc_rg443 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg443_e - ntc_rg443 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg443_e - ntc_rg443 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg443:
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

ntc_rg443_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg444_e - ntc_rg444 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg444_e - ntc_rg444 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg444_e - ntc_rg444 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg444:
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

ntc_rg444_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg445_e - ntc_rg445 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg445_e - ntc_rg445 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg445_e - ntc_rg445 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg445:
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

ntc_rg445_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg446_e - ntc_rg446 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg446_e - ntc_rg446 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg446_e - ntc_rg446 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg446:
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

ntc_rg446_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg447_e - ntc_rg447 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg447_e - ntc_rg447 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg447_e - ntc_rg447 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg447:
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

ntc_rg447_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg448_e - ntc_rg448 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg448_e - ntc_rg448 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg448_e - ntc_rg448 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg448:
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

ntc_rg448_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg449_e - ntc_rg449 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg449_e - ntc_rg449 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg449_e - ntc_rg449 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg449:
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

ntc_rg449_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg450_e - ntc_rg450 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg450_e - ntc_rg450 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg450_e - ntc_rg450 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg450:
;## kw_printstrvar ntc_printbuf
;kw_printstrvar, <straddr>
kw_printstrvar:
			pop hl
			ld (ntc_sptr), hl
			jp ntc_printbuf

ntc_rg450_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg451_e - ntc_rg451 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg451_e - ntc_rg451 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg451_e - ntc_rg451 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg451:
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

ntc_rg451_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg452_e - ntc_rg452 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg452_e - ntc_rg452 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg452_e - ntc_rg452 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg452:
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

ntc_rg452_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg453_e - ntc_rg453 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg453_e - ntc_rg453 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg453_e - ntc_rg453 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg453:
;## kw_printnl0 ntc_data ntc_plat_screen
;kw_printnl0  - new line unless the cursor is at the start of a line
kw_printnl0:
			ld a, (ntc_curx)
			or a
			ret z
			ld ix, ntc_next
			jp ntc_plat_newline

ntc_rg453_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg454_e - ntc_rg454 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg454_e - ntc_rg454 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg454_e - ntc_rg454 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg454:
;## kw_printnl ntc_data ntc_plat_screen
;kw_printnl
kw_printnl:
			ld ix, ntc_next
			jp ntc_plat_newline

ntc_rg454_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg455_e - ntc_rg455 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg455_e - ntc_rg455 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg455_e - ntc_rg455 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg455:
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

ntc_rg455_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg456_e - ntc_rg456 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg456_e - ntc_rg456 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg456_e - ntc_rg456 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg456:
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

ntc_rg456_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg457_e - ntc_rg457 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg457_e - ntc_rg457 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg457_e - ntc_rg457 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg457:
;## kw_model ntc_data ntc_plat_screen
;kw_model, <literal>  - 0, 1 or 2, clears the screen
kw_model:
			pop hl
			ld a, l
			ld ix, ntc_next
			jp ntc_plat_mode

ntc_rg457_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg458_e - ntc_rg458 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg458_e - ntc_rg458 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg458_e - ntc_rg458 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg458:
;## kw_frame ntc_data ntc_plat_frame
;kw_frame  - wait for the start of the next frame flyback
kw_frame:
			ld ix, ntc_next
			jp ntc_plat_frame

ntc_rg458_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg459_e - ntc_rg459 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg459_e - ntc_rg459 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg459_e - ntc_rg459 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg459:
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

ntc_rg459_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg460_e - ntc_rg460 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg460_e - ntc_rg460 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg460_e - ntc_rg460 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg460:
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

ntc_rg460_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg461_e - ntc_rg461 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg461_e - ntc_rg461 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg461_e - ntc_rg461 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg461:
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

ntc_rg461_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg462_e - ntc_rg462 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg462_e - ntc_rg462 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg462_e - ntc_rg462 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg462:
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

ntc_rg462_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg463_e - ntc_rg463 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg463_e - ntc_rg463 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg463_e - ntc_rg463 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg463:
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

ntc_rg463_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg464_e - ntc_rg464 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg464_e - ntc_rg464 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg464_e - ntc_rg464 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg464:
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

ntc_rg464_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg465_e - ntc_rg465 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg465_e - ntc_rg465 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg465_e - ntc_rg465 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg465:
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

ntc_rg465_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg466_e - ntc_rg466 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg466_e - ntc_rg466 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg466_e - ntc_rg466 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg466:
;## kw_strval ntc_atoi
;kw_strval, <src>, <destvar>  - Val(src): decimal or &H hex
kw_strval:
			pop hl
			pop de
			ld (ntc_ivar), de
			jp ntc_atoi_hl

ntc_rg466_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg467_e - ntc_rg467 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg467_e - ntc_rg467 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg467_e - ntc_rg467 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg467:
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

ntc_rg467_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg468_e - ntc_rg468 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg468_e - ntc_rg468 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg468_e - ntc_rg468 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg468:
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

ntc_rg468_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg469_e - ntc_rg469 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg469_e - ntc_rg469 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg469_e - ntc_rg469 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg469:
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

ntc_rg469_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg470_e - ntc_rg470 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg470_e - ntc_rg470 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg470_e - ntc_rg470 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg470:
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

ntc_rg470_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg471_e - ntc_rg471 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg471_e - ntc_rg471 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg471_e - ntc_rg471 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg471:
;## ntc_buf2k
ntc_buf	equ 16256		; Option Buffer: the buffer outside the program

ntc_rg471_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg472_e - ntc_rg472 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg472_e - ntc_rg472 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg472_e - ntc_rg472 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg472:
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

ntc_rg472_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg473_e - ntc_rg473 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg473_e - ntc_rg473 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg473_e - ntc_rg473 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg473:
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
			jp nz, mem_chk_bad		; (jr: another part, maybe across Option Memory Reserved)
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

ntc_rg473_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg474_e - ntc_rg474 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg474_e - ntc_rg474 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg474_e - ntc_rg474 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg474:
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

ntc_rg474_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg475_e - ntc_rg475 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg475_e - ntc_rg475 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg475_e - ntc_rg475 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg475:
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

ntc_rg475_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg476_e - ntc_rg476 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg476_e - ntc_rg476 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg476_e - ntc_rg476 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg476:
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

ntc_rg476_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg477_e - ntc_rg477 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg477_e - ntc_rg477 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg477_e - ntc_rg477 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg477:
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

ntc_rg477_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg478_e - ntc_rg478 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg478_e - ntc_rg478 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg478_e - ntc_rg478 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg478:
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

ntc_rg478_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg479_e - ntc_rg479 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg479_e - ntc_rg479 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg479_e - ntc_rg479 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg479:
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

ntc_rg479_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg480_e - ntc_rg480 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg480_e - ntc_rg480 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg480_e - ntc_rg480 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg480:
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

ntc_rg480_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg481_e - ntc_rg481 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg481_e - ntc_rg481 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg481_e - ntc_rg481 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg481:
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

ntc_rg481_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg482_e - ntc_rg482 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg482_e - ntc_rg482 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg482_e - ntc_rg482 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg482:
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

ntc_rg482_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg483_e - ntc_rg483 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg483_e - ntc_rg483 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg483_e - ntc_rg483 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg483:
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

ntc_rg483_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg484_e - ntc_rg484 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg484_e - ntc_rg484 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg484_e - ntc_rg484 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg484:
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

ntc_rg484_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg485_e - ntc_rg485 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg485_e - ntc_rg485 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg485_e - ntc_rg485 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg485:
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

ntc_rg485_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg486_e - ntc_rg486 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg486_e - ntc_rg486 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg486_e - ntc_rg486 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg486:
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

ntc_rg486_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg487_e - ntc_rg487 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg487_e - ntc_rg487 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg487_e - ntc_rg487 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg487:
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

ntc_rg487_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg488_e - ntc_rg488 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg488_e - ntc_rg488 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg488_e - ntc_rg488 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg488:
;## ntc_plat_frame ntc_plat_fw
; ntc_plat_frame - MC WAIT FLYBACK
ntc_plat_frame:
			ld iy, #BD19
			jp ntc_fwcall

ntc_rg488_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg489_e - ntc_rg489 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg489_e - ntc_rg489 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg489_e - ntc_rg489 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg489:
;## ntc_plat_ticks ntc_plat_fw
; ntc_plat_ticks - HL = the firmware's 1/300 s clock (KL TIME PLEASE, low word)
ntc_plat_ticks:
			ld iy, #BD0D
			jp ntc_fwcall

ntc_rg489_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg490_e - ntc_rg490 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg490_e - ntc_rg490 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg490_e - ntc_rg490 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg490:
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

ntc_rg490_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg491_e - ntc_rg491 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg491_e - ntc_rg491 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg491_e - ntc_rg491 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg491:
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

ntc_rg491_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg492_e - ntc_rg492 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg492_e - ntc_rg492 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg492_e - ntc_rg492 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg492:
;## ntc_plat_memtop ntc_plat_data
; ntc_plat_memtop - HL = the first byte the Memory class's Small heap must not
; use: #A600 (the firmware's and AMSDOS's RAM is above), #A5F0 when the fast
; ticker's event block is there (Interrupt, interrupt classes). Called on the
; real stack (call / ret).
ntc_plat_memtop:
			ld hl, (ntc_fwtop)
			ret

ntc_rg492_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed) && (ntc_rg493_e - ntc_rg493 + $ > 64)	; fwdref-ok
			org ntc_sa1_ed		; over what is in Option Memory Safe #0040-#3F7F
			ENDIF
			IF ($ < 32768) && (ntc_rg493_e - ntc_rg493 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed) && (ntc_rg493_e - ntc_rg493 + $ > 32768)	; fwdref-ok
			org ntc_sa2_ed		; over what is in Option Memory Safe #8000-#A2FF
			ENDIF
ntc_rg493:
;## ntc_plat_rmr ntc_plat_data
; ntc_plat_rmr - A = the gate array's ROM / mode byte now: the firmware keeps
; it in C' (B' = #7F), so Memory's CallBank can turn both ROMs off and put
; them back. Keeps BC, DE, HL.
ntc_plat_rmr:
			exx
			ld a, c
			exx
			ret


ntc_rg493_e:
			IF (ntc_sa1_ed > 64) && ($ < ntc_sa1_ed)
			org ntc_sa1_ed		; Option Memory Safe #0040-#3F7F: the program ends after what is in it
			ENDIF
			IF (ntc_sa2_ed > 32768) && ($ < ntc_sa2_ed)
			org ntc_sa2_ed		; Option Memory Safe #8000-#A2FF: the program ends after what is in it
			ENDIF
ntc_end:				; the end of the program (and of its file)
var_kdin_n		equ var_kdin_p + 2
var_kdout_n		equ var_kdout_p + 2
var_ramdisc_p		equ var_ramdisc_t + 2
var_far_a		equ var_far_t + 2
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
var_hyp_bootdrive_vdv		equ var_hyp_bootdrive_d + 2
var_hyp_svc_p		equ var_hyp_svc_t + 2
var_hyp_svc_setting		equ var_hyp_svc_t + 4
var_hyp_svc_buf		equ var_hyp_svc_t + 6
var_memory_bankpage_n		equ var_memory_bankpage_bank + 2
			IF $ < #4000	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= #8000, "the window data (; @window) must fit in the window"
			ENDIF
ntc_fileend:			; the file ends here (the window data in it)
			DISPLAY "NTC memory: program ", /H, ntc_start, "-", /H, ntc_end - 1, " (the file: to ", /H, ntc_fileend - 1, ")", " arrays ", /H, ntc_bss, "-", /H, ntc_free - 1, " stack the caller's"
			DISPLAY "NTC memory: Reserved #4000-#7FFF"
			DISPLAY "NTC memory: Reserved #3F80-#3FFF (Option Buffer)"
			DISPLAY "NTC memory: Paged #4000-#7FFF from bank 1 - Reserved too: nothing under it"
			IF ntc_sa1_ed > 64
			DISPLAY "NTC memory: Safe #0040-#3F7F: used to ", /H, ntc_sa1_ed - 1, ", the rest of it ordinary memory"
			ELSE
			DISPLAY "NTC memory: Safe #0040-#3F7F: nothing needed it - ordinary memory"
			ENDIF
			IF ntc_sa2_ed > 32768
			DISPLAY "NTC memory: Safe #8000-#A2FF: used to ", /H, ntc_sa2_ed - 1, ", the rest of it ordinary memory"
			ELSE
			DISPLAY "NTC memory: Safe #8000-#A2FF: nothing needed it - ordinary memory"
			ENDIF
; arrays: after the program, not in its file - kw_bssinit checks they fit and clears them
ntc_bssfrom	equ ntc_end
			IF (ntc_bssfrom < 32768) && (ntc_bssfrom + ntc_bss_size > 16256)	; fwdref-ok
ntc_bss		equ 32768		; after Option Memory Reserved #3F80-#7FFF
			ELSE
ntc_bss		equ ntc_bssfrom
			ENDIF
			ASSERT ntc_bss + ntc_bss_size <= #10000, "out of memory: the arrays (after the last Option Memory Reserved / Paged range) do not fit below #10000"	; fwdref-ok
arr_bk		equ ntc_bss + 0		; 42 bytes
arr_sg		equ ntc_bss + 42		; 42 bytes
arr_st		equ ntc_bss + 84		; 42 bytes
arr_wp		equ ntc_bss + 126		; 42 bytes
arr_bpg		equ ntc_bss + 168		; 168 bytes
arr_dv		equ ntc_bss + 336		; 42 bytes
arr_dm		equ ntc_bss + 378		; 42 bytes
arr_pk		equ ntc_bss + 420		; 169 bytes
arr_cnb		equ ntc_bss + 589		; 42 bytes
arr_cnc		equ ntc_bss + 631		; 42 bytes
arr_kw		equ ntc_bss + 673		; 32 bytes
arr_kd		equ ntc_bss + 705		; 224 bytes
arr_rb		equ ntc_bss + 929		; 128 bytes
arr_hyp_fib		equ ntc_bss + 1057		; 2048 bytes
arr_hyp_fob		equ ntc_bss + 3105		; 2048 bytes
arr_ent_en		equ ntc_bss + 5153		; 12 bytes
arr_cybsys_rn		equ ntc_bss + 5165		; 64 bytes
arr_cybsys_b		equ ntc_bss + 5229		; 64 bytes
arr_cybsys_pm		equ ntc_bss + 5293		; 128 bytes
ntc_bss_size	equ 5421
ntc_free	equ ntc_bss + ntc_bss_size	; the first free byte (heap, Memory tables)
			IF ntc_free <= 32768	; fwdref-ok
ntc_memtab	equ 32768		; the Memory class's tables: above the window
			ELSE
ntc_memtab	equ ntc_free
			ENDIF
; Option Reserve: the program and its arrays (ntc_start .. ntc_free) must stay out of these
			ASSERT (ntc_free <= 16384) || (ntc_bss >= 32768), "the program (or its arrays) reaches into Option Memory Reserved #4000-#7FFF (Main.bas line 34)"
			ASSERT (ntc_free <= 16256) || (ntc_bss >= 16384), "the program (or its arrays) reaches into Option Memory Reserved #3F80-#3FFF (Main.bas line 38)"
; Option Memory Paged: the arrays (data) must stay out of these
			ASSERT (ntc_free <= ntc_bss) || (ntc_free <= 16384) || (ntc_bss >= 32768), "the arrays reach into Option Memory Paged #4000-#7FFF (Main.bas line 33)"
			SAVEAMSDOS "CYBORGOS.BIN", ntc_start, ntc_fileend - ntc_start, ntc_start