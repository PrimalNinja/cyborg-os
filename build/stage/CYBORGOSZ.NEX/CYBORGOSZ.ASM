; the window data (; @window ... ; @endwindow in #asm): put in the window hole by its guard
			MACRO ntc_windata
; (the hypervisor's page from #5300 - #4000 the disc buffers, #5000 the font: Install copies
; these into each bank from there, FileCall 99 put them there at the start. zxn: the SD card's
; code from #4000 - no disc buffers, no font there)
    IFDEF NTC_ZXN		; Hyp.cls 2296
; ---- zxn: the SD card, through NextZXOS's esxDOS API (rst 8, a hook byte). Here in the
; hypervisor's page (window data from #4000: the CPC's disc buffers' room; the page code from
; #5300 on is full) - called with the page in the window, by the hooks in FileCall's code (the
; names it needs come as g_* from that block; this is Info's block, so no {name} here). A drive
; letter with a path in FL_MAP ("C:", "C:GAMES/": CD, CV as with UniDOS on the CPC) is a folder
; of the SD card: fl_pfxm notes a path put before a name (fl_sdf) and the hooks take the call -
; the boot archive keeps the letters with none. Reading is as the CPC's CAS IN: one file at a
; time, records in turn (random: fl_rdran reads on, or opens again); make / write / close,
; delete, rename, the search's cache (17 / 18), BDOS 30's folder ops (CD, DIR, MKDIR).
; An esxDOS call (sd_x): the 48K ROM into slots 0-1 (MMU 0, 1 = 255), ROM 3 selected (NextReg
; #8E: it leaves slots 6, 7 alone), a stack of its own here, rst 8; then ROM 3 off (so no rst 8
; can page DivMMC in: NextReg #B8 lets only rst 8 with ROM 3 - the NEX stub), the slots as they
; were, interrupts off again. Should the DOS let an interrupt in, the ROM's handler writes its
; system variables at #5C00-#5C7B: the page code keeps that a scratch area (fl_sysv)
fn_hyp_info_sd_fi:      db 0                    ; the file being read: its handle + 1 (0: none, or the archive's) [2311]
fn_hyp_info_sd_fo:      db 0                    ; the file being written: its handle + 1 [2312]
fn_hyp_info_sd_hk:      db 0                    ; the hook [2313]
fn_hyp_info_sd_a:       db 0                    ; A for it [2314]
fn_hyp_info_sd_hn:      db 0                    ; a handle + 1 for sd_hcall [2315]
fn_hyp_info_sd_sp:      dw 0		; Hyp.cls 2316
fn_hyp_info_sd_tmp:     dw 0		; Hyp.cls 2317
fn_hyp_info_sd_mmu:     ds 2                    ; MMU 0, 1 round a call [2318]
fn_hyp_info_sd_trp:     dw fn_hyp_info_sd_trc               ; DIAG [2319]
fn_hyp_info_sd_trc:     ds 160		; Hyp.cls 2320
fn_hyp_info_sd_par:     dw 0                    ; FileCall's parameters: f, fcb, slot, setting, dma, drive, buf (sd_h_init) [2321]
fn_hyp_info_sd_pfin:    dw 0                    ; fin's address, fout's (the slot reading / writing a file) [2322]
fn_hyp_info_sd_pfout:   dw 0		; Hyp.cls 2323
; sd_bufix - IX = buf (FileCall's); sd_fcbhl - HL = fcb
fn_hyp_info_sd_bufix:		; Hyp.cls 2325
            ld hl, (g_fl_bufa)      ; (not sd_par + 12: an open can come before sd_h_init) [2326]
            ld e, (hl)		; Hyp.cls 2327
            inc hl		; Hyp.cls 2328
            ld d, (hl)		; Hyp.cls 2329
            push de		; Hyp.cls 2330
            pop ix		; Hyp.cls 2331
            ret		; Hyp.cls 2332
fn_hyp_info_sd_fcbhl:		; Hyp.cls 2333
            ld hl, (fn_hyp_info_sd_par)		; Hyp.cls 2334
            inc hl		; Hyp.cls 2335
            inc hl		; Hyp.cls 2336
            ld a, (hl)		; Hyp.cls 2337
            inc hl		; Hyp.cls 2338
            ld h, (hl)		; Hyp.cls 2339
            ld l, a		; Hyp.cls 2340
            ret		; Hyp.cls 2341
fn_hyp_info_sd_dirs:    db 0                    ; sd_cache: 1 folders too [2342]
fn_hyp_info_sd_nm:      ds 64                   ; a name: the path and NAME.EXT, ASCIIZ [2343]
fn_hyp_info_sd_nm2:     ds 64                   ; (rename: the new one) [2344]
fn_hyp_info_sd_de:      ds 32                   ; a directory entry: attributes, the name (ASCIIZ), time, date, size [2345]
fn_hyp_info_sd_st:      ds 11                   ; F_GETFREE's, F_STAT's [2346]
fn_hyp_info_sd_stk:     ds 128		; Hyp.cls 2347
fn_hyp_info_sd_stke:		; Hyp.cls 2348
fn_hyp_info_sd_hl:      dw 0		; Hyp.cls 2349
; sd_x - the call: (sd_hk) the hook, (sd_a) A; IX, B, C, DE, HL as it wants. Back: AF, BC, DE, HL its
fn_hyp_info_sd_x:		; Hyp.cls 2351
            ld (fn_hyp_info_sd_hl), hl		; Hyp.cls 2352
            ld (fn_hyp_info_sd_sp), sp		; Hyp.cls 2353
            ld hl, fn_hyp_info_sd_stke		; Hyp.cls 2354
            ld (fn_hyp_info_sd_tmp), hl		; Hyp.cls 2355
            ld sp, (fn_hyp_info_sd_tmp)		; Hyp.cls 2356
            push bc		; Hyp.cls 2357
            push de		; Hyp.cls 2358
            ld bc, #243B		; Hyp.cls 2359
            ld hl, fn_hyp_info_sd_mmu		; Hyp.cls 2360
            ld a, #50		; Hyp.cls 2361
            call fn_hyp_info_sd_rd		; Hyp.cls 2362
            ld a, #51		; Hyp.cls 2363
            call fn_hyp_info_sd_rd		; Hyp.cls 2364
            ld a, #50		; Hyp.cls 2365
            ld e, #FF		; Hyp.cls 2366
            call fn_hyp_info_sd_wr              ; the ROM in slots 0, 1 [2367]
            ld a, #51		; Hyp.cls 2368
            ld e, #FF		; Hyp.cls 2369
            call fn_hyp_info_sd_wr		; Hyp.cls 2370
            ld a, #8E		; Hyp.cls 2371
            ld e, #03               ; ROM 3 (normal paging; bit 3 off: slots 6, 7 kept) [2372]
            call fn_hyp_info_sd_wr		; Hyp.cls 2373
            pop de		; Hyp.cls 2374
            pop bc		; Hyp.cls 2375
            ld a, (fn_hyp_info_sd_hk)		; Hyp.cls 2376
            ld (fn_hyp_info_sd_rst + 1), a		; Hyp.cls 2377
            ld hl, (fn_hyp_info_sd_trp)         ; DIAG: the call noted (sd_trc: hook, A, IX, BC, then A, F, BC back) [2378]
            ld (hl), a		; Hyp.cls 2379
            inc hl		; Hyp.cls 2380
            ld a, (fn_hyp_info_sd_a)		; Hyp.cls 2381
            ld (hl), a		; Hyp.cls 2382
            inc hl		; Hyp.cls 2383
            push de		; Hyp.cls 2384
            push ix		; Hyp.cls 2385
            pop de		; Hyp.cls 2386
            ld (hl), e		; Hyp.cls 2387
            inc hl		; Hyp.cls 2388
            ld (hl), d		; Hyp.cls 2389
            inc hl		; Hyp.cls 2390
            pop de		; Hyp.cls 2391
            ld (hl), c		; Hyp.cls 2392
            inc hl		; Hyp.cls 2393
            ld (hl), b		; Hyp.cls 2394
            inc hl		; Hyp.cls 2395
            ld (fn_hyp_info_sd_trp), hl		; Hyp.cls 2396
            ld hl, (fn_hyp_info_sd_hl)		; Hyp.cls 2397
            ld a, (fn_hyp_info_sd_a)		; Hyp.cls 2398
fn_hyp_info_sd_rst:     rst 8		; Hyp.cls 2399
            db 0		; Hyp.cls 2400
            di		; Hyp.cls 2401
            push af		; Hyp.cls 2402
            push bc		; Hyp.cls 2403
            push de		; Hyp.cls 2404
            push hl		; Hyp.cls 2405
            ld hl, (fn_hyp_info_sd_trp)		; Hyp.cls 2406
            ld (hl), a		; Hyp.cls 2407
            inc hl		; Hyp.cls 2408
            push af		; Hyp.cls 2409
            pop de		; Hyp.cls 2410
            ld (hl), e		; Hyp.cls 2411
            inc hl		; Hyp.cls 2412
            ld (hl), c		; Hyp.cls 2413
            inc hl		; Hyp.cls 2414
            ld (hl), b		; Hyp.cls 2415
            inc hl		; Hyp.cls 2416
            ld a, l		; Hyp.cls 2417
            cp (fn_hyp_info_sd_trc + 160) & 255		; Hyp.cls 2418
            jr nz, fn_hyp_info_sd_trk		; Hyp.cls 2419
            ld hl, fn_hyp_info_sd_trc		; Hyp.cls 2420
fn_hyp_info_sd_trk:		; Hyp.cls 2421
            ld (fn_hyp_info_sd_trp), hl		; Hyp.cls 2422
            ld bc, #243B		; Hyp.cls 2423
            ld a, #8E		; Hyp.cls 2424
            ld e, #00               ; ROM 0: no rst 8 pages DivMMC in now [2425]
            call fn_hyp_info_sd_wr		; Hyp.cls 2426
            ld hl, fn_hyp_info_sd_mmu		; Hyp.cls 2427
            ld a, #50		; Hyp.cls 2428
            call fn_hyp_info_sd_rs		; Hyp.cls 2429
            ld a, #51		; Hyp.cls 2430
            call fn_hyp_info_sd_rs		; Hyp.cls 2431
            pop hl		; Hyp.cls 2432
            pop de		; Hyp.cls 2433
            pop bc		; Hyp.cls 2434
            pop af		; Hyp.cls 2435
            ld sp, (fn_hyp_info_sd_sp)		; Hyp.cls 2436
            ret		; Hyp.cls 2437
fn_hyp_info_sd_rd:                              ; NextReg A into (HL), on [2438]
            out (c), a		; Hyp.cls 2439
            inc b		; Hyp.cls 2440
            in a, (c)		; Hyp.cls 2441
            dec b		; Hyp.cls 2442
            ld (hl), a		; Hyp.cls 2443
            inc hl		; Hyp.cls 2444
            ret		; Hyp.cls 2445
fn_hyp_info_sd_wr:                              ; NextReg A = E [2446]
            out (c), a		; Hyp.cls 2447
            inc b		; Hyp.cls 2448
            out (c), e		; Hyp.cls 2449
            dec b		; Hyp.cls 2450
            ret		; Hyp.cls 2451
fn_hyp_info_sd_rs:                              ; NextReg A = (HL), on [2452]
            out (c), a		; Hyp.cls 2453
            inc b		; Hyp.cls 2454
            ld e, (hl)		; Hyp.cls 2455
            out (c), e		; Hyp.cls 2456
            dec b		; Hyp.cls 2457
            inc hl		; Hyp.cls 2458
            ret		; Hyp.cls 2459
; sd_name - fl_name_s (the length, the characters) to sd_nm, ASCIIZ (the page in the window).
; sd_namehl: HL = such a name, DE = where; sd_nmz: the end
fn_hyp_info_sd_name:		; Hyp.cls 2462
            ld hl, g_fl_name_s		; Hyp.cls 2463
fn_hyp_info_sd_name1:		; Hyp.cls 2464
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2465
fn_hyp_info_sd_namehl:		; Hyp.cls 2466
            ld b, (hl)		; Hyp.cls 2467
            inc hl		; Hyp.cls 2468
            inc b		; Hyp.cls 2469
            dec b		; Hyp.cls 2470
            jr z, fn_hyp_info_sd_nmz		; Hyp.cls 2471
fn_hyp_info_sd_nmcp:		; Hyp.cls 2472
            ld a, (hl)		; Hyp.cls 2473
            ld (de), a		; Hyp.cls 2474
            inc hl		; Hyp.cls 2475
            inc de		; Hyp.cls 2476
            djnz fn_hyp_info_sd_nmcp		; Hyp.cls 2477
fn_hyp_info_sd_nmz:		; Hyp.cls 2478
            xor a		; Hyp.cls 2479
            ld (de), a		; Hyp.cls 2480
            ret		; Hyp.cls 2481
; sd_folder - a path (length, characters at HL) to sd_nm as esxDOS wants a folder: no "/" at the
; end ("C:GAMES/" -> "C:GAMES"; "C:" as it is: the drive's current folder - its top, sd_h_init)
fn_hyp_info_sd_folder:		; Hyp.cls 2484
            call fn_hyp_info_sd_name1		; Hyp.cls 2485
            dec de		; Hyp.cls 2486
            ld a, (de)		; Hyp.cls 2487
            cp '/'		; Hyp.cls 2488
            ret nz		; Hyp.cls 2489
            dec de		; Hyp.cls 2490
            ld a, (de)		; Hyp.cls 2491
            cp ':'		; Hyp.cls 2492
            ret z		; Hyp.cls 2493
            inc de		; Hyp.cls 2494
            xor a		; Hyp.cls 2495
            ld (de), a		; Hyp.cls 2496
            ret		; Hyp.cls 2497
; sd_call - the common call: A = the hook, the name sd_nm (IX), B = the mode; A back = the
; handle (carry: the error)
fn_hyp_info_sd_call:		; Hyp.cls 2500
            ld (fn_hyp_info_sd_hk), a		; Hyp.cls 2501
            ld a, '*'		; Hyp.cls 2502
            ld (fn_hyp_info_sd_a), a		; Hyp.cls 2503
            ld ix, fn_hyp_info_sd_nm		; Hyp.cls 2504
            jp fn_hyp_info_sd_x		; Hyp.cls 2505
; sd_hcall - the call on a handle: A = the hook, (sd_hn) the handle + 1 (BC, DE, IX as it wants)
fn_hyp_info_sd_hcall:		; Hyp.cls 2507
            ld (fn_hyp_info_sd_hk), a		; Hyp.cls 2508
            ld a, (fn_hyp_info_sd_hn)		; Hyp.cls 2509
            dec a		; Hyp.cls 2510
            ld (fn_hyp_info_sd_a), a		; Hyp.cls 2511
            jp fn_hyp_info_sd_x		; Hyp.cls 2512
; ---- fl_inopen: a path's file opened on the SD card (carry: done), else the archive's open
@sd_h_inopen:		; Hyp.cls 2514
            ld a, (g_fl_sdf)		; Hyp.cls 2515
            or a		; Hyp.cls 2516
            jp z, g_fl_inopen_a		; Hyp.cls 2517
            call fn_hyp_info_sd_name		; Hyp.cls 2518
            ld a, #9A               ; F_OPEN [2519]
            ld b, 1                 ; to read [2520]
            call fn_hyp_info_sd_call		; Hyp.cls 2521
            jr c, fn_hyp_info_sd_io_no		; Hyp.cls 2522
            inc a		; Hyp.cls 2523
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 2524
            call fn_hyp_info_sd_hdr             ; its AMSDOS header, if it has one, read past [2525]
            jr nz, fn_hyp_info_sd_io_rw		; Hyp.cls 2526
            scf		; Hyp.cls 2527
            ret		; Hyp.cls 2528
fn_hyp_info_sd_io_rw:                           ; (none: the start again - F_SEEK, BCDE = 0, L = 0 from the [2529]
            ld bc, 0                ; start; IXL = 0 too: esxDOS's own doc says IXL, NextZXOS's L) [2530]
            ld de, 0		; Hyp.cls 2531
            ld hl, 0		; Hyp.cls 2532
            ld ix, 0		; Hyp.cls 2533
            ld a, #9F		; Hyp.cls 2534
            call fn_hyp_info_sd_hcall		; Hyp.cls 2535
            scf		; Hyp.cls 2536
            ret		; Hyp.cls 2537
fn_hyp_info_sd_io_no:		; Hyp.cls 2538
            or a		; Hyp.cls 2539
            ret		; Hyp.cls 2540
; sd_hdr - the first record of the file just opened read into buf: Z when it is an AMSDOS header
; (the CPC's .CYB, a .BIN), which is then not part of the file - as AMSDOS's CAS IN OPEN leaves it
; out on the CPC, so a program reads "what CP/M sees" and Z: gets the program alone; NZ: a file
; without one - the caller reads from its start again
fn_hyp_info_sd_hdr:		; Hyp.cls 2545
            ld a, 128		; Hyp.cls 2546
            ld (g_fl_n), a		; Hyp.cls 2547
            ld hl, 0		; Hyp.cls 2548
            ld (g_fl_cnt), hl		; Hyp.cls 2549
            ld ix, (g_fl_bufa)      ; the record into sd_hb: the open has no buffer of the [2550]
            ld l, (ix + 0)          ; caller's (the hypervisor's own opens give none) [2551]
            ld h, (ix + 1)		; Hyp.cls 2552
            push hl		; Hyp.cls 2553
            ld hl, fn_hyp_info_sd_hb		; Hyp.cls 2554
            ld (ix + 0), l		; Hyp.cls 2555
            ld (ix + 1), h		; Hyp.cls 2556
            call g_fl_rdrec         ; (either driver: the one just opened) [2557]
            ld ix, (g_fl_bufa)		; Hyp.cls 2558
            pop hl		; Hyp.cls 2559
            ld (ix + 0), l		; Hyp.cls 2560
            ld (ix + 1), h		; Hyp.cls 2561
            jr z, fn_hyp_info_sd_hdr_no		; Hyp.cls 2562
            ld hl, fn_hyp_info_sd_hb + 128		; Hyp.cls 2563
            jp sd_amsh		; Hyp.cls 2564
fn_hyp_info_sd_hdr_no:		; Hyp.cls 2565
            inc a                   ; NZ [2566]
            ret		; Hyp.cls 2567
fn_hyp_info_sd_hb:      ds 128		; Hyp.cls 2568
; sd_h_ahdr - the archive's open: the header read past (the open's state back if there is none)
@sd_h_ahdr:		; Hyp.cls 2570
            ld hl, (g_fl_arec)		; Hyp.cls 2571
            push hl		; Hyp.cls 2572
            ld hl, (g_fl_aleft)		; Hyp.cls 2573
            push hl		; Hyp.cls 2574
            call fn_hyp_info_sd_hdr		; Hyp.cls 2575
            pop hl		; Hyp.cls 2576
            jr z, fn_hyp_info_sd_ah_yes		; Hyp.cls 2577
            ld (g_fl_aleft), hl		; Hyp.cls 2578
            pop hl		; Hyp.cls 2579
            ld (g_fl_arec), hl		; Hyp.cls 2580
            xor a		; Hyp.cls 2581
            ld (g_fl_aoff), a		; Hyp.cls 2582
            ret		; Hyp.cls 2583
fn_hyp_info_sd_ah_yes:		; Hyp.cls 2584
            pop hl		; Hyp.cls 2585
            ret		; Hyp.cls 2586
; ---- fl_rdrec: fl_n bytes (128 at most) into buf: A = how many (Z none), HL past them
@sd_h_rdrec:		; Hyp.cls 2588
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2589
            or a		; Hyp.cls 2590
            jp z, g_fl_rdrec_a		; Hyp.cls 2591
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 2592
            call fn_hyp_info_sd_bufix		; Hyp.cls 2593
            ld a, (g_fl_n)		; Hyp.cls 2594
            ld c, a		; Hyp.cls 2595
            ld b, 0		; Hyp.cls 2596
            ld a, #9D               ; F_READ: BC = bytes [2597]
            call fn_hyp_info_sd_hcall		; Hyp.cls 2598
            jr nc, fn_hyp_info_sd_rr_ok		; Hyp.cls 2599
            ld bc, 0		; Hyp.cls 2600
fn_hyp_info_sd_rr_ok:		; Hyp.cls 2601
            push ix		; Hyp.cls 2602
            pop hl		; Hyp.cls 2603
            add hl, bc		; Hyp.cls 2604
            ld a, c		; Hyp.cls 2605
            or a		; Hyp.cls 2606
            ret		; Hyp.cls 2607
; ---- fl_inclose
@sd_h_inclose:		; Hyp.cls 2609
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2610
            or a		; Hyp.cls 2611
            jp z, g_fl_inclose_a		; Hyp.cls 2612
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 2613
            ld a, #9B               ; F_CLOSE [2614]
            call fn_hyp_info_sd_hcall		; Hyp.cls 2615
            xor a		; Hyp.cls 2616
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 2617
            ld hl, (fn_hyp_info_sd_pfin)		; Hyp.cls 2618
            ld (hl), a		; Hyp.cls 2619
            ret		; Hyp.cls 2620
; ---- 22: make - a new file to write (fout), where the name has a path (else 255: the archive)
@sd_h_make:		; Hyp.cls 2622
            ld hl, (fn_hyp_info_sd_pfout)		; Hyp.cls 2623
            ld a, (hl)		; Hyp.cls 2624
            or a		; Hyp.cls 2625
            jp nz, g_fp_done		; Hyp.cls 2626
            call g_fl_name		; Hyp.cls 2627
            ld a, (g_fl_sdf)		; Hyp.cls 2628
            or a		; Hyp.cls 2629
            jp z, g_fp_done		; Hyp.cls 2630
            call fn_hyp_info_sd_name		; Hyp.cls 2631
            ld a, #9A               ; F_OPEN [2632]
            ld b, #0E               ; to write, made anew [2633]
            call fn_hyp_info_sd_call		; Hyp.cls 2634
            jp c, g_fp_done		; Hyp.cls 2635
            inc a		; Hyp.cls 2636
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 2637
            ld a, (g_fl_slot)		; Hyp.cls 2638
            ld hl, (fn_hyp_info_sd_pfout)		; Hyp.cls 2639
            ld (hl), a		; Hyp.cls 2640
            call fn_hyp_info_sd_fcbhl		; Hyp.cls 2641
            ld (g_fl_outfcb), hl		; Hyp.cls 2642
            ld a, 1		; Hyp.cls 2643
            ld (g_fl_outfcb + 2), a		; Hyp.cls 2644
            ld hl, 0		; Hyp.cls 2645
            ld (g_fl_outrec), hl		; Hyp.cls 2646
            jp g_fl_ok		; Hyp.cls 2647
; ---- 21 / 34: the record in buf written
@sd_h_write:		; Hyp.cls 2649
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 2650
            or a		; Hyp.cls 2651
            jp z, g_fp_done		; Hyp.cls 2652
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 2653
            call fn_hyp_info_sd_bufix		; Hyp.cls 2654
            ld bc, 128		; Hyp.cls 2655
            ld a, #9E               ; F_WRITE: BC = bytes [2656]
            call fn_hyp_info_sd_hcall		; Hyp.cls 2657
            jp c, g_fp_done		; Hyp.cls 2658
            ld a, c		; Hyp.cls 2659
            cp 128		; Hyp.cls 2660
            jp nz, g_fp_done        ; (fewer: the card is full) [2661]
            ld hl, (g_fl_outrec)		; Hyp.cls 2662
            inc hl		; Hyp.cls 2663
            ld (g_fl_outrec), hl		; Hyp.cls 2664
            jp g_fl_ok		; Hyp.cls 2665
; ---- 16: close - the file being written
@sd_h_clout:		; Hyp.cls 2667
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 2668
            or a		; Hyp.cls 2669
            jp z, g_fl_ok		; Hyp.cls 2670
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 2671
            ld a, #9B		; Hyp.cls 2672
            call fn_hyp_info_sd_hcall		; Hyp.cls 2673
            xor a		; Hyp.cls 2674
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 2675
            jp g_fl_ok		; Hyp.cls 2676
; ---- 19: delete (a folder after BDOS 30 op 8: RMDIR)
@sd_h_del:		; Hyp.cls 2678
            ld a, (g_fl_sdf)		; Hyp.cls 2679
            or a		; Hyp.cls 2680
            jp z, g_fp_done		; Hyp.cls 2681
            call fn_hyp_info_sd_name		; Hyp.cls 2682
            call fn_hyp_info_sd_unread          ; (open to read still, as CP/M leaves it: closed first) [2683]
            ld hl, g_fl_yes		; Hyp.cls 2684
            ld a, (hl)		; Hyp.cls 2685
            ld (hl), 0		; Hyp.cls 2686
            or a		; Hyp.cls 2687
            ld a, #AD               ; F_UNLINK [2688]
            jr z, fn_hyp_info_sd_del_f		; Hyp.cls 2689
            ld a, #AB               ; F_RMDIR [2690]
fn_hyp_info_sd_del_f:		; Hyp.cls 2691
            call fn_hyp_info_sd_call		; Hyp.cls 2692
            jp c, g_fp_done		; Hyp.cls 2693
            jp g_fl_ok		; Hyp.cls 2694
; ---- 23: rename - fl_name_s the old name, fl_new_s the new
@sd_h_ren:		; Hyp.cls 2696
            ld a, (g_fl_sdf)		; Hyp.cls 2697
            or a		; Hyp.cls 2698
            jp z, g_fp_done		; Hyp.cls 2699
            call fn_hyp_info_sd_name		; Hyp.cls 2700
            call fn_hyp_info_sd_unread		; Hyp.cls 2701
            ld hl, g_fl_new_s		; Hyp.cls 2702
            ld de, fn_hyp_info_sd_nm2		; Hyp.cls 2703
            call fn_hyp_info_sd_namehl		; Hyp.cls 2704
            ld hl, fn_hyp_info_sd_nm2           ; the new name without its drive letter ("C:"): esxDOS says [2705]
fn_hyp_info_sd_rn_lp:                           ; "invalid path" to one there (the folder stays: from the [2706]
            ld a, (hl)              ; drive's top, where its current folder is kept) [2707]
            or a		; Hyp.cls 2708
            jr z, fn_hyp_info_sd_rn_go		; Hyp.cls 2709
            inc hl		; Hyp.cls 2710
            cp ':'		; Hyp.cls 2711
            jr nz, fn_hyp_info_sd_rn_lp		; Hyp.cls 2712
            ld de, fn_hyp_info_sd_nm2		; Hyp.cls 2713
            call fn_hyp_info_sd_zcopy		; Hyp.cls 2714
fn_hyp_info_sd_rn_go:		; Hyp.cls 2715
            ld de, fn_hyp_info_sd_nm2		; Hyp.cls 2716
            ld a, #B0               ; F_RENAME: IX the old, DE the new [2717]
            call fn_hyp_info_sd_call		; Hyp.cls 2718
            jp c, g_fp_done		; Hyp.cls 2719
            jp g_fl_ok		; Hyp.cls 2720
; ---- 17: the folder's files into the search's cache (#6000): the path's (the SD card), else
; the archive's. DE: past the path at fl_name_s + 1
@sd_h_srch1:		; Hyp.cls 2723
            ld a, (g_fl_sdf)		; Hyp.cls 2724
            or a		; Hyp.cls 2725
            jr nz, fn_hyp_info_sd_s1_sd		; Hyp.cls 2726
            call g_fl_arc_dir		; Hyp.cls 2727
            jp g_fl_srch		; Hyp.cls 2728
fn_hyp_info_sd_s1_sd:		; Hyp.cls 2729
            ld hl, -(g_fl_name_s + 1)		; Hyp.cls 2730
            add hl, de		; Hyp.cls 2731
            ld a, l		; Hyp.cls 2732
            ld (g_fl_name_s), a		; Hyp.cls 2733
            ld hl, g_fl_name_s		; Hyp.cls 2734
            xor a		; Hyp.cls 2735
            call fn_hyp_info_sd_cache		; Hyp.cls 2736
            jp g_fl_srch		; Hyp.cls 2737
; sd_cache - the folder whose path is at HL (length, characters) into the cache: A = 1 folders
; too (DIR), 0 files only (CP/M's search). An entry (64 bytes): 1, the name (8 + 3), kind (1 a
; folder), the attributes, the length as a word (#FFFF: 64K or more), the size (4), time, date
; (MS-DOS's words). fl_cn how many (FL_CMAX at most). A = 0 done, else esxDOS's error
fn_hyp_info_sd_cache:		; Hyp.cls 2742
            ld (fn_hyp_info_sd_dirs), a		; Hyp.cls 2743
            call fn_hyp_info_sd_folder		; Hyp.cls 2744
            xor a		; Hyp.cls 2745
            ld (g_fl_cn), a		; Hyp.cls 2746
            ld hl, #6000		; Hyp.cls 2747
            ld (g_fl_at), hl		; Hyp.cls 2748
            ld a, #A3               ; F_OPENDIR [2749]
            ld b, 0                 ; (short names) [2750]
            call fn_hyp_info_sd_call		; Hyp.cls 2751
            ret c		; Hyp.cls 2752
            inc a		; Hyp.cls 2753
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 2754
fn_hyp_info_sd_ca_lp:		; Hyp.cls 2755
            ld ix, fn_hyp_info_sd_de		; Hyp.cls 2756
            ld a, #A4               ; F_READDIR [2757]
            call fn_hyp_info_sd_hcall		; Hyp.cls 2758
            jr c, fn_hyp_info_sd_ca_end		; Hyp.cls 2759
            or a		; Hyp.cls 2760
            jr z, fn_hyp_info_sd_ca_end		; Hyp.cls 2761
            ld a, (fn_hyp_info_sd_de + 1)		; Hyp.cls 2762
            cp '.'		; Hyp.cls 2763
            jr z, fn_hyp_info_sd_ca_lp          ; (".", "..": not entries) [2764]
            ld a, (fn_hyp_info_sd_de)		; Hyp.cls 2765
            bit 4, a		; Hyp.cls 2766
            jr z, fn_hyp_info_sd_ca_f		; Hyp.cls 2767
            ld a, (fn_hyp_info_sd_dirs)		; Hyp.cls 2768
            or a		; Hyp.cls 2769
            jr z, fn_hyp_info_sd_ca_lp          ; (a folder: not for CP/M) [2770]
fn_hyp_info_sd_ca_f:		; Hyp.cls 2771
            ld a, (g_fl_cn)		; Hyp.cls 2772
            cp g_FL_CMAX		; Hyp.cls 2773
            jr nc, fn_hyp_info_sd_ca_end		; Hyp.cls 2774
            ld hl, (g_fl_at)		; Hyp.cls 2775
            ld (hl), 1		; Hyp.cls 2776
            inc hl		; Hyp.cls 2777
            ex de, hl		; Hyp.cls 2778
            ld hl, fn_hyp_info_sd_de + 1		; Hyp.cls 2779
            call fn_hyp_info_sd_n11             ; the name, DE on past it [2780]
            ld hl, fn_hyp_info_sd_de + 1		; Hyp.cls 2781
            call fn_hyp_info_sd_zend            ; HL = past the name's 0: time, date, size [2782]
            ld a, (fn_hyp_info_sd_de)		; Hyp.cls 2783
            bit 4, a		; Hyp.cls 2784
            ld a, 0		; Hyp.cls 2785
            jr z, fn_hyp_info_sd_ca_k		; Hyp.cls 2786
            inc a		; Hyp.cls 2787
fn_hyp_info_sd_ca_k:		; Hyp.cls 2788
            ld (de), a              ; kind [2789]
            inc de		; Hyp.cls 2790
            ld a, (fn_hyp_info_sd_de)		; Hyp.cls 2791
            ld (de), a              ; the attributes [2792]
            inc de		; Hyp.cls 2793
            push hl		; Hyp.cls 2794
            ld bc, 4		; Hyp.cls 2795
            add hl, bc              ; the size [2796]
            ld a, (hl)		; Hyp.cls 2797
            ld (de), a		; Hyp.cls 2798
            inc hl		; Hyp.cls 2799
            inc de		; Hyp.cls 2800
            ld a, (hl)		; Hyp.cls 2801
            ld (de), a              ; (its low word; #FFFF when more) [2802]
            inc hl		; Hyp.cls 2803
            inc de		; Hyp.cls 2804
            ld a, (hl)		; Hyp.cls 2805
            inc hl		; Hyp.cls 2806
            or (hl)		; Hyp.cls 2807
            jr z, fn_hyp_info_sd_ca_sz		; Hyp.cls 2808
            dec de		; Hyp.cls 2809
            ld a, #FF		; Hyp.cls 2810
            ld (de), a		; Hyp.cls 2811
            dec de		; Hyp.cls 2812
            ld (de), a		; Hyp.cls 2813
            inc de		; Hyp.cls 2814
            inc de		; Hyp.cls 2815
fn_hyp_info_sd_ca_sz:		; Hyp.cls 2816
            pop hl		; Hyp.cls 2817
            push hl		; Hyp.cls 2818
            ld bc, 4		; Hyp.cls 2819
            add hl, bc		; Hyp.cls 2820
            ld bc, 4		; Hyp.cls 2821
            ldir                    ; the size [2822]
            pop hl		; Hyp.cls 2823
            ld bc, 4		; Hyp.cls 2824
            ldir                    ; time, date [2825]
            ld hl, (g_fl_at)		; Hyp.cls 2826
            ld bc, 64		; Hyp.cls 2827
            add hl, bc		; Hyp.cls 2828
            ld (g_fl_at), hl		; Hyp.cls 2829
            ld hl, g_fl_cn		; Hyp.cls 2830
            inc (hl)		; Hyp.cls 2831
            jp fn_hyp_info_sd_ca_lp		; Hyp.cls 2832
fn_hyp_info_sd_ca_end:		; Hyp.cls 2833
            ld a, #9B               ; F_CLOSE (the folder) [2834]
            call fn_hyp_info_sd_hcall		; Hyp.cls 2835
            xor a		; Hyp.cls 2836
            ret		; Hyp.cls 2837
; sd_unread - the file fl_name_s names closed if it is the one being read (fl_inname): CP/M
; needs no close after reading, so a program deletes or renames it still open - esxDOS says
; access denied to that
fn_hyp_info_sd_unread:		; Hyp.cls 2841
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2842
            or a		; Hyp.cls 2843
            ret z		; Hyp.cls 2844
            ld hl, g_fl_name_s		; Hyp.cls 2845
            ld de, g_fl_inname		; Hyp.cls 2846
            ld a, (de)		; Hyp.cls 2847
            cp (hl)		; Hyp.cls 2848
            ret nz		; Hyp.cls 2849
            ld b, a		; Hyp.cls 2850
            inc b		; Hyp.cls 2851
fn_hyp_info_sd_ur_cmp:		; Hyp.cls 2852
            ld a, (de)		; Hyp.cls 2853
            cp (hl)		; Hyp.cls 2854
            ret nz		; Hyp.cls 2855
            inc hl		; Hyp.cls 2856
            inc de		; Hyp.cls 2857
            djnz fn_hyp_info_sd_ur_cmp		; Hyp.cls 2858
            jp sd_h_inclose		; Hyp.cls 2859
; sd_amsh - A = the bytes fl_rdrec read (not 0), HL past them: Z when that record is an AMSDOS
; header (a file's first: fl_cnt = 0, 128 read, the checksum at 67 the sum of bytes 0-66, not 0); else NZ
; with A as it was. BC, DE, HL used
@sd_amsh:		; Hyp.cls 2863
            cp 128		; Hyp.cls 2864
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2865
            push hl		; Hyp.cls 2866
            ld hl, g_fl_cnt		; Hyp.cls 2867
            ld a, (hl)		; Hyp.cls 2868
            inc hl		; Hyp.cls 2869
            or (hl)		; Hyp.cls 2870
            pop hl		; Hyp.cls 2871
            jr nz, fn_hyp_info_sd_am_no         ; (not the first record) [2872]
            ld de, -128		; Hyp.cls 2873
            add hl, de              ; the record [2874]
            ld bc, 67		; Hyp.cls 2875
            ld de, 0		; Hyp.cls 2876
fn_hyp_info_sd_am_lp:		; Hyp.cls 2877
            ld a, (hl)		; Hyp.cls 2878
            add a, e		; Hyp.cls 2879
            ld e, a		; Hyp.cls 2880
            jr nc, fn_hyp_info_sd_am_c		; Hyp.cls 2881
            inc d		; Hyp.cls 2882
fn_hyp_info_sd_am_c:		; Hyp.cls 2883
            inc hl		; Hyp.cls 2884
            dec c		; Hyp.cls 2885
            jr nz, fn_hyp_info_sd_am_lp		; Hyp.cls 2886
            ld a, d		; Hyp.cls 2887
            or e		; Hyp.cls 2888
            jr z, fn_hyp_info_sd_am_no          ; (0: no header) [2889]
            ld a, (hl)		; Hyp.cls 2890
            cp e		; Hyp.cls 2891
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2892
            inc hl		; Hyp.cls 2893
            ld a, (hl)		; Hyp.cls 2894
            cp d		; Hyp.cls 2895
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2896
            xor a                   ; Z: a header [2897]
            ret		; Hyp.cls 2898
fn_hyp_info_sd_am_no:		; Hyp.cls 2899
            ld a, 1		; Hyp.cls 2900
            or a                    ; NZ [2901]
            ret		; Hyp.cls 2902
; sd_zcopy - the string at HL (to its 0) to DE
fn_hyp_info_sd_zcopy:		; Hyp.cls 2904
            ld a, (hl)		; Hyp.cls 2905
            ld (de), a		; Hyp.cls 2906
            inc hl		; Hyp.cls 2907
            inc de		; Hyp.cls 2908
            or a		; Hyp.cls 2909
            jr nz, fn_hyp_info_sd_zcopy		; Hyp.cls 2910
            ret		; Hyp.cls 2911
; sd_zend - HL past the 0 ending the string at HL
fn_hyp_info_sd_zend:		; Hyp.cls 2913
            ld a, (hl)		; Hyp.cls 2914
            inc hl		; Hyp.cls 2915
            or a		; Hyp.cls 2916
            jr nz, fn_hyp_info_sd_zend		; Hyp.cls 2917
            ret		; Hyp.cls 2918
; sd_n11 - the name at HL (NAME.EXT, ASCIIZ) as 8 + 3 at DE (spaces), DE on past it
fn_hyp_info_sd_n11:		; Hyp.cls 2920
            push de		; Hyp.cls 2921
            ld b, 11		; Hyp.cls 2922
            ld a, ' '		; Hyp.cls 2923
fn_hyp_info_sd_n1_sp:		; Hyp.cls 2924
            ld (de), a		; Hyp.cls 2925
            inc de		; Hyp.cls 2926
            djnz fn_hyp_info_sd_n1_sp		; Hyp.cls 2927
            pop de		; Hyp.cls 2928
            push de		; Hyp.cls 2929
            ld b, 8		; Hyp.cls 2930
fn_hyp_info_sd_n1_nm:		; Hyp.cls 2931
            ld a, (hl)		; Hyp.cls 2932
            or a		; Hyp.cls 2933
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2934
            cp '.'		; Hyp.cls 2935
            jr z, fn_hyp_info_sd_n1_dot		; Hyp.cls 2936
            ld (de), a		; Hyp.cls 2937
            inc hl		; Hyp.cls 2938
            inc de		; Hyp.cls 2939
            djnz fn_hyp_info_sd_n1_nm		; Hyp.cls 2940
fn_hyp_info_sd_n1_sk:                           ; (past 8: on to the dot) [2941]
            ld a, (hl)		; Hyp.cls 2942
            or a		; Hyp.cls 2943
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2944
            inc hl		; Hyp.cls 2945
            cp '.'		; Hyp.cls 2946
            jr nz, fn_hyp_info_sd_n1_sk		; Hyp.cls 2947
            dec hl		; Hyp.cls 2948
fn_hyp_info_sd_n1_dot:		; Hyp.cls 2949
            inc hl                  ; past the dot [2950]
            pop de		; Hyp.cls 2951
            push de		; Hyp.cls 2952
            ex de, hl		; Hyp.cls 2953
            ld bc, 8		; Hyp.cls 2954
            add hl, bc		; Hyp.cls 2955
            ex de, hl		; Hyp.cls 2956
            ld b, 3		; Hyp.cls 2957
fn_hyp_info_sd_n1_ex:		; Hyp.cls 2958
            ld a, (hl)		; Hyp.cls 2959
            or a		; Hyp.cls 2960
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2961
            ld (de), a		; Hyp.cls 2962
            inc hl		; Hyp.cls 2963
            inc de		; Hyp.cls 2964
            djnz fn_hyp_info_sd_n1_ex		; Hyp.cls 2965
fn_hyp_info_sd_n1_end:		; Hyp.cls 2966
            pop de		; Hyp.cls 2967
            ld hl, 11		; Hyp.cls 2968
            add hl, de		; Hyp.cls 2969
            ex de, hl		; Hyp.cls 2970
            ret		; Hyp.cls 2971
; ---- BDOS 30 (fl_unicall): the block in FL_UB, its op 0-8 at FL_UB
;   0 here: 0;  1 the letter's path (fl_uc_get);  2 the letter's path set (a folder of the SD card:
;   F_OPENDIR tries it);  3 the devices: the SD card's drive letter;  4 a device: folders, its free K
;   (F_GETFREE);  5 the folder's entry Word(2) (the cache, filled at entry 0);  6 a folder made
;   (F_MKDIR);  7 no header (255);  8 the next delete may take a folder
@sd_h_uc:		; Hyp.cls 2977
            ld a, (g_FL_UB)		; Hyp.cls 2978
            or a		; Hyp.cls 2979
            jp z, g_fl_ok		; Hyp.cls 2980
            dec a		; Hyp.cls 2981
            jp z, g_fl_uc_get		; Hyp.cls 2982
            dec a		; Hyp.cls 2983
            jp z, fn_hyp_info_sd_uc_set		; Hyp.cls 2984
            dec a		; Hyp.cls 2985
            jr z, fn_hyp_info_sd_uc_dev		; Hyp.cls 2986
            dec a		; Hyp.cls 2987
            jr z, fn_hyp_info_sd_uc_inf		; Hyp.cls 2988
            dec a		; Hyp.cls 2989
            jp z, fn_hyp_info_sd_uc_dir		; Hyp.cls 2990
            dec a		; Hyp.cls 2991
            jr z, fn_hyp_info_sd_uc_md		; Hyp.cls 2992
            dec a		; Hyp.cls 2993
            jp z, g_fp_done		; Hyp.cls 2994
            ld a, 1		; Hyp.cls 2995
            ld (g_fl_yes), a		; Hyp.cls 2996
            jp g_fl_ok		; Hyp.cls 2997
fn_hyp_info_sd_uc_dev:		; Hyp.cls 2998
            ld a, (fn_hyp_info_sd_drv)		; Hyp.cls 2999
            or #80		; Hyp.cls 3000
            ld (g_FL_UB + 2), a		; Hyp.cls 3001
            ld a, 255		; Hyp.cls 3002
            ld (g_FL_UB + 3), a		; Hyp.cls 3003
            xor a		; Hyp.cls 3004
            ld b, 66		; Hyp.cls 3005
            jp g_fl_uc_back		; Hyp.cls 3006
fn_hyp_info_sd_uc_inf:		; Hyp.cls 3007
            ld a, 3                 ; there (bit 0), folders (bit 1) [3008]
            ld (g_FL_UB + 8), a		; Hyp.cls 3009
            ld a, #B1               ; F_GETFREE: BCDE 512 byte blocks [3010]
            ld (fn_hyp_info_sd_hk), a		; Hyp.cls 3011
            ld a, '*'		; Hyp.cls 3012
            ld (fn_hyp_info_sd_a), a		; Hyp.cls 3013
            call fn_hyp_info_sd_x		; Hyp.cls 3014
            jr nc, fn_hyp_info_sd_ui_free		; Hyp.cls 3015
            ld bc, 0		; Hyp.cls 3016
            ld de, 0		; Hyp.cls 3017
fn_hyp_info_sd_ui_free:		; Hyp.cls 3018
            srl b                   ; K: halved [3019]
            rr c		; Hyp.cls 3020
            rr d		; Hyp.cls 3021
            rr e		; Hyp.cls 3022
            ld hl, g_FL_UB + 10		; Hyp.cls 3023
            ld (hl), e		; Hyp.cls 3024
            inc hl		; Hyp.cls 3025
            ld (hl), d		; Hyp.cls 3026
            inc hl		; Hyp.cls 3027
            ld (hl), c		; Hyp.cls 3028
            inc hl		; Hyp.cls 3029
            ld (hl), b		; Hyp.cls 3030
            inc hl		; Hyp.cls 3031
            ld b, 4		; Hyp.cls 3032
fn_hyp_info_sd_ui_z:		; Hyp.cls 3033
            ld (hl), 0              ; (all K: not known) [3034]
            inc hl		; Hyp.cls 3035
            djnz fn_hyp_info_sd_ui_z		; Hyp.cls 3036
            ex de, hl		; Hyp.cls 3037
            ld hl, fn_hyp_info_sd_desc		; Hyp.cls 3038
            ld bc, 8		; Hyp.cls 3039
            ldir		; Hyp.cls 3040
            xor a		; Hyp.cls 3041
            ld b, 72		; Hyp.cls 3042
            jp g_fl_uc_back		; Hyp.cls 3043
fn_hyp_info_sd_desc:    db "SD car", "d" + #80, 255		; Hyp.cls 3044
fn_hyp_info_sd_uc_md:		; Hyp.cls 3045
            ld hl, g_FL_UB + 2		; Hyp.cls 3046
            call fn_hyp_info_sd_folder		; Hyp.cls 3047
            ld a, #AA               ; F_MKDIR [3048]
            call fn_hyp_info_sd_call		; Hyp.cls 3049
            jp nc, g_fl_ok		; Hyp.cls 3050
            ld (g_fl_res), a		; Hyp.cls 3051
            jp g_fp_done		; Hyp.cls 3052
; 2: the letter's path from Byte(2) (length, 31 at most, "/" put at its end when it has no "/" or
; ":"): 0 the letter itself again; a folder of the SD card, else esxDOS's error
fn_hyp_info_sd_uc_set:		; Hyp.cls 3055
            ld a, (g_FL_UB + 1)		; Hyp.cls 3056
            call g_fl_mapa		; Hyp.cls 3057
            jp c, g_fp_done		; Hyp.cls 3058
            push hl		; Hyp.cls 3059
            ld a, (g_FL_UB + 2)		; Hyp.cls 3060
            or a		; Hyp.cls 3061
            jr z, fn_hyp_info_sd_us_put		; Hyp.cls 3062
            cp 32		; Hyp.cls 3063
            jr nc, fn_hyp_info_sd_us_no		; Hyp.cls 3064
            ld b, a		; Hyp.cls 3065
            ld hl, g_FL_UB + 3		; Hyp.cls 3066
fn_hyp_info_sd_us_up:                           ; capitals [3067]
            ld a, (hl)		; Hyp.cls 3068
            cp 'a'		; Hyp.cls 3069
            jr c, fn_hyp_info_sd_us_c		; Hyp.cls 3070
            cp 'z' + 1		; Hyp.cls 3071
            jr nc, fn_hyp_info_sd_us_c		; Hyp.cls 3072
            sub 32		; Hyp.cls 3073
            ld (hl), a		; Hyp.cls 3074
fn_hyp_info_sd_us_c:		; Hyp.cls 3075
            inc hl		; Hyp.cls 3076
            djnz fn_hyp_info_sd_us_up		; Hyp.cls 3077
            dec hl		; Hyp.cls 3078
            ld a, (hl)		; Hyp.cls 3079
            cp ':'		; Hyp.cls 3080
            jr z, fn_hyp_info_sd_us_try		; Hyp.cls 3081
            cp '/'		; Hyp.cls 3082
            jr z, fn_hyp_info_sd_us_try		; Hyp.cls 3083
            ld a, (g_FL_UB + 2)		; Hyp.cls 3084
            cp 31		; Hyp.cls 3085
            jr nc, fn_hyp_info_sd_us_no		; Hyp.cls 3086
            inc a		; Hyp.cls 3087
            ld (g_FL_UB + 2), a		; Hyp.cls 3088
            inc hl		; Hyp.cls 3089
            ld (hl), '/'		; Hyp.cls 3090
fn_hyp_info_sd_us_try:		; Hyp.cls 3091
            ld hl, g_FL_UB + 2		; Hyp.cls 3092
            call fn_hyp_info_sd_folder		; Hyp.cls 3093
            ld a, #A3               ; F_OPENDIR: a folder? [3094]
            ld b, 0		; Hyp.cls 3095
            call fn_hyp_info_sd_call		; Hyp.cls 3096
            jr c, fn_hyp_info_sd_us_err		; Hyp.cls 3097
            inc a		; Hyp.cls 3098
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 3099
            ld a, #9B		; Hyp.cls 3100
            call fn_hyp_info_sd_hcall		; Hyp.cls 3101
fn_hyp_info_sd_us_put:		; Hyp.cls 3102
            pop de		; Hyp.cls 3103
            ld hl, g_FL_UB + 2		; Hyp.cls 3104
            ld bc, 32		; Hyp.cls 3105
            ldir		; Hyp.cls 3106
            jp g_fl_ok		; Hyp.cls 3107
fn_hyp_info_sd_us_no:		; Hyp.cls 3108
            pop hl		; Hyp.cls 3109
            jp g_fp_done		; Hyp.cls 3110
fn_hyp_info_sd_us_err:		; Hyp.cls 3111
            pop hl		; Hyp.cls 3112
            or a		; Hyp.cls 3113
            jr nz, fn_hyp_info_sd_us_e1		; Hyp.cls 3114
            inc a		; Hyp.cls 3115
fn_hyp_info_sd_us_e1:		; Hyp.cls 3116
            ld (g_fl_res), a		; Hyp.cls 3117
            jp g_fp_done		; Hyp.cls 3118
; 5: the folder's entry Word(2): Byte(1) the letter (its path; none: 254 - the archive, listed
; by the search), 0 the path at Byte(28). Entry 0 fills the cache (folders too). Back: Byte(4)
; its bits (bit 4 a folder, 0 read only, 1 hidden, 2 system), Byte(5-8) its size, Byte(9-15)
; its date (the year as a word, month, day, hours, minutes, seconds), Byte(16-26) its name: 0;
; 1 no more
fn_hyp_info_sd_uc_dir:		; Hyp.cls 3124
            ld a, (g_FL_UB + 1)		; Hyp.cls 3125
            or a		; Hyp.cls 3126
            jr z, fn_hyp_info_sd_ud_p		; Hyp.cls 3127
            call g_fl_mapa		; Hyp.cls 3128
            jp c, fn_hyp_info_sd_ud_254		; Hyp.cls 3129
            jp z, fn_hyp_info_sd_ud_254		; Hyp.cls 3130
            jr fn_hyp_info_sd_ud_k		; Hyp.cls 3131
fn_hyp_info_sd_ud_p:		; Hyp.cls 3132
            ld hl, g_FL_UB + 28		; Hyp.cls 3133
            ld a, (hl)		; Hyp.cls 3134
            cp 32		; Hyp.cls 3135
            jp nc, g_fp_done		; Hyp.cls 3136
fn_hyp_info_sd_ud_k:		; Hyp.cls 3137
            ld de, (g_FL_UB + 2)		; Hyp.cls 3138
            ld a, d		; Hyp.cls 3139
            or e		; Hyp.cls 3140
            jr nz, fn_hyp_info_sd_ud_n		; Hyp.cls 3141
            ld a, 1		; Hyp.cls 3142
            call fn_hyp_info_sd_cache           ; (HL = the path) [3143]
            or a		; Hyp.cls 3144
            jr z, fn_hyp_info_sd_ud_n		; Hyp.cls 3145
            ld (g_fl_res), a		; Hyp.cls 3146
            jp g_fp_done		; Hyp.cls 3147
fn_hyp_info_sd_ud_n:		; Hyp.cls 3148
            ld a, (g_fl_cn)		; Hyp.cls 3149
            ld hl, (g_FL_UB + 2)		; Hyp.cls 3150
            ld c, a		; Hyp.cls 3151
            ld b, 0		; Hyp.cls 3152
            or a		; Hyp.cls 3153
            sbc hl, bc		; Hyp.cls 3154
            jp nc, fn_hyp_info_sd_ud_end        ; no more (1) [3155]
            ld hl, (g_FL_UB + 2)		; Hyp.cls 3156
            add hl, hl		; Hyp.cls 3157
            add hl, hl		; Hyp.cls 3158
            add hl, hl		; Hyp.cls 3159
            add hl, hl		; Hyp.cls 3160
            add hl, hl		; Hyp.cls 3161
            add hl, hl		; Hyp.cls 3162
            ld de, #6000		; Hyp.cls 3163
            add hl, de              ; the entry [3164]
            push hl		; Hyp.cls 3165
            ld bc, 13		; Hyp.cls 3166
            add hl, bc		; Hyp.cls 3167
            ld a, (hl)		; Hyp.cls 3168
            and #17		; Hyp.cls 3169
            ld (g_FL_UB + 4), a		; Hyp.cls 3170
            inc hl		; Hyp.cls 3171
            inc hl		; Hyp.cls 3172
            inc hl		; Hyp.cls 3173
            ld de, g_FL_UB + 5		; Hyp.cls 3174
            ld bc, 4		; Hyp.cls 3175
            ldir                    ; the size [3176]
            ld e, (hl)              ; time [3177]
            inc hl		; Hyp.cls 3178
            ld d, (hl)		; Hyp.cls 3179
            inc hl		; Hyp.cls 3180
            ld c, (hl)              ; date [3181]
            inc hl		; Hyp.cls 3182
            ld b, (hl)		; Hyp.cls 3183
            push de		; Hyp.cls 3184
            ld a, b		; Hyp.cls 3185
            srl a		; Hyp.cls 3186
            ld l, a		; Hyp.cls 3187
            ld h, 0		; Hyp.cls 3188
            ld de, 1980		; Hyp.cls 3189
            add hl, de		; Hyp.cls 3190
            ld (g_FL_UB + 9), hl    ; the year [3191]
            ld a, b		; Hyp.cls 3192
            and 1		; Hyp.cls 3193
            rlca		; Hyp.cls 3194
            rlca		; Hyp.cls 3195
            rlca		; Hyp.cls 3196
            ld h, a		; Hyp.cls 3197
            ld a, c		; Hyp.cls 3198
            rlca		; Hyp.cls 3199
            rlca		; Hyp.cls 3200
            rlca		; Hyp.cls 3201
            and 7		; Hyp.cls 3202
            or h		; Hyp.cls 3203
            ld (g_FL_UB + 11), a    ; the month [3204]
            ld a, c		; Hyp.cls 3205
            and 31		; Hyp.cls 3206
            ld (g_FL_UB + 12), a    ; the day [3207]
            pop de		; Hyp.cls 3208
            ld a, d		; Hyp.cls 3209
            srl a		; Hyp.cls 3210
            srl a		; Hyp.cls 3211
            srl a		; Hyp.cls 3212
            ld (g_FL_UB + 13), a    ; hours [3213]
            ld a, d		; Hyp.cls 3214
            and 7		; Hyp.cls 3215
            rlca		; Hyp.cls 3216
            rlca		; Hyp.cls 3217
            rlca		; Hyp.cls 3218
            ld h, a		; Hyp.cls 3219
            ld a, e		; Hyp.cls 3220
            rlca		; Hyp.cls 3221
            rlca		; Hyp.cls 3222
            rlca		; Hyp.cls 3223
            and 7		; Hyp.cls 3224
            or h		; Hyp.cls 3225
            ld (g_FL_UB + 14), a    ; minutes [3226]
            ld a, e		; Hyp.cls 3227
            and 31		; Hyp.cls 3228
            add a, a		; Hyp.cls 3229
            ld (g_FL_UB + 15), a    ; seconds [3230]
            pop hl		; Hyp.cls 3231
            inc hl		; Hyp.cls 3232
            ld de, g_FL_UB + 16		; Hyp.cls 3233
            ld bc, 11		; Hyp.cls 3234
            ldir                    ; the name [3235]
            xor a		; Hyp.cls 3236
            ld b, 28		; Hyp.cls 3237
            jp g_fl_uc_back		; Hyp.cls 3238
fn_hyp_info_sd_ud_254:		; Hyp.cls 3239
            ld a, 254		; Hyp.cls 3240
            ld (g_fl_res), a		; Hyp.cls 3241
            jp g_fp_done		; Hyp.cls 3242
fn_hyp_info_sd_ud_end:		; Hyp.cls 3243
            ld a, 1		; Hyp.cls 3244
            ld (g_fl_res), a		; Hyp.cls 3245
            jp g_fp_done		; Hyp.cls 3246
; ---- at the start (FileCall 99, the page in the window): the paths on (fl_cjf), none but the
; SD card's drive letter (M_GETSETDRV: NextZXOS's current drive) as drive C - "C:", its top
; (F_CHDIR "/"); then fl_done
fn_hyp_info_sd_drv:     db 'C'                  ; the SD card's drive letter (esxDOS's) [3250]
fn_hyp_info_sd_root:    db "/", 0		; Hyp.cls 3251
@sd_h_init:		; Hyp.cls 3252
            ld (fn_hyp_info_sd_par), hl         ; (fl_inst: HL FileCall's parameters, DE fin, BC fout) [3253]
            ld (fn_hyp_info_sd_pfin), de		; Hyp.cls 3254
            ld (fn_hyp_info_sd_pfout), bc		; Hyp.cls 3255
            ld a, 1		; Hyp.cls 3256
            ld (g_fl_cjf), a		; Hyp.cls 3257
            ld hl, g_FL_MAP		; Hyp.cls 3258
            ld de, g_FL_MAP + 1		; Hyp.cls 3259
            ld bc, 511		; Hyp.cls 3260
            ld (hl), 0		; Hyp.cls 3261
            ldir		; Hyp.cls 3262
            ld a, #89               ; M_GETSETDRV: A = 0 asks [3263]
            ld (fn_hyp_info_sd_hk), a		; Hyp.cls 3264
            xor a		; Hyp.cls 3265
            ld (fn_hyp_info_sd_a), a		; Hyp.cls 3266
            call fn_hyp_info_sd_x		; Hyp.cls 3267
            jr c, fn_hyp_info_sd_in_c		; Hyp.cls 3268
            rrca		; Hyp.cls 3269
            rrca		; Hyp.cls 3270
            rrca		; Hyp.cls 3271
            and 15		; Hyp.cls 3272
            add a, 'A'		; Hyp.cls 3273
            ld (fn_hyp_info_sd_drv), a		; Hyp.cls 3274
fn_hyp_info_sd_in_c:		; Hyp.cls 3275
            ld a, #A9               ; F_CHDIR "/": its top [3276]
            ld (fn_hyp_info_sd_hk), a		; Hyp.cls 3277
            ld a, '*'		; Hyp.cls 3278
            ld (fn_hyp_info_sd_a), a		; Hyp.cls 3279
            ld ix, fn_hyp_info_sd_root		; Hyp.cls 3280
            call fn_hyp_info_sd_x		; Hyp.cls 3281
            ld hl, g_FL_MAP + 2 * 32 ; C: "C:" (the letter, 2 characters) [3282]
            ld (hl), 2		; Hyp.cls 3283
            inc hl		; Hyp.cls 3284
            ld a, (fn_hyp_info_sd_drv)		; Hyp.cls 3285
            ld (hl), a		; Hyp.cls 3286
            inc hl		; Hyp.cls 3287
            ld (hl), ':'		; Hyp.cls 3288
            ld hl, fn_hyp_info_sd_cosd           ; and D: the folder CyborgOS is copied to, C:CYBORGOS/, when [3289]
            ld de, g_FL_UB           ; it is there (as CD would set it): FileCall 99's answer is 0 [3290]
            ld bc, 14                ; then, and Main makes it the boot drive - the slots start on [3291]
            ldir                     ; it (RUN 2 MODEL PET finds PET.MDL, HELP its HELP/), as the [3292]
            ld hl, fn_hyp_info_sd_cosd_d         ; CPC boots on the drive CyborgOS was run from. sd_uc_set ends [3293]
            push hl                  ; at fp_done (ld sp, (fp_sp) / ret): a return to here set up [3294]
            ld (g_fp_sp), sp		; Hyp.cls 3295
            jp fn_hyp_info_sd_uc_set		; Hyp.cls 3296
fn_hyp_info_sd_cosd_d:		; Hyp.cls 3297
            ld a, (g_fl_res)         ; (D:'s answer is FileCall 99's) [3298]
            ld (fn_hyp_info_sd_cosr), a		; Hyp.cls 3299
            ld hl, fn_hyp_info_sd_cosp           ; and P: the commands' folder, C:CYBORGOS/C/ - a build without Z [3300]
            ld de, g_FL_UB           ; runs them from there (Main's NOSYSZ); with Z it is a letter [3301]
            ld bc, 16                ; like any other [3302]
            ldir		; Hyp.cls 3303
            ld hl, fn_hyp_info_sd_cosp_d		; Hyp.cls 3304
            push hl		; Hyp.cls 3305
            ld (g_fp_sp), sp		; Hyp.cls 3306
            jp fn_hyp_info_sd_uc_set		; Hyp.cls 3307
fn_hyp_info_sd_cosp_d:		; Hyp.cls 3308
            ld a, (fn_hyp_info_sd_cosr)		; Hyp.cls 3309
            ld (g_fl_res), a		; Hyp.cls 3310
            jp g_fl_done		; Hyp.cls 3311
fn_hyp_info_sd_cosr:    db 0		; Hyp.cls 3312
fn_hyp_info_sd_cosd:    db 2, 'D', 11, "C:CYBORGOS/"		; Hyp.cls 3313
fn_hyp_info_sd_cosp:    db 2, 'P', 13, "C:CYBORGOS/C/"		; Hyp.cls 3314
; ---- FileShut: the slot's SD files closed with the rest
@sd_shut_in:		; Hyp.cls 3316
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 3317
            or a		; Hyp.cls 3318
            ret z		; Hyp.cls 3319
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 3320
            ld a, #9B		; Hyp.cls 3321
            call fn_hyp_info_sd_hcall		; Hyp.cls 3322
            xor a		; Hyp.cls 3323
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 3324
            ret		; Hyp.cls 3325
@sd_shut_out:		; Hyp.cls 3326
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 3327
            or a		; Hyp.cls 3328
            ret z		; Hyp.cls 3329
            ld (fn_hyp_info_sd_hn), a		; Hyp.cls 3330
            ld a, #9B		; Hyp.cls 3331
            call fn_hyp_info_sd_hcall		; Hyp.cls 3332
            xor a		; Hyp.cls 3333
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 3334
            ret		; Hyp.cls 3335
    ENDIF		; Hyp.cls 3336
            ds #5300 - $		; Hyp.cls 3337
; page zero (#0000-#0080)
fn_hyp_info_hi_p0:		; Hyp.cls 3339
            db #C3		; Hyp.cls 3340
            dw fn_hyp_info_sb_bwb                           ; #0000: warm boot - the BIOS's WBOOT (the task [3341]
            db 0, 0                             ; ends); (#0001) - 3: the BIOS jump table [3342]
            db #C3		; Hyp.cls 3343
            dw fn_hyp_info_sb_start                         ; #0005: BDOS (#0006: the top of the TPA) [3344]
            ds #38 - 8		; Hyp.cls 3345
            db #C3		; Hyp.cls 3346
            dw fn_hyp_info_sb_int                           ; #0038: the interrupt [3347]
            ds #44 - #3B		; Hyp.cls 3348
    IFDEF NTC_ZXN		; Hyp.cls 3349
            db #08                              ; #0044: ex af, af - stash A + FLAGS (carry = far / interrupt) before the port flip clobbers A [3350]
            ld bc, #243B                        ; zxn PIVOT via the MMU ports (no Z80N opcode): select MMU slot 0 (#50) [3351]
            ld a, #50		; Hyp.cls 3352
            out (c), a		; Hyp.cls 3353
            inc b                               ; #253B [3354]
            ld a, 16                            ; the hypervisor's slot-0 page; slot 0 flips HERE, next byte (#0051) is its receiver [3355]
            out (c), a		; Hyp.cls 3356
            dw 13674                   ; #0051: CyborgOS's version (VER: as below)                               <--- NEW [3357]
            db 1                    ; #0053                                                                   <--- NEW [3358]
            ds #5C - #54                        ; (no #0046 landing on zxn: hyp->task arrives high via sb_hin -> sb_land) <--- CHANGED [3359]
    ELSE		; Hyp.cls 3360
            db #ED, #49                         ; #0044: out (c), c [3361]
            db #C3		; Hyp.cls 3362
            dw fn_hyp_info_sb_land                          ; #0046: this bank switched in [3363]
            ds #51 - #49                                                                                               ; <--- NEW [3364]
            dw 13674                   ; #0051: CyborgOS's version - the build's date, (year - 2000) * 512 + <--- NEW [3365]
            db 1                    ; #0053: month * 32 + day, and its number that day (VER reads them: <--- NEW [3366]
            ds #5C - #54                        ; CybSys.VersionDate / VersionNum; src/bas/Version.cls, the builder's) <--- CHANGED [3367]
    ENDIF		; Hyp.cls 3368
            db 0, "           "                 ; #005C: the default FCB [3369]
            ds #80 - #68		; Hyp.cls 3370
            db 0                                ; #0080: no command tail [3371]
fn_hyp_info_hi_p0e:		; Hyp.cls 3372
; the stubs: assembled here, run at STUB in the bank (DISP: their labels are the bank's
; addresses). The BDOS: what needs nothing of the hypervisor is answered here, with no
; switch - the console out (2, 9: collected at OBUF; the hypervisor gets them, IX = how many, at
; the next far call or interrupt, or when 128 wait), the keys (1, 6, 10, 11: from KEY, where
; the hypervisor leaves the slot's next key), the IOBYTE (7, 8), the disc's parameters (27, 31)
; and the calls with nothing to do (3, 4, 5, 28, 29, 30, 37 - 30 with #C0 on at DE is CyborgOS's
; UniDOS call), CP/M 3's 49 for the console's size (MODE); the rest is a far call. Then the
; BIOS (its jump table: (#0001) - 3) and the start-up (the default FCBs)
fn_hyp_info_sb_img:		; Hyp.cls 3381
            DISP 61184		; Hyp.cls 3382
fn_hyp_info_sb_start:		; Hyp.cls 3383
            ld a, c                             ; BDOS: C = function, DE = argument [3384]
            cp 6                                ; 6 and 11 with interrupts left as they are: a key poll [3385]
            jr z, fn_hyp_info_sb_f6                         ; loop is the time a slot has them in at all, and a [3386]
            cp 11                               ; tick missed there is the Next's pulse gone (sb_get [3387]
            jr z, fn_hyp_info_sb_stat                       ; closes them for the two instructions that take the key) [3388]
            di		; Hyp.cls 3389
            cp 2		; Hyp.cls 3390
            jp z, fn_hyp_info_sb_put		; Hyp.cls 3391
            cp 1		; Hyp.cls 3392
            jp z, fn_hyp_info_sb_f1		; Hyp.cls 3393
            cp 9		; Hyp.cls 3394
            jp z, fn_hyp_info_sb_str		; Hyp.cls 3395
            cp 10		; Hyp.cls 3396
            jp z, fn_hyp_info_sb_line		; Hyp.cls 3397
            cp 3		; Hyp.cls 3398
            jr z, fn_hyp_info_sb_rdr		; Hyp.cls 3399
            cp 7		; Hyp.cls 3400
            jr z, fn_hyp_info_sb_iob		; Hyp.cls 3401
            cp 8		; Hyp.cls 3402
            jr z, fn_hyp_info_sb_siob		; Hyp.cls 3403
            cp 27		; Hyp.cls 3404
            jr z, fn_hyp_info_sb_alv		; Hyp.cls 3405
            cp 31		; Hyp.cls 3406
            jr z, fn_hyp_info_sb_dpb		; Hyp.cls 3407
            cp 4		; Hyp.cls 3408
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3409
            cp 5		; Hyp.cls 3410
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3411
            cp 28		; Hyp.cls 3412
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3413
            cp 29		; Hyp.cls 3414
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3415
            cp 30		; Hyp.cls 3416
            jr z, fn_hyp_info_sb_f30		; Hyp.cls 3417
            cp 37		; Hyp.cls 3418
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3419
            cp 49		; Hyp.cls 3420
            jp z, fn_hyp_info_sb_scb		; Hyp.cls 3421
            jp fn_hyp_info_sb_call		; Hyp.cls 3422
fn_hyp_info_sb_f30:                                         ; 30: nothing - unless #C0 on at DE: CyborgOS's [3423]
            ld a, (de)                          ; UniDOS call (CD, DIR: the hypervisor's) [3424]
            cp #C0		; Hyp.cls 3425
            jp nc, fn_hyp_info_sb_call		; Hyp.cls 3426
fn_hyp_info_sb_zero:		; Hyp.cls 3427
            xor a                               ; 4, 5 (the printer: not yet), 28, 29, 30, 37 [3428]
fn_hyp_info_sb_ret:		; Hyp.cls 3429
            ld l, a		; Hyp.cls 3430
            ld h, 0		; Hyp.cls 3431
            ei		; Hyp.cls 3432
            ret		; Hyp.cls 3433
fn_hyp_info_sb_rdr:		; Hyp.cls 3434
            ld a, #1A                           ; 3: the reader - the end of a file [3435]
            jr fn_hyp_info_sb_ret		; Hyp.cls 3436
fn_hyp_info_sb_iob:		; Hyp.cls 3437
            ld a, (#0003)                       ; 7: the IOBYTE [3438]
            jr fn_hyp_info_sb_ret		; Hyp.cls 3439
fn_hyp_info_sb_siob:		; Hyp.cls 3440
            ld a, e                             ; 8 [3441]
            ld (#0003), a		; Hyp.cls 3442
            jr fn_hyp_info_sb_zero		; Hyp.cls 3443
fn_hyp_info_sb_alv:		; Hyp.cls 3444
            ld hl, fn_hyp_info_sb_alvec                     ; 27: the allocation vector (a CPC data disc's) [3445]
            ei		; Hyp.cls 3446
            ret		; Hyp.cls 3447
fn_hyp_info_sb_dpb:		; Hyp.cls 3448
            ld hl, fn_hyp_info_sb_dpbv                      ; 31: the disc parameter block [3449]
            ei		; Hyp.cls 3450
            ret		; Hyp.cls 3451
fn_hyp_info_sb_f6:		; Hyp.cls 3452
            ld a, e		; Hyp.cls 3453
            cp #FF		; Hyp.cls 3454
            jr z, fn_hyp_info_sb_get		; Hyp.cls 3455
            cp #FE		; Hyp.cls 3456
            jr c, fn_hyp_info_sb_put		; Hyp.cls 3457
fn_hyp_info_sb_stat:		; Hyp.cls 3458
            ld a, (63105)                       ; 6 / #FE, 11: is a key waiting (#FF / 0) [3459]
            or a		; Hyp.cls 3460
            jr z, fn_hyp_info_sb_poll		; Hyp.cls 3461
            ld a, #FF		; Hyp.cls 3462
            jr fn_hyp_info_sb_ret		; Hyp.cls 3463
fn_hyp_info_sb_get:		; Hyp.cls 3464
            ld hl, 63105                        ; 6 / #FF: the key or 0 (no wait) [3465]
            di		; Hyp.cls 3466
            ld a, (hl)		; Hyp.cls 3467
            ld (hl), 0		; Hyp.cls 3468
            or a		; Hyp.cls 3469
            jr nz, fn_hyp_info_sb_ret		; Hyp.cls 3470
fn_hyp_info_sb_poll:                                        ; no key: a program polling (Inkey, Input) gives the [3471]
            ld hl, fn_hyp_info_SB_POLLC                     ; hypervisor a turn every 256th empty poll - its keys [3472]
            inc (hl)                            ; reach KEY only when it runs, and a tight poll loop [3473]
            jr nz, fn_hyp_info_sb_zero                      ; with interrupts off (NTC: on for an instruction a [3474]
            ld c, 12                            ; call) can miss the Next's INT pulse for ever [3475]
            call fn_hyp_info_sb_call                        ; (a far call ends the slot's turn, as 12 does) [3476]
            jr fn_hyp_info_sb_zero		; Hyp.cls 3477
fn_hyp_info_sb_f1:		; Hyp.cls 3478
            call fn_hyp_info_sb_key                         ; 1: a key (waited for), echoed [3479]
            push af		; Hyp.cls 3480
            ld e, a		; Hyp.cls 3481
            call fn_hyp_info_sb_putc		; Hyp.cls 3482
            pop af		; Hyp.cls 3483
            jr fn_hyp_info_sb_ret		; Hyp.cls 3484
fn_hyp_info_sb_put:		; Hyp.cls 3485
            di		; Hyp.cls 3486
            call fn_hyp_info_sb_putc                        ; 2: E out (6 / E < #FE too) [3487]
            ei		; Hyp.cls 3488
            ret		; Hyp.cls 3489
fn_hyp_info_sb_str:		; Hyp.cls 3490
            ld h, d                             ; 9: the string at DE, to "$" [3491]
            ld l, e		; Hyp.cls 3492
fn_hyp_info_sb_st_lp:		; Hyp.cls 3493
            ld a, (hl)		; Hyp.cls 3494
            cp '$'		; Hyp.cls 3495
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3496
            push hl		; Hyp.cls 3497
            ld e, a		; Hyp.cls 3498
            call fn_hyp_info_sb_putc		; Hyp.cls 3499
            pop hl		; Hyp.cls 3500
            inc hl		; Hyp.cls 3501
            jr fn_hyp_info_sb_st_lp		; Hyp.cls 3502
; sb_putc - E collected at OBUF (the hypervisor shown them when 128 wait). Interrupts off
fn_hyp_info_sb_putc:		; Hyp.cls 3504
            ld hl, 62976 + 128                 ; the count [3505]
            ld a, (hl)		; Hyp.cls 3506
            inc (hl)		; Hyp.cls 3507
            ld l, a		; Hyp.cls 3508
            ld h, 62976 / 256		; Hyp.cls 3509
            ld (hl), e		; Hyp.cls 3510
            cp 127		; Hyp.cls 3511
            ret c		; Hyp.cls 3512
            push bc		; Hyp.cls 3513
            push de		; Hyp.cls 3514
            ld c, #80                           ; full: function #80, only the characters [3515]
            call fn_hyp_info_sb_call		; Hyp.cls 3516
            di		; Hyp.cls 3517
            pop de		; Hyp.cls 3518
            pop bc		; Hyp.cls 3519
            ret		; Hyp.cls 3520
; sb_key - A = the next key, waited for: none at KEY - a far call (#81) that has the hypervisor
; run the others until a key comes (or the clock moves on), then look again
fn_hyp_info_sb_key:		; Hyp.cls 3523
            ld hl, 63105		; Hyp.cls 3524
            ld a, (hl)		; Hyp.cls 3525
            or a		; Hyp.cls 3526
            jr z, fn_hyp_info_sb_k_wait		; Hyp.cls 3527
            ld (hl), 0		; Hyp.cls 3528
            ret		; Hyp.cls 3529
fn_hyp_info_sb_k_wait:		; Hyp.cls 3530
            ld c, #81                           ; (BC, DE: nothing after needs them) [3531]
            call fn_hyp_info_sb_call		; Hyp.cls 3532
            di		; Hyp.cls 3533
            jr fn_hyp_info_sb_key		; Hyp.cls 3534
; 10: a line typed into the buffer at DE (its size, then how many came, then them): BS / DEL
; rub out, Control + U / X the whole line, Control + C at its start ends the program, CR / LF
; end it (CR echoed)
fn_hyp_info_sb_line:		; Hyp.cls 3538
            ld (fn_hyp_info_sb_lbuf), de		; Hyp.cls 3539
            xor a		; Hyp.cls 3540
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3541
fn_hyp_info_sb_l_lp:		; Hyp.cls 3542
            call fn_hyp_info_sb_key		; Hyp.cls 3543
            cp 13		; Hyp.cls 3544
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 3545
            cp 10		; Hyp.cls 3546
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 3547
            cp 8		; Hyp.cls 3548
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 3549
            cp 127		; Hyp.cls 3550
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 3551
            cp 21		; Hyp.cls 3552
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 3553
            cp 24		; Hyp.cls 3554
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 3555
            cp 3		; Hyp.cls 3556
            jr nz, fn_hyp_info_sb_l_ch		; Hyp.cls 3557
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3558
            or a		; Hyp.cls 3559
            jr nz, fn_hyp_info_sb_l_lp		; Hyp.cls 3560
            ld c, 0                             ; Control + C: the program ends [3561]
            jp fn_hyp_info_sb_call		; Hyp.cls 3562
fn_hyp_info_sb_l_ch:		; Hyp.cls 3563
            cp 32		; Hyp.cls 3564
            jr c, fn_hyp_info_sb_l_lp		; Hyp.cls 3565
            ld b, a		; Hyp.cls 3566
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 3567
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3568
            cp (hl)		; Hyp.cls 3569
            jr nc, fn_hyp_info_sb_l_lp                      ; full [3570]
            inc a		; Hyp.cls 3571
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3572
            ld e, a		; Hyp.cls 3573
            ld d, 0		; Hyp.cls 3574
            inc hl		; Hyp.cls 3575
            add hl, de		; Hyp.cls 3576
            ld (hl), b		; Hyp.cls 3577
            ld e, b		; Hyp.cls 3578
            call fn_hyp_info_sb_putc		; Hyp.cls 3579
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 3580
fn_hyp_info_sb_l_kill:		; Hyp.cls 3581
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3582
            or a		; Hyp.cls 3583
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 3584
            call fn_hyp_info_sb_l_rub		; Hyp.cls 3585
            jr fn_hyp_info_sb_l_kill		; Hyp.cls 3586
fn_hyp_info_sb_l_bs:		; Hyp.cls 3587
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3588
            or a		; Hyp.cls 3589
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 3590
            call fn_hyp_info_sb_l_rub		; Hyp.cls 3591
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 3592
fn_hyp_info_sb_l_rub:		; Hyp.cls 3593
            dec a		; Hyp.cls 3594
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3595
            ld e, 8		; Hyp.cls 3596
            call fn_hyp_info_sb_putc		; Hyp.cls 3597
            ld e, ' '		; Hyp.cls 3598
            call fn_hyp_info_sb_putc		; Hyp.cls 3599
            ld e, 8		; Hyp.cls 3600
            jp fn_hyp_info_sb_putc		; Hyp.cls 3601
fn_hyp_info_sb_l_end:		; Hyp.cls 3602
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 3603
            inc hl		; Hyp.cls 3604
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3605
            ld (hl), a		; Hyp.cls 3606
            ld e, 13		; Hyp.cls 3607
            call fn_hyp_info_sb_putc		; Hyp.cls 3608
            jp fn_hyp_info_sb_zero		; Hyp.cls 3609
fn_hyp_info_sb_lbuf:    equ #F6E9                           ; (the bank's own bytes after the program's name, [3610]
fn_hyp_info_sb_lcnt:    equ #F6EB                           ; #F6D8-#F6E4, not the stub's: it is at its limit) [3611]
fn_hyp_info_SB_POLLC:   equ #F6E8		; Hyp.cls 3612
fn_hyp_info_sb_call:		; Hyp.cls 3613
            di                                  ; (a poll's turn given with them in) [3614]
            push ix                             ; a far call: IX, IY and the alternate [3615]
            push iy                             ; registers kept over it (ex af, af') [3616]
            db #08		; Hyp.cls 3617
            exx		; Hyp.cls 3618
            push af		; Hyp.cls 3619
            push bc		; Hyp.cls 3620
            push de		; Hyp.cls 3621
            push hl		; Hyp.cls 3622
            exx		; Hyp.cls 3623
            db #08		; Hyp.cls 3624
            ld a, (62976 + 128)		; Hyp.cls 3625
            ld ixl, a		; Hyp.cls 3626
            ld ixh, 0		; Hyp.cls 3627
            ld a, c		; Hyp.cls 3628
            ld hl, fn_hyp_info_sb_far		; Hyp.cls 3629
            push hl		; Hyp.cls 3630
            ld (#FFFE), sp		; Hyp.cls 3631
            ld bc, #7FC0		; Hyp.cls 3632
            scf                                 ; carry: a far call [3633]
            jp #0044		; Hyp.cls 3634
fn_hyp_info_sb_far:		; Hyp.cls 3635
            db #08                              ; the answer in A and HL; the program's [3636]
            exx                                 ; other registers back [3637]
            pop hl		; Hyp.cls 3638
            pop de		; Hyp.cls 3639
            pop bc		; Hyp.cls 3640
            pop af		; Hyp.cls 3641
            exx		; Hyp.cls 3642
            db #08		; Hyp.cls 3643
            pop iy		; Hyp.cls 3644
            pop ix		; Hyp.cls 3645
            ei		; Hyp.cls 3646
            ret		; Hyp.cls 3647
fn_hyp_info_sb_int:		; Hyp.cls 3648
            push af                             ; an interrupt: everything kept [3649]
            push bc		; Hyp.cls 3650
            push de		; Hyp.cls 3651
            push hl		; Hyp.cls 3652
            db #08                              ; ex af, af' [3653]
            exx		; Hyp.cls 3654
            push af		; Hyp.cls 3655
            push bc		; Hyp.cls 3656
            push de		; Hyp.cls 3657
            push hl		; Hyp.cls 3658
            push ix		; Hyp.cls 3659
            push iy		; Hyp.cls 3660
            ld a, (62976 + 128)		; Hyp.cls 3661
            ld ixl, a		; Hyp.cls 3662
            ld ixh, 0		; Hyp.cls 3663
            ld hl, fn_hyp_info_sb_rest		; Hyp.cls 3664
            push hl		; Hyp.cls 3665
            ld (#FFFE), sp		; Hyp.cls 3666
            ld bc, #7FC0		; Hyp.cls 3667
            or a                                ; no carry: an interrupt [3668]
            jp #0044		; Hyp.cls 3669
fn_hyp_info_sb_rest:		; Hyp.cls 3670
            pop iy		; Hyp.cls 3671
            pop ix		; Hyp.cls 3672
            pop hl		; Hyp.cls 3673
            pop de		; Hyp.cls 3674
            pop bc		; Hyp.cls 3675
            pop af		; Hyp.cls 3676
            exx		; Hyp.cls 3677
            db #08                              ; ex af, af' [3678]
            pop hl		; Hyp.cls 3679
            pop de		; Hyp.cls 3680
            pop bc		; Hyp.cls 3681
            pop af		; Hyp.cls 3682
            ei		; Hyp.cls 3683
            ret		; Hyp.cls 3684
fn_hyp_info_sb_land:		; Hyp.cls 3685
            ld sp, (#FFFE)                      ; this bank's SP [3686]
            push af		; Hyp.cls 3687
            ld a, e                             ; E = 1: the hypervisor has the characters [3688]
            or a		; Hyp.cls 3689
            jr z, fn_hyp_info_sb_lkeep		; Hyp.cls 3690
            xor a		; Hyp.cls 3691
            ld (62976 + 128), a		; Hyp.cls 3692
fn_hyp_info_sb_lkeep:		; Hyp.cls 3693
            pop af		; Hyp.cls 3694
            ret		; Hyp.cls 3695
fn_hyp_info_sb_scb:		; Hyp.cls 3696
            ld h, d                             ; 49 (CP/M 3's system control block): the [3697]
            ld l, e                             ; console's width - 1 (#1A), its page length [3698]
            inc hl                              ; (#1C) - MODE's; other bytes 0, sets kept [3699]
            ld a, (hl)                          ; nowhere [3700]
            or a		; Hyp.cls 3701
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 3702
            ld a, (de)		; Hyp.cls 3703
            cp #1C		; Hyp.cls 3704
            ld hl, 63112		; Hyp.cls 3705
            jr z, fn_hyp_info_sb_scb_a		; Hyp.cls 3706
            cp #1A		; Hyp.cls 3707
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 3708
            ld a, (63111)		; Hyp.cls 3709
            dec a		; Hyp.cls 3710
            jp fn_hyp_info_sb_ret		; Hyp.cls 3711
fn_hyp_info_sb_scb_a:		; Hyp.cls 3712
            ld a, (hl)		; Hyp.cls 3713
            jp fn_hyp_info_sb_ret		; Hyp.cls 3714
; the BIOS: CP/M 2.2's 17 entries. The console ones as the BDOS's; the printer and punch take
; nothing yet; the disc ones (sectors) can't be had here: SELDSK gives 0 (no such drive),
; READ / WRITE 1 (an error)
fn_hyp_info_sb_bios:		; Hyp.cls 3718
            jp fn_hyp_info_sb_bboot                         ; BOOT [3719]
fn_hyp_info_sb_bwb:		; Hyp.cls 3720
            jp fn_hyp_info_sb_bboot                         ; WBOOT: (#0001) [3721]
            jp fn_hyp_info_sb_bconst                        ; CONST [3722]
            jp fn_hyp_info_sb_bconin                        ; CONIN [3723]
            jp fn_hyp_info_sb_bconout                       ; CONOUT [3724]
            jp fn_hyp_info_sb_bnone                         ; LIST [3725]
            jp fn_hyp_info_sb_bnone                         ; PUNCH [3726]
            jp fn_hyp_info_sb_brdr                          ; READER [3727]
            jp fn_hyp_info_sb_bnone                         ; HOME [3728]
            jp fn_hyp_info_sb_bseld                         ; SELDSK [3729]
            jp fn_hyp_info_sb_bnone                         ; SETTRK [3730]
            jp fn_hyp_info_sb_bnone                         ; SETSEC [3731]
            jp fn_hyp_info_sb_bdma                          ; SETDMA [3732]
            jp fn_hyp_info_sb_bfail                         ; READ [3733]
            jp fn_hyp_info_sb_bfail                         ; WRITE [3734]
            jp fn_hyp_info_sb_blstst                        ; LISTST [3735]
            jp fn_hyp_info_sb_bsectr                        ; SECTRAN [3736]
fn_hyp_info_sb_bboot:		; Hyp.cls 3737
            ld c, 0                             ; the task ends [3738]
            jp fn_hyp_info_sb_start		; Hyp.cls 3739
fn_hyp_info_sb_bconst:		; Hyp.cls 3740
            di		; Hyp.cls 3741
            ld a, (63105)		; Hyp.cls 3742
            or a		; Hyp.cls 3743
            jr z, fn_hyp_info_sb_bc_n		; Hyp.cls 3744
            ld a, #FF		; Hyp.cls 3745
fn_hyp_info_sb_bc_n:		; Hyp.cls 3746
            ei		; Hyp.cls 3747
            ret		; Hyp.cls 3748
fn_hyp_info_sb_bconin:		; Hyp.cls 3749
            di		; Hyp.cls 3750
            call fn_hyp_info_sb_key		; Hyp.cls 3751
            ei		; Hyp.cls 3752
            ret		; Hyp.cls 3753
fn_hyp_info_sb_bconout:		; Hyp.cls 3754
            di		; Hyp.cls 3755
            ld e, c		; Hyp.cls 3756
            call fn_hyp_info_sb_putc		; Hyp.cls 3757
            ei		; Hyp.cls 3758
fn_hyp_info_sb_bnone:		; Hyp.cls 3759
            ret		; Hyp.cls 3760
fn_hyp_info_sb_brdr:		; Hyp.cls 3761
            ld a, #1A		; Hyp.cls 3762
            ret		; Hyp.cls 3763
fn_hyp_info_sb_bseld:		; Hyp.cls 3764
            ld hl, 0		; Hyp.cls 3765
            ret		; Hyp.cls 3766
fn_hyp_info_sb_bdma:		; Hyp.cls 3767
            ld d, b		; Hyp.cls 3768
            ld e, c		; Hyp.cls 3769
            ld c, 26		; Hyp.cls 3770
            jp fn_hyp_info_sb_start		; Hyp.cls 3771
fn_hyp_info_sb_bfail:		; Hyp.cls 3772
            ld a, 1		; Hyp.cls 3773
            ret		; Hyp.cls 3774
fn_hyp_info_sb_blstst:		; Hyp.cls 3775
            ld a, #FF		; Hyp.cls 3776
            ret		; Hyp.cls 3777
fn_hyp_info_sb_bsectr:		; Hyp.cls 3778
            ld h, b		; Hyp.cls 3779
            ld l, c		; Hyp.cls 3780
            ret		; Hyp.cls 3781
; a CPC data format disc's parameters (31) and allocation vector (27): 180 1K blocks, 64
; directory entries in the first two
fn_hyp_info_sb_dpbv:		; Hyp.cls 3784
            dw 36                               ; SPT: 128 byte records a track [3785]
            db 3, 7, 0                          ; BSH, BLM, EXM [3786]
            dw 179, 63                          ; DSM, DRM [3787]
            db #C0, 0                           ; AL0, AL1 [3788]
            dw 16, 0                            ; CKS, OFF [3789]
fn_hyp_info_sb_alvec:		; Hyp.cls 3790
            db #C0		; Hyp.cls 3791
            ds 22		; Hyp.cls 3792
; the start-up: the default FCBs (#005C, #006C) from the command tail (#0080), as the CCP
; makes them - "B:NAME.EXT", * as ?s - then the program at #0100
fn_hyp_info_sb_init:		; Hyp.cls 3795
            ld hl, #005C		; Hyp.cls 3796
            call fn_hyp_info_sb_iclr		; Hyp.cls 3797
            ld hl, #006C		; Hyp.cls 3798
            call fn_hyp_info_sb_iclr		; Hyp.cls 3799
            ld hl, #0081		; Hyp.cls 3800
            ld a, (#0080)		; Hyp.cls 3801
            ld b, a		; Hyp.cls 3802
            ld de, #005C		; Hyp.cls 3803
            call fn_hyp_info_sb_parse		; Hyp.cls 3804
            ld de, #006C		; Hyp.cls 3805
            call fn_hyp_info_sb_parse		; Hyp.cls 3806
            jp #0100		; Hyp.cls 3807
fn_hyp_info_sb_iclr:		; Hyp.cls 3808
            ld (hl), 0		; Hyp.cls 3809
            inc hl		; Hyp.cls 3810
            ld c, 11		; Hyp.cls 3811
fn_hyp_info_sb_ic_sp:		; Hyp.cls 3812
            ld (hl), ' '		; Hyp.cls 3813
            inc hl		; Hyp.cls 3814
            dec c		; Hyp.cls 3815
            jr nz, fn_hyp_info_sb_ic_sp		; Hyp.cls 3816
            ld c, 4		; Hyp.cls 3817
fn_hyp_info_sb_ic_z:		; Hyp.cls 3818
            ld (hl), 0		; Hyp.cls 3819
            inc hl		; Hyp.cls 3820
            dec c		; Hyp.cls 3821
            jr nz, fn_hyp_info_sb_ic_z		; Hyp.cls 3822
            ret		; Hyp.cls 3823
; sb_parse - HL = the tail, B = characters left; DE = an FCB: the next word into it
fn_hyp_info_sb_parse:		; Hyp.cls 3825
            ld a, b		; Hyp.cls 3826
            or a		; Hyp.cls 3827
            ret z		; Hyp.cls 3828
            ld a, (hl)		; Hyp.cls 3829
            cp ' '		; Hyp.cls 3830
            jr nz, fn_hyp_info_sb_p_word		; Hyp.cls 3831
            inc hl		; Hyp.cls 3832
            dec b		; Hyp.cls 3833
            jr fn_hyp_info_sb_parse		; Hyp.cls 3834
fn_hyp_info_sb_p_word:		; Hyp.cls 3835
            ld (fn_hyp_info_sb_pfcb), de		; Hyp.cls 3836
            ld a, b		; Hyp.cls 3837
            cp 2		; Hyp.cls 3838
            jr c, fn_hyp_info_sb_p_name		; Hyp.cls 3839
            inc hl		; Hyp.cls 3840
            ld a, (hl)		; Hyp.cls 3841
            dec hl		; Hyp.cls 3842
            cp ':'		; Hyp.cls 3843
            jr nz, fn_hyp_info_sb_p_name		; Hyp.cls 3844
            ld a, (hl)		; Hyp.cls 3845
            sub '@'		; Hyp.cls 3846
            ld (de), a                          ; its drive [3847]
            inc hl		; Hyp.cls 3848
            inc hl		; Hyp.cls 3849
            dec b		; Hyp.cls 3850
            dec b		; Hyp.cls 3851
fn_hyp_info_sb_p_name:		; Hyp.cls 3852
            inc de		; Hyp.cls 3853
            ld c, 8		; Hyp.cls 3854
            call fn_hyp_info_sb_pfield		; Hyp.cls 3855
            ld a, b		; Hyp.cls 3856
            or a		; Hyp.cls 3857
            ret z		; Hyp.cls 3858
            ld a, (hl)		; Hyp.cls 3859
            cp '.'		; Hyp.cls 3860
            jr nz, fn_hyp_info_sb_p_skip		; Hyp.cls 3861
            inc hl		; Hyp.cls 3862
            dec b		; Hyp.cls 3863
            ld de, (fn_hyp_info_sb_pfcb)		; Hyp.cls 3864
            ld a, e		; Hyp.cls 3865
            add a, 9		; Hyp.cls 3866
            ld e, a		; Hyp.cls 3867
            ld c, 3		; Hyp.cls 3868
            call fn_hyp_info_sb_pfield		; Hyp.cls 3869
fn_hyp_info_sb_p_skip:		; Hyp.cls 3870
            ld a, b                             ; the rest of the word [3871]
            or a		; Hyp.cls 3872
            ret z		; Hyp.cls 3873
            ld a, (hl)		; Hyp.cls 3874
            cp ' '		; Hyp.cls 3875
            ret z		; Hyp.cls 3876
            inc hl		; Hyp.cls 3877
            dec b		; Hyp.cls 3878
            jr fn_hyp_info_sb_p_skip		; Hyp.cls 3879
; sb_pfield - up to C characters into the field at DE, to a "." or a space; * fills it with ?
fn_hyp_info_sb_pfield:		; Hyp.cls 3881
            ld a, b		; Hyp.cls 3882
            or a		; Hyp.cls 3883
            ret z		; Hyp.cls 3884
            ld a, (hl)		; Hyp.cls 3885
            cp ' '		; Hyp.cls 3886
            ret z		; Hyp.cls 3887
            cp '.'		; Hyp.cls 3888
            ret z		; Hyp.cls 3889
            cp '*'		; Hyp.cls 3890
            jr z, fn_hyp_info_sb_pf_star		; Hyp.cls 3891
            inc c		; Hyp.cls 3892
            dec c		; Hyp.cls 3893
            jr z, fn_hyp_info_sb_pf_on                      ; (the field full: the extra left out) [3894]
            ld (de), a		; Hyp.cls 3895
            inc de		; Hyp.cls 3896
            dec c		; Hyp.cls 3897
fn_hyp_info_sb_pf_on:		; Hyp.cls 3898
            inc hl		; Hyp.cls 3899
            dec b		; Hyp.cls 3900
            jr fn_hyp_info_sb_pfield		; Hyp.cls 3901
fn_hyp_info_sb_pf_star:		; Hyp.cls 3902
            inc c		; Hyp.cls 3903
            dec c		; Hyp.cls 3904
            jr z, fn_hyp_info_sb_pf_on		; Hyp.cls 3905
            ld a, '?'		; Hyp.cls 3906
            ld (de), a		; Hyp.cls 3907
            inc de		; Hyp.cls 3908
            dec c		; Hyp.cls 3909
            jr fn_hyp_info_sb_pf_star		; Hyp.cls 3910
fn_hyp_info_sb_pfcb:    dw 0		; Hyp.cls 3911
fn_hyp_info_sb_end:		; Hyp.cls 3912
            ENT		; Hyp.cls 3913
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= 62208 - 61184, "the bank stubs must fit below FONT"		; Hyp.cls 3914
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= #340, "the stubs must leave a program's first stack (#F240-#F2FF) free"		; Hyp.cls 3915
    IFDEF NTC_ZXN		; Hyp.cls 3916
; sb_hin: the hyp->task switch-back receiver, placed below #FFFE in each bank (its own high memory,
; clear of the stub budget). Reached from Run after nextreg #57 maps the task's slot 7 in; it maps
; slots 0-6 to the task too, loads the handed-over result/rclr out of the task's SWAP scratch, then
; lands the task through sb_land. Install copies it in via the window, like the stubs and font.
fn_hyp_info_hi_sw:		; Hyp.cls 3921
            DISP 65488		; Hyp.cls 3922
fn_hyp_info_sb_hin:		; Hyp.cls 3923
            ld a, (63185 + 0)                  ; the task's slot-0 base page [3924]
            ld e, a		; Hyp.cls 3925
            ld bc, #243B                        ; NextReg select port (#253B = value) [3926]
            ld d, #50                           ; slot register 0 [3927]
fn_hyp_info_sb_hin1:		; Hyp.cls 3928
            ld a, d		; Hyp.cls 3929
            out (c), a                          ; select the slot register [3930]
            inc b                               ; #253B [3931]
            out (c), e                          ; = its page (base, base+1, ...) [3932]
            dec b                               ; #243B [3933]
            inc d		; Hyp.cls 3934
            inc e		; Hyp.cls 3935
            ld a, d		; Hyp.cls 3936
            cp #57                              ; slots #50..#56 (0..6)? (slot 7 already mapped by Run) [3937]
            jr nz, fn_hyp_info_sb_hin1		; Hyp.cls 3938
            ld a, (63185 + 2)		; Hyp.cls 3939
            ld e, a                             ; rclr -> E (for sb_land) [3940]
            ld hl, (63185 + 3)                 ; far-call result -> HL [3941]
            ld a, (63185 + 1)                  ; far-call result -> A [3942]
            jp fn_hyp_info_sb_land		; Hyp.cls 3943
fn_hyp_info_sb_hin_end:		; Hyp.cls 3944
            ENT		; Hyp.cls 3945
            ASSERT fn_hyp_info_sb_hin_end - fn_hyp_info_sb_hin <= #FFFE - 65488, "fn_hyp_info_sb_hin must fit below #FFFE"		; Hyp.cls 3946
fn_hyp_info_hi_swe:		; Hyp.cls 3947
    ENDIF		; Hyp.cls 3948
    IFDEF NTC_ZXN		; Hyp.cls 4591
; zxn: the SD card's code (sd_*: in FileShut's block, main RAM - this page code is full) reaches
; this block's names through these (a name with no colon is sjasmplus's, not the block's own)
@g_fl_peek: EQU asm_1_3995_n_fl_peek		; Hyp.cls 4594
@g_fl_poke: EQU asm_1_3995_n_fl_poke		; Hyp.cls 4595
@g_fl_toslot: EQU asm_1_3995_n_fl_toslot		; Hyp.cls 4596
@g_fl_fromslot: EQU asm_1_3995_n_fl_fromslot		; Hyp.cls 4597
@g_fl_ok: EQU asm_1_3995_n_fl_ok		; Hyp.cls 4598
@g_fp_done: EQU asm_1_3995_n_fp_done		; Hyp.cls 4599
@g_fp_sp: EQU asm_1_3995_n_fp_sp		; Hyp.cls 4600
@g_fl_done: EQU asm_1_3995_n_fl_done		; Hyp.cls 4601
@g_fl_srch: EQU asm_1_3995_n_fl_srch		; Hyp.cls 4602
@g_fl_uc_back: EQU asm_1_3995_n_fl_uc_back		; Hyp.cls 4603
@g_fl_uc_get: EQU asm_1_3995_n_fl_uc_get		; Hyp.cls 4604
@g_fl_inopen_a: EQU asm_1_3995_n_fl_inopen_a		; Hyp.cls 4605
@g_fl_rdrec_a: EQU asm_1_3995_n_fl_rdrec_a		; Hyp.cls 4606
@g_fl_rdrec: EQU asm_1_3995_n_fl_rdrec		; Hyp.cls 4607
@g_fl_bufa: dw var_hyp_filecall_buf                ; (where {buf} is: a dw, not an EQU - an EQU to a variable lags a pass) [4608]
@g_fl_arec: EQU asm_1_3995_n_fl_arec		; Hyp.cls 4609
@g_fl_aoff: EQU asm_1_3995_n_fl_aoff		; Hyp.cls 4610
@g_fl_aleft: EQU asm_1_3995_n_fl_aleft		; Hyp.cls 4611
@g_fl_inclose_a: EQU asm_1_3995_n_fl_inclose_a		; Hyp.cls 4612
@g_fl_arc_dir: EQU asm_1_3995_n_fl_arc_dir		; Hyp.cls 4613
@g_fl_mapa: EQU asm_1_3995_n_fl_mapa		; Hyp.cls 4614
@g_fl_name: EQU asm_1_3995_n_fl_name		; Hyp.cls 4615
@g_fl_n: EQU asm_1_3995_n_fl_n		; Hyp.cls 4616
@g_fl_cn: EQU asm_1_3995_n_fl_cn		; Hyp.cls 4617
@g_fl_cnt: EQU asm_1_3995_n_fl_cnt		; Hyp.cls 4618
@g_fl_at: EQU asm_1_3995_n_fl_at		; Hyp.cls 4619
@g_fl_res: EQU asm_1_3995_n_fl_res		; Hyp.cls 4620
@g_fl_slot: EQU asm_1_3995_n_fl_slot		; Hyp.cls 4621
@g_fl_outfcb: EQU asm_1_3995_n_fl_outfcb		; Hyp.cls 4622
@g_fl_outrec: EQU asm_1_3995_n_fl_outrec		; Hyp.cls 4623
@g_fl_yes: EQU asm_1_3995_n_fl_yes		; Hyp.cls 4624
@g_fl_sdf: EQU asm_1_3995_n_fl_sdf		; Hyp.cls 4625
@g_fl_exv: EQU asm_1_3995_n_fl_exv		; Hyp.cls 4626
@g_fl_cjf: EQU asm_1_3995_n_fl_cjf		; Hyp.cls 4627
@g_fl_name_s: EQU asm_1_3995_n_fl_name_s		; Hyp.cls 4628
@g_fl_new_s: EQU asm_1_3995_n_fl_new_s		; Hyp.cls 4629
@g_fl_inname: EQU asm_1_3995_n_fl_inname		; Hyp.cls 4630
@g_FL_UB: EQU asm_1_3995_n_FL_UB		; Hyp.cls 4631
@g_FL_MAP: EQU asm_1_3995_n_FL_MAP		; Hyp.cls 4632
@g_FL_EXK: EQU asm_1_3995_n_FL_EXK		; Hyp.cls 4633
@g_FL_CMAX: EQU asm_1_3995_n_FL_CMAX		; Hyp.cls 4634
    ENDIF		; Hyp.cls 4635
; ---- the page code: in the hypervisor's page (window data), called with it in the window
asm_1_3995_n_fp_start:		; Hyp.cls 4637
            ASSERT asm_1_3995_n_fp_start >= #5300, "FileCall's page code: after the disc buffers and the font"		; Hyp.cls 4638
asm_1_3995_n_fp_go:		; Hyp.cls 4639
            ld (asm_1_3995_n_fp_sp), sp		; Hyp.cls 4640
            ld a, (var_hyp_filecall_f)		; Hyp.cls 4641
            cp 15		; Hyp.cls 4642
            jp z, asm_1_3995_n_fl_open		; Hyp.cls 4643
            cp 16		; Hyp.cls 4644
            jp z, asm_1_3995_n_fl_close		; Hyp.cls 4645
            cp 19		; Hyp.cls 4646
            jp z, asm_1_3995_n_fl_del		; Hyp.cls 4647
            cp 23		; Hyp.cls 4648
            jp z, asm_1_3995_n_fl_ren		; Hyp.cls 4649
            cp 20		; Hyp.cls 4650
            jp z, asm_1_3995_n_fl_rdseq		; Hyp.cls 4651
            cp 33		; Hyp.cls 4652
            jp z, asm_1_3995_n_fl_rdran		; Hyp.cls 4653
            cp 21		; Hyp.cls 4654
            jp z, asm_1_3995_n_fl_write		; Hyp.cls 4655
            cp 34		; Hyp.cls 4656
            jp z, asm_1_3995_n_fl_write		; Hyp.cls 4657
            cp 22		; Hyp.cls 4658
            jp z, asm_1_3995_n_fl_make		; Hyp.cls 4659
            cp 17		; Hyp.cls 4660
            jp z, asm_1_3995_n_fl_srch1		; Hyp.cls 4661
            cp 18		; Hyp.cls 4662
            jp z, asm_1_3995_n_fl_srch		; Hyp.cls 4663
            cp 35		; Hyp.cls 4664
            jp z, asm_1_3995_n_fl_size		; Hyp.cls 4665
            cp 36		; Hyp.cls 4666
            jp z, asm_1_3995_n_fl_setran		; Hyp.cls 4667
            cp 100		; Hyp.cls 4668
            jp z, asm_1_3995_n_fl_hopen		; Hyp.cls 4669
            cp 101		; Hyp.cls 4670
            jp z, asm_1_3995_n_fl_hread		; Hyp.cls 4671
            cp 102		; Hyp.cls 4672
            jp z, asm_1_3995_n_fl_hclose		; Hyp.cls 4673
            cp 103		; Hyp.cls 4674
            jp z, asm_1_3995_n_fl_hload		; Hyp.cls 4675
            cp 30		; Hyp.cls 4676
            jp z, asm_1_3995_n_fl_unicall		; Hyp.cls 4677
            jp asm_1_3995_n_fp_done		; Hyp.cls 4678
; ---- the hypervisor's own reading (RUN, DIR, CD): 100 open the file named at fcb (dma
; characters, main RAM); 101 read dma bytes (128 at most) to buf: how many; 102 close; 103 the
; rest of it into the slot (setting) from address dma, fcb bytes at most: how many. Not while
; a slot reads a file (255)
asm_1_3995_n_fl_hopen:		; Hyp.cls 4683
            ld a, (var_hyp_fin)		; Hyp.cls 4684
            or a		; Hyp.cls 4685
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 4686
            ld de, asm_1_3995_n_fl_name_s + 1		; Hyp.cls 4687
            ld hl, (var_hyp_filecall_fcb)          ; a name with no drive: the hypervisor's drive's path first [4688]
            ld bc, (var_hyp_filecall_dma)          ; when it has one (UniDOS: CD IDE: ...) [4689]
            ld a, ':'		; Hyp.cls 4690
            cpir		; Hyp.cls 4691
            jr z, asm_1_3995_n_fl_ho_nm		; Hyp.cls 4692
            ld a, (var_hyp_hdr)		; Hyp.cls 4693
            call asm_1_3995_n_fl_pfxm		; Hyp.cls 4694
asm_1_3995_n_fl_ho_nm:		; Hyp.cls 4695
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4696
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 4697
            ldir		; Hyp.cls 4698
            call asm_1_3995_n_fl_nlen		; Hyp.cls 4699
            call asm_1_3995_n_fl_inopen		; Hyp.cls 4700
            jr c, asm_1_3995_n_fl_ho_ok		; Hyp.cls 4701
            ld hl, asm_1_3995_n_fl_name_s        ; NAME.CYB not there: with UniDOS NAME.COM instead (RUN - a [4702]
            ld e, (hl)              ; .COM with no entry: UniDOS reads a file with no header to [4703]
            ld d, 0                 ; its real end) [4704]
            add hl, de		; Hyp.cls 4705
            ld a, (hl)		; Hyp.cls 4706
            cp 'B'		; Hyp.cls 4707
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 4708
            ld (hl), 'M'		; Hyp.cls 4709
            dec hl		; Hyp.cls 4710
            ld a, (hl)		; Hyp.cls 4711
            cp 'Y'		; Hyp.cls 4712
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 4713
            ld (hl), 'O'		; Hyp.cls 4714
    IFNDEF NTC_ZXN		; Hyp.cls 4715
            call asm_1_3995_n_fl_uni		; Hyp.cls 4716
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4717
    ENDIF		; Hyp.cls 4718
            call asm_1_3995_n_fl_inopen		; Hyp.cls 4719
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4720
            ld hl, (var_hyp_filecall_fcb)          ; (the caller's name too: NAME.COM) [4721]
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 4722
            add hl, bc		; Hyp.cls 4723
            dec hl		; Hyp.cls 4724
            ld (hl), 'M'		; Hyp.cls 4725
            dec hl		; Hyp.cls 4726
            ld (hl), 'O'		; Hyp.cls 4727
asm_1_3995_n_fl_ho_ok:		; Hyp.cls 4728
            ld a, 99                ; (99: the hypervisor's) [4729]
            ld (var_hyp_fin), a		; Hyp.cls 4730
            jp asm_1_3995_n_fl_ok		; Hyp.cls 4731
asm_1_3995_n_fl_hread:		; Hyp.cls 4732
            ld a, (var_hyp_filecall_dma)		; Hyp.cls 4733
            ld (asm_1_3995_n_fl_n), a		; Hyp.cls 4734
            call asm_1_3995_n_fl_rdrec		; Hyp.cls 4735
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 4736
            jp asm_1_3995_n_fp_done		; Hyp.cls 4737
asm_1_3995_n_fl_hclose:		; Hyp.cls 4738
            ld a, (var_hyp_fin)		; Hyp.cls 4739
            cp 99		; Hyp.cls 4740
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 4741
            call asm_1_3995_n_fl_inclose		; Hyp.cls 4742
            jp asm_1_3995_n_fl_ok		; Hyp.cls 4743
asm_1_3995_n_fl_hload:		; Hyp.cls 4744
            ld hl, 0		; Hyp.cls 4745
            ld (asm_1_3995_n_fl_cnt), hl		; Hyp.cls 4746
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 4747
            ld (asm_1_3995_n_fl_at), hl		; Hyp.cls 4748
asm_1_3995_n_fl_hl_lp:		; Hyp.cls 4749
            ld hl, (var_hyp_filecall_fcb)          ; what is left to load (fcb bytes at most) [4750]
            ld de, (asm_1_3995_n_fl_cnt)		; Hyp.cls 4751
            or a		; Hyp.cls 4752
            sbc hl, de		; Hyp.cls 4753
            jr z, asm_1_3995_n_fl_hl_end		; Hyp.cls 4754
            ld a, h		; Hyp.cls 4755
            or a		; Hyp.cls 4756
            ld a, 128		; Hyp.cls 4757
            jr nz, asm_1_3995_n_fl_hl_n		; Hyp.cls 4758
            ld a, l		; Hyp.cls 4759
            cp 128		; Hyp.cls 4760
            jr c, asm_1_3995_n_fl_hl_n		; Hyp.cls 4761
            ld a, 128		; Hyp.cls 4762
asm_1_3995_n_fl_hl_n:		; Hyp.cls 4763
            ld (asm_1_3995_n_fl_n), a		; Hyp.cls 4764
            ld (asm_1_3995_n_fl_want), a		; Hyp.cls 4765
            call asm_1_3995_n_fl_rdrec           ; a record's worth into buf [4766]
            jr z, asm_1_3995_n_fl_hl_end		; Hyp.cls 4767
            ld b, a		; Hyp.cls 4768
            ld (asm_1_3995_n_fl_want + 1), a		; Hyp.cls 4769
            ld hl, (asm_1_3995_n_fl_cnt)		; Hyp.cls 4770
            ld e, a		; Hyp.cls 4771
            ld d, 0		; Hyp.cls 4772
            add hl, de		; Hyp.cls 4773
            ld (asm_1_3995_n_fl_cnt), hl		; Hyp.cls 4774
            ld hl, (asm_1_3995_n_fl_at)		; Hyp.cls 4775
            ld c, b		; Hyp.cls 4776
            ld b, 0		; Hyp.cls 4777
            call asm_1_3995_n_fl_fits		; Hyp.cls 4778
            jr c, asm_1_3995_n_fl_hl_slow		; Hyp.cls 4779
            push bc		; Hyp.cls 4780
            ld de, (var_hyp_filecall_buf)          ; in one page: one ldir [4781]
            call asm_1_3995_n_fl_toslot		; Hyp.cls 4782
            pop bc		; Hyp.cls 4783
            ld hl, (asm_1_3995_n_fl_at)		; Hyp.cls 4784
            add hl, bc		; Hyp.cls 4785
            jr asm_1_3995_n_fl_hl_put		; Hyp.cls 4786
asm_1_3995_n_fl_hl_slow:		; Hyp.cls 4787
            ld b, c		; Hyp.cls 4788
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4789
asm_1_3995_n_fl_hl_cp:		; Hyp.cls 4790
            ld a, (de)              ; into the slot [4791]
            call asm_1_3995_n_fl_poke		; Hyp.cls 4792
            inc hl		; Hyp.cls 4793
            inc de		; Hyp.cls 4794
            djnz asm_1_3995_n_fl_hl_cp		; Hyp.cls 4795
asm_1_3995_n_fl_hl_put:		; Hyp.cls 4796
            ld (asm_1_3995_n_fl_at), hl		; Hyp.cls 4797
            ld a, (asm_1_3995_n_fl_want)		; Hyp.cls 4798
            ld b, a		; Hyp.cls 4799
            ld a, (asm_1_3995_n_fl_want + 1)		; Hyp.cls 4800
            cp b		; Hyp.cls 4801
            jr z, asm_1_3995_n_fl_hl_lp          ; a whole one: on [4802]
asm_1_3995_n_fl_hl_end:		; Hyp.cls 4803
            ld hl, (asm_1_3995_n_fl_cnt)		; Hyp.cls 4804
            ld (asm_1_3995_n_fl_res16), hl		; Hyp.cls 4805
            ld a, 1		; Hyp.cls 4806
            ld (asm_1_3995_n_fl_r16), a		; Hyp.cls 4807
            jp asm_1_3995_n_fp_done		; Hyp.cls 4808
; ---- 15: open (to read)
asm_1_3995_n_fl_open:		; Hyp.cls 4810
            ld a, (var_hyp_fin)		; Hyp.cls 4811
            or a		; Hyp.cls 4812
            jr z, asm_1_3995_n_fl_op_new		; Hyp.cls 4813
            ld b, a		; Hyp.cls 4814
            ld a, (asm_1_3995_n_fl_slot)		; Hyp.cls 4815
            cp b		; Hyp.cls 4816
            jp nz, asm_1_3995_n_fp_done          ; another slot's being read [4817]
            call asm_1_3995_n_fl_inclose         ; this slot's: CP/M needs no close after reading - this open [4818]
asm_1_3995_n_fl_op_new:                          ; replaces it (Exists opens and leaves it) [4819]
            call asm_1_3995_n_fl_name		; Hyp.cls 4820
            call asm_1_3995_n_fl_inopen		; Hyp.cls 4821
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4822
            ld hl, asm_1_3995_n_fl_name_s        ; kept, to open it again (33 going back) [4823]
            ld de, asm_1_3995_n_fl_inname		; Hyp.cls 4824
            ld bc, asm_1_3995_n_FL_NL		; Hyp.cls 4825
            ldir		; Hyp.cls 4826
            ld a, (asm_1_3995_n_fl_slot)		; Hyp.cls 4827
            ld (var_hyp_fin), a		; Hyp.cls 4828
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4829
            ld (asm_1_3995_n_fl_infcb), hl		; Hyp.cls 4830
            ld a, 1		; Hyp.cls 4831
            ld (asm_1_3995_n_fl_infcb + 2), a		; Hyp.cls 4832
            ld hl, 0		; Hyp.cls 4833
            ld (asm_1_3995_n_fl_inrec), hl		; Hyp.cls 4834
            jp asm_1_3995_n_fl_ok		; Hyp.cls 4835
; ---- 22: make (a new file, to write)
asm_1_3995_n_fl_make:		; Hyp.cls 4837
    IFDEF NTC_ZXN		; Hyp.cls 4838
            jp sd_h_make            ; zxn: the SD card's (the boot archive is read only: 255) [4839]
    ENDIF		; Hyp.cls 4840
            ld a, (var_hyp_fout)		; Hyp.cls 4841
            or a		; Hyp.cls 4842
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 4843
            call asm_1_3995_n_fl_name		; Hyp.cls 4844
            call asm_1_3995_n_fl_plain		; Hyp.cls 4845
            ld hl, asm_1_3995_n_fl_name_s + 1		; Hyp.cls 4846
            ld a, (asm_1_3995_n_fl_name_s)		; Hyp.cls 4847
            ld b, a		; Hyp.cls 4848
            ld de, #4800		; Hyp.cls 4849
            call #BC8C              ; CAS OUT OPEN [4850]
            di		; Hyp.cls 4851
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4852
            ld a, (asm_1_3995_n_fl_slot)		; Hyp.cls 4853
            ld (var_hyp_fout), a		; Hyp.cls 4854
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4855
            ld (asm_1_3995_n_fl_outfcb), hl		; Hyp.cls 4856
            ld a, 1		; Hyp.cls 4857
            ld (asm_1_3995_n_fl_outfcb + 2), a		; Hyp.cls 4858
            ld hl, 0		; Hyp.cls 4859
            ld (asm_1_3995_n_fl_outrec), hl		; Hyp.cls 4860
            jp asm_1_3995_n_fl_ok		; Hyp.cls 4861
; ---- 16: close
asm_1_3995_n_fl_close:		; Hyp.cls 4863
            call asm_1_3995_n_fl_isin		; Hyp.cls 4864
            jr nz, asm_1_3995_n_fl_cl_out		; Hyp.cls 4865
            call asm_1_3995_n_fl_inclose		; Hyp.cls 4866
            jp asm_1_3995_n_fl_ok		; Hyp.cls 4867
asm_1_3995_n_fl_cl_out:		; Hyp.cls 4868
            call asm_1_3995_n_fl_isout		; Hyp.cls 4869
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 4870
            xor a		; Hyp.cls 4871
            ld (var_hyp_fout), a		; Hyp.cls 4872
    IFDEF NTC_ZXN		; Hyp.cls 4873
            jp sd_h_clout		; Hyp.cls 4874
    ELSE		; Hyp.cls 4875
            call asm_1_3995_n_fl_plain		; Hyp.cls 4876
            call #BC8F              ; CAS OUT CLOSE [4877]
            di		; Hyp.cls 4878
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4879
    ENDIF		; Hyp.cls 4880
            jp asm_1_3995_n_fl_ok		; Hyp.cls 4881
; ---- 19: delete (|ERA, "name")
asm_1_3995_n_fl_del:		; Hyp.cls 4883
            call asm_1_3995_n_fl_name		; Hyp.cls 4884
    IFDEF NTC_ZXN		; Hyp.cls 4885
            jp sd_h_del             ; zxn: the SD card's (the boot archive is read only: 255) [4886]
    ENDIF		; Hyp.cls 4887
            call asm_1_3995_n_fl_plain		; Hyp.cls 4888
            ld hl, asm_1_3995_n_fl_name_s + 1		; Hyp.cls 4889
            ld (asm_1_3995_n_fl_desc + 1), hl		; Hyp.cls 4890
            ld a, (asm_1_3995_n_fl_name_s)		; Hyp.cls 4891
            ld (asm_1_3995_n_fl_desc), a		; Hyp.cls 4892
            ld hl, asm_1_3995_n_fl_yes           ; (UniDOS asks before it deletes a folder - all it holds too -, [4893]
            ld a, (hl)              ; a read-only or a hidden file: KM WAIT CHAR, its text unseen, [4894]
            ld (hl), 0              ; the VDU off. KM CHAR RETURN: the answer waiting for it - N, [4895]
            or a                    ; so a CP/M program's delete never takes a folder; Y only after [4896]
            ld a, 'N'               ; BDOS 30 op 8, RMDIR's, for its empty folder) [4897]
            jr z, asm_1_3995_n_fl_del_n		; Hyp.cls 4898
            ld a, 'Y'		; Hyp.cls 4899
asm_1_3995_n_fl_del_n:		; Hyp.cls 4900
            call #BB0C		; Hyp.cls 4901
            ld hl, asm_1_3995_n_fl_era           ; KL FIND COMMAND; KM READ CHAR after [4902]
            call #BCD4              ; takes the answer back when nothing asked [4903]
            di		; Hyp.cls 4904
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4905
            ld ix, asm_1_3995_n_fl_par		; Hyp.cls 4906
            ld a, 1                 ; one parameter: the string [4907]
            call #001B              ; KL FAR PCALL [4908]
            call #BB09              ; KM READ CHAR (interrupts: off again in fl_done) [4909]
            jp asm_1_3995_n_fl_ok		; Hyp.cls 4910
; ---- 23: rename (the disc ROM's |REN, "new", "old"): the old name at FCB 0-11, the new
; at 16-27 (its drive 0: the old one's)
asm_1_3995_n_fl_ren:		; Hyp.cls 4913
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4914
            call asm_1_3995_n_fl_peek		; Hyp.cls 4915
            ld (asm_1_3995_n_fl_dfl), a		; Hyp.cls 4916
            ld de, 16		; Hyp.cls 4917
            add hl, de		; Hyp.cls 4918
            call asm_1_3995_n_fl_namehl          ; the new name [4919]
            xor a		; Hyp.cls 4920
            ld (asm_1_3995_n_fl_dfl), a		; Hyp.cls 4921
            ld hl, asm_1_3995_n_fl_name_s		; Hyp.cls 4922
            ld de, asm_1_3995_n_fl_new_s		; Hyp.cls 4923
            ld bc, asm_1_3995_n_FL_NL		; Hyp.cls 4924
            ldir		; Hyp.cls 4925
            call asm_1_3995_n_fl_name            ; the old one [4926]
    IFDEF NTC_ZXN		; Hyp.cls 4927
            jp sd_h_ren             ; zxn: the SD card's (the boot archive is read only: 255) [4928]
    ENDIF		; Hyp.cls 4929
            call asm_1_3995_n_fl_plain		; Hyp.cls 4930
            ld hl, asm_1_3995_n_fl_name_s + 1		; Hyp.cls 4931
            ld (asm_1_3995_n_fl_desc + 1), hl		; Hyp.cls 4932
            ld a, (asm_1_3995_n_fl_name_s)		; Hyp.cls 4933
            ld (asm_1_3995_n_fl_desc), a		; Hyp.cls 4934
            ld hl, asm_1_3995_n_fl_new_s + 1		; Hyp.cls 4935
            ld (asm_1_3995_n_fl_desc2 + 1), hl		; Hyp.cls 4936
            ld a, (asm_1_3995_n_fl_new_s)		; Hyp.cls 4937
            ld (asm_1_3995_n_fl_desc2), a		; Hyp.cls 4938
            ld hl, asm_1_3995_n_fl_rencmd		; Hyp.cls 4939
            call #BCD4              ; KL FIND COMMAND [4940]
            di		; Hyp.cls 4941
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4942
            ld ix, asm_1_3995_n_fl_par2          ; IX+0: the last parameter (the old name), IX+2: the new [4943]
            ld a, 2		; Hyp.cls 4944
            call #001B              ; KL FAR PCALL [4945]
            jp asm_1_3995_n_fl_ok              ; (interrupts: off again in fl_done) [4946]
; ---- 33: read record r0-r1: on to it (from the start again if it is behind)
asm_1_3995_n_fl_rdran:		; Hyp.cls 4948
            call asm_1_3995_n_fl_isin		; Hyp.cls 4949
            jp nz, asm_1_3995_n_fl_rdout		; Hyp.cls 4950
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4951
            ld de, 33		; Hyp.cls 4952
            add hl, de		; Hyp.cls 4953
            call asm_1_3995_n_fl_peek		; Hyp.cls 4954
            ld e, a		; Hyp.cls 4955
            inc hl		; Hyp.cls 4956
            call asm_1_3995_n_fl_peek		; Hyp.cls 4957
            ld d, a		; Hyp.cls 4958
            ld (asm_1_3995_n_fl_want), de		; Hyp.cls 4959
            ld hl, (asm_1_3995_n_fl_inrec)		; Hyp.cls 4960
            or a		; Hyp.cls 4961
            sbc hl, de		; Hyp.cls 4962
            jr c, asm_1_3995_n_fl_rr_on		; Hyp.cls 4963
            jr z, asm_1_3995_n_fl_rr_on		; Hyp.cls 4964
            call asm_1_3995_n_fl_inclose         ; behind: open it again [4965]
            ld hl, asm_1_3995_n_fl_inname		; Hyp.cls 4966
            ld de, asm_1_3995_n_fl_name_s		; Hyp.cls 4967
            ld bc, asm_1_3995_n_FL_NL		; Hyp.cls 4968
            ldir		; Hyp.cls 4969
            call asm_1_3995_n_fl_inopen		; Hyp.cls 4970
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 4971
            ld a, (asm_1_3995_n_fl_slot)		; Hyp.cls 4972
            ld (var_hyp_fin), a		; Hyp.cls 4973
            ld hl, 0		; Hyp.cls 4974
            ld (asm_1_3995_n_fl_inrec), hl		; Hyp.cls 4975
asm_1_3995_n_fl_rr_on:		; Hyp.cls 4976
            ld hl, (asm_1_3995_n_fl_inrec)		; Hyp.cls 4977
            ld de, (asm_1_3995_n_fl_want)		; Hyp.cls 4978
            or a		; Hyp.cls 4979
            sbc hl, de		; Hyp.cls 4980
            jr nc, asm_1_3995_n_fl_rdseq		; Hyp.cls 4981
            call asm_1_3995_n_fl_rdrec		; Hyp.cls 4982
            jp z, asm_1_3995_n_fl_eof		; Hyp.cls 4983
            ld hl, (asm_1_3995_n_fl_inrec)		; Hyp.cls 4984
            inc hl		; Hyp.cls 4985
            ld (asm_1_3995_n_fl_inrec), hl		; Hyp.cls 4986
            jr asm_1_3995_n_fl_rr_on		; Hyp.cls 4987
; ---- 20: read the next record
asm_1_3995_n_fl_rdseq:		; Hyp.cls 4989
            call asm_1_3995_n_fl_isin		; Hyp.cls 4990
            jr nz, asm_1_3995_n_fl_rdout		; Hyp.cls 4991
            call asm_1_3995_n_fl_rdrec		; Hyp.cls 4992
            jr z, asm_1_3995_n_fl_eof		; Hyp.cls 4993
            ex de, hl		; Hyp.cls 4994
            ld hl, (asm_1_3995_n_fl_inrec)		; Hyp.cls 4995
            inc hl		; Hyp.cls 4996
            ld (asm_1_3995_n_fl_inrec), hl		; Hyp.cls 4997
            ex de, hl		; Hyp.cls 4998
            ld b, a                 ; the record padded with #1A [4999]
            ld a, 128		; Hyp.cls 5000
            sub b		; Hyp.cls 5001
            jr z, asm_1_3995_n_fl_rd_put		; Hyp.cls 5002
            ld b, a		; Hyp.cls 5003
            ld a, #1A		; Hyp.cls 5004
asm_1_3995_n_fl_rd_pad:		; Hyp.cls 5005
            ld (hl), a		; Hyp.cls 5006
            inc hl		; Hyp.cls 5007
            djnz asm_1_3995_n_fl_rd_pad		; Hyp.cls 5008
asm_1_3995_n_fl_rd_put:		; Hyp.cls 5009
            ld hl, (var_hyp_filecall_dma)          ; into the slot's DMA: in one page, one ldir [5010]
            ld bc, 128		; Hyp.cls 5011
            call asm_1_3995_n_fl_fits		; Hyp.cls 5012
            jr c, asm_1_3995_n_fl_rd_slow		; Hyp.cls 5013
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5014
            call asm_1_3995_n_fl_toslot		; Hyp.cls 5015
            jp asm_1_3995_n_fl_ok		; Hyp.cls 5016
asm_1_3995_n_fl_rd_slow:                         ; (across two pages: a byte at a time) [5017]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5018
            ld de, (var_hyp_filecall_dma)		; Hyp.cls 5019
            ld b, 128		; Hyp.cls 5020
asm_1_3995_n_fl_rd_cp:		; Hyp.cls 5021
            ld a, (hl)		; Hyp.cls 5022
            ex de, hl		; Hyp.cls 5023
            call asm_1_3995_n_fl_poke		; Hyp.cls 5024
            ex de, hl		; Hyp.cls 5025
            inc hl		; Hyp.cls 5026
            inc de		; Hyp.cls 5027
            djnz asm_1_3995_n_fl_rd_cp		; Hyp.cls 5028
            jp asm_1_3995_n_fl_ok		; Hyp.cls 5029
asm_1_3995_n_fl_rdout:		; Hyp.cls 5030
            call asm_1_3995_n_fl_isout           ; a file being written: nothing to read back [5031]
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 5032
asm_1_3995_n_fl_eof:		; Hyp.cls 5033
            ld a, 1		; Hyp.cls 5034
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 5035
            jp asm_1_3995_n_fp_done		; Hyp.cls 5036
; ---- 21 / 34: write the next record
asm_1_3995_n_fl_write:		; Hyp.cls 5038
            call asm_1_3995_n_fl_isout		; Hyp.cls 5039
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 5040
            ld hl, (var_hyp_filecall_dma)          ; the slot's DMA into buf [5041]
            ld bc, 128		; Hyp.cls 5042
            call asm_1_3995_n_fl_fits		; Hyp.cls 5043
            jr c, asm_1_3995_n_fl_wr_slow		; Hyp.cls 5044
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5045
            call asm_1_3995_n_fl_fromslot		; Hyp.cls 5046
            jr asm_1_3995_n_fl_wr_got		; Hyp.cls 5047
asm_1_3995_n_fl_wr_slow:		; Hyp.cls 5048
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5049
            ld b, 128		; Hyp.cls 5050
asm_1_3995_n_fl_wr_cp:		; Hyp.cls 5051
            call asm_1_3995_n_fl_peek		; Hyp.cls 5052
            ld (de), a		; Hyp.cls 5053
            inc hl		; Hyp.cls 5054
            inc de		; Hyp.cls 5055
            djnz asm_1_3995_n_fl_wr_cp		; Hyp.cls 5056
asm_1_3995_n_fl_wr_got:		; Hyp.cls 5057
    IFDEF NTC_ZXN		; Hyp.cls 5058
            jp sd_h_write           ; zxn: buf to the SD card's file [5059]
    ENDIF		; Hyp.cls 5060
            call asm_1_3995_n_fl_plain		; Hyp.cls 5061
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5062
            ld b, 128		; Hyp.cls 5063
asm_1_3995_n_fl_wr_lp:		; Hyp.cls 5064
            ld a, (hl)		; Hyp.cls 5065
            push bc		; Hyp.cls 5066
            push hl		; Hyp.cls 5067
            call #BC95              ; CAS OUT CHAR [5068]
            di		; Hyp.cls 5069
            pop hl		; Hyp.cls 5070
            pop bc		; Hyp.cls 5071
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5072
            inc hl		; Hyp.cls 5073
            djnz asm_1_3995_n_fl_wr_lp		; Hyp.cls 5074
            ld hl, (asm_1_3995_n_fl_outrec)		; Hyp.cls 5075
            inc hl		; Hyp.cls 5076
            ld (asm_1_3995_n_fl_outrec), hl		; Hyp.cls 5077
            jp asm_1_3995_n_fl_ok		; Hyp.cls 5078
; ---- 35: the file's size in records (r0-r2): counted, reading it through. The file this slot
; is reading is opened again after, at its record; another slot's being read: 255
asm_1_3995_n_fl_size:		; Hyp.cls 5081
            ld a, (var_hyp_fin)		; Hyp.cls 5082
            or a		; Hyp.cls 5083
            jr z, asm_1_3995_n_fl_sz_free		; Hyp.cls 5084
            ld b, a		; Hyp.cls 5085
            ld a, (asm_1_3995_n_fl_slot)		; Hyp.cls 5086
            cp b		; Hyp.cls 5087
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 5088
            call asm_1_3995_n_fl_inclose		; Hyp.cls 5089
            ld a, 1		; Hyp.cls 5090
asm_1_3995_n_fl_sz_free:		; Hyp.cls 5091
            ld (asm_1_3995_n_fl_had), a		; Hyp.cls 5092
            call asm_1_3995_n_fl_name		; Hyp.cls 5093
            call asm_1_3995_n_fl_inopen		; Hyp.cls 5094
            jr nc, asm_1_3995_n_fl_sz_back		; Hyp.cls 5095
            ld hl, 0		; Hyp.cls 5096
            ld (asm_1_3995_n_fl_cnt), hl		; Hyp.cls 5097
asm_1_3995_n_fl_sz_lp:		; Hyp.cls 5098
            call asm_1_3995_n_fl_rdrec		; Hyp.cls 5099
            jr z, asm_1_3995_n_fl_sz_end		; Hyp.cls 5100
            ld hl, (asm_1_3995_n_fl_cnt)		; Hyp.cls 5101
            inc hl		; Hyp.cls 5102
            ld (asm_1_3995_n_fl_cnt), hl		; Hyp.cls 5103
            cp 128		; Hyp.cls 5104
            jr z, asm_1_3995_n_fl_sz_lp		; Hyp.cls 5105
asm_1_3995_n_fl_sz_end:		; Hyp.cls 5106
            call asm_1_3995_n_fl_inclose		; Hyp.cls 5107
            ld hl, (asm_1_3995_n_fl_cnt)		; Hyp.cls 5108
            call asm_1_3995_n_fl_ranput		; Hyp.cls 5109
            xor a		; Hyp.cls 5110
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 5111
asm_1_3995_n_fl_sz_back:		; Hyp.cls 5112
            ld a, (asm_1_3995_n_fl_had)		; Hyp.cls 5113
            or a		; Hyp.cls 5114
            jp z, asm_1_3995_n_fp_done		; Hyp.cls 5115
            ld hl, asm_1_3995_n_fl_inname        ; the slot's read file again, on to its record [5116]
            ld de, asm_1_3995_n_fl_name_s		; Hyp.cls 5117
            ld bc, asm_1_3995_n_FL_NL		; Hyp.cls 5118
            ldir		; Hyp.cls 5119
            call asm_1_3995_n_fl_inopen		; Hyp.cls 5120
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5121
            ld a, (asm_1_3995_n_fl_slot)		; Hyp.cls 5122
            ld (var_hyp_fin), a		; Hyp.cls 5123
            ld hl, (asm_1_3995_n_fl_inrec)		; Hyp.cls 5124
asm_1_3995_n_fl_sz_skip:		; Hyp.cls 5125
            ld a, h		; Hyp.cls 5126
            or l		; Hyp.cls 5127
            jp z, asm_1_3995_n_fp_done		; Hyp.cls 5128
            push hl		; Hyp.cls 5129
            call asm_1_3995_n_fl_rdrec		; Hyp.cls 5130
            pop hl		; Hyp.cls 5131
            dec hl		; Hyp.cls 5132
            jr asm_1_3995_n_fl_sz_skip		; Hyp.cls 5133
    IFDEF NTC_ZXN		; Hyp.cls 5134
; zxn: #5B00-#5CFF kept as scratch - the 48K ROM and the DOS keep their system variables there
; (BANKM #5B5C, BANK678 #5B67; the interrupt handler's KSTATE, LAST_K, FLAGS, FRAMES at #5C00-
; #5C7B), and this page is in the window during an esxDOS call (sd_x)
            ASSERT $ <= #5B00, "the page code up to asm_1_3995_n_fl_setran must end below #5B00 (asm_1_3995_n_fl_sysv)"		; Hyp.cls 5138
            ds #5B00 - $		; Hyp.cls 5139
asm_1_3995_n_fl_sysv:    ds #200		; Hyp.cls 5140
    ENDIF		; Hyp.cls 5141
; ---- 36: set the random record (r0-r2) from where the file is: the next record read or
; written; a file not open here: from the FCB's extent and record (ex * 128 + cr)
asm_1_3995_n_fl_setran:		; Hyp.cls 5144
            call asm_1_3995_n_fl_isin		; Hyp.cls 5145
            ld hl, (asm_1_3995_n_fl_inrec)		; Hyp.cls 5146
            jr z, asm_1_3995_n_fl_sr_put		; Hyp.cls 5147
            call asm_1_3995_n_fl_isout		; Hyp.cls 5148
            ld hl, (asm_1_3995_n_fl_outrec)		; Hyp.cls 5149
            jr z, asm_1_3995_n_fl_sr_put		; Hyp.cls 5150
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5151
            ld de, 32		; Hyp.cls 5152
            add hl, de		; Hyp.cls 5153
            call asm_1_3995_n_fl_peek            ; cr [5154]
            ld e, a		; Hyp.cls 5155
            ld bc, -20		; Hyp.cls 5156
            add hl, bc		; Hyp.cls 5157
            call asm_1_3995_n_fl_peek            ; ex [5158]
            ld h, a		; Hyp.cls 5159
            srl h		; Hyp.cls 5160
            ld a, e		; Hyp.cls 5161
            jr nc, asm_1_3995_n_fl_sr_lo		; Hyp.cls 5162
            or #80		; Hyp.cls 5163
asm_1_3995_n_fl_sr_lo:		; Hyp.cls 5164
            ld l, a		; Hyp.cls 5165
asm_1_3995_n_fl_sr_put:		; Hyp.cls 5166
            call asm_1_3995_n_fl_ranput		; Hyp.cls 5167
            jp asm_1_3995_n_fl_ok		; Hyp.cls 5168
; ---- 17 / 18: search the folder (UniDOS: the FCB's drive's, else the slot's) for BDOS 17's
; name ("?" any character; kept at SRCH in the bank, SRCH + 12 the entries passed - 18 goes on
; from there): the next one, as a CP/M directory entry at the DMA (its record count from its
; length, 128 at most). 17 examines the folder (Ctrl J) into the hypervisor's page (#6000-#7BFF:
; 112 entries at most), then 17 and 18 look there. No UniDOS (or an AMSDOS floppy): none (255)
asm_1_3995_n_fl_srch1:		; Hyp.cls 5174
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5175
            ld de, 63216		; Hyp.cls 5176
            ld b, 12		; Hyp.cls 5177
asm_1_3995_n_fl_s1_lp:		; Hyp.cls 5178
            call asm_1_3995_n_fl_peek		; Hyp.cls 5179
            ex de, hl		; Hyp.cls 5180
            call asm_1_3995_n_fl_poke		; Hyp.cls 5181
            ex de, hl		; Hyp.cls 5182
            inc hl		; Hyp.cls 5183
            inc de		; Hyp.cls 5184
            djnz asm_1_3995_n_fl_s1_lp		; Hyp.cls 5185
            ex de, hl		; Hyp.cls 5186
            xor a		; Hyp.cls 5187
            call asm_1_3995_n_fl_poke            ; none passed [5188]
            xor a		; Hyp.cls 5189
            ld (asm_1_3995_n_fl_cn), a		; Hyp.cls 5190
            ld hl, #6000		; Hyp.cls 5191
            ld (asm_1_3995_n_fl_at), hl		; Hyp.cls 5192
            ld de, asm_1_3995_n_fl_name_s + 1    ; "B:" (or B's path) [5193]
            ld hl, 63216		; Hyp.cls 5194
            call asm_1_3995_n_fl_peek		; Hyp.cls 5195
            or a		; Hyp.cls 5196
            jr z, asm_1_3995_n_fl_s_own		; Hyp.cls 5197
            add a, 64		; Hyp.cls 5198
            jr asm_1_3995_n_fl_s_drv		; Hyp.cls 5199
asm_1_3995_n_fl_s_own:		; Hyp.cls 5200
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 5201
            or a		; Hyp.cls 5202
            jr z, asm_1_3995_n_fl_s_nod		; Hyp.cls 5203
asm_1_3995_n_fl_s_drv:		; Hyp.cls 5204
            call asm_1_3995_n_fl_pfx		; Hyp.cls 5205
asm_1_3995_n_fl_s_nod:		; Hyp.cls 5206
    IFDEF NTC_ZXN		; Hyp.cls 5207
            jp sd_h_srch1           ; zxn: the folder (the SD card's, else the boot archive's) into the cache [5208]
    ENDIF		; Hyp.cls 5209
; UniDOS: the directory itself (Ctrl J examine), its files into the cache - no file opened (so
; not held up by another slot's reading)
    IFNDEF NTC_ZXN		; Hyp.cls 5212
            push de		; Hyp.cls 5213
            call asm_1_3995_n_fl_exdir		; Hyp.cls 5214
            pop de		; Hyp.cls 5215
            jp nz, asm_1_3995_n_fp_done          ; (none to list: no UniDOS, an AMSDOS floppy - 255) [5216]
asm_1_3995_n_fl_sx_lp:		; Hyp.cls 5217
            ld hl, (asm_1_3995_n_fl_at)		; Hyp.cls 5218
            inc hl                  ; (the name straight into the entry) [5219]
            ld ix, asm_1_3995_n_FL_DATE		; Hyp.cls 5220
            ld c, 13                ; examine next [5221]
            call asm_1_3995_n_fl_cjc		; Hyp.cls 5222
            jr nc, asm_1_3995_n_fl_sx_end		; Hyp.cls 5223
            jr nz, asm_1_3995_n_fl_sx_end		; Hyp.cls 5224
            bit 4, a		; Hyp.cls 5225
            jr nz, asm_1_3995_n_fl_sx_lp         ; (a folder: not for CP/M) [5226]
            ld hl, (asm_1_3995_n_fl_at)		; Hyp.cls 5227
            ld (hl), 1              ; in use [5228]
            ld a, b		; Hyp.cls 5229
            or c		; Hyp.cls 5230
            jr z, asm_1_3995_n_fl_sx_sz		; Hyp.cls 5231
            ld de, #FFFF            ; (64K or more) [5232]
asm_1_3995_n_fl_sx_sz:		; Hyp.cls 5233
            ld bc, 12		; Hyp.cls 5234
            add hl, bc		; Hyp.cls 5235
            ld (hl), b              ; kind, flags 0 [5236]
            inc hl		; Hyp.cls 5237
            ld (hl), b		; Hyp.cls 5238
            inc hl		; Hyp.cls 5239
            ld (hl), e              ; its length [5240]
            inc hl		; Hyp.cls 5241
            ld (hl), d		; Hyp.cls 5242
            ld hl, (asm_1_3995_n_fl_at)		; Hyp.cls 5243
            ld bc, 64		; Hyp.cls 5244
            add hl, bc		; Hyp.cls 5245
            ld (asm_1_3995_n_fl_at), hl		; Hyp.cls 5246
            ld hl, asm_1_3995_n_fl_cn		; Hyp.cls 5247
            inc (hl)		; Hyp.cls 5248
            ld a, (hl)		; Hyp.cls 5249
            cp asm_1_3995_n_FL_CMAX		; Hyp.cls 5250
            jr c, asm_1_3995_n_fl_sx_lp		; Hyp.cls 5251
asm_1_3995_n_fl_sx_end:		; Hyp.cls 5252
            jp asm_1_3995_n_fl_srch		; Hyp.cls 5253
    ENDIF		; Hyp.cls 5254
    IFDEF NTC_ZXN		; Hyp.cls 5255
; fl_arc_dir - the archive's entries into the search's cache (#6000: 64 bytes each - 1, the name
; 8 + 3, 0, 0, the length as a word; FL_CMAX at most): fl_cn how many, for fl_srch (17 / 18)
asm_1_3995_n_fl_arc_dir:		; Hyp.cls 5258
            xor a		; Hyp.cls 5259
            ld (asm_1_3995_n_fl_cn), a		; Hyp.cls 5260
            ld hl, #6000		; Hyp.cls 5261
            ld (asm_1_3995_n_fl_at), hl		; Hyp.cls 5262
            ld hl, 0		; Hyp.cls 5263
            call asm_1_3995_n_fl_arc_pg          ; the directory: HL = #C000 [5264]
            ld de, 4		; Hyp.cls 5265
            add hl, de		; Hyp.cls 5266
            ld e, (hl)		; Hyp.cls 5267
            inc hl		; Hyp.cls 5268
            ld d, (hl)              ; DE = the entries [5269]
            ld bc, 0                ; BC = this entry [5270]
asm_1_3995_n_fl_ad_lp:		; Hyp.cls 5271
            ld a, c		; Hyp.cls 5272
            cp e		; Hyp.cls 5273
            ld a, b		; Hyp.cls 5274
            sbc a, d		; Hyp.cls 5275
            jr nc, asm_1_3995_n_fl_ad_end		; Hyp.cls 5276
            ld a, (asm_1_3995_n_fl_cn)		; Hyp.cls 5277
            cp asm_1_3995_n_FL_CMAX		; Hyp.cls 5278
            jr nc, asm_1_3995_n_fl_ad_end		; Hyp.cls 5279
            push bc		; Hyp.cls 5280
            push de		; Hyp.cls 5281
            inc bc                  ; the entry's record: (n + 1) / 8, in it ((n + 1) and 7) * 16 [5282]
            ld h, b		; Hyp.cls 5283
            ld l, c		; Hyp.cls 5284
            srl h		; Hyp.cls 5285
            rr l		; Hyp.cls 5286
            srl h		; Hyp.cls 5287
            rr l		; Hyp.cls 5288
            srl h		; Hyp.cls 5289
            rr l		; Hyp.cls 5290
            call asm_1_3995_n_fl_arc_pg		; Hyp.cls 5291
            ld a, c		; Hyp.cls 5292
            and 7		; Hyp.cls 5293
            add a, a		; Hyp.cls 5294
            add a, a		; Hyp.cls 5295
            add a, a		; Hyp.cls 5296
            add a, a		; Hyp.cls 5297
            add a, l		; Hyp.cls 5298
            ld l, a		; Hyp.cls 5299
            ld de, (asm_1_3995_n_fl_at)		; Hyp.cls 5300
            ld a, 1		; Hyp.cls 5301
            ld (de), a              ; in use [5302]
            inc de		; Hyp.cls 5303
            ld bc, 11		; Hyp.cls 5304
            ldir                    ; the name [5305]
            ex de, hl		; Hyp.cls 5306
            ld (hl), 0              ; kind, flags [5307]
            inc hl		; Hyp.cls 5308
            ld (hl), 0		; Hyp.cls 5309
            inc hl		; Hyp.cls 5310
            ex de, hl		; Hyp.cls 5311
            ld a, (hl)              ; the length: a word (65535 from 64K) [5312]
            inc hl		; Hyp.cls 5313
            ld c, (hl)		; Hyp.cls 5314
            inc hl		; Hyp.cls 5315
            ld b, (hl)		; Hyp.cls 5316
            ld l, a		; Hyp.cls 5317
            ld h, c		; Hyp.cls 5318
            ld a, b		; Hyp.cls 5319
            or a		; Hyp.cls 5320
            jr z, asm_1_3995_n_fl_ad_ln		; Hyp.cls 5321
            ld hl, 65535		; Hyp.cls 5322
asm_1_3995_n_fl_ad_ln:		; Hyp.cls 5323
            ex de, hl		; Hyp.cls 5324
            ld (hl), e		; Hyp.cls 5325
            inc hl		; Hyp.cls 5326
            ld (hl), d		; Hyp.cls 5327
            ld hl, (asm_1_3995_n_fl_at)		; Hyp.cls 5328
            ld bc, 64		; Hyp.cls 5329
            add hl, bc		; Hyp.cls 5330
            ld (asm_1_3995_n_fl_at), hl		; Hyp.cls 5331
            ld hl, asm_1_3995_n_fl_cn		; Hyp.cls 5332
            inc (hl)		; Hyp.cls 5333
            pop de		; Hyp.cls 5334
            pop bc		; Hyp.cls 5335
            inc bc		; Hyp.cls 5336
            jr asm_1_3995_n_fl_ad_lp		; Hyp.cls 5337
asm_1_3995_n_fl_ad_end:		; Hyp.cls 5338
            jp asm_1_3995_n_fl_arc_off		; Hyp.cls 5339
    ENDIF		; Hyp.cls 5340
asm_1_3995_n_fl_srch:		; Hyp.cls 5341
            ld hl, 63216 + 12		; Hyp.cls 5342
            call asm_1_3995_n_fl_peek		; Hyp.cls 5343
            ld (asm_1_3995_n_fl_skip), a		; Hyp.cls 5344
            xor a		; Hyp.cls 5345
            ld (asm_1_3995_n_fl_k), a		; Hyp.cls 5346
asm_1_3995_n_fl_s_lp:		; Hyp.cls 5347
            ld a, (asm_1_3995_n_fl_cn)           ; the next entry, from the cache [5348]
            ld b, a		; Hyp.cls 5349
            ld a, (asm_1_3995_n_fl_k)		; Hyp.cls 5350
            cp b		; Hyp.cls 5351
            jp nc, asm_1_3995_n_fp_done          ; (none: 255) [5352]
            ld l, a		; Hyp.cls 5353
            ld h, 0		; Hyp.cls 5354
            add hl, hl		; Hyp.cls 5355
            add hl, hl		; Hyp.cls 5356
            add hl, hl		; Hyp.cls 5357
            add hl, hl		; Hyp.cls 5358
            add hl, hl		; Hyp.cls 5359
            add hl, hl		; Hyp.cls 5360
            ld de, #6000		; Hyp.cls 5361
            add hl, de		; Hyp.cls 5362
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5363
            ld bc, 64		; Hyp.cls 5364
            ldir		; Hyp.cls 5365
            ld hl, asm_1_3995_n_fl_k		; Hyp.cls 5366
            inc (hl)		; Hyp.cls 5367
            ld a, (asm_1_3995_n_fl_skip)		; Hyp.cls 5368
            cp (hl)		; Hyp.cls 5369
            jr nc, asm_1_3995_n_fl_s_lp          ; passed already [5370]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5371
            ld a, (hl)		; Hyp.cls 5372
            dec a		; Hyp.cls 5373
            jr nz, asm_1_3995_n_fl_s_lp          ; not in use (1) [5374]
            inc hl		; Hyp.cls 5375
            ld de, 63216 + 1		; Hyp.cls 5376
            ld b, 11		; Hyp.cls 5377
asm_1_3995_n_fl_s_cmp:		; Hyp.cls 5378
            ex de, hl		; Hyp.cls 5379
            call asm_1_3995_n_fl_peek		; Hyp.cls 5380
            ex de, hl		; Hyp.cls 5381
            and #7F		; Hyp.cls 5382
            cp '?'		; Hyp.cls 5383
            jr z, asm_1_3995_n_fl_s_any		; Hyp.cls 5384
            ld c, a		; Hyp.cls 5385
            ld a, (hl)		; Hyp.cls 5386
            and #7F		; Hyp.cls 5387
            cp c		; Hyp.cls 5388
            jr nz, asm_1_3995_n_fl_s_lp		; Hyp.cls 5389
asm_1_3995_n_fl_s_any:		; Hyp.cls 5390
            inc hl		; Hyp.cls 5391
            inc de		; Hyp.cls 5392
            djnz asm_1_3995_n_fl_s_cmp		; Hyp.cls 5393
            ld hl, (var_hyp_filecall_buf)          ; the entry: user 0, the name, extent 0, the records, no blocks [5394]
            ld (hl), 0		; Hyp.cls 5395
            ld de, 14		; Hyp.cls 5396
            add hl, de		; Hyp.cls 5397
            ld e, (hl)		; Hyp.cls 5398
            inc hl		; Hyp.cls 5399
            ld d, (hl)		; Hyp.cls 5400
            ex de, hl		; Hyp.cls 5401
            ld bc, 127		; Hyp.cls 5402
            add hl, bc		; Hyp.cls 5403
            jr c, asm_1_3995_n_fl_s_big		; Hyp.cls 5404
            ld a, h		; Hyp.cls 5405
            cp #40		; Hyp.cls 5406
            jr nc, asm_1_3995_n_fl_s_big		; Hyp.cls 5407
            sla l		; Hyp.cls 5408
            rla		; Hyp.cls 5409
            jr asm_1_3995_n_fl_s_rc		; Hyp.cls 5410
asm_1_3995_n_fl_s_big:		; Hyp.cls 5411
            ld a, 128		; Hyp.cls 5412
asm_1_3995_n_fl_s_rc:		; Hyp.cls 5413
            ex de, hl		; Hyp.cls 5414
            ld (hl), a		; Hyp.cls 5415
            ld b, 3		; Hyp.cls 5416
asm_1_3995_n_fl_s_z1:		; Hyp.cls 5417
            dec hl		; Hyp.cls 5418
            ld (hl), 0		; Hyp.cls 5419
            djnz asm_1_3995_n_fl_s_z1		; Hyp.cls 5420
            ld de, 4		; Hyp.cls 5421
            add hl, de		; Hyp.cls 5422
            ld b, 16		; Hyp.cls 5423
asm_1_3995_n_fl_s_z2:		; Hyp.cls 5424
            ld (hl), 0		; Hyp.cls 5425
            inc hl		; Hyp.cls 5426
            djnz asm_1_3995_n_fl_s_z2		; Hyp.cls 5427
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 5428
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5429
            ld b, 32		; Hyp.cls 5430
asm_1_3995_n_fl_s_put:		; Hyp.cls 5431
            ld a, (de)		; Hyp.cls 5432
            call asm_1_3995_n_fl_poke		; Hyp.cls 5433
            inc hl		; Hyp.cls 5434
            inc de		; Hyp.cls 5435
            djnz asm_1_3995_n_fl_s_put		; Hyp.cls 5436
            ld hl, 63216 + 12		; Hyp.cls 5437
            ld a, (asm_1_3995_n_fl_k)		; Hyp.cls 5438
            call asm_1_3995_n_fl_poke		; Hyp.cls 5439
            jp asm_1_3995_n_fl_ok		; Hyp.cls 5440
asm_1_3995_n_fl_skip:    db 0		; Hyp.cls 5441
asm_1_3995_n_fl_k:       db 0		; Hyp.cls 5442
asm_1_3995_n_fl_cn:      db 0                    ; the folder's entries in the cache (#6000) [5443]
asm_1_3995_n_fl_ranput:                          ; the FCB's r0-r2 = HL [5444]
            ex de, hl		; Hyp.cls 5445
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5446
            ld bc, 33		; Hyp.cls 5447
            add hl, bc		; Hyp.cls 5448
            ld a, e		; Hyp.cls 5449
            call asm_1_3995_n_fl_poke		; Hyp.cls 5450
            inc hl		; Hyp.cls 5451
            ld a, d		; Hyp.cls 5452
            call asm_1_3995_n_fl_poke		; Hyp.cls 5453
            inc hl		; Hyp.cls 5454
            xor a		; Hyp.cls 5455
            jp asm_1_3995_n_fl_poke		; Hyp.cls 5456
; ---- the parts
    IFNDEF NTC_ZXN		; Hyp.cls 5458
asm_1_3995_n_fl_inopen:                          ; open fl_name_s to read: carry = done [5459]
            call asm_1_3995_n_fl_plain		; Hyp.cls 5460
            ld hl, asm_1_3995_n_fl_name_s + 1		; Hyp.cls 5461
            ld a, (asm_1_3995_n_fl_name_s)		; Hyp.cls 5462
            ld b, a		; Hyp.cls 5463
            ld de, #4000		; Hyp.cls 5464
            call #BC77              ; CAS IN OPEN [5465]
            di		; Hyp.cls 5466
            ld (asm_1_3995_n_fl_hdr), hl         ; (its header: BDOS 30 #C7) [5467]
            ret		; Hyp.cls 5468
asm_1_3995_n_fl_inclose:		; Hyp.cls 5469
            xor a		; Hyp.cls 5470
            ld (var_hyp_fin), a		; Hyp.cls 5471
            call asm_1_3995_n_fl_plain		; Hyp.cls 5472
            call #BC7A              ; CAS IN CLOSE [5473]
            di		; Hyp.cls 5474
            ret		; Hyp.cls 5475
asm_1_3995_n_fl_rdrec:                           ; read up to fl_n bytes (128) into buf: A = how many (Z [5476]
            call asm_1_3995_n_fl_plain           ; none), HL past them. A #1A is a byte (the soft end of file) [5477]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5478
            ld a, (asm_1_3995_n_fl_n)		; Hyp.cls 5479
            ld b, a		; Hyp.cls 5480
asm_1_3995_n_fl_rr_lp:		; Hyp.cls 5481
            push bc		; Hyp.cls 5482
            push hl		; Hyp.cls 5483
            call #BC80              ; CAS IN CHAR [5484]
            di		; Hyp.cls 5485
            pop hl		; Hyp.cls 5486
            pop bc		; Hyp.cls 5487
            jr c, asm_1_3995_n_fl_rr_b		; Hyp.cls 5488
            cp #1A		; Hyp.cls 5489
            jr nz, asm_1_3995_n_fl_rr_end		; Hyp.cls 5490
asm_1_3995_n_fl_rr_b:		; Hyp.cls 5491
            ld (hl), a		; Hyp.cls 5492
            inc hl		; Hyp.cls 5493
            djnz asm_1_3995_n_fl_rr_lp		; Hyp.cls 5494
asm_1_3995_n_fl_rr_end:		; Hyp.cls 5495
            ld a, (asm_1_3995_n_fl_n)		; Hyp.cls 5496
            sub b		; Hyp.cls 5497
            ld c, a		; Hyp.cls 5498
            ld a, 128		; Hyp.cls 5499
            ld (asm_1_3995_n_fl_n), a            ; (128 again for the next) [5500]
            ld a, c		; Hyp.cls 5501
            or a		; Hyp.cls 5502
            ret		; Hyp.cls 5503
    ENDIF		; Hyp.cls 5504
asm_1_3995_n_fl_fits:                            ; HL = a slot address, BC = bytes: NC = all in its 16K page. [5505]
            push hl                 ; Keeps BC, DE, HL [5506]
            ld a, h		; Hyp.cls 5507
            and #3F		; Hyp.cls 5508
            ld h, a		; Hyp.cls 5509
            add hl, bc		; Hyp.cls 5510
            ld a, h		; Hyp.cls 5511
            cp #40		; Hyp.cls 5512
            jr c, asm_1_3995_n_fl_ft_ok		; Hyp.cls 5513
            jr nz, asm_1_3995_n_fl_ft_no		; Hyp.cls 5514
            ld a, l		; Hyp.cls 5515
            or a		; Hyp.cls 5516
            jr nz, asm_1_3995_n_fl_ft_no		; Hyp.cls 5517
asm_1_3995_n_fl_ft_ok:		; Hyp.cls 5518
            pop hl		; Hyp.cls 5519
            or a		; Hyp.cls 5520
            ret		; Hyp.cls 5521
asm_1_3995_n_fl_ft_no:		; Hyp.cls 5522
            pop hl		; Hyp.cls 5523
            scf		; Hyp.cls 5524
            ret		; Hyp.cls 5525
asm_1_3995_n_fl_plain:                           ; the hypervisor's page in the window (the buffers) [5526]
            ld bc, (var_hyp_hps)		; Hyp.cls 5527
    IFDEF NTC_ZXN		; Hyp.cls 5528
            call nxt_win		; Hyp.cls 5529
    ELSE		; Hyp.cls 5530
            out (c), c		; Hyp.cls 5531
    ENDIF		; Hyp.cls 5532
            ret		; Hyp.cls 5533
asm_1_3995_n_fl_name:                            ; fl_name_s = the FCB's file: length, "B:NAME.EXT" [5534]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5535
asm_1_3995_n_fl_namehl:                          ; (HL = an FCB in the slot) [5536]
            ld de, asm_1_3995_n_fl_name_s + 1		; Hyp.cls 5537
            call asm_1_3995_n_fl_peek            ; its drive: 0 = the slot's (or fl_dfl's) [5538]
            or a		; Hyp.cls 5539
            jr nz, asm_1_3995_n_fl_nm_d		; Hyp.cls 5540
            ld a, (asm_1_3995_n_fl_dfl)		; Hyp.cls 5541
            or a		; Hyp.cls 5542
            jr nz, asm_1_3995_n_fl_nm_d		; Hyp.cls 5543
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 5544
            or a		; Hyp.cls 5545
            jr z, asm_1_3995_n_fl_nm_nod		; Hyp.cls 5546
            sub 64		; Hyp.cls 5547
asm_1_3995_n_fl_nm_d:		; Hyp.cls 5548
            add a, 64		; Hyp.cls 5549
            call asm_1_3995_n_fl_pfx             ; "B:", or B's path (UniDOS: "IDE:GAMES/") [5550]
asm_1_3995_n_fl_nm_nod:		; Hyp.cls 5551
            ld b, 11		; Hyp.cls 5552
asm_1_3995_n_fl_nm_lp:		; Hyp.cls 5553
            inc hl		; Hyp.cls 5554
            ld a, b		; Hyp.cls 5555
            cp 3		; Hyp.cls 5556
            jr nz, asm_1_3995_n_fl_nm_c		; Hyp.cls 5557
            ld a, '.'		; Hyp.cls 5558
            ld (de), a		; Hyp.cls 5559
            inc de		; Hyp.cls 5560
asm_1_3995_n_fl_nm_c:		; Hyp.cls 5561
            call asm_1_3995_n_fl_peek		; Hyp.cls 5562
            and #7F		; Hyp.cls 5563
            cp ' ' + 1		; Hyp.cls 5564
            jr c, asm_1_3995_n_fl_nm_sk		; Hyp.cls 5565
            ld (de), a		; Hyp.cls 5566
            inc de		; Hyp.cls 5567
asm_1_3995_n_fl_nm_sk:		; Hyp.cls 5568
            djnz asm_1_3995_n_fl_nm_lp		; Hyp.cls 5569
            ex de, hl		; Hyp.cls 5570
            ld de, asm_1_3995_n_fl_name_s + 1		; Hyp.cls 5571
            or a		; Hyp.cls 5572
            sbc hl, de		; Hyp.cls 5573
            ld a, l		; Hyp.cls 5574
            ld (asm_1_3995_n_fl_name_s), a		; Hyp.cls 5575
            ret		; Hyp.cls 5576
asm_1_3995_n_fl_ok:		; Hyp.cls 5577
            xor a		; Hyp.cls 5578
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 5579
asm_1_3995_n_fp_done:                            ; back to FileCall in main RAM (fp_done) [5580]
            ld sp, (asm_1_3995_n_fp_sp)		; Hyp.cls 5581
            ret		; Hyp.cls 5582
asm_1_3995_n_fl_era:     db "ER", "A" + #80		; Hyp.cls 5583
asm_1_3995_n_fl_rencmd:  db "RE", "N" + #80		; Hyp.cls 5584
asm_1_3995_n_fl_par2:    dw asm_1_3995_n_fl_desc, asm_1_3995_n_fl_desc2		; Hyp.cls 5585
asm_1_3995_n_fl_desc2:   db 0		; Hyp.cls 5586
            dw 0		; Hyp.cls 5587
asm_1_3995_n_fl_dfl:     db 0                    ; fl_name: the drive for an FCB whose own is 0 (rename) [5588]
asm_1_3995_n_fl_par:     dw asm_1_3995_n_fl_desc		; Hyp.cls 5589
asm_1_3995_n_fl_desc:    db 0		; Hyp.cls 5590
            dw 0		; Hyp.cls 5591
asm_1_3995_n_fl_n:       db 128                  ; bytes fl_rdrec reads [5592]
asm_1_3995_n_fl_cnt:     dw 0		; Hyp.cls 5593
asm_1_3995_n_fl_at:      dw 0		; Hyp.cls 5594
asm_1_3995_n_fl_infcb:   dw 0		; Hyp.cls 5595
            db 0                    ; (1: fl_infcb the open's - fl_is) [5596]
asm_1_3995_n_fl_inrec:   dw 0		; Hyp.cls 5597
asm_1_3995_n_fl_want:    dw 0		; Hyp.cls 5598
asm_1_3995_n_fl_outfcb:  dw 0		; Hyp.cls 5599
            db 0		; Hyp.cls 5600
asm_1_3995_n_fl_outrec:  dw 0                    ; the next record written (36) [5601]
asm_1_3995_n_fl_had:     db 0                    ; 35: this slot's read file closed for it [5602]
asm_1_3995_n_fp_sp:      dw 0		; Hyp.cls 5603
; ---- UniDOS: its Ctrl J BIOS command (found once, KL FIND COMMAND) - a drive letter can be a
; path (CD IDE:, CD SD:GAMES ...: any UniDOS device's folder), folders listed (examine). FL_MAP:
; letters A-P, 32 bytes each: the path's length (0 none: the letter itself, "B:"), the path
; ("IDE:GAMES/": a device or logical drive, its folders, the last "/" or ":"). Cleared when
; UniDOS is found, and only set with it: with AMSDOS no letter has a path. Up there with the
; names (48 characters: a path and NAME.EXT), BDOS 132's block, DIR's listing: the FILES.DIR
; cache is #6000-#7BFF (112 entries)
asm_1_3995_n_FL_CMAX:    equ 112                 ; the cache's entries [5611]
asm_1_3995_n_FL_NL:      equ 49                  ; a name: its length, then the characters [5612]
asm_1_3995_n_fl_name_s:  equ #7C00               ; length, then "B:NAME.EXT" (or "IDE:GAMES/NAME.EXT") [5613]
asm_1_3995_n_fl_inname:  equ asm_1_3995_n_fl_name_s + asm_1_3995_n_FL_NL   ; the one being read's (33 going back) [5614]
asm_1_3995_n_fl_new_s:   equ asm_1_3995_n_fl_inname + asm_1_3995_n_FL_NL   ; (23: the new name) [5615]
asm_1_3995_n_FL_UB:      equ #7D00               ; BDOS 132's block (72 bytes) [5616]
asm_1_3995_n_FL_EXK:     equ #7D48               ; the folder DIR lists (its path: length, 31 characters) [5617]
asm_1_3995_n_FL_DATE:    equ #7D68               ; a date examine gives (7), then a name (11) [5618]
asm_1_3995_n_FL_TN:      equ #7D70		; Hyp.cls 5619
asm_1_3995_n_FL_MAP:     equ #7E00		; Hyp.cls 5620
            ASSERT #6000 + asm_1_3995_n_FL_CMAX * 64 <= asm_1_3995_n_fl_name_s, "the search's cache, below the names"		; Hyp.cls 5621
            ASSERT asm_1_3995_n_fl_new_s + asm_1_3995_n_FL_NL <= asm_1_3995_n_FL_UB, "the names, below BDOS 132's block"		; Hyp.cls 5622
            ASSERT (asm_1_3995_n_FL_MAP & 255) = 0, "asm_1_3995_n_FL_MAP: a page's start (asm_1_3995_n_fl_mapa)"		; Hyp.cls 5623
asm_1_3995_n_fl_cjf:     db 0                    ; 0: not looked for yet, 1: UniDOS, 2: none [5624]
asm_1_3995_n_fl_cj:      dw 0                    ; Ctrl J's far address (address, ROM) [5625]
            db 0		; Hyp.cls 5626
asm_1_3995_n_fl_cjn:     db #8A                  ; (its name) [5627]
asm_1_3995_n_fl_exv:     db 0                    ; FL_EXK's listing is the one UniDOS examines now ... [5628]
asm_1_3995_n_fl_exi:     dw 0                    ; ... at this entry next [5629]
asm_1_3995_n_fl_ue:      dw 0		; Hyp.cls 5630
; carry: UniDOS here (the first time: looked for, the paths cleared)
asm_1_3995_n_fl_uni:		; Hyp.cls 5632
    IFDEF NTC_ZXN		; Hyp.cls 5633
            scf                     ; zxn: the SD card stands in for UniDOS (paths: FL_MAP) [5634]
            ret		; Hyp.cls 5635
    ELSE		; Hyp.cls 5636
            ld a, (asm_1_3995_n_fl_cjf)		; Hyp.cls 5637
            cp 1		; Hyp.cls 5638
            jr z, asm_1_3995_n_fl_un_y		; Hyp.cls 5639
            or a		; Hyp.cls 5640
            ret nz                  ; (2: none - NC) [5641]
            ld hl, asm_1_3995_n_fl_cjn		; Hyp.cls 5642
            call #BCD4              ; KL FIND COMMAND: C = its ROM, HL = its address [5643]
            di		; Hyp.cls 5644
            ld a, 2		; Hyp.cls 5645
            jr nc, asm_1_3995_n_fl_un_s		; Hyp.cls 5646
            ld (asm_1_3995_n_fl_cj), hl		; Hyp.cls 5647
            ld a, c		; Hyp.cls 5648
            ld (asm_1_3995_n_fl_cj + 2), a		; Hyp.cls 5649
            ld hl, asm_1_3995_n_FL_MAP		; Hyp.cls 5650
            ld de, asm_1_3995_n_FL_MAP + 1		; Hyp.cls 5651
            ld bc, 511		; Hyp.cls 5652
            ld (hl), 0		; Hyp.cls 5653
            ldir		; Hyp.cls 5654
            ld a, 1		; Hyp.cls 5655
asm_1_3995_n_fl_un_s:		; Hyp.cls 5656
            ld (asm_1_3995_n_fl_cjf), a		; Hyp.cls 5657
            jr asm_1_3995_n_fl_uni		; Hyp.cls 5658
asm_1_3995_n_fl_un_y:		; Hyp.cls 5659
            scf		; Hyp.cls 5660
            ret		; Hyp.cls 5661
; Ctrl J command C (the other registers its input; its output back)
asm_1_3995_n_fl_cjc:		; Hyp.cls 5663
            rst #18                 ; (RST 3: a far call) [5664]
            dw asm_1_3995_n_fl_cj		; Hyp.cls 5665
            di		; Hyp.cls 5666
            ret		; Hyp.cls 5667
    ENDIF		; Hyp.cls 5668
; A = a drive letter: HL = its FL_MAP entry, A = its path's length (Z: none). Carry: not A-P,
; or no UniDOS (no paths). A, HL only
asm_1_3995_n_fl_mapa:		; Hyp.cls 5671
            sub 'A'		; Hyp.cls 5672
            cp 16		; Hyp.cls 5673
            ccf		; Hyp.cls 5674
            ret c		; Hyp.cls 5675
            ld l, a		; Hyp.cls 5676
            ld a, (asm_1_3995_n_fl_cjf)		; Hyp.cls 5677
            cp 1		; Hyp.cls 5678
            scf		; Hyp.cls 5679
            ret nz		; Hyp.cls 5680
            ld h, 0		; Hyp.cls 5681
            add hl, hl		; Hyp.cls 5682
            add hl, hl		; Hyp.cls 5683
            add hl, hl		; Hyp.cls 5684
            add hl, hl		; Hyp.cls 5685
            add hl, hl		; Hyp.cls 5686
            ld a, h		; Hyp.cls 5687
            add a, asm_1_3995_n_FL_MAP / 256		; Hyp.cls 5688
            ld h, a		; Hyp.cls 5689
            ld a, (hl)		; Hyp.cls 5690
            or a		; Hyp.cls 5691
            ret		; Hyp.cls 5692
; A = a drive letter: "B:" at DE, or its path - DE past it (BC, HL kept)
asm_1_3995_n_fl_pfx:		; Hyp.cls 5694
            push af		; Hyp.cls 5695
            call asm_1_3995_n_fl_pfxm		; Hyp.cls 5696
            jr nz, asm_1_3995_n_fl_px_d		; Hyp.cls 5697
            pop af		; Hyp.cls 5698
            ld (de), a		; Hyp.cls 5699
            inc de		; Hyp.cls 5700
            ld a, ':'		; Hyp.cls 5701
            ld (de), a		; Hyp.cls 5702
            inc de		; Hyp.cls 5703
            ret		; Hyp.cls 5704
asm_1_3995_n_fl_px_d:		; Hyp.cls 5705
            pop af		; Hyp.cls 5706
            ret		; Hyp.cls 5707
; ... its path only, if it has one (NZ; Z: none, nothing put)
asm_1_3995_n_fl_pfxm:		; Hyp.cls 5709
            push hl		; Hyp.cls 5710
            call asm_1_3995_n_fl_mapa		; Hyp.cls 5711
            jr c, asm_1_3995_n_fl_pm_no		; Hyp.cls 5712
            jr z, asm_1_3995_n_fl_pm_no		; Hyp.cls 5713
            push bc		; Hyp.cls 5714
            ld c, a		; Hyp.cls 5715
            ld b, 0		; Hyp.cls 5716
            inc hl		; Hyp.cls 5717
            ldir		; Hyp.cls 5718
            pop bc		; Hyp.cls 5719
            or a		; Hyp.cls 5720
            jr asm_1_3995_n_fl_pm_r		; Hyp.cls 5721
asm_1_3995_n_fl_pm_no:		; Hyp.cls 5722
            xor a		; Hyp.cls 5723
asm_1_3995_n_fl_pm_r:		; Hyp.cls 5724
    IFDEF NTC_ZXN		; Hyp.cls 5725
            ld (asm_1_3995_n_fl_sdf), a          ; (zxn: a path put = the SD card's file) [5726]
    ENDIF		; Hyp.cls 5727
            pop hl		; Hyp.cls 5728
            ret		; Hyp.cls 5729
    IFDEF NTC_ZXN		; Hyp.cls 5730
asm_1_3995_n_fl_sdf:     db 0		; Hyp.cls 5731
    ENDIF		; Hyp.cls 5732
asm_1_3995_n_fl_nlen:                            ; fl_name_s's length: its characters end at DE [5733]
            ld hl, -(asm_1_3995_n_fl_name_s + 1)		; Hyp.cls 5734
            add hl, de		; Hyp.cls 5735
            ld a, l		; Hyp.cls 5736
            ld (asm_1_3995_n_fl_name_s), a		; Hyp.cls 5737
            ret		; Hyp.cls 5738
; the folder whose path is at fl_name_s + 1 to DE (fl_exdir2: fl_name_s, its length set)
; examined (Ctrl J 12): Z its listing ready (examine next: Ctrl J 13), NZ no UniDOS, a drive
; it can't examine (AMSDOS's floppies), not a folder
    IFNDEF NTC_ZXN		; Hyp.cls 5742
asm_1_3995_n_fl_exdir:		; Hyp.cls 5743
            call asm_1_3995_n_fl_nlen		; Hyp.cls 5744
asm_1_3995_n_fl_exdir2:		; Hyp.cls 5745
            call asm_1_3995_n_fl_uni		; Hyp.cls 5746
            jr nc, asm_1_3995_n_fl_ed_no		; Hyp.cls 5747
            xor a		; Hyp.cls 5748
            ld (asm_1_3995_n_fl_exv), a		; Hyp.cls 5749
            ld hl, asm_1_3995_n_fl_name_s		; Hyp.cls 5750
            ld b, (hl)		; Hyp.cls 5751
            inc hl		; Hyp.cls 5752
            ld ix, asm_1_3995_n_FL_DATE		; Hyp.cls 5753
            ld c, 12		; Hyp.cls 5754
            call asm_1_3995_n_fl_cjc		; Hyp.cls 5755
            ret c		; Hyp.cls 5756
asm_1_3995_n_fl_ed_no:		; Hyp.cls 5757
            ld a, 254               ; (254: no UniDOS, or a drive it can't examine) [5758]
            or a		; Hyp.cls 5759
            ret		; Hyp.cls 5760
    ENDIF		; Hyp.cls 5761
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
asm_1_3995_n_fl_unicall:		; Hyp.cls 5785
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5786
            ld de, asm_1_3995_n_FL_UB		; Hyp.cls 5787
            ld b, 72		; Hyp.cls 5788
asm_1_3995_n_fl_uc_in:		; Hyp.cls 5789
            call asm_1_3995_n_fl_peek		; Hyp.cls 5790
            ld (de), a		; Hyp.cls 5791
            inc hl		; Hyp.cls 5792
            inc de		; Hyp.cls 5793
            djnz asm_1_3995_n_fl_uc_in		; Hyp.cls 5794
            ld a, (asm_1_3995_n_FL_UB)		; Hyp.cls 5795
            sub #C0		; Hyp.cls 5796
            cp 9		; Hyp.cls 5797
            jp nc, asm_1_3995_n_fp_done          ; (CP/M's 30) [5798]
            ld (asm_1_3995_n_FL_UB), a		; Hyp.cls 5799
    IFDEF NTC_ZXN		; Hyp.cls 5800
            jp sd_h_uc              ; zxn: the SD card's folders [5801]
    ELSE		; Hyp.cls 5802
            call asm_1_3995_n_fl_uni		; Hyp.cls 5803
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5804
            ld a, (asm_1_3995_n_FL_UB)		; Hyp.cls 5805
            or a		; Hyp.cls 5806
            jp z, asm_1_3995_n_fl_ok		; Hyp.cls 5807
            dec a		; Hyp.cls 5808
            jp z, asm_1_3995_n_fl_uc_get		; Hyp.cls 5809
            dec a		; Hyp.cls 5810
            jp z, asm_1_3995_n_fl_uc_set		; Hyp.cls 5811
            dec a		; Hyp.cls 5812
            jp z, asm_1_3995_n_fl_uc_dev		; Hyp.cls 5813
            dec a		; Hyp.cls 5814
            jp z, asm_1_3995_n_fl_uc_inf		; Hyp.cls 5815
            dec a		; Hyp.cls 5816
            jp z, asm_1_3995_n_fl_uc_dir		; Hyp.cls 5817
            dec a		; Hyp.cls 5818
            jr z, asm_1_3995_n_fl_uc_md		; Hyp.cls 5819
            cp 2		; Hyp.cls 5820
            jr z, asm_1_3995_n_fl_uc_yes		; Hyp.cls 5821
            ld a, (var_hyp_fin)           ; 7: the header of the file this slot reads (the disc ROM's, [5822]
            ld hl, asm_1_3995_n_fl_slot          ; from CAS IN OPEN: 69 bytes) to Byte(2) [5823]
            cp (hl)		; Hyp.cls 5824
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 5825
            ld hl, (asm_1_3995_n_fl_hdr)		; Hyp.cls 5826
            ld de, asm_1_3995_n_FL_UB + 2		; Hyp.cls 5827
            ld bc, 69		; Hyp.cls 5828
            ldir		; Hyp.cls 5829
            xor a		; Hyp.cls 5830
            ld b, 71		; Hyp.cls 5831
            jp asm_1_3995_n_fl_uc_back		; Hyp.cls 5832
    ENDIF		; Hyp.cls 5833
asm_1_3995_n_fl_hdr:     dw 0		; Hyp.cls 5834
    IFNDEF NTC_ZXN		; Hyp.cls 5835
asm_1_3995_n_fl_uc_yes:                          ; 8: the next delete (19) may take a folder (RMDIR's) [5836]
            ld a, 1		; Hyp.cls 5837
            ld (asm_1_3995_n_fl_yes), a		; Hyp.cls 5838
            jp asm_1_3995_n_fl_ok		; Hyp.cls 5839
    ENDIF		; Hyp.cls 5840
asm_1_3995_n_fl_yes:     db 0		; Hyp.cls 5841
    IFNDEF NTC_ZXN		; Hyp.cls 5842
asm_1_3995_n_fl_uc_md:                           ; 6: a folder made (CAS OUT OPEN, the path ending "/") [5843]
            ld a, (var_hyp_fout)		; Hyp.cls 5844
            or a		; Hyp.cls 5845
            jp nz, asm_1_3995_n_fp_done		; Hyp.cls 5846
            ld hl, asm_1_3995_n_FL_UB + 2		; Hyp.cls 5847
            ld a, (hl)		; Hyp.cls 5848
            or a		; Hyp.cls 5849
            jp z, asm_1_3995_n_fp_done		; Hyp.cls 5850
            ld b, a		; Hyp.cls 5851
            inc hl		; Hyp.cls 5852
            ld de, #4800		; Hyp.cls 5853
            call #BC8C              ; CAS OUT OPEN [5854]
            di		; Hyp.cls 5855
            jr nc, asm_1_3995_n_fl_md_nc		; Hyp.cls 5856
            call #BC92              ; (a file: CAS OUT ABANDON - not made) [5857]
            di		; Hyp.cls 5858
            ld a, 1		; Hyp.cls 5859
            jr asm_1_3995_n_fl_md_r		; Hyp.cls 5860
asm_1_3995_n_fl_md_nc:		; Hyp.cls 5861
            and #7F		; Hyp.cls 5862
            cp #17                  ; (DSK_ERR_DIRECTORY_FOUND: made) [5863]
            jp z, asm_1_3995_n_fl_ok		; Hyp.cls 5864
            or a		; Hyp.cls 5865
            jr nz, asm_1_3995_n_fl_md_r		; Hyp.cls 5866
            inc a		; Hyp.cls 5867
asm_1_3995_n_fl_md_r:		; Hyp.cls 5868
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 5869
            jp asm_1_3995_n_fp_done		; Hyp.cls 5870
    ENDIF		; Hyp.cls 5871
asm_1_3995_n_fl_uc_back:                         ; A the answer, the block's first B bytes back to the slot [5872]
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 5873
            ld a, (asm_1_3995_n_FL_UB)		; Hyp.cls 5874
            add a, #C0		; Hyp.cls 5875
            ld (asm_1_3995_n_FL_UB), a		; Hyp.cls 5876
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5877
            ld de, asm_1_3995_n_FL_UB		; Hyp.cls 5878
asm_1_3995_n_fl_uc_out:		; Hyp.cls 5879
            ld a, (de)		; Hyp.cls 5880
            call asm_1_3995_n_fl_poke		; Hyp.cls 5881
            inc hl		; Hyp.cls 5882
            inc de		; Hyp.cls 5883
            djnz asm_1_3995_n_fl_uc_out		; Hyp.cls 5884
            jp asm_1_3995_n_fp_done		; Hyp.cls 5885
asm_1_3995_n_fl_uc_get:		; Hyp.cls 5886
            ld a, (asm_1_3995_n_FL_UB + 1)		; Hyp.cls 5887
            call asm_1_3995_n_fl_mapa		; Hyp.cls 5888
            jp c, asm_1_3995_n_fp_done		; Hyp.cls 5889
            ld de, asm_1_3995_n_FL_UB + 2		; Hyp.cls 5890
            ld c, (hl)		; Hyp.cls 5891
            ld b, 0		; Hyp.cls 5892
            inc bc		; Hyp.cls 5893
            ldir		; Hyp.cls 5894
            xor a		; Hyp.cls 5895
            ld b, 34		; Hyp.cls 5896
            jr asm_1_3995_n_fl_uc_back		; Hyp.cls 5897
    IFNDEF NTC_ZXN		; Hyp.cls 5898
asm_1_3995_n_fl_uc_dev:		; Hyp.cls 5899
            ld de, asm_1_3995_n_FL_UB + 2		; Hyp.cls 5900
            ld c, 1		; Hyp.cls 5901
            call asm_1_3995_n_fl_cjc		; Hyp.cls 5902
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5903
            xor a		; Hyp.cls 5904
            ld b, 66		; Hyp.cls 5905
            jr asm_1_3995_n_fl_uc_back		; Hyp.cls 5906
asm_1_3995_n_fl_uc_inf:		; Hyp.cls 5907
            ld hl, asm_1_3995_n_FL_UB + 2		; Hyp.cls 5908
            ld de, asm_1_3995_n_FL_UB + 8		; Hyp.cls 5909
            ld c, 2		; Hyp.cls 5910
            call asm_1_3995_n_fl_cjc		; Hyp.cls 5911
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5912
            xor a		; Hyp.cls 5913
            ld b, 72		; Hyp.cls 5914
            jr asm_1_3995_n_fl_uc_back		; Hyp.cls 5915
asm_1_3995_n_fl_uc_set:		; Hyp.cls 5916
            ld a, (asm_1_3995_n_FL_UB + 1)		; Hyp.cls 5917
            call asm_1_3995_n_fl_mapa		; Hyp.cls 5918
            jp c, asm_1_3995_n_fp_done		; Hyp.cls 5919
            ld (asm_1_3995_n_fl_ue), hl		; Hyp.cls 5920
            xor a		; Hyp.cls 5921
            ld (asm_1_3995_n_fl_exv), a		; Hyp.cls 5922
            ld a, (asm_1_3995_n_FL_UB + 2)		; Hyp.cls 5923
            or a		; Hyp.cls 5924
            jr z, asm_1_3995_n_fl_us_put         ; none: the letter itself again [5925]
            cp 32		; Hyp.cls 5926
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5927
            ld b, a		; Hyp.cls 5928
            ld hl, asm_1_3995_n_FL_UB + 3		; Hyp.cls 5929
asm_1_3995_n_fl_us_up:                           ; capitals [5930]
            ld a, (hl)		; Hyp.cls 5931
            cp 'a'		; Hyp.cls 5932
            jr c, asm_1_3995_n_fl_us_c		; Hyp.cls 5933
            cp 'z' + 1		; Hyp.cls 5934
            jr nc, asm_1_3995_n_fl_us_c		; Hyp.cls 5935
            sub 32		; Hyp.cls 5936
            ld (hl), a		; Hyp.cls 5937
asm_1_3995_n_fl_us_c:		; Hyp.cls 5938
            inc hl		; Hyp.cls 5939
            djnz asm_1_3995_n_fl_us_up		; Hyp.cls 5940
            dec hl		; Hyp.cls 5941
            ld a, (hl)		; Hyp.cls 5942
            cp ':'		; Hyp.cls 5943
            jr z, asm_1_3995_n_fl_us_ex		; Hyp.cls 5944
            cp '/'		; Hyp.cls 5945
            jr z, asm_1_3995_n_fl_us_ex		; Hyp.cls 5946
            ld a, (asm_1_3995_n_FL_UB + 2)		; Hyp.cls 5947
            cp 31		; Hyp.cls 5948
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5949
            inc a		; Hyp.cls 5950
            ld (asm_1_3995_n_FL_UB + 2), a		; Hyp.cls 5951
            inc hl		; Hyp.cls 5952
            ld (hl), '/'		; Hyp.cls 5953
asm_1_3995_n_fl_us_ex:		; Hyp.cls 5954
            ld a, (hl)              ; (its last character, kept: ':' a device's top) [5955]
            push af		; Hyp.cls 5956
            ld hl, asm_1_3995_n_FL_UB + 2        ; a folder? [5957]
            ld de, asm_1_3995_n_fl_name_s		; Hyp.cls 5958
            ld bc, 32		; Hyp.cls 5959
            ldir		; Hyp.cls 5960
            call asm_1_3995_n_fl_exdir2		; Hyp.cls 5961
            pop bc                  ; (B: the last character - the flags kept) [5962]
            jr z, asm_1_3995_n_fl_us_put		; Hyp.cls 5963
            cp 254		; Hyp.cls 5964
            jr z, asm_1_3995_n_fl_us_put         ; (a floppy AMSDOS runs - DFA:, DFB: - can't be examined: taken) [5965]
            cp 18                   ; a device's top with nothing on it (UniDOS's examine: 18, no [5966]
            jr nz, asm_1_3995_n_fl_us_e18        ; entry - an empty SD: or UMS:): taken, as BASIC takes it [5967]
            ld a, b		; Hyp.cls 5968
            cp ':'		; Hyp.cls 5969
            jr z, asm_1_3995_n_fl_us_put		; Hyp.cls 5970
            ld a, 18		; Hyp.cls 5971
asm_1_3995_n_fl_us_e18:		; Hyp.cls 5972
            or a		; Hyp.cls 5973
            jr nz, asm_1_3995_n_fl_us_err		; Hyp.cls 5974
            inc a		; Hyp.cls 5975
asm_1_3995_n_fl_us_err:		; Hyp.cls 5976
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 5977
            jp asm_1_3995_n_fp_done		; Hyp.cls 5978
asm_1_3995_n_fl_us_put:		; Hyp.cls 5979
            ld hl, asm_1_3995_n_FL_UB + 2		; Hyp.cls 5980
            ld de, (asm_1_3995_n_fl_ue)		; Hyp.cls 5981
            ld bc, 32		; Hyp.cls 5982
            ldir		; Hyp.cls 5983
            jp asm_1_3995_n_fl_ok		; Hyp.cls 5984
asm_1_3995_n_fl_uc_dir:		; Hyp.cls 5985
            ld de, asm_1_3995_n_fl_name_s + 1    ; the folder's path [5986]
            ld a, (asm_1_3995_n_FL_UB + 1)		; Hyp.cls 5987
            or a		; Hyp.cls 5988
            jr z, asm_1_3995_n_fl_ud_p		; Hyp.cls 5989
            call asm_1_3995_n_fl_pfx		; Hyp.cls 5990
            jr asm_1_3995_n_fl_ud_k		; Hyp.cls 5991
asm_1_3995_n_fl_ud_p:		; Hyp.cls 5992
            ld hl, asm_1_3995_n_FL_UB + 28		; Hyp.cls 5993
            ld a, (hl)		; Hyp.cls 5994
            cp 32		; Hyp.cls 5995
            jp nc, asm_1_3995_n_fp_done		; Hyp.cls 5996
            ld c, a		; Hyp.cls 5997
            ld b, 0		; Hyp.cls 5998
            inc hl		; Hyp.cls 5999
            ldir		; Hyp.cls 6000
asm_1_3995_n_fl_ud_k:		; Hyp.cls 6001
            call asm_1_3995_n_fl_nlen		; Hyp.cls 6002
            ld hl, asm_1_3995_n_fl_name_s        ; the same folder, still the one examined, at this entry: [6003]
            ld de, asm_1_3995_n_FL_EXK           ; on from there [6004]
            ld a, (asm_1_3995_n_fl_exv)		; Hyp.cls 6005
            or a		; Hyp.cls 6006
            jr z, asm_1_3995_n_fl_ud_new		; Hyp.cls 6007
            ld a, (hl)		; Hyp.cls 6008
            inc a		; Hyp.cls 6009
            ld b, a		; Hyp.cls 6010
asm_1_3995_n_fl_ud_cmp:		; Hyp.cls 6011
            ld a, (de)		; Hyp.cls 6012
            cp (hl)		; Hyp.cls 6013
            jr nz, asm_1_3995_n_fl_ud_new		; Hyp.cls 6014
            inc hl		; Hyp.cls 6015
            inc de		; Hyp.cls 6016
            djnz asm_1_3995_n_fl_ud_cmp		; Hyp.cls 6017
            ld hl, (asm_1_3995_n_fl_exi)		; Hyp.cls 6018
            ld de, (asm_1_3995_n_FL_UB + 2)		; Hyp.cls 6019
            or a		; Hyp.cls 6020
            sbc hl, de		; Hyp.cls 6021
            jr z, asm_1_3995_n_fl_ud_next		; Hyp.cls 6022
asm_1_3995_n_fl_ud_new:		; Hyp.cls 6023
            ld hl, asm_1_3995_n_fl_name_s		; Hyp.cls 6024
            ld de, asm_1_3995_n_FL_EXK		; Hyp.cls 6025
            ld bc, 32		; Hyp.cls 6026
            ldir		; Hyp.cls 6027
            call asm_1_3995_n_fl_exdir2		; Hyp.cls 6028
            jr z, asm_1_3995_n_fl_ud_ok		; Hyp.cls 6029
            or a		; Hyp.cls 6030
            jr nz, asm_1_3995_n_fl_us_err		; Hyp.cls 6031
            inc a		; Hyp.cls 6032
            jr asm_1_3995_n_fl_us_err		; Hyp.cls 6033
asm_1_3995_n_fl_ud_ok:		; Hyp.cls 6034
            ld hl, 0		; Hyp.cls 6035
            ld (asm_1_3995_n_fl_exi), hl		; Hyp.cls 6036
            ld a, 1		; Hyp.cls 6037
            ld (asm_1_3995_n_fl_exv), a		; Hyp.cls 6038
asm_1_3995_n_fl_ud_skip:                         ; on to entry Word(2) [6039]
            ld hl, (asm_1_3995_n_fl_exi)		; Hyp.cls 6040
            ld de, (asm_1_3995_n_FL_UB + 2)		; Hyp.cls 6041
            or a		; Hyp.cls 6042
            sbc hl, de		; Hyp.cls 6043
            jr z, asm_1_3995_n_fl_ud_next		; Hyp.cls 6044
            ld hl, asm_1_3995_n_FL_TN		; Hyp.cls 6045
            ld ix, asm_1_3995_n_FL_DATE		; Hyp.cls 6046
            ld c, 13		; Hyp.cls 6047
            call asm_1_3995_n_fl_cjc		; Hyp.cls 6048
            jr nc, asm_1_3995_n_fl_ud_end		; Hyp.cls 6049
            jr nz, asm_1_3995_n_fl_ud_end		; Hyp.cls 6050
            ld hl, (asm_1_3995_n_fl_exi)		; Hyp.cls 6051
            inc hl		; Hyp.cls 6052
            ld (asm_1_3995_n_fl_exi), hl		; Hyp.cls 6053
            jr asm_1_3995_n_fl_ud_skip		; Hyp.cls 6054
asm_1_3995_n_fl_ud_next:		; Hyp.cls 6055
            ld hl, asm_1_3995_n_FL_UB + 16		; Hyp.cls 6056
            ld ix, asm_1_3995_n_FL_UB + 9		; Hyp.cls 6057
            ld c, 13		; Hyp.cls 6058
            call asm_1_3995_n_fl_cjc		; Hyp.cls 6059
            jr nc, asm_1_3995_n_fl_ud_end		; Hyp.cls 6060
            jr nz, asm_1_3995_n_fl_ud_end		; Hyp.cls 6061
            ld (asm_1_3995_n_FL_UB + 4), a		; Hyp.cls 6062
            ld (asm_1_3995_n_FL_UB + 5), de		; Hyp.cls 6063
            ld (asm_1_3995_n_FL_UB + 7), bc		; Hyp.cls 6064
            ld hl, (asm_1_3995_n_fl_exi)		; Hyp.cls 6065
            inc hl		; Hyp.cls 6066
            ld (asm_1_3995_n_fl_exi), hl		; Hyp.cls 6067
            xor a		; Hyp.cls 6068
            ld b, 28		; Hyp.cls 6069
            jp asm_1_3995_n_fl_uc_back		; Hyp.cls 6070
asm_1_3995_n_fl_ud_end:		; Hyp.cls 6071
            xor a		; Hyp.cls 6072
            ld (asm_1_3995_n_fl_exv), a		; Hyp.cls 6073
            inc a		; Hyp.cls 6074
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 6075
            jp asm_1_3995_n_fp_done		; Hyp.cls 6076
    ENDIF		; Hyp.cls 6077
asm_1_3995_n_fp_end:		; Hyp.cls 6078
            ASSERT asm_1_3995_n_fp_end <= #6000, "FileCall's page code: below the search's cache (#6000)"		; Hyp.cls 6079
; ---- the service page's code (window data from #6000, copied there by FileCall 99)
            ds #6000 - $		; Hyp.cls 6299
asm_1_6183_n_sv_go:		; Hyp.cls 6300
            ld (asm_1_6183_n_sv_sp), sp		; Hyp.cls 6301
            ld hl, (var_hyp_svc_p)            ; p 0: slot t's claims freed (Main's FilesShut) [6302]
            ld a, h		; Hyp.cls 6303
            or l		; Hyp.cls 6304
            jp z, asm_1_6183_n_sv_cfree		; Hyp.cls 6305
            ld hl, (var_hyp_svc_p)            ; the request (16 bytes) from the slot [6306]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 6307
            call asm_1_6183_n_sv_sw		; Hyp.cls 6308
            push bc		; Hyp.cls 6309
            pop ix		; Hyp.cls 6310
            ld iy, (var_hyp_svp)		; Hyp.cls 6311
            ld de, asm_1_6183_n_sv_blk		; Hyp.cls 6312
            ld a, 16		; Hyp.cls 6313
            call asm_1_6183_n_sv_dx		; Hyp.cls 6314
            ld hl, (asm_1_6183_n_sv_blk + 8)     ; how many: 2K at most [6315]
            bit 7, h		; Hyp.cls 6316
            jr nz, asm_1_6183_n_sv_n2		; Hyp.cls 6317
            ld de, 2049		; Hyp.cls 6318
            or a		; Hyp.cls 6319
            sbc hl, de		; Hyp.cls 6320
            add hl, de		; Hyp.cls 6321
            jr c, asm_1_6183_n_sv_n1		; Hyp.cls 6322
asm_1_6183_n_sv_n2:		; Hyp.cls 6323
            ld hl, 2048		; Hyp.cls 6324
asm_1_6183_n_sv_n1:		; Hyp.cls 6325
            ld (asm_1_6183_n_sv_n), hl		; Hyp.cls 6326
            xor a		; Hyp.cls 6327
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 6328
            ld a, 2                 ; (the copies to the slot: its bank) [6329]
            ld (asm_1_6183_n_sv_dk), a		; Hyp.cls 6330
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6331
            ld (asm_1_6183_n_sv_ds), hl		; Hyp.cls 6332
            ld hl, (asm_1_6183_n_sv_blk + 6)		; Hyp.cls 6333
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6334
            ld a, (asm_1_6183_n_sv_blk)		; Hyp.cls 6335
            cp 10		; Hyp.cls 6336
            jp z, asm_1_6183_n_sv_mem		; Hyp.cls 6337
            cp 11		; Hyp.cls 6338
            jp z, asm_1_6183_n_sv_ptr		; Hyp.cls 6339
            cp 13		; Hyp.cls 6340
            jp z, asm_1_6183_n_sv_store		; Hyp.cls 6341
            cp 14		; Hyp.cls 6342
            jp z, asm_1_6183_n_sv_store		; Hyp.cls 6343
            cp 15		; Hyp.cls 6344
            jp z, asm_1_6183_n_sv_tab		; Hyp.cls 6345
            cp 16		; Hyp.cls 6346
            jp c, asm_1_6183_n_sv_err		; Hyp.cls 6347
            cp 20		; Hyp.cls 6348
            jp c, asm_1_6183_n_sv_claim		; Hyp.cls 6349
            cp 28		; Hyp.cls 6350
            jp c, asm_1_6183_n_sv_net		; Hyp.cls 6351
            cp 34		; Hyp.cls 6352
            jp c, asm_1_6183_n_sv_port		; Hyp.cls 6353
            jp z, asm_1_6183_n_pt_list		; Hyp.cls 6354
asm_1_6183_n_sv_err:		; Hyp.cls 6355
            ld sp, (asm_1_6183_n_sv_sp)		; Hyp.cls 6356
            ld a, 255		; Hyp.cls 6357
            ret		; Hyp.cls 6358
asm_1_6183_n_sv_ok:		; Hyp.cls 6359
            ld sp, (asm_1_6183_n_sv_sp)		; Hyp.cls 6360
            xor a		; Hyp.cls 6361
            ret		; Hyp.cls 6362
; 10: memory
asm_1_6183_n_sv_mem:		; Hyp.cls 6364
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 6365
            cp 4		; Hyp.cls 6366
            jr z, asm_1_6183_n_sv_m4             ; 4: the caller's Word(6) into slot Word(2) at Word(4) [6367]
            ld hl, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 6368
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 6369
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 6370
            or a		; Hyp.cls 6371
            jr nz, asm_1_6183_n_sv_m1		; Hyp.cls 6372
            ld de, (mem_count)      ; 0: a page (below Pages) [6373]
            push hl		; Hyp.cls 6374
            or a		; Hyp.cls 6375
            sbc hl, de		; Hyp.cls 6376
            pop hl		; Hyp.cls 6377
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 6378
            call asm_1_6183_n_sv_pgset		; Hyp.cls 6379
            ld (asm_1_6183_n_sv_ss), bc		; Hyp.cls 6380
            ld a, 1		; Hyp.cls 6381
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 6382
            jr asm_1_6183_n_sv_mgo		; Hyp.cls 6383
asm_1_6183_n_sv_m1:		; Hyp.cls 6384
            dec a		; Hyp.cls 6385
            jr nz, asm_1_6183_n_sv_m2		; Hyp.cls 6386
            ld (asm_1_6183_n_sv_ss), hl          ; 1: a ROM [6387]
            ld a, 1		; Hyp.cls 6388
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 6389
            ld a, 3		; Hyp.cls 6390
            jr asm_1_6183_n_sv_mgo1		; Hyp.cls 6391
asm_1_6183_n_sv_m2:		; Hyp.cls 6392
            dec a		; Hyp.cls 6393
            jr nz, asm_1_6183_n_sv_m3		; Hyp.cls 6394
            ld a, 4                 ; 2: main RAM [6395]
            jr asm_1_6183_n_sv_mgo1		; Hyp.cls 6396
asm_1_6183_n_sv_m3:		; Hyp.cls 6397
            dec a		; Hyp.cls 6398
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 6399
            call asm_1_6183_n_sv_slot            ; 3: a slot's memory (one in use) [6400]
            jp z, asm_1_6183_n_sv_err		; Hyp.cls 6401
            ld (asm_1_6183_n_sv_ss), de		; Hyp.cls 6402
            ld a, 2		; Hyp.cls 6403
            jr asm_1_6183_n_sv_mgo1		; Hyp.cls 6404
asm_1_6183_n_sv_mgo:		; Hyp.cls 6405
            ld a, 1		; Hyp.cls 6406
asm_1_6183_n_sv_mgo1:		; Hyp.cls 6407
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 6408
            call asm_1_6183_n_sv_copy		; Hyp.cls 6409
            jr asm_1_6183_n_sv_ok		; Hyp.cls 6410
; 10 Byte(1) 4: the caller's own Word(6) written into slot Word(2) at Word(4), Word(8) bytes
asm_1_6183_n_sv_m4:		; Hyp.cls 6412
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 6413
            call asm_1_6183_n_sv_slot            ; the target slot (one in use): DE its RAM setting [6414]
            jp z, asm_1_6183_n_sv_err		; Hyp.cls 6415
            ld (asm_1_6183_n_sv_ds), de          ; dest: that slot's bank, at Word(4) [6416]
            ld a, 2		; Hyp.cls 6417
            ld (asm_1_6183_n_sv_dk), a		; Hyp.cls 6418
            ld hl, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 6419
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6420
            ld hl, (var_hyp_svc_setting)      ; source: the caller's bank, at Word(6) [6421]
            ld (asm_1_6183_n_sv_ss), hl		; Hyp.cls 6422
            ld a, 2		; Hyp.cls 6423
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 6424
            ld hl, (asm_1_6183_n_sv_blk + 6)		; Hyp.cls 6425
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 6426
            xor a		; Hyp.cls 6427
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 6428
            call asm_1_6183_n_sv_copy		; Hyp.cls 6429
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6430
; HL = a slot number: Z when it isn't one in use, else DE = its RAM setting
asm_1_6183_n_sv_slot:		; Hyp.cls 6432
            ld a, h		; Hyp.cls 6433
            or a		; Hyp.cls 6434
            jr nz, asm_1_6183_n_sv_sl0		; Hyp.cls 6435
            or l		; Hyp.cls 6436
            ret z		; Hyp.cls 6437
            ld de, (var_hyp_svns)		; Hyp.cls 6438
            ld a, (de)		; Hyp.cls 6439
            cp l		; Hyp.cls 6440
            jr c, asm_1_6183_n_sv_sl0		; Hyp.cls 6441
            add hl, hl		; Hyp.cls 6442
            push hl		; Hyp.cls 6443
            ld de, (var_hyp_svst)		; Hyp.cls 6444
            add hl, de		; Hyp.cls 6445
            ld a, (hl)		; Hyp.cls 6446
            pop hl		; Hyp.cls 6447
            or a		; Hyp.cls 6448
            ret z		; Hyp.cls 6449
            ld de, (var_hyp_svsg)		; Hyp.cls 6450
            add hl, de		; Hyp.cls 6451
            ld e, (hl)		; Hyp.cls 6452
            inc hl		; Hyp.cls 6453
            ld d, (hl)		; Hyp.cls 6454
            or 1                    ; (NZ) [6455]
            ret		; Hyp.cls 6456
asm_1_6183_n_sv_sl0:		; Hyp.cls 6457
            xor a		; Hyp.cls 6458
            ret		; Hyp.cls 6459
; 13 / 14: a 2K block of the store (13 from the slot, 14 to it) - Byte(1) 1: from Word(4) bytes into
; the block (any part of its 16K page, not past the page's end: Pluto's KEYMAN reads a key a byte at a time)
asm_1_6183_n_sv_store:		; Hyp.cls 6462
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 6463
            ld a, h		; Hyp.cls 6464
            or a		; Hyp.cls 6465
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 6466
            ld a, l		; Hyp.cls 6467
            and 7		; Hyp.cls 6468
            add a, a		; Hyp.cls 6469
            add a, a		; Hyp.cls 6470
            add a, a		; Hyp.cls 6471
            ld (asm_1_6183_n_sv_sa + 1), a       ; the block's place in its page [6472]
            xor a		; Hyp.cls 6473
            ld (asm_1_6183_n_sv_sa), a		; Hyp.cls 6474
            srl l		; Hyp.cls 6475
            srl l		; Hyp.cls 6476
            srl l		; Hyp.cls 6477
            ld a, (asm_1_6183_n_sv_blk + 1)      ; Byte(1) 1: Word(4) bytes on from the block's start (its page's end the limit) [6478]
            or a		; Hyp.cls 6479
            jr z, asm_1_6183_n_sv_sto0		; Hyp.cls 6480
            ld a, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 6481
            ld (asm_1_6183_n_sv_sa), a		; Hyp.cls 6482
            ld a, (asm_1_6183_n_sv_blk + 5)		; Hyp.cls 6483
            ld b, a		; Hyp.cls 6484
            ld a, (asm_1_6183_n_sv_sa + 1)		; Hyp.cls 6485
            add a, b		; Hyp.cls 6486
            and #3F		; Hyp.cls 6487
            ld (asm_1_6183_n_sv_sa + 1), a		; Hyp.cls 6488
asm_1_6183_n_sv_sto0:		; Hyp.cls 6489
            ld h, #FF               ; its page: the slot's byte at #FF00 + block / 8 [6490]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 6491
            call asm_1_6183_n_sv_sw		; Hyp.cls 6492
            push bc		; Hyp.cls 6493
            pop ix		; Hyp.cls 6494
            ld iy, (var_hyp_svp)		; Hyp.cls 6495
            ld de, asm_1_6183_n_sv_tmp		; Hyp.cls 6496
            ld a, 1		; Hyp.cls 6497
            call asm_1_6183_n_sv_dx		; Hyp.cls 6498
            ld a, (asm_1_6183_n_sv_tmp)		; Hyp.cls 6499
            or a		; Hyp.cls 6500
            jp z, asm_1_6183_n_sv_err		; Hyp.cls 6501
            ld l, a		; Hyp.cls 6502
            ld h, 0		; Hyp.cls 6503
            call asm_1_6183_n_sv_pgset		; Hyp.cls 6504
            ld (asm_1_6183_n_sv_ss), bc		; Hyp.cls 6505
            ld a, 1		; Hyp.cls 6506
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 6507
            ld a, (asm_1_6183_n_sv_blk)		; Hyp.cls 6508
            cp 14		; Hyp.cls 6509
            jr z, asm_1_6183_n_sv_st1		; Hyp.cls 6510
            ld hl, (asm_1_6183_n_sv_sa)          ; 13: the slot to the page [6511]
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6512
            ld hl, (asm_1_6183_n_sv_ss)		; Hyp.cls 6513
            ld (asm_1_6183_n_sv_ds), hl		; Hyp.cls 6514
            ld a, 1		; Hyp.cls 6515
            ld (asm_1_6183_n_sv_dk), a		; Hyp.cls 6516
            ld hl, (asm_1_6183_n_sv_blk + 6)		; Hyp.cls 6517
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 6518
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6519
            ld (asm_1_6183_n_sv_ss), hl		; Hyp.cls 6520
            ld a, 2		; Hyp.cls 6521
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 6522
asm_1_6183_n_sv_st1:		; Hyp.cls 6523
            call asm_1_6183_n_sv_copy		; Hyp.cls 6524
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6525
; 11: the pointer, while the slot is in front
asm_1_6183_n_sv_ptr:		; Hyp.cls 6527
            ld hl, (var_hyp_svfr)		; Hyp.cls 6528
            ld a, (hl)		; Hyp.cls 6529
            ld hl, var_hyp_svc_t		; Hyp.cls 6530
            cp (hl)		; Hyp.cls 6531
            jp nz, asm_1_6183_n_sv_ok		; Hyp.cls 6532
            ld a, (var_hyp_pon)		; Hyp.cls 6533
            or a		; Hyp.cls 6534
            call nz, asm_1_6183_n_pt_xor		; Hyp.cls 6535
            xor a		; Hyp.cls 6536
            ld (var_hyp_pon), a		; Hyp.cls 6537
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 6538
            or a		; Hyp.cls 6539
            jp z, asm_1_6183_n_sv_ok		; Hyp.cls 6540
            ld a, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 6541
            ld hl, var_hyp_scc		; Hyp.cls 6542
            cp (hl)		; Hyp.cls 6543
            jp nc, asm_1_6183_n_sv_ok            ; (off the screen: none) [6544]
            ld (var_hyp_pox), a		; Hyp.cls 6545
            ld a, (asm_1_6183_n_sv_blk + 3)		; Hyp.cls 6546
            ld (var_hyp_poy), a		; Hyp.cls 6547
            call asm_1_6183_n_pt_xor		; Hyp.cls 6548
            ld a, 1		; Hyp.cls 6549
            ld (var_hyp_pon), a		; Hyp.cls 6550
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6551
asm_1_6183_n_pt_xor:                             ; the checkerboard XORed at pox, poy (the screen is main RAM) [6552]
            ld a, (var_hyp_poy)		; Hyp.cls 6553
            ld e, a		; Hyp.cls 6554
            ld d, 0		; Hyp.cls 6555
            ld hl, 0		; Hyp.cls 6556
            ld a, (var_hyp_scc)		; Hyp.cls 6557
            ld b, 8		; Hyp.cls 6558
asm_1_6183_n_pt_mul:		; Hyp.cls 6559
            add hl, hl		; Hyp.cls 6560
            rlca		; Hyp.cls 6561
            jr nc, asm_1_6183_n_pt_mn		; Hyp.cls 6562
            add hl, de		; Hyp.cls 6563
asm_1_6183_n_pt_mn:		; Hyp.cls 6564
            djnz asm_1_6183_n_pt_mul		; Hyp.cls 6565
            ld a, (var_hyp_pox)		; Hyp.cls 6566
            ld e, a		; Hyp.cls 6567
            add hl, de		; Hyp.cls 6568
            ld de, (var_hyp_sco)		; Hyp.cls 6569
            add hl, de		; Hyp.cls 6570
            ld a, h		; Hyp.cls 6571
            and #07		; Hyp.cls 6572
            or #C0		; Hyp.cls 6573
            ld h, a		; Hyp.cls 6574
            ld b, 4		; Hyp.cls 6575
asm_1_6183_n_pt_ln:		; Hyp.cls 6576
            ld a, (hl)		; Hyp.cls 6577
            xor #AA		; Hyp.cls 6578
            ld (hl), a		; Hyp.cls 6579
            ld a, h		; Hyp.cls 6580
            add a, 8		; Hyp.cls 6581
            ld h, a		; Hyp.cls 6582
            ld a, (hl)		; Hyp.cls 6583
            xor #55		; Hyp.cls 6584
            ld (hl), a		; Hyp.cls 6585
            ld a, h		; Hyp.cls 6586
            add a, 8		; Hyp.cls 6587
            ld h, a		; Hyp.cls 6588
            djnz asm_1_6183_n_pt_ln		; Hyp.cls 6589
            ret		; Hyp.cls 6590
; 15: a table
asm_1_6183_n_sv_tab:		; Hyp.cls 6592
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 6593
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6594
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 6595
            or a		; Hyp.cls 6596
            jr z, asm_1_6183_n_sv_t0		; Hyp.cls 6597
            dec a		; Hyp.cls 6598
            jp z, asm_1_6183_n_sv_t1		; Hyp.cls 6599
            dec a		; Hyp.cls 6600
            jp z, asm_1_6183_n_sv_t2		; Hyp.cls 6601
            dec a		; Hyp.cls 6602
            jp z, asm_1_6183_n_sv_t3		; Hyp.cls 6603
            dec a		; Hyp.cls 6604
            jp z, asm_1_6183_n_sv_t4		; Hyp.cls 6605
            jp asm_1_6183_n_sv_err		; Hyp.cls 6606
; 4: the claims - CL_N records of 10 bytes: the slot holding it (0: a free record), the unit,
; the name (8 characters, spaces after it)
asm_1_6183_n_sv_t4:		; Hyp.cls 6609
            ld hl, asm_1_6183_n_sv_cl		; Hyp.cls 6610
            ld de, (asm_1_6183_n_sv_da)		; Hyp.cls 6611
            ld bc, asm_1_6183_n_CL_N * 10		; Hyp.cls 6612
            call asm_1_6183_n_sv_out		; Hyp.cls 6613
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6614
; 0: the slots - a word how many, then from 16 a record each: state, in front, MODE, the name's
; length, the name
asm_1_6183_n_sv_t0:		; Hyp.cls 6617
            call asm_1_6183_n_sv_clr		; Hyp.cls 6618
            ld hl, (var_hyp_svns)		; Hyp.cls 6619
            ld a, (hl)		; Hyp.cls 6620
            ld (asm_1_6183_n_sv_rec), a		; Hyp.cls 6621
            ld (asm_1_6183_n_sv_tn), a		; Hyp.cls 6622
            call asm_1_6183_n_sv_out16		; Hyp.cls 6623
            ld a, 1		; Hyp.cls 6624
            ld (asm_1_6183_n_sv_tj), a		; Hyp.cls 6625
asm_1_6183_n_sv_t0lp:		; Hyp.cls 6626
            ld a, (asm_1_6183_n_sv_tn)		; Hyp.cls 6627
            ld b, a		; Hyp.cls 6628
            ld a, (asm_1_6183_n_sv_tj)		; Hyp.cls 6629
            cp b		; Hyp.cls 6630
            jr z, asm_1_6183_n_sv_t0a		; Hyp.cls 6631
            jp nc, asm_1_6183_n_sv_ok		; Hyp.cls 6632
asm_1_6183_n_sv_t0a:		; Hyp.cls 6633
            ld hl, (asm_1_6183_n_sv_da)		; Hyp.cls 6634
            ld de, 16		; Hyp.cls 6635
            add hl, de		; Hyp.cls 6636
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6637
            call asm_1_6183_n_sv_clr		; Hyp.cls 6638
            ld a, (asm_1_6183_n_sv_tj)		; Hyp.cls 6639
            ld l, a		; Hyp.cls 6640
            ld h, 0		; Hyp.cls 6641
            add hl, hl		; Hyp.cls 6642
            ld de, (var_hyp_svst)		; Hyp.cls 6643
            add hl, de		; Hyp.cls 6644
            ld a, (hl)		; Hyp.cls 6645
            ld (asm_1_6183_n_sv_rec), a          ; its state [6646]
            ld hl, (var_hyp_svfr)		; Hyp.cls 6647
            ld a, (asm_1_6183_n_sv_tj)		; Hyp.cls 6648
            cp (hl)		; Hyp.cls 6649
            jr nz, asm_1_6183_n_sv_t0b		; Hyp.cls 6650
            ld a, 1		; Hyp.cls 6651
            ld (asm_1_6183_n_sv_rec + 1), a      ; in front [6652]
asm_1_6183_n_sv_t0b:		; Hyp.cls 6653
            ld a, (asm_1_6183_n_sv_rec)		; Hyp.cls 6654
            or a		; Hyp.cls 6655
            jr z, asm_1_6183_n_sv_t0d		; Hyp.cls 6656
            ld a, (asm_1_6183_n_sv_tj)           ; its RAM setting [6657]
            ld l, a		; Hyp.cls 6658
            ld h, 0		; Hyp.cls 6659
            add hl, hl		; Hyp.cls 6660
            ld de, (var_hyp_svsg)		; Hyp.cls 6661
            add hl, de		; Hyp.cls 6662
            ld e, (hl)		; Hyp.cls 6663
            inc hl		; Hyp.cls 6664
            ld d, (hl)		; Hyp.cls 6665
            ld (asm_1_6183_n_sv_tsg), de		; Hyp.cls 6666
            ld hl, 63113          ; MODE [6667]
            ld a, 1		; Hyp.cls 6668
            call asm_1_6183_n_sv_from		; Hyp.cls 6669
            ld a, (asm_1_6183_n_sv_tmp)		; Hyp.cls 6670
            ld (asm_1_6183_n_sv_rec + 2), a		; Hyp.cls 6671
            ld a, (asm_1_6183_n_sv_rec)		; Hyp.cls 6672
            cp 2		; Hyp.cls 6673
            jr nz, asm_1_6183_n_sv_t0d		; Hyp.cls 6674
            ld de, (asm_1_6183_n_sv_tsg)		; Hyp.cls 6675
            ld hl, #F6D8            ; the program's name: its length, then 12 [6676]
            ld a, 13		; Hyp.cls 6677
            call asm_1_6183_n_sv_from		; Hyp.cls 6678
            ld a, (asm_1_6183_n_sv_tmp)		; Hyp.cls 6679
            cp 13		; Hyp.cls 6680
            jr c, asm_1_6183_n_sv_t0c		; Hyp.cls 6681
            ld a, 12		; Hyp.cls 6682
asm_1_6183_n_sv_t0c:		; Hyp.cls 6683
            ld (asm_1_6183_n_sv_rec + 3), a		; Hyp.cls 6684
            ld hl, asm_1_6183_n_sv_tmp + 1		; Hyp.cls 6685
            ld de, asm_1_6183_n_sv_rec + 4		; Hyp.cls 6686
            ld bc, 12		; Hyp.cls 6687
            ldir		; Hyp.cls 6688
asm_1_6183_n_sv_t0d:		; Hyp.cls 6689
            ld hl, asm_1_6183_n_sv_tj		; Hyp.cls 6690
            push hl		; Hyp.cls 6691
            call asm_1_6183_n_sv_out16		; Hyp.cls 6692
            pop hl		; Hyp.cls 6693
            inc (hl)		; Hyp.cls 6694
            jp asm_1_6183_n_sv_t0lp		; Hyp.cls 6695
; 1: the memory - words: the tables' end, the top, the pages, total K, free pages; from 16 a byte a page
asm_1_6183_n_sv_t1:		; Hyp.cls 6697
            call asm_1_6183_n_sv_clr		; Hyp.cls 6698
            ld hl, (mem_tend)		; Hyp.cls 6699
            ld (asm_1_6183_n_sv_rec), hl		; Hyp.cls 6700
            call mem_top		; Hyp.cls 6701
            ld (asm_1_6183_n_sv_rec + 2), hl		; Hyp.cls 6702
            ld hl, (mem_count)		; Hyp.cls 6703
            ld (asm_1_6183_n_sv_rec + 4), hl		; Hyp.cls 6704
            call mem_ramsize		; Hyp.cls 6705
            ld (asm_1_6183_n_sv_rec + 6), hl		; Hyp.cls 6706
            call mem_freepages		; Hyp.cls 6707
            ld (asm_1_6183_n_sv_rec + 8), hl		; Hyp.cls 6708
            ld hl, asm_1_6183_n_sv_rec		; Hyp.cls 6709
            ld de, (asm_1_6183_n_sv_da)		; Hyp.cls 6710
            ld bc, 18               ; (and pages 0, 1: 0) [6711]
            call asm_1_6183_n_sv_out		; Hyp.cls 6712
            ld hl, (mem_count)      ; pages 2 on: the RAT (2030 at most) [6713]
            dec hl		; Hyp.cls 6714
            ld a, h		; Hyp.cls 6715
            or l		; Hyp.cls 6716
            jp z, asm_1_6183_n_sv_ok		; Hyp.cls 6717
            ld de, 2031		; Hyp.cls 6718
            or a		; Hyp.cls 6719
            sbc hl, de		; Hyp.cls 6720
            add hl, de		; Hyp.cls 6721
            jr c, asm_1_6183_n_sv_t1a		; Hyp.cls 6722
            ld hl, 2030		; Hyp.cls 6723
asm_1_6183_n_sv_t1a:		; Hyp.cls 6724
            ld (asm_1_6183_n_sv_n), hl		; Hyp.cls 6725
            ld hl, (mem_ttype)		; Hyp.cls 6726
            inc hl		; Hyp.cls 6727
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 6728
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 6729
            ld de, 18		; Hyp.cls 6730
            add hl, de		; Hyp.cls 6731
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6732
            xor a		; Hyp.cls 6733
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 6734
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 6735
            call asm_1_6183_n_sv_copy		; Hyp.cls 6736
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6737
; 2: the upper ROMs 0-31 - 64 bytes each: the first 16, then 48 of the name table (0s if none)
asm_1_6183_n_sv_t2:		; Hyp.cls 6739
    IFDEF NTC_ZXN		; Hyp.cls 6740
            jp asm_1_6183_n_sv_err               ; zxn: no upper ROMs [6741]
    ENDIF		; Hyp.cls 6742
            xor a		; Hyp.cls 6743
            ld (asm_1_6183_n_sv_tj), a		; Hyp.cls 6744
asm_1_6183_n_sv_t2lp:		; Hyp.cls 6745
            call asm_1_6183_n_sv_clr		; Hyp.cls 6746
            ld a, (asm_1_6183_n_sv_tj)		; Hyp.cls 6747
            ld c, a		; Hyp.cls 6748
            call #B90F              ; KL ROM SELECT (#C000 only: this code at #6000 stays) [6749]
            di		; Hyp.cls 6750
            push bc		; Hyp.cls 6751
            ld hl, #C000		; Hyp.cls 6752
            ld de, asm_1_6183_n_sv_rec		; Hyp.cls 6753
            ld bc, 16		; Hyp.cls 6754
            ldir		; Hyp.cls 6755
            ld hl, (asm_1_6183_n_sv_rec + 4)		; Hyp.cls 6756
            ld a, h		; Hyp.cls 6757
            and #C0		; Hyp.cls 6758
            cp #C0		; Hyp.cls 6759
            jr nz, asm_1_6183_n_sv_t2a		; Hyp.cls 6760
            ld de, #FF90		; Hyp.cls 6761
            or a		; Hyp.cls 6762
            sbc hl, de		; Hyp.cls 6763
            add hl, de		; Hyp.cls 6764
            jr nc, asm_1_6183_n_sv_t2a		; Hyp.cls 6765
            ld de, asm_1_6183_n_sv_rec + 16		; Hyp.cls 6766
            ld bc, 48		; Hyp.cls 6767
            ldir		; Hyp.cls 6768
asm_1_6183_n_sv_t2a:		; Hyp.cls 6769
            pop bc		; Hyp.cls 6770
            call #B918              ; KL ROM DESELECT [6771]
            di		; Hyp.cls 6772
            ld hl, asm_1_6183_n_sv_rec		; Hyp.cls 6773
            ld de, (asm_1_6183_n_sv_da)		; Hyp.cls 6774
            ld bc, 64		; Hyp.cls 6775
            call asm_1_6183_n_sv_out		; Hyp.cls 6776
            ld hl, (asm_1_6183_n_sv_da)		; Hyp.cls 6777
            ld de, 64		; Hyp.cls 6778
            add hl, de		; Hyp.cls 6779
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6780
            ld hl, asm_1_6183_n_sv_tj		; Hyp.cls 6781
            inc (hl)		; Hyp.cls 6782
            ld a, (hl)		; Hyp.cls 6783
            cp 32		; Hyp.cls 6784
            jr c, asm_1_6183_n_sv_t2lp		; Hyp.cls 6785
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6786
; 3: the RAM discs - the driver's table (its page, #6A00: 128 bytes), 0s if none
asm_1_6183_n_sv_t3:		; Hyp.cls 6788
            call asm_1_6183_n_sv_clr		; Hyp.cls 6789
            ld hl, (var_hyp_svdp)		; Hyp.cls 6790
            ld e, (hl)		; Hyp.cls 6791
            inc hl		; Hyp.cls 6792
            ld d, (hl)		; Hyp.cls 6793
            ld a, d		; Hyp.cls 6794
            or e		; Hyp.cls 6795
            jr z, asm_1_6183_n_sv_t3a		; Hyp.cls 6796
            ex de, hl		; Hyp.cls 6797
            call asm_1_6183_n_sv_pgset		; Hyp.cls 6798
            ld (asm_1_6183_n_sv_ss), bc		; Hyp.cls 6799
            ld hl, #6A00		; Hyp.cls 6800
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 6801
            ld hl, 128		; Hyp.cls 6802
            ld (asm_1_6183_n_sv_n), hl		; Hyp.cls 6803
            ld a, 1		; Hyp.cls 6804
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 6805
            xor a		; Hyp.cls 6806
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 6807
            call asm_1_6183_n_sv_copy		; Hyp.cls 6808
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6809
asm_1_6183_n_sv_t3a:		; Hyp.cls 6810
            ld hl, asm_1_6183_n_sv_rec		; Hyp.cls 6811
            ld de, (asm_1_6183_n_sv_da)		; Hyp.cls 6812
            ld bc, 128		; Hyp.cls 6813
            call asm_1_6183_n_sv_out		; Hyp.cls 6814
            jp asm_1_6183_n_sv_ok		; Hyp.cls 6815
; sv_from - A bytes from slot (sv_tsg's) HL into sv_tmp
asm_1_6183_n_sv_from:		; Hyp.cls 6817
            ld de, (asm_1_6183_n_sv_tsg)		; Hyp.cls 6818
            push af		; Hyp.cls 6819
            call asm_1_6183_n_sv_sw		; Hyp.cls 6820
            push bc		; Hyp.cls 6821
            pop ix		; Hyp.cls 6822
            ld iy, (var_hyp_svp)		; Hyp.cls 6823
            ld de, asm_1_6183_n_sv_tmp		; Hyp.cls 6824
            pop af		; Hyp.cls 6825
            jp asm_1_6183_n_sv_dx		; Hyp.cls 6826
; sv_clr - sv_rec (128 bytes) 0
asm_1_6183_n_sv_clr:		; Hyp.cls 6828
            ld hl, asm_1_6183_n_sv_rec		; Hyp.cls 6829
            ld de, asm_1_6183_n_sv_rec + 1		; Hyp.cls 6830
            ld bc, 127		; Hyp.cls 6831
            ld (hl), 0		; Hyp.cls 6832
            ldir		; Hyp.cls 6833
            ret		; Hyp.cls 6834
; sv_out16 - sv_rec's first 16 to the slot at sv_da; sv_out - BC bytes from HL (here) to the slot's DE
asm_1_6183_n_sv_out16:		; Hyp.cls 6836
            ld hl, asm_1_6183_n_sv_rec		; Hyp.cls 6837
            ld de, (asm_1_6183_n_sv_da)		; Hyp.cls 6838
            ld bc, 16		; Hyp.cls 6839
asm_1_6183_n_sv_out:		; Hyp.cls 6840
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 6841
            ld (asm_1_6183_n_sv_da), de		; Hyp.cls 6842
            ld (asm_1_6183_n_sv_n), bc		; Hyp.cls 6843
            ld a, 1		; Hyp.cls 6844
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 6845
            ld hl, (var_hyp_svp)		; Hyp.cls 6846
            ld (asm_1_6183_n_sv_ss), hl		; Hyp.cls 6847
            xor a		; Hyp.cls 6848
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 6849
            ld hl, (asm_1_6183_n_sv_da)		; Hyp.cls 6850
            push hl		; Hyp.cls 6851
            call asm_1_6183_n_sv_copy		; Hyp.cls 6852
            pop hl		; Hyp.cls 6853
            ld (asm_1_6183_n_sv_da), hl          ; (where it went: kept) [6854]
            ret		; Hyp.cls 6855
; sv_copy - sv_n bytes from the source (sv_sk: 0 main RAM outside the window, 1 a page - RAM setting
; sv_ss, 2 a bank - C2 setting sv_ss, 3 ROM sv_ss, 4 main RAM anywhere) at sv_sa to the
; destination (sv_dk: 1 a page, 2 a bank; sv_ds) at sv_da, 128 at most a go, none across a 16K
; page's end; sv_stop: at the source's page end, stop
asm_1_6183_n_sv_copy:		; Hyp.cls 6860
            ld hl, (asm_1_6183_n_sv_n)		; Hyp.cls 6861
            ld a, h		; Hyp.cls 6862
            or l		; Hyp.cls 6863
            ret z		; Hyp.cls 6864
            ld bc, 128		; Hyp.cls 6865
            or a		; Hyp.cls 6866
            sbc hl, bc		; Hyp.cls 6867
            add hl, bc		; Hyp.cls 6868
            jr nc, asm_1_6183_n_sc_c1		; Hyp.cls 6869
            ld b, h		; Hyp.cls 6870
            ld c, l		; Hyp.cls 6871
asm_1_6183_n_sc_c1:		; Hyp.cls 6872
            ld (asm_1_6183_n_sv_c), bc		; Hyp.cls 6873
            ld a, (asm_1_6183_n_sv_sk)		; Hyp.cls 6874
            or a		; Hyp.cls 6875
            jr z, asm_1_6183_n_sc_dl		; Hyp.cls 6876
            ld hl, (asm_1_6183_n_sv_sa)		; Hyp.cls 6877
            call asm_1_6183_n_sc_room		; Hyp.cls 6878
asm_1_6183_n_sc_dl:		; Hyp.cls 6879
            ld hl, (asm_1_6183_n_sv_da)		; Hyp.cls 6880
            call asm_1_6183_n_sc_room		; Hyp.cls 6881
            ld a, (asm_1_6183_n_sv_sk)           ; the source: IX its RAM setting, HL where [6882]
            ld hl, (asm_1_6183_n_sv_sa)		; Hyp.cls 6883
            ld ix, 0		; Hyp.cls 6884
            or a		; Hyp.cls 6885
            jr z, asm_1_6183_n_sc_sok		; Hyp.cls 6886
            cp 1		; Hyp.cls 6887
            jr nz, asm_1_6183_n_sc_s2		; Hyp.cls 6888
            ld ix, (asm_1_6183_n_sv_ss)		; Hyp.cls 6889
            call asm_1_6183_n_sc_win		; Hyp.cls 6890
            jr asm_1_6183_n_sc_sok		; Hyp.cls 6891
asm_1_6183_n_sc_s2:		; Hyp.cls 6892
            cp 2		; Hyp.cls 6893
            jr nz, asm_1_6183_n_sc_s3		; Hyp.cls 6894
            ld de, (asm_1_6183_n_sv_ss)		; Hyp.cls 6895
            call asm_1_6183_n_sv_sw		; Hyp.cls 6896
            push bc		; Hyp.cls 6897
            pop ix		; Hyp.cls 6898
            jr asm_1_6183_n_sc_sok		; Hyp.cls 6899
asm_1_6183_n_sc_s3:		; Hyp.cls 6900
            cp 3		; Hyp.cls 6901
            jr nz, asm_1_6183_n_sc_s4		; Hyp.cls 6902
    IFDEF NTC_ZXN		; Hyp.cls 6903
            jp asm_1_6183_n_sv_err               ; zxn: no upper ROMs [6904]
    ENDIF		; Hyp.cls 6905
            ld a, (asm_1_6183_n_sv_ss)           ; a ROM: its bytes into buf first [6906]
            ld c, a		; Hyp.cls 6907
            call #B90F              ; KL ROM SELECT [6908]
            di		; Hyp.cls 6909
            push bc		; Hyp.cls 6910
            ld hl, (asm_1_6183_n_sv_sa)		; Hyp.cls 6911
            ld a, h		; Hyp.cls 6912
            or #C0		; Hyp.cls 6913
            ld h, a		; Hyp.cls 6914
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6915
            ld bc, (asm_1_6183_n_sv_c)		; Hyp.cls 6916
            ldir		; Hyp.cls 6917
            pop bc		; Hyp.cls 6918
            call #B918              ; KL ROM DESELECT [6919]
            di		; Hyp.cls 6920
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6921
            jr asm_1_6183_n_sc_sok		; Hyp.cls 6922
asm_1_6183_n_sc_s4:		; Hyp.cls 6923
            ld a, h                 ; main RAM: its #4000-#7FFF is page 1 [6924]
            and #C0		; Hyp.cls 6925
            cp #40		; Hyp.cls 6926
            jr nz, asm_1_6183_n_sc_sok		; Hyp.cls 6927
            push hl		; Hyp.cls 6928
            ld hl, 1		; Hyp.cls 6929
            call asm_1_6183_n_sv_pgset		; Hyp.cls 6930
            pop hl		; Hyp.cls 6931
            push bc		; Hyp.cls 6932
            pop ix		; Hyp.cls 6933
asm_1_6183_n_sc_sok:		; Hyp.cls 6934
            push hl		; Hyp.cls 6935
            ld a, (asm_1_6183_n_sv_dk)           ; the destination: IY, DE [6936]
            ld hl, (asm_1_6183_n_sv_da)		; Hyp.cls 6937
            cp 1		; Hyp.cls 6938
            jr nz, asm_1_6183_n_sc_d2		; Hyp.cls 6939
            ld iy, (asm_1_6183_n_sv_ds)		; Hyp.cls 6940
            call asm_1_6183_n_sc_win		; Hyp.cls 6941
            jr asm_1_6183_n_sc_dok		; Hyp.cls 6942
asm_1_6183_n_sc_d2:		; Hyp.cls 6943
            ld de, (asm_1_6183_n_sv_ds)		; Hyp.cls 6944
            call asm_1_6183_n_sv_sw		; Hyp.cls 6945
            push bc		; Hyp.cls 6946
            pop iy		; Hyp.cls 6947
asm_1_6183_n_sc_dok:		; Hyp.cls 6948
            ex de, hl		; Hyp.cls 6949
            pop hl		; Hyp.cls 6950
            ld a, (asm_1_6183_n_sv_c)		; Hyp.cls 6951
            call asm_1_6183_n_sv_dx		; Hyp.cls 6952
            ld bc, (asm_1_6183_n_sv_c)		; Hyp.cls 6953
            ld hl, (asm_1_6183_n_sv_sa)		; Hyp.cls 6954
            add hl, bc		; Hyp.cls 6955
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 6956
            ld hl, (asm_1_6183_n_sv_da)		; Hyp.cls 6957
            add hl, bc		; Hyp.cls 6958
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 6959
            ld hl, (asm_1_6183_n_sv_n)		; Hyp.cls 6960
            or a		; Hyp.cls 6961
            sbc hl, bc		; Hyp.cls 6962
            ld (asm_1_6183_n_sv_n), hl		; Hyp.cls 6963
            ld a, (asm_1_6183_n_sv_stop)		; Hyp.cls 6964
            or a		; Hyp.cls 6965
            jp z, asm_1_6183_n_sv_copy		; Hyp.cls 6966
            ld a, (asm_1_6183_n_sv_sa + 1)		; Hyp.cls 6967
            and #3F		; Hyp.cls 6968
            ld b, a		; Hyp.cls 6969
            ld a, (asm_1_6183_n_sv_sa)		; Hyp.cls 6970
            or b		; Hyp.cls 6971
            jp nz, asm_1_6183_n_sv_copy		; Hyp.cls 6972
            ret		; Hyp.cls 6973
asm_1_6183_n_sc_room:                            ; sv_c no more than to HL's 16K page's end [6974]
            ld a, h		; Hyp.cls 6975
            and #3F		; Hyp.cls 6976
            ld h, a		; Hyp.cls 6977
            ex de, hl		; Hyp.cls 6978
            ld hl, 16384		; Hyp.cls 6979
            or a		; Hyp.cls 6980
            sbc hl, de		; Hyp.cls 6981
            ld de, (asm_1_6183_n_sv_c)		; Hyp.cls 6982
            or a		; Hyp.cls 6983
            sbc hl, de		; Hyp.cls 6984
            ret nc		; Hyp.cls 6985
            add hl, de		; Hyp.cls 6986
            ld (asm_1_6183_n_sv_c), hl		; Hyp.cls 6987
            ret		; Hyp.cls 6988
asm_1_6183_n_sc_win:                             ; HL: its place in the window [6989]
            ld a, h		; Hyp.cls 6990
            and #3F		; Hyp.cls 6991
            or #40		; Hyp.cls 6992
            ld h, a		; Hyp.cls 6993
            ret		; Hyp.cls 6994
; sv_sw - DE = a bank's C2 setting, HL = an address in it: BC = the setting with its page in the
; window, HL = the address there
asm_1_6183_n_sv_sw:		; Hyp.cls 6997
            ld a, h		; Hyp.cls 6998
            rlca		; Hyp.cls 6999
            rlca		; Hyp.cls 7000
            and 3		; Hyp.cls 7001
            add a, 4		; Hyp.cls 7002
            ld b, a		; Hyp.cls 7003
            ld a, e		; Hyp.cls 7004
            and #F8		; Hyp.cls 7005
            or b		; Hyp.cls 7006
            ld c, a		; Hyp.cls 7007
            ld b, d		; Hyp.cls 7008
            jr asm_1_6183_n_sc_win		; Hyp.cls 7009
; sv_pgset - HL = a page: BC = its RAM setting (the Memory class's port table; 0 main RAM)
asm_1_6183_n_sv_pgset:		; Hyp.cls 7011
            ld a, h		; Hyp.cls 7012
            or l		; Hyp.cls 7013
            ld bc, #7FC0		; Hyp.cls 7014
            ret z		; Hyp.cls 7015
            add hl, hl		; Hyp.cls 7016
            ld de, (mem_tport)		; Hyp.cls 7017
            add hl, de		; Hyp.cls 7018
            dec hl		; Hyp.cls 7019
            ld b, (hl)		; Hyp.cls 7020
            dec hl		; Hyp.cls 7021
            ld c, (hl)		; Hyp.cls 7022
            ret		; Hyp.cls 7023
; ---- 16-19: the claims - hardware a program drives itself (FDC, SOUND, MF2, NVRAM, M4 ...): a
; name (Byte(2-9): 8 characters, spaces after) and a unit (Byte(1): which of them - a LUN), held
; by one slot at a time; all a slot's freed when its program ends, is killed or reset (p 0). The
; answer: 16 claim - 0 yours (now, or already), else the slot holding it (255: CL_N in use);
; 17 release - 0 done, 1 not yours; 18 take - yours now, whoever had it: the slot that had it
; (0 nobody); 19 held - 0 yours, else the slot holding it (254 nobody)
asm_1_6183_n_CL_N:       equ 16		; Hyp.cls 7030
asm_1_6183_n_sv_claim:		; Hyp.cls 7031
            ld b, a                 ; B = the op [7032]
            call asm_1_6183_n_cl_find            ; Z: HL = its record [7033]
            ld a, (var_hyp_svc_t)		; Hyp.cls 7034
            ld c, a                 ; C = this slot [7035]
            jr nz, asm_1_6183_n_cl_none		; Hyp.cls 7036
            ld a, b		; Hyp.cls 7037
            cp 17		; Hyp.cls 7038
            jr z, asm_1_6183_n_cl_rel		; Hyp.cls 7039
            ld a, (hl)              ; who has it [7040]
            ld (asm_1_6183_n_sv_tn), a		; Hyp.cls 7041
            ld a, b		; Hyp.cls 7042
            cp 18		; Hyp.cls 7043
            jr nz, asm_1_6183_n_cl_who		; Hyp.cls 7044
            ld (hl), c              ; 18: taken [7045]
            ld a, (asm_1_6183_n_sv_tn)		; Hyp.cls 7046
            jr asm_1_6183_n_cl_ret		; Hyp.cls 7047
asm_1_6183_n_cl_who:		; Hyp.cls 7048
            ld a, (asm_1_6183_n_sv_tn)           ; 16, 19: 0 when it is this slot's [7049]
            cp c		; Hyp.cls 7050
            jp z, asm_1_6183_n_sv_ok		; Hyp.cls 7051
            jr asm_1_6183_n_cl_ret		; Hyp.cls 7052
asm_1_6183_n_cl_rel:		; Hyp.cls 7053
            ld a, (hl)		; Hyp.cls 7054
            cp c		; Hyp.cls 7055
            jr nz, asm_1_6183_n_cl_one		; Hyp.cls 7056
            ld (hl), 0		; Hyp.cls 7057
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7058
asm_1_6183_n_cl_none:		; Hyp.cls 7059
            ld a, b		; Hyp.cls 7060
            cp 17		; Hyp.cls 7061
            jr z, asm_1_6183_n_cl_one		; Hyp.cls 7062
            cp 19		; Hyp.cls 7063
            ld a, 254		; Hyp.cls 7064
            jr z, asm_1_6183_n_cl_ret		; Hyp.cls 7065
            ld hl, asm_1_6183_n_sv_cl            ; 16, 18: into a free record [7066]
            ld de, 10		; Hyp.cls 7067
            ld b, asm_1_6183_n_CL_N		; Hyp.cls 7068
asm_1_6183_n_cl_fr:		; Hyp.cls 7069
            ld a, (hl)		; Hyp.cls 7070
            or a		; Hyp.cls 7071
            jr z, asm_1_6183_n_cl_put		; Hyp.cls 7072
            add hl, de		; Hyp.cls 7073
            djnz asm_1_6183_n_cl_fr		; Hyp.cls 7074
            jp asm_1_6183_n_sv_err		; Hyp.cls 7075
asm_1_6183_n_cl_put:		; Hyp.cls 7076
            ld (hl), c		; Hyp.cls 7077
            inc hl		; Hyp.cls 7078
            ex de, hl		; Hyp.cls 7079
            ld hl, asm_1_6183_n_sv_blk + 1		; Hyp.cls 7080
            ld bc, 9		; Hyp.cls 7081
            ldir		; Hyp.cls 7082
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7083
asm_1_6183_n_cl_one:		; Hyp.cls 7084
            ld a, 1		; Hyp.cls 7085
asm_1_6183_n_cl_ret:		; Hyp.cls 7086
            ld sp, (asm_1_6183_n_sv_sp)		; Hyp.cls 7087
            ret		; Hyp.cls 7088
; cl_find - Z: HL = the record with sv_blk's unit and name, else NZ (B kept)
asm_1_6183_n_cl_find:		; Hyp.cls 7090
            ld hl, asm_1_6183_n_sv_cl		; Hyp.cls 7091
            ld c, asm_1_6183_n_CL_N		; Hyp.cls 7092
asm_1_6183_n_cl_f1:		; Hyp.cls 7093
            ld a, (hl)		; Hyp.cls 7094
            or a		; Hyp.cls 7095
            jr z, asm_1_6183_n_cl_f3             ; (a free record) [7096]
            push hl		; Hyp.cls 7097
            push bc		; Hyp.cls 7098
            inc hl		; Hyp.cls 7099
            ld de, asm_1_6183_n_sv_blk + 1		; Hyp.cls 7100
            ld b, 9		; Hyp.cls 7101
asm_1_6183_n_cl_f2:		; Hyp.cls 7102
            ld a, (de)		; Hyp.cls 7103
            cp (hl)		; Hyp.cls 7104
            jr nz, asm_1_6183_n_cl_f4		; Hyp.cls 7105
            inc hl		; Hyp.cls 7106
            inc de		; Hyp.cls 7107
            djnz asm_1_6183_n_cl_f2		; Hyp.cls 7108
asm_1_6183_n_cl_f4:		; Hyp.cls 7109
            pop bc		; Hyp.cls 7110
            pop hl		; Hyp.cls 7111
            ret z		; Hyp.cls 7112
asm_1_6183_n_cl_f3:		; Hyp.cls 7113
            ld de, 10		; Hyp.cls 7114
            add hl, de		; Hyp.cls 7115
            dec c		; Hyp.cls 7116
            jr nz, asm_1_6183_n_cl_f1		; Hyp.cls 7117
            or 1		; Hyp.cls 7118
            ret		; Hyp.cls 7119
; p 0: slot t's claims all freed
asm_1_6183_n_sv_cfree:		; Hyp.cls 7121
            ld a, (var_hyp_svc_t)		; Hyp.cls 7122
            ld c, a		; Hyp.cls 7123
            ld hl, asm_1_6183_n_sv_cl		; Hyp.cls 7124
            ld de, 10		; Hyp.cls 7125
            ld b, asm_1_6183_n_CL_N		; Hyp.cls 7126
asm_1_6183_n_cl_cf:		; Hyp.cls 7127
            ld a, (hl)		; Hyp.cls 7128
            cp c		; Hyp.cls 7129
            jr nz, asm_1_6183_n_cl_cf1		; Hyp.cls 7130
            ld (hl), 0		; Hyp.cls 7131
asm_1_6183_n_cl_cf1:		; Hyp.cls 7132
            add hl, de		; Hyp.cls 7133
            djnz asm_1_6183_n_cl_cf		; Hyp.cls 7134
            call asm_1_6183_n_pt_free            ; its ports closed, its calls forgotten (C = the slot) [7135]
            ld a, (asm_1_6183_n_nt_rom)          ; its sockets closed [7136]
            inc a		; Hyp.cls 7137
            jp z, asm_1_6183_n_sv_ok		; Hyp.cls 7138
            ld b, 0		; Hyp.cls 7139
asm_1_6183_n_cl_cs:		; Hyp.cls 7140
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 7141
            ld e, b		; Hyp.cls 7142
            ld d, 0		; Hyp.cls 7143
            add hl, de		; Hyp.cls 7144
            ld a, (hl)		; Hyp.cls 7145
            cp c		; Hyp.cls 7146
            jr nz, asm_1_6183_n_cl_cs1		; Hyp.cls 7147
            push bc		; Hyp.cls 7148
            ld a, b		; Hyp.cls 7149
            call asm_1_6183_n_nt_close		; Hyp.cls 7150
            pop bc		; Hyp.cls 7151
asm_1_6183_n_cl_cs1:		; Hyp.cls 7152
            inc b		; Hyp.cls 7153
            ld a, b		; Hyp.cls 7154
            cp 8		; Hyp.cls 7155
            jr c, asm_1_6183_n_cl_cs		; Hyp.cls 7156
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7157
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
;       1 a ZX Spectrum Next (a program built for the cyborgos platform runs on both)
;   21  a name looked up: Word(2) where it is, Byte(4) its length (63 at most) - 1: started
;       (22 with 255 then: the state, 0 found - its IP at +4)
;   22  socket Byte(1)'s 16 bytes to Word(2) (255: the lookup's): its state
;   23  a TCP socket: its number (255 none)
;   24  socket Byte(1) connected to IP Byte(2-5), port Word(6): 0 started (22: 1 still, 0 done)
;   25  Word(4) bytes (1-240) from Word(2) sent on socket Byte(1): 0 done
;   26  up to Word(4) bytes (2048 at most) of socket Byte(1)'s to Word(2): 0 done - how many
;       written back to the request's Word(6)
;   27  socket Byte(1) closed
asm_1_6183_n_NT_N:       equ 8                   ; sockets 0-7 [7179]
asm_1_6183_n_sv_net:		; Hyp.cls 7180
    IFDEF NTC_ZXN		; Hyp.cls 7181
            jp asm_1_6183_n_es_net               ; zxn: the ESP (below) [7182]
    ENDIF		; Hyp.cls 7183
            ld b, a		; Hyp.cls 7184
            cp 20		; Hyp.cls 7185
            jr z, asm_1_6183_n_nt_20		; Hyp.cls 7186
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 7187
            inc a		; Hyp.cls 7188
            jp z, asm_1_6183_n_sv_err            ; (no network) [7189]
            ld a, b		; Hyp.cls 7190
            cp 21		; Hyp.cls 7191
            jp z, asm_1_6183_n_nt_look		; Hyp.cls 7192
            cp 23		; Hyp.cls 7193
            jp z, asm_1_6183_n_nt_sock		; Hyp.cls 7194
            call asm_1_6183_n_nt_chk             ; (the rest: one of the slot's sockets) [7195]
            ld a, b		; Hyp.cls 7196
            cp 22		; Hyp.cls 7197
            jp z, asm_1_6183_n_nt_stat		; Hyp.cls 7198
            cp 24		; Hyp.cls 7199
            jp z, asm_1_6183_n_nt_conn		; Hyp.cls 7200
            cp 25		; Hyp.cls 7201
            jp z, asm_1_6183_n_nt_send		; Hyp.cls 7202
            cp 26		; Hyp.cls 7203
            jp z, asm_1_6183_n_nt_recv		; Hyp.cls 7204
            ld a, (asm_1_6183_n_sv_blk + 1)      ; 27 [7205]
            call asm_1_6183_n_nt_close		; Hyp.cls 7206
            jp asm_1_6183_n_nt_ans		; Hyp.cls 7207
asm_1_6183_n_nt_20:		; Hyp.cls 7208
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7209
            or a		; Hyp.cls 7210
            jr nz, asm_1_6183_n_nt_20a		; Hyp.cls 7211
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 7212
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7213
asm_1_6183_n_nt_20a:		; Hyp.cls 7214
            cp 7		; Hyp.cls 7215
            jp z, asm_1_6183_n_nt_shared		; Hyp.cls 7216
            cp 6		; Hyp.cls 7217
            jp z, asm_1_6183_n_nt_boot		; Hyp.cls 7218
            cp 5		; Hyp.cls 7219
            jp z, asm_1_6183_n_nt_host		; Hyp.cls 7220
            cp 4		; Hyp.cls 7221
            jr z, asm_1_6183_n_nt_uptime		; Hyp.cls 7222
            cp 3		; Hyp.cls 7223
            jr z, asm_1_6183_n_nt_time		; Hyp.cls 7224
            dec a		; Hyp.cls 7225
            jp nz, asm_1_6183_n_nt_off		; Hyp.cls 7226
    IFDEF NTC_ZXN		; Hyp.cls 7227
            jp asm_1_6183_n_sv_err               ; zxn: no M4 (the Next's own network is to come) [7228]
    ENDIF		; Hyp.cls 7229
            ld a, (asm_1_6183_n_sv_blk + 2)      ; on: the M4's ROM, where its answers and sockets are [7230]
            ld (asm_1_6183_n_nt_rom), a		; Hyp.cls 7231
            ld a, 1                 ; the network indicator: up [7232]
            ld (var_hyp_ntu), a		; Hyp.cls 7233
            ld hl, #FF02		; Hyp.cls 7234
            ld de, asm_1_6183_n_nt_rsp		; Hyp.cls 7235
            ld bc, 2		; Hyp.cls 7236
            call asm_1_6183_n_nt_rd		; Hyp.cls 7237
            ld hl, #FF06		; Hyp.cls 7238
            ld de, asm_1_6183_n_nt_skt		; Hyp.cls 7239
            ld bc, 2		; Hyp.cls 7240
            call asm_1_6183_n_nt_rd		; Hyp.cls 7241
            ld c, 255               ; M4 0: CyborgOS's [7242]
            call asm_1_6183_n_nt_m4c		; Hyp.cls 7243
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7244
asm_1_6183_n_nt_off:		; Hyp.cls 7245
    IFDEF NTC_ZXN		; Hyp.cls 7246
            jp asm_1_6183_n_sv_ok                ; zxn: nothing to close [7247]
    ENDIF		; Hyp.cls 7248
            ld b, 0                 ; off: every socket closed, M4 0 given back [7249]
asm_1_6183_n_nt_of1:		; Hyp.cls 7250
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 7251
            ld e, b		; Hyp.cls 7252
            ld d, 0		; Hyp.cls 7253
            add hl, de		; Hyp.cls 7254
            ld a, (hl)		; Hyp.cls 7255
            or a		; Hyp.cls 7256
            jr z, asm_1_6183_n_nt_of2		; Hyp.cls 7257
            push bc		; Hyp.cls 7258
            ld a, b		; Hyp.cls 7259
            call asm_1_6183_n_nt_close		; Hyp.cls 7260
            pop bc		; Hyp.cls 7261
asm_1_6183_n_nt_of2:		; Hyp.cls 7262
            inc b		; Hyp.cls 7263
            ld a, b		; Hyp.cls 7264
            cp asm_1_6183_n_NT_N		; Hyp.cls 7265
            jr c, asm_1_6183_n_nt_of1		; Hyp.cls 7266
            ld c, 0		; Hyp.cls 7267
            call asm_1_6183_n_nt_m4c		; Hyp.cls 7268
            ld a, 255		; Hyp.cls 7269
            ld (asm_1_6183_n_nt_rom), a		; Hyp.cls 7270
            xor a                   ; the network indicator: off [7271]
            ld (var_hyp_ntu), a		; Hyp.cls 7272
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7273
asm_1_6183_n_nt_time:		; Hyp.cls 7274
    IFDEF NTC_ZXN		; Hyp.cls 7275
            ld hl, (ntc_ticks)      ; zxn: the interrupt count (300 a second, as the CPC's) [7276]
    ELSE		; Hyp.cls 7277
            call #BD0D              ; 3: KL TIME PLEASE - its low word (300 a second) to Word(6) [7278]
            di		; Hyp.cls 7279
    ENDIF		; Hyp.cls 7280
            ld (asm_1_6183_n_sv_tmp + 4), hl		; Hyp.cls 7281
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7282
            ld de, 6		; Hyp.cls 7283
            add hl, de		; Hyp.cls 7284
            ex de, hl		; Hyp.cls 7285
            ld hl, asm_1_6183_n_sv_tmp + 4		; Hyp.cls 7286
            ld bc, 2		; Hyp.cls 7287
            call asm_1_6183_n_sv_out		; Hyp.cls 7288
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7289
asm_1_6183_n_nt_uptime:		; Hyp.cls 7290
    IFDEF NTC_ZXN		; Hyp.cls 7291
            ld hl, (ntc_ticks)      ; zxn: the interrupt count (16 bits: wraps at 65536 / 300 s) [7292]
            ld de, 0		; Hyp.cls 7293
    ELSE		; Hyp.cls 7294
            call #BD0D              ; 4: KL TIME PLEASE - all 32 bits (300 a second since the reset) to Word(6), Word(8) [7295]
            di		; Hyp.cls 7296
    ENDIF		; Hyp.cls 7297
            ld (asm_1_6183_n_sv_tmp + 4), hl		; Hyp.cls 7298
            ld (asm_1_6183_n_sv_tmp + 6), de		; Hyp.cls 7299
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7300
            ld de, 6		; Hyp.cls 7301
            add hl, de		; Hyp.cls 7302
            ex de, hl		; Hyp.cls 7303
            ld hl, asm_1_6183_n_sv_tmp + 4		; Hyp.cls 7304
            ld bc, 4		; Hyp.cls 7305
            call asm_1_6183_n_sv_out		; Hyp.cls 7306
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7307
asm_1_6183_n_nt_ans:		; Hyp.cls 7308
            ld a, (asm_1_6183_n_sv_tmp + 3)      ; the M4's answer [7309]
asm_1_6183_n_nt_ret:		; Hyp.cls 7310
            ld sp, (asm_1_6183_n_sv_sp)		; Hyp.cls 7311
            ret		; Hyp.cls 7312
asm_1_6183_n_nt_boot:                            ; 6: the boot drive's letter (CybSys.BootDrive: A, or the Next's D = [7313]
            ld a, (var_hyp_svbd)          ; C:CYBORGOS/): CD on it gives the slot a free letter, as on A and B [7314]
            jp asm_1_6183_n_nt_ret               ; (the letter is every slot's: its path changed would move them all) [7315]
asm_1_6183_n_nt_shared:                          ; 7: the other slots (open) on drive letter Byte(2) - their dv(), [7316]
            ld a, (var_hyp_svc_t)             ; 0 being the boot drive's (CybSys.Shared: CD moves a letter only [7317]
            ld c, a                 ; nobody else is on - a letter's path is every slot's) [7318]
            ld b, 0                 ; B = the count [7319]
            ld hl, (var_hyp_svns)		; Hyp.cls 7320
            ld a, (hl)		; Hyp.cls 7321
            or a		; Hyp.cls 7322
            jr z, asm_1_6183_n_ns_end		; Hyp.cls 7323
            ld e, a                 ; E = the slot [7324]
asm_1_6183_n_ns_lp:		; Hyp.cls 7325
            ld a, e		; Hyp.cls 7326
            cp c		; Hyp.cls 7327
            jr z, asm_1_6183_n_ns_nx		; Hyp.cls 7328
            ld l, e		; Hyp.cls 7329
            ld h, 0		; Hyp.cls 7330
            add hl, hl		; Hyp.cls 7331
            push hl		; Hyp.cls 7332
            push de		; Hyp.cls 7333
            ld de, (var_hyp_svst)		; Hyp.cls 7334
            add hl, de		; Hyp.cls 7335
            ld a, (hl)		; Hyp.cls 7336
            pop de		; Hyp.cls 7337
            pop hl		; Hyp.cls 7338
            or a		; Hyp.cls 7339
            jr z, asm_1_6183_n_ns_nx		; Hyp.cls 7340
            push de		; Hyp.cls 7341
            ld de, (var_hyp_svdv)		; Hyp.cls 7342
            add hl, de		; Hyp.cls 7343
            pop de		; Hyp.cls 7344
            ld a, (hl)		; Hyp.cls 7345
            or a		; Hyp.cls 7346
            jr nz, asm_1_6183_n_ns_d		; Hyp.cls 7347
            ld a, (var_hyp_svbd)		; Hyp.cls 7348
asm_1_6183_n_ns_d:		; Hyp.cls 7349
            ld d, a		; Hyp.cls 7350
            ld a, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7351
            cp d		; Hyp.cls 7352
            jr nz, asm_1_6183_n_ns_nx		; Hyp.cls 7353
            inc b		; Hyp.cls 7354
asm_1_6183_n_ns_nx:		; Hyp.cls 7355
            dec e		; Hyp.cls 7356
            jr nz, asm_1_6183_n_ns_lp		; Hyp.cls 7357
asm_1_6183_n_ns_end:		; Hyp.cls 7358
            ld a, b		; Hyp.cls 7359
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7360
asm_1_6183_n_nt_host:                            ; 5: the host machine (CybSys.Host): 0 an Amstrad CPC, 1 a ZX Spectrum Next [7361]
    IFDEF NTC_ZXN		; Hyp.cls 7362
            ld a, 1		; Hyp.cls 7363
    ELSE		; Hyp.cls 7364
            xor a		; Hyp.cls 7365
    ENDIF		; Hyp.cls 7366
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7367
; 21: a name looked up
asm_1_6183_n_nt_look:		; Hyp.cls 7369
            ld a, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7370
            cp 64		; Hyp.cls 7371
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 7372
            ld c, a		; Hyp.cls 7373
            ld b, 0		; Hyp.cls 7374
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7375
            ld de, asm_1_6183_n_nt_pk + 3		; Hyp.cls 7376
            push bc		; Hyp.cls 7377
            call asm_1_6183_n_sv_in		; Hyp.cls 7378
            pop bc		; Hyp.cls 7379
            ld hl, asm_1_6183_n_nt_pk + 3		; Hyp.cls 7380
            add hl, bc		; Hyp.cls 7381
            ld (hl), 0		; Hyp.cls 7382
            ld a, c		; Hyp.cls 7383
            add a, 3		; Hyp.cls 7384
            ld hl, #4336            ; C_NETHOSTIP [7385]
            call asm_1_6183_n_nt_hdr		; Hyp.cls 7386
            call asm_1_6183_n_nt_go		; Hyp.cls 7387
            jr asm_1_6183_n_nt_ans		; Hyp.cls 7388
; 22: a socket's 16 bytes to the slot
asm_1_6183_n_nt_stat:		; Hyp.cls 7390
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7391
            call asm_1_6183_n_nt_ent		; Hyp.cls 7392
            ld de, asm_1_6183_n_sv_tmp		; Hyp.cls 7393
            ld bc, 16		; Hyp.cls 7394
            call asm_1_6183_n_nt_rd		; Hyp.cls 7395
            ld hl, asm_1_6183_n_sv_tmp		; Hyp.cls 7396
            ld de, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7397
            ld bc, 16		; Hyp.cls 7398
            call asm_1_6183_n_sv_out		; Hyp.cls 7399
            ld a, (asm_1_6183_n_sv_tmp)		; Hyp.cls 7400
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7401
; 23: a TCP socket
asm_1_6183_n_nt_sock:		; Hyp.cls 7403
            ld hl, #0600            ; (domain 0, type 0, protocol 6: TCP) [7404]
            ld (asm_1_6183_n_nt_pk + 4), hl		; Hyp.cls 7405
            xor a		; Hyp.cls 7406
            ld (asm_1_6183_n_nt_pk + 3), a		; Hyp.cls 7407
            ld a, 5		; Hyp.cls 7408
            ld hl, #4331            ; C_NETSOCKET [7409]
            call asm_1_6183_n_nt_hdr		; Hyp.cls 7410
            call asm_1_6183_n_nt_go		; Hyp.cls 7411
            ld a, (asm_1_6183_n_sv_tmp + 3)		; Hyp.cls 7412
            cp asm_1_6183_n_NT_N		; Hyp.cls 7413
            jp nc, asm_1_6183_n_nt_sk1		; Hyp.cls 7414
            ld e, a		; Hyp.cls 7415
            ld d, 0		; Hyp.cls 7416
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 7417
            add hl, de		; Hyp.cls 7418
            ld a, (var_hyp_svc_t)		; Hyp.cls 7419
            ld (hl), a		; Hyp.cls 7420
            jp asm_1_6183_n_nt_ans		; Hyp.cls 7421
asm_1_6183_n_nt_sk1:		; Hyp.cls 7422
            cp 255		; Hyp.cls 7423
            jp z, asm_1_6183_n_nt_ret		; Hyp.cls 7424
            call asm_1_6183_n_nt_close           ; (one this can't keep: closed) [7425]
            ld a, 255		; Hyp.cls 7426
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7427
; 24: connected to an IP address and port
asm_1_6183_n_nt_conn:		; Hyp.cls 7429
            ld hl, asm_1_6183_n_sv_blk + 1		; Hyp.cls 7430
            ld de, asm_1_6183_n_nt_pk + 3		; Hyp.cls 7431
            ld bc, 7		; Hyp.cls 7432
            ldir		; Hyp.cls 7433
            ld a, 9		; Hyp.cls 7434
            ld hl, #4332            ; C_NETCONNECT [7435]
            call asm_1_6183_n_nt_hdr		; Hyp.cls 7436
            call asm_1_6183_n_nt_go		; Hyp.cls 7437
            jp asm_1_6183_n_nt_ans		; Hyp.cls 7438
; 25: bytes sent
asm_1_6183_n_nt_send:		; Hyp.cls 7440
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [7441]
            ld (var_hyp_nta), a		; Hyp.cls 7442
            ld hl, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7443
            ld a, h		; Hyp.cls 7444
            or a		; Hyp.cls 7445
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 7446
            ld a, l		; Hyp.cls 7447
            or a		; Hyp.cls 7448
            jp z, asm_1_6183_n_sv_err		; Hyp.cls 7449
            cp 241		; Hyp.cls 7450
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 7451
            ld (asm_1_6183_n_nt_pk + 4), hl		; Hyp.cls 7452
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7453
            ld (asm_1_6183_n_nt_pk + 3), a		; Hyp.cls 7454
            ld b, h		; Hyp.cls 7455
            ld c, l		; Hyp.cls 7456
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7457
            ld de, asm_1_6183_n_nt_pk + 6		; Hyp.cls 7458
            call asm_1_6183_n_sv_in		; Hyp.cls 7459
            ld a, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7460
            add a, 5		; Hyp.cls 7461
            ld hl, #4334            ; C_NETSEND [7462]
            call asm_1_6183_n_nt_hdr		; Hyp.cls 7463
            call asm_1_6183_n_nt_go		; Hyp.cls 7464
            jp asm_1_6183_n_nt_ans		; Hyp.cls 7465
; 26: bytes received
asm_1_6183_n_nt_recv:		; Hyp.cls 7467
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [7468]
            ld (var_hyp_nta), a		; Hyp.cls 7469
            ld hl, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7470
            ld de, 2049		; Hyp.cls 7471
            or a		; Hyp.cls 7472
            sbc hl, de		; Hyp.cls 7473
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 7474
            ld hl, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7475
            ld (asm_1_6183_n_nt_pk + 4), hl		; Hyp.cls 7476
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7477
            ld (asm_1_6183_n_nt_pk + 3), a		; Hyp.cls 7478
            ld a, 5		; Hyp.cls 7479
            ld hl, #4335            ; C_NETRECV [7480]
            call asm_1_6183_n_nt_hdr		; Hyp.cls 7481
            call asm_1_6183_n_nt_go		; Hyp.cls 7482
            ld hl, 0		; Hyp.cls 7483
            ld a, (asm_1_6183_n_sv_tmp + 3)		; Hyp.cls 7484
            or a		; Hyp.cls 7485
            jr nz, asm_1_6183_n_nt_rc1		; Hyp.cls 7486
            ld hl, (asm_1_6183_n_sv_tmp + 4)     ; how many (no more than asked for) [7487]
            ld de, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7488
            or a		; Hyp.cls 7489
            sbc hl, de		; Hyp.cls 7490
            add hl, de		; Hyp.cls 7491
            jr c, asm_1_6183_n_nt_rc0		; Hyp.cls 7492
            ex de, hl		; Hyp.cls 7493
asm_1_6183_n_nt_rc0:		; Hyp.cls 7494
            ld (asm_1_6183_n_sv_n), hl		; Hyp.cls 7495
            push hl		; Hyp.cls 7496
            ld hl, (asm_1_6183_n_nt_rsp)         ; from the M4's ROM to the slot [7497]
            ld de, 6		; Hyp.cls 7498
            add hl, de		; Hyp.cls 7499
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 7500
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 7501
            ld (asm_1_6183_n_sv_ss), a		; Hyp.cls 7502
            ld a, 3		; Hyp.cls 7503
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 7504
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7505
            ld (asm_1_6183_n_sv_da), hl		; Hyp.cls 7506
            xor a		; Hyp.cls 7507
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 7508
            call asm_1_6183_n_sv_copy		; Hyp.cls 7509
            pop hl		; Hyp.cls 7510
asm_1_6183_n_nt_rc1:		; Hyp.cls 7511
            ld (asm_1_6183_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [7512]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7513
            ld de, 6		; Hyp.cls 7514
            add hl, de		; Hyp.cls 7515
            ex de, hl		; Hyp.cls 7516
            ld hl, asm_1_6183_n_sv_tmp + 4		; Hyp.cls 7517
            ld bc, 2		; Hyp.cls 7518
            call asm_1_6183_n_sv_out		; Hyp.cls 7519
            jp asm_1_6183_n_nt_ans		; Hyp.cls 7520
; nt_chk - Byte(1): a socket of this slot's (else the request fails)
asm_1_6183_n_nt_chk:		; Hyp.cls 7522
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7523
            cp asm_1_6183_n_NT_N		; Hyp.cls 7524
            jp nc, asm_1_6183_n_nt_chk1		; Hyp.cls 7525
            ld e, a		; Hyp.cls 7526
            ld d, 0		; Hyp.cls 7527
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 7528
            add hl, de		; Hyp.cls 7529
            ld a, (var_hyp_svc_t)		; Hyp.cls 7530
            cp (hl)		; Hyp.cls 7531
            ret z		; Hyp.cls 7532
            jp asm_1_6183_n_sv_err		; Hyp.cls 7533
asm_1_6183_n_nt_chk1:		; Hyp.cls 7534
            cp 255                  ; (255: the lookup's - 22 only) [7535]
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 7536
            ld a, b		; Hyp.cls 7537
            cp 22		; Hyp.cls 7538
            ret z		; Hyp.cls 7539
            jp asm_1_6183_n_sv_err		; Hyp.cls 7540
; nt_close - socket A closed (no longer anyone's)
asm_1_6183_n_nt_close:		; Hyp.cls 7542
    IFDEF NTC_ZXN		; Hyp.cls 7543
            jp asm_1_6183_n_es_close             ; zxn: the ESP's link [7544]
    ENDIF		; Hyp.cls 7545
            ld (asm_1_6183_n_nt_pk + 3), a		; Hyp.cls 7546
            cp asm_1_6183_n_NT_N		; Hyp.cls 7547
            jr nc, asm_1_6183_n_nt_cl1		; Hyp.cls 7548
            ld e, a		; Hyp.cls 7549
            ld d, 0		; Hyp.cls 7550
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 7551
            add hl, de		; Hyp.cls 7552
            ld (hl), 0		; Hyp.cls 7553
asm_1_6183_n_nt_cl1:		; Hyp.cls 7554
            ld a, 3		; Hyp.cls 7555
            ld hl, #4333            ; C_NETCLOSE [7556]
            call asm_1_6183_n_nt_hdr		; Hyp.cls 7557
; nt_go - the packet at nt_pk to the M4 (its size first); the answer's first 8 bytes to sv_tmp
asm_1_6183_n_nt_go:		; Hyp.cls 7559
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 7560
            ld bc, #FE00		; Hyp.cls 7561
            ld d, (hl)		; Hyp.cls 7562
            inc d		; Hyp.cls 7563
asm_1_6183_n_nt_go1:		; Hyp.cls 7564
            inc b		; Hyp.cls 7565
            outi		; Hyp.cls 7566
            dec d		; Hyp.cls 7567
            jr nz, asm_1_6183_n_nt_go1		; Hyp.cls 7568
            ld bc, #FC00		; Hyp.cls 7569
            out (c), c		; Hyp.cls 7570
            ld hl, (asm_1_6183_n_nt_rsp)		; Hyp.cls 7571
            ld de, asm_1_6183_n_sv_tmp		; Hyp.cls 7572
            ld bc, 8		; Hyp.cls 7573
; nt_rd - BC bytes of the M4's ROM from HL to DE (here)
asm_1_6183_n_nt_rd:		; Hyp.cls 7575
            push hl		; Hyp.cls 7576
            push de		; Hyp.cls 7577
            push bc		; Hyp.cls 7578
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 7579
            ld c, a		; Hyp.cls 7580
            call #B90F              ; KL ROM SELECT [7581]
            di		; Hyp.cls 7582
            ld (asm_1_6183_n_nt_old), bc		; Hyp.cls 7583
            pop bc		; Hyp.cls 7584
            pop de		; Hyp.cls 7585
            pop hl		; Hyp.cls 7586
            ld a, h		; Hyp.cls 7587
            or #C0		; Hyp.cls 7588
            ld h, a		; Hyp.cls 7589
            ldir		; Hyp.cls 7590
            ld bc, (asm_1_6183_n_nt_old)		; Hyp.cls 7591
            call #B918              ; KL ROM DESELECT [7592]
            di		; Hyp.cls 7593
            ret		; Hyp.cls 7594
; nt_hdr - the packet's size A, its command HL
asm_1_6183_n_nt_hdr:		; Hyp.cls 7596
            ld (asm_1_6183_n_nt_pk), a		; Hyp.cls 7597
            ld (asm_1_6183_n_nt_pk + 1), hl		; Hyp.cls 7598
            ret		; Hyp.cls 7599
; nt_ent - socket A's 16 bytes in the M4's table: HL (255: the first - the lookup's)
asm_1_6183_n_nt_ent:		; Hyp.cls 7601
            cp 255		; Hyp.cls 7602
            jr nz, asm_1_6183_n_nt_e1		; Hyp.cls 7603
            xor a		; Hyp.cls 7604
asm_1_6183_n_nt_e1:		; Hyp.cls 7605
            ld l, a		; Hyp.cls 7606
            ld h, 0		; Hyp.cls 7607
            add hl, hl		; Hyp.cls 7608
            add hl, hl		; Hyp.cls 7609
            add hl, hl		; Hyp.cls 7610
            add hl, hl		; Hyp.cls 7611
            ld de, (asm_1_6183_n_nt_skt)		; Hyp.cls 7612
            add hl, de		; Hyp.cls 7613
            ret		; Hyp.cls 7614
; nt_m4c - the claim on M4 0 held by C (255 CyborgOS, 0 given back)
asm_1_6183_n_nt_m4c:		; Hyp.cls 7616
            push bc		; Hyp.cls 7617
            ld hl, asm_1_6183_n_sv_blk + 1		; Hyp.cls 7618
            ld (hl), 0		; Hyp.cls 7619
            inc hl		; Hyp.cls 7620
            ld (hl), 'M'		; Hyp.cls 7621
            inc hl		; Hyp.cls 7622
            ld (hl), '4'		; Hyp.cls 7623
            ld b, 6		; Hyp.cls 7624
asm_1_6183_n_nt_m4c1:		; Hyp.cls 7625
            inc hl		; Hyp.cls 7626
            ld (hl), ' '		; Hyp.cls 7627
            djnz asm_1_6183_n_nt_m4c1		; Hyp.cls 7628
            call asm_1_6183_n_cl_find		; Hyp.cls 7629
            pop bc		; Hyp.cls 7630
            jr nz, asm_1_6183_n_nt_m4c2		; Hyp.cls 7631
            ld (hl), c              ; (CyborgOS's now - or no one's) [7632]
            ret		; Hyp.cls 7633
asm_1_6183_n_nt_m4c2:		; Hyp.cls 7634
            ld a, c		; Hyp.cls 7635
            or a		; Hyp.cls 7636
            ret z		; Hyp.cls 7637
            ld hl, asm_1_6183_n_sv_cl            ; into a free record [7638]
            ld de, 10		; Hyp.cls 7639
            ld b, asm_1_6183_n_CL_N		; Hyp.cls 7640
asm_1_6183_n_nt_m4c3:		; Hyp.cls 7641
            ld a, (hl)		; Hyp.cls 7642
            or a		; Hyp.cls 7643
            jr z, asm_1_6183_n_nt_m4c4		; Hyp.cls 7644
            add hl, de		; Hyp.cls 7645
            djnz asm_1_6183_n_nt_m4c3		; Hyp.cls 7646
            ret		; Hyp.cls 7647
asm_1_6183_n_nt_m4c4:		; Hyp.cls 7648
            ld (hl), c		; Hyp.cls 7649
            inc hl		; Hyp.cls 7650
            ex de, hl		; Hyp.cls 7651
            ld hl, asm_1_6183_n_sv_blk + 1		; Hyp.cls 7652
            ld bc, 9		; Hyp.cls 7653
            ldir		; Hyp.cls 7654
            ret		; Hyp.cls 7655
; sv_in - BC bytes from the slot's HL to DE (here, in the service page)
asm_1_6183_n_sv_in:		; Hyp.cls 7657
            ld (asm_1_6183_n_sv_sa), hl		; Hyp.cls 7658
            ld (asm_1_6183_n_sv_da), de		; Hyp.cls 7659
            ld (asm_1_6183_n_sv_n), bc		; Hyp.cls 7660
            ld a, 2		; Hyp.cls 7661
            ld (asm_1_6183_n_sv_sk), a		; Hyp.cls 7662
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 7663
            ld (asm_1_6183_n_sv_ss), hl		; Hyp.cls 7664
            ld a, 1		; Hyp.cls 7665
            ld (asm_1_6183_n_sv_dk), a		; Hyp.cls 7666
            ld hl, (var_hyp_svp)		; Hyp.cls 7667
            ld (asm_1_6183_n_sv_ds), hl		; Hyp.cls 7668
            xor a		; Hyp.cls 7669
            ld (asm_1_6183_n_sv_stop), a		; Hyp.cls 7670
            call asm_1_6183_n_sv_copy		; Hyp.cls 7671
            ld a, 2                 ; (the copies to the slot again) [7672]
            ld (asm_1_6183_n_sv_dk), a		; Hyp.cls 7673
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 7674
            ld (asm_1_6183_n_sv_ds), hl		; Hyp.cls 7675
            ret		; Hyp.cls 7676
    IFDEF NTC_ZXN		; Hyp.cls 7677
; ---- the Next's network: its ESP8266 wifi on the UART (#133B: write a byte / read the status - bit 0
; a byte waiting, bit 1 the send buffer full; #143B: read a byte / write the speed; #153B: which
; UART - 0 the ESP). Its AT firmware does TCP/IP; CyborgOS gives programs the same ops 20-27 as on
; the CPC's M4, so Http.cls, NET, IPCONFIG, NETSTAT ... run unchanged. Passive receive
; (AT+CIPRECVMODE=1): the ESP keeps what comes in until asked (AT+CIPRECVDATA), and says only
; +IPD,n,len and n,CLOSED on its own - a few bytes, so the UART's 512 never overflow. One AT
; command at a time: the slow ones (a name looked up, a connect, a send) go on in the background -
; es_pump, run by every network op, reads what the ESP has said and moves them on (a program
; waiting on a socket's state asks often); the quick ones (a receive, the details) are waited
; for here. Links 0-4 are sockets 0-4; es_tab: 8 bytes a link and the lookup's (5) - the state
; (0 ready, 1 connecting, 2 sending, 3 closed, 5 looking up, 255 failed), the bytes waiting (a
; word), the IP. Never AT+CIPSERVER: nothing listens.
asm_1_6183_n_ES_TX:      equ #133B		; Hyp.cls 7690
asm_1_6183_n_ES_RX:      equ #143B		; Hyp.cls 7691
asm_1_6183_n_ES_SEL:     equ #153B		; Hyp.cls 7692
asm_1_6183_n_ES_NL:      equ 5                   ; links (sockets) 0-4 [7693]
asm_1_6183_n_es_net:		; Hyp.cls 7694
            ld b, a		; Hyp.cls 7695
            cp 20		; Hyp.cls 7696
            jr nz, asm_1_6183_n_es_n1		; Hyp.cls 7697
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7698
            or a		; Hyp.cls 7699
            jr z, asm_1_6183_n_es_n0		; Hyp.cls 7700
            cp 1		; Hyp.cls 7701
            jp z, asm_1_6183_n_es_init		; Hyp.cls 7702
            cp 2		; Hyp.cls 7703
            jp z, asm_1_6183_n_es_off		; Hyp.cls 7704
            cp 8		; Hyp.cls 7705
            jp z, asm_1_6183_n_es_info		; Hyp.cls 7706
            cp 9		; Hyp.cls 7707
            jp z, asm_1_6183_n_es_set		; Hyp.cls 7708
            cp 10		; Hyp.cls 7709
            jp z, asm_1_6183_n_es_list		; Hyp.cls 7710
            jp asm_1_6183_n_nt_20a               ; (3-7: the clock, the host ... - not the network's) [7711]
asm_1_6183_n_es_n0:		; Hyp.cls 7712
            ld a, (asm_1_6183_n_nt_rom)          ; 0: 255 off, else on [7713]
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7714
asm_1_6183_n_es_n1:		; Hyp.cls 7715
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 7716
            inc a		; Hyp.cls 7717
            jp z, asm_1_6183_n_sv_err            ; (no network) [7718]
            call asm_1_6183_n_es_pump		; Hyp.cls 7719
            ld a, (asm_1_6183_n_sv_blk)          ; (the op again: es_pump used B) [7720]
            ld b, a		; Hyp.cls 7721
            cp 21		; Hyp.cls 7722
            jp z, asm_1_6183_n_es_look		; Hyp.cls 7723
            cp 23		; Hyp.cls 7724
            jp z, asm_1_6183_n_es_sock		; Hyp.cls 7725
            call asm_1_6183_n_nt_chk             ; (the rest: one of the slot's sockets) [7726]
            ld a, b		; Hyp.cls 7727
            cp 22		; Hyp.cls 7728
            jp z, asm_1_6183_n_es_stat		; Hyp.cls 7729
            cp 24		; Hyp.cls 7730
            jp z, asm_1_6183_n_es_conn		; Hyp.cls 7731
            cp 25		; Hyp.cls 7732
            jp z, asm_1_6183_n_es_send		; Hyp.cls 7733
            cp 26		; Hyp.cls 7734
            jp z, asm_1_6183_n_es_recv		; Hyp.cls 7735
            ld a, (asm_1_6183_n_sv_blk + 1)      ; 27 [7736]
            call asm_1_6183_n_nt_close		; Hyp.cls 7737
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7738

; 20/1: on - the ESP's UART chosen, 115200 from the video timing's clock, then AT, ATE0, every
; link closed, AT+CIPMUX=1, AT+CIPRECVMODE=1 (a firmware without passive receive: not on)
asm_1_6183_n_es_init:		; Hyp.cls 7742
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 7743
            inc a		; Hyp.cls 7744
            jp nz, asm_1_6183_n_sv_ok            ; (on already) [7745]
            ld bc, asm_1_6183_n_ES_SEL		; Hyp.cls 7746
            xor a		; Hyp.cls 7747
            out (c), a              ; the ESP's UART [7748]
            ld bc, #243B		; Hyp.cls 7749
            ld a, #11		; Hyp.cls 7750
            out (c), a		; Hyp.cls 7751
            inc b		; Hyp.cls 7752
            in a, (c)               ; the video timing: its clock [7753]
            and 7		; Hyp.cls 7754
            add a, a		; Hyp.cls 7755
            ld e, a		; Hyp.cls 7756
            ld d, 0		; Hyp.cls 7757
            ld hl, asm_1_6183_n_es_baud		; Hyp.cls 7758
            add hl, de		; Hyp.cls 7759
            ld e, (hl)		; Hyp.cls 7760
            inc hl		; Hyp.cls 7761
            ld d, (hl)              ; DE = clock / 115200 [7762]
            ld bc, asm_1_6183_n_ES_RX		; Hyp.cls 7763
            ld a, e		; Hyp.cls 7764
            and #7F		; Hyp.cls 7765
            out (c), a              ; its low 7 bits [7766]
            sla e		; Hyp.cls 7767
            rl d		; Hyp.cls 7768
            ld a, d		; Hyp.cls 7769
            and #7F		; Hyp.cls 7770
            or #80		; Hyp.cls 7771
            out (c), a              ; the next 7 [7772]
            call asm_1_6183_n_es_flush		; Hyp.cls 7773
            xor a		; Hyp.cls 7774
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 7775
            ld hl, asm_1_6183_n_es_tab		; Hyp.cls 7776
            ld b, 48		; Hyp.cls 7777
asm_1_6183_n_es_i0:		; Hyp.cls 7778
            ld (hl), a		; Hyp.cls 7779
            inc hl		; Hyp.cls 7780
            djnz asm_1_6183_n_es_i0		; Hyp.cls 7781
            ld hl, asm_1_6183_n_es_s_at          ; AT (twice: the first may meet half a line) [7782]
            call asm_1_6183_n_es_sync		; Hyp.cls 7783
            ld hl, asm_1_6183_n_es_s_at		; Hyp.cls 7784
            call asm_1_6183_n_es_sync		; Hyp.cls 7785
            jr nz, asm_1_6183_n_es_ifail		; Hyp.cls 7786
            ld hl, asm_1_6183_n_es_s_e0		; Hyp.cls 7787
            call asm_1_6183_n_es_sync		; Hyp.cls 7788
            ld hl, asm_1_6183_n_es_s_cl5		; Hyp.cls 7789
            call asm_1_6183_n_es_sync            ; (every link closed: an error is all right) [7790]
            ld hl, asm_1_6183_n_es_s_mux		; Hyp.cls 7791
            call asm_1_6183_n_es_sync		; Hyp.cls 7792
            jr nz, asm_1_6183_n_es_ifail		; Hyp.cls 7793
            ld hl, asm_1_6183_n_es_s_rcv		; Hyp.cls 7794
            call asm_1_6183_n_es_sync		; Hyp.cls 7795
            jr nz, asm_1_6183_n_es_ifail		; Hyp.cls 7796
            xor a		; Hyp.cls 7797
            ld (asm_1_6183_n_nt_rom), a          ; on (0: the ESP, as the M4's ROM number would be) [7798]
            inc a		; Hyp.cls 7799
            ld (var_hyp_ntu), a           ; the network indicator: up [7800]
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7801
asm_1_6183_n_es_ifail:		; Hyp.cls 7802
            ld a, 1		; Hyp.cls 7803
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7804
asm_1_6183_n_es_baud:    dw 243, 248, 256, 260, 269, 278, 286, 234   ; 28.0 28.57 29.46 30 31 32 33 27 MHz / 115200 [7805]

; 20/2: off - every link closed
asm_1_6183_n_es_off:		; Hyp.cls 7808
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 7809
            inc a		; Hyp.cls 7810
            jp z, asm_1_6183_n_sv_ok		; Hyp.cls 7811
            call asm_1_6183_n_es_idle		; Hyp.cls 7812
            ld hl, asm_1_6183_n_es_s_cl5		; Hyp.cls 7813
            call asm_1_6183_n_es_sync		; Hyp.cls 7814
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 7815
            ld b, asm_1_6183_n_NT_N		; Hyp.cls 7816
asm_1_6183_n_es_o1:		; Hyp.cls 7817
            ld (hl), 0		; Hyp.cls 7818
            inc hl		; Hyp.cls 7819
            djnz asm_1_6183_n_es_o1		; Hyp.cls 7820
            ld a, 255		; Hyp.cls 7821
            ld (asm_1_6183_n_nt_rom), a		; Hyp.cls 7822
            xor a		; Hyp.cls 7823
            ld (var_hyp_ntu), a		; Hyp.cls 7824
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7825

; 21: a name looked up (Word(2), Byte(4) its length): AT+CIPDOMAIN="name" - 1: started (22 with
; 255: 5 looking, 0 found, its IP at +4; 255 not found)
asm_1_6183_n_es_look:		; Hyp.cls 7829
            ld a, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7830
            cp 64		; Hyp.cls 7831
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 7832
            ld c, a		; Hyp.cls 7833
            ld b, 0		; Hyp.cls 7834
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7835
            ld de, asm_1_6183_n_nt_pk		; Hyp.cls 7836
            push bc		; Hyp.cls 7837
            call asm_1_6183_n_sv_in		; Hyp.cls 7838
            pop bc		; Hyp.cls 7839
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 7840
            add hl, bc		; Hyp.cls 7841
            ld (hl), 0		; Hyp.cls 7842
            call asm_1_6183_n_es_idle		; Hyp.cls 7843
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 7844
            ld hl, asm_1_6183_n_es_s_dom		; Hyp.cls 7845
            call asm_1_6183_n_es_puts		; Hyp.cls 7846
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 7847
            call asm_1_6183_n_es_puts		; Hyp.cls 7848
            ld a, '"'		; Hyp.cls 7849
            call asm_1_6183_n_es_put		; Hyp.cls 7850
            call asm_1_6183_n_es_crlf		; Hyp.cls 7851
            ld a, 5		; Hyp.cls 7852
            ld (asm_1_6183_n_es_tab + 40), a     ; the lookup's: looking [7853]
            ld a, 5		; Hyp.cls 7854
            ld (asm_1_6183_n_es_bl), a		; Hyp.cls 7855
            ld a, 2		; Hyp.cls 7856
            call asm_1_6183_n_es_start		; Hyp.cls 7857
            ld a, 1		; Hyp.cls 7858
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7859

; 22: socket Byte(1)'s 16 bytes to Word(2) (255: the lookup's) - its state
asm_1_6183_n_es_stat:		; Hyp.cls 7862
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7863
            call asm_1_6183_n_es_ent		; Hyp.cls 7864
            ld de, asm_1_6183_n_sv_tmp		; Hyp.cls 7865
            ld bc, 8		; Hyp.cls 7866
            ldir		; Hyp.cls 7867
            ld hl, asm_1_6183_n_sv_tmp + 8		; Hyp.cls 7868
            ld b, 8		; Hyp.cls 7869
asm_1_6183_n_es_st1:		; Hyp.cls 7870
            ld (hl), 0		; Hyp.cls 7871
            inc hl		; Hyp.cls 7872
            djnz asm_1_6183_n_es_st1		; Hyp.cls 7873
            ld hl, asm_1_6183_n_sv_tmp		; Hyp.cls 7874
            ld de, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7875
            ld bc, 16		; Hyp.cls 7876
            call asm_1_6183_n_sv_out		; Hyp.cls 7877
            ld a, (asm_1_6183_n_sv_tmp)		; Hyp.cls 7878
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7879

; 23: a socket: a free link (255 none)
asm_1_6183_n_es_sock:		; Hyp.cls 7882
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 7883
            ld b, 0		; Hyp.cls 7884
asm_1_6183_n_es_sk1:		; Hyp.cls 7885
            ld a, (hl)		; Hyp.cls 7886
            or a		; Hyp.cls 7887
            jr z, asm_1_6183_n_es_sk2		; Hyp.cls 7888
            inc hl		; Hyp.cls 7889
            inc b		; Hyp.cls 7890
            ld a, b		; Hyp.cls 7891
            cp asm_1_6183_n_ES_NL		; Hyp.cls 7892
            jr c, asm_1_6183_n_es_sk1		; Hyp.cls 7893
            ld a, 255		; Hyp.cls 7894
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7895
asm_1_6183_n_es_sk2:		; Hyp.cls 7896
            ld a, (var_hyp_svc_t)		; Hyp.cls 7897
            ld (hl), a              ; the slot's now [7898]
            ld a, b		; Hyp.cls 7899
            ld (asm_1_6183_n_sv_tmp), a		; Hyp.cls 7900
            call asm_1_6183_n_es_ent		; Hyp.cls 7901
            ld b, 8		; Hyp.cls 7902
asm_1_6183_n_es_sk3:		; Hyp.cls 7903
            ld (hl), 0		; Hyp.cls 7904
            inc hl		; Hyp.cls 7905
            djnz asm_1_6183_n_es_sk3		; Hyp.cls 7906
            ld a, (asm_1_6183_n_sv_tmp)		; Hyp.cls 7907
            jp asm_1_6183_n_nt_ret		; Hyp.cls 7908

; 24: socket Byte(1) connected to IP Byte(2-5), port Word(6): AT+CIPSTART=n,"TCP","a.b.c.d",port
asm_1_6183_n_es_conn:		; Hyp.cls 7911
            call asm_1_6183_n_es_idle		; Hyp.cls 7912
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 7913
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7914
            call asm_1_6183_n_es_ent		; Hyp.cls 7915
            push hl		; Hyp.cls 7916
            ld (hl), 1              ; connecting [7917]
            ld de, 4		; Hyp.cls 7918
            add hl, de		; Hyp.cls 7919
            ex de, hl		; Hyp.cls 7920
            ld hl, asm_1_6183_n_sv_blk + 2       ; its IP kept (NETSTAT) [7921]
            ld bc, 4		; Hyp.cls 7922
            ldir		; Hyp.cls 7923
            pop hl		; Hyp.cls 7924
            ld hl, asm_1_6183_n_es_s_start		; Hyp.cls 7925
            call asm_1_6183_n_es_puts		; Hyp.cls 7926
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7927
            add a, '0'		; Hyp.cls 7928
            call asm_1_6183_n_es_put		; Hyp.cls 7929
            ld hl, asm_1_6183_n_es_s_tcp		; Hyp.cls 7930
            call asm_1_6183_n_es_puts		; Hyp.cls 7931
            ld b, 4		; Hyp.cls 7932
            ld hl, asm_1_6183_n_sv_blk + 2		; Hyp.cls 7933
asm_1_6183_n_es_c1:		; Hyp.cls 7934
            push bc		; Hyp.cls 7935
            push hl		; Hyp.cls 7936
            ld l, (hl)		; Hyp.cls 7937
            ld h, 0		; Hyp.cls 7938
            call asm_1_6183_n_es_putdec		; Hyp.cls 7939
            pop hl		; Hyp.cls 7940
            pop bc		; Hyp.cls 7941
            inc hl		; Hyp.cls 7942
            ld a, b		; Hyp.cls 7943
            cp 1		; Hyp.cls 7944
            ld a, '.'		; Hyp.cls 7945
            call nz, asm_1_6183_n_es_put		; Hyp.cls 7946
            djnz asm_1_6183_n_es_c1		; Hyp.cls 7947
            ld a, '"'		; Hyp.cls 7948
            call asm_1_6183_n_es_put		; Hyp.cls 7949
            ld a, ','		; Hyp.cls 7950
            call asm_1_6183_n_es_put		; Hyp.cls 7951
            ld hl, (asm_1_6183_n_sv_blk + 6)		; Hyp.cls 7952
            call asm_1_6183_n_es_putdec		; Hyp.cls 7953
            call asm_1_6183_n_es_crlf		; Hyp.cls 7954
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7955
            ld (asm_1_6183_n_es_bl), a		; Hyp.cls 7956
            ld a, 3		; Hyp.cls 7957
            call asm_1_6183_n_es_start		; Hyp.cls 7958
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7959

; 25: Word(4) bytes (1-240) from Word(2) sent on socket Byte(1): AT+CIPSEND=n,len, then (es_pump)
; the data at the ESP's > and SEND OK - the state 2 meanwhile
asm_1_6183_n_es_send:		; Hyp.cls 7963
            ld hl, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7964
            ld a, h		; Hyp.cls 7965
            or a		; Hyp.cls 7966
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 7967
            ld a, l		; Hyp.cls 7968
            or a		; Hyp.cls 7969
            jp z, asm_1_6183_n_sv_err		; Hyp.cls 7970
            cp 241		; Hyp.cls 7971
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 7972
            call asm_1_6183_n_es_idle		; Hyp.cls 7973
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 7974
            ld bc, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 7975
            ld (asm_1_6183_n_es_sl), bc		; Hyp.cls 7976
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 7977
            ld de, asm_1_6183_n_nt_pk		; Hyp.cls 7978
            call asm_1_6183_n_sv_in		; Hyp.cls 7979
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7980
            call asm_1_6183_n_es_ent		; Hyp.cls 7981
            ld (hl), 2              ; sending [7982]
            ld hl, asm_1_6183_n_es_s_send		; Hyp.cls 7983
            call asm_1_6183_n_es_puts		; Hyp.cls 7984
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7985
            add a, '0'		; Hyp.cls 7986
            call asm_1_6183_n_es_put		; Hyp.cls 7987
            ld a, ','		; Hyp.cls 7988
            call asm_1_6183_n_es_put		; Hyp.cls 7989
            ld hl, (asm_1_6183_n_es_sl)		; Hyp.cls 7990
            call asm_1_6183_n_es_putdec		; Hyp.cls 7991
            call asm_1_6183_n_es_crlf		; Hyp.cls 7992
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 7993
            ld (asm_1_6183_n_es_bl), a		; Hyp.cls 7994
            ld a, 4		; Hyp.cls 7995
            call asm_1_6183_n_es_start		; Hyp.cls 7996
            jp asm_1_6183_n_sv_ok		; Hyp.cls 7997

; 26: up to Word(4) bytes of socket Byte(1)'s to Word(2) - how many to the request's Word(6). The
; ESP has them (passive): AT+CIPRECVDATA=n,len, its answer +CIPRECVDATA,len:data (or
; +CIPRECVDATA:len,data) waited for here - 160 at most a call (14 ms at 115200: within a frame)
asm_1_6183_n_es_recv:		; Hyp.cls 8002
            ld hl, 0		; Hyp.cls 8003
            ld (asm_1_6183_n_es_rn), hl		; Hyp.cls 8004
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 8005
            call asm_1_6183_n_es_ent		; Hyp.cls 8006
            inc hl		; Hyp.cls 8007
            inc hl		; Hyp.cls 8008
            ld a, (hl)		; Hyp.cls 8009
            inc hl		; Hyp.cls 8010
            or (hl)		; Hyp.cls 8011
            jp z, asm_1_6183_n_es_r9             ; (nothing waiting) [8012]
            call asm_1_6183_n_es_idle		; Hyp.cls 8013
            jp nz, asm_1_6183_n_es_r9            ; (the ESP busy: none this time) [8014]
            ld hl, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 8015
            ld de, 161		; Hyp.cls 8016
            or a		; Hyp.cls 8017
            sbc hl, de		; Hyp.cls 8018
            add hl, de		; Hyp.cls 8019
            jr c, asm_1_6183_n_es_r1		; Hyp.cls 8020
            ld hl, 160		; Hyp.cls 8021
asm_1_6183_n_es_r1:		; Hyp.cls 8022
            ld a, h		; Hyp.cls 8023
            or l		; Hyp.cls 8024
            jp z, asm_1_6183_n_es_r9		; Hyp.cls 8025
            push hl		; Hyp.cls 8026
            ld hl, asm_1_6183_n_es_s_rdat		; Hyp.cls 8027
            call asm_1_6183_n_es_puts		; Hyp.cls 8028
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 8029
            add a, '0'		; Hyp.cls 8030
            call asm_1_6183_n_es_put		; Hyp.cls 8031
            ld a, ','		; Hyp.cls 8032
            call asm_1_6183_n_es_put		; Hyp.cls 8033
            pop hl		; Hyp.cls 8034
            call asm_1_6183_n_es_putdec		; Hyp.cls 8035
            call asm_1_6183_n_es_crlf		; Hyp.cls 8036
            ld a, 7                 ; (7: a receive - es_line hands its data line here) [8037]
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8038
            ld hl, 0		; Hyp.cls 8039
            ld (asm_1_6183_n_es_rn), hl		; Hyp.cls 8040
            ld hl, (ntc_ticks)		; Hyp.cls 8041
            ld (asm_1_6183_n_es_t0), hl		; Hyp.cls 8042
            call asm_1_6183_n_es_now		; Hyp.cls 8043
            ld (asm_1_6183_n_es_f0), hl		; Hyp.cls 8044
asm_1_6183_n_es_r2:		; Hyp.cls 8045
            call asm_1_6183_n_es_pump            ; until its OK (es_busy 0) - 2 s at most [8046]
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8047
            or a		; Hyp.cls 8048
            jr z, asm_1_6183_n_es_r3		; Hyp.cls 8049
            call asm_1_6183_n_es_since		; Hyp.cls 8050
            ld de, 100		; Hyp.cls 8051
            or a		; Hyp.cls 8052
            sbc hl, de		; Hyp.cls 8053
            jr c, asm_1_6183_n_es_r2		; Hyp.cls 8054
            xor a		; Hyp.cls 8055
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8056
asm_1_6183_n_es_r3:		; Hyp.cls 8057
            ld hl, (asm_1_6183_n_es_rn)          ; how many came [8058]
            ld (asm_1_6183_n_es_rn), hl		; Hyp.cls 8059
            ld a, h		; Hyp.cls 8060
            or l		; Hyp.cls 8061
            jr z, asm_1_6183_n_es_r4		; Hyp.cls 8062
            push hl		; Hyp.cls 8063
            ld b, h		; Hyp.cls 8064
            ld c, l		; Hyp.cls 8065
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 8066
            ld de, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 8067
            call asm_1_6183_n_sv_out		; Hyp.cls 8068
            pop bc		; Hyp.cls 8069
asm_1_6183_n_es_r4:		; Hyp.cls 8070
            ld a, (asm_1_6183_n_sv_blk + 1)      ; the bytes waiting less those [8071]
            call asm_1_6183_n_es_ent		; Hyp.cls 8072
            inc hl		; Hyp.cls 8073
            inc hl		; Hyp.cls 8074
            ld e, (hl)		; Hyp.cls 8075
            inc hl		; Hyp.cls 8076
            ld d, (hl)		; Hyp.cls 8077
            ex de, hl		; Hyp.cls 8078
            ld bc, (asm_1_6183_n_es_rn)		; Hyp.cls 8079
            ld a, b		; Hyp.cls 8080
            or c		; Hyp.cls 8081
            jr z, asm_1_6183_n_es_r5             ; (none came: none waiting) [8082]
            or a		; Hyp.cls 8083
            sbc hl, bc		; Hyp.cls 8084
            jr nc, asm_1_6183_n_es_r6		; Hyp.cls 8085
asm_1_6183_n_es_r5:		; Hyp.cls 8086
            ld hl, 0		; Hyp.cls 8087
asm_1_6183_n_es_r6:		; Hyp.cls 8088
            ex de, hl		; Hyp.cls 8089
            ld (hl), d		; Hyp.cls 8090
            dec hl		; Hyp.cls 8091
            ld (hl), e		; Hyp.cls 8092
asm_1_6183_n_es_r9:		; Hyp.cls 8093
            ld hl, (asm_1_6183_n_es_rn)		; Hyp.cls 8094
            ld (asm_1_6183_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [8095]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 8096
            ld de, 6		; Hyp.cls 8097
            add hl, de		; Hyp.cls 8098
            ex de, hl		; Hyp.cls 8099
            ld hl, asm_1_6183_n_sv_tmp + 4		; Hyp.cls 8100
            ld bc, 2		; Hyp.cls 8101
            call asm_1_6183_n_sv_out		; Hyp.cls 8102
            jp asm_1_6183_n_sv_ok		; Hyp.cls 8103

; 20/8: the details (IPCONFIG) - 64 bytes to Word(2), as the CPC's: AT+CWJAP_CUR? (the network's
; name, the signal), AT+CIPSTA_CUR? (the IP, gateway, netmask), AT+CIPSTAMAC_CUR? (the MAC)
asm_1_6183_n_es_info:		; Hyp.cls 8107
            ld hl, asm_1_6183_n_nt_pk + 192		; Hyp.cls 8108
            ld b, 64		; Hyp.cls 8109
asm_1_6183_n_es_fz:		; Hyp.cls 8110
            ld (hl), 0		; Hyp.cls 8111
            inc hl		; Hyp.cls 8112
            djnz asm_1_6183_n_es_fz		; Hyp.cls 8113
            ld a, 255		; Hyp.cls 8114
            ld (asm_1_6183_n_nt_pk + 193), a		; Hyp.cls 8115
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 8116
            inc a		; Hyp.cls 8117
            jr z, asm_1_6183_n_es_f9		; Hyp.cls 8118
            ld a, 1		; Hyp.cls 8119
            ld (asm_1_6183_n_nt_pk + 192), a     ; on [8120]
            call asm_1_6183_n_es_idle		; Hyp.cls 8121
            jr nz, asm_1_6183_n_es_f9		; Hyp.cls 8122
            ld a, 1		; Hyp.cls 8123
            ld (asm_1_6183_n_es_cap), a          ; (lines starting +CWJAP / +CIPSTA: es_capl) [8124]
            ld hl, asm_1_6183_n_es_s_jap		; Hyp.cls 8125
            call asm_1_6183_n_es_sync		; Hyp.cls 8126
            ld hl, asm_1_6183_n_es_s_sta		; Hyp.cls 8127
            call asm_1_6183_n_es_sync		; Hyp.cls 8128
            ld hl, asm_1_6183_n_es_s_mac		; Hyp.cls 8129
            call asm_1_6183_n_es_sync		; Hyp.cls 8130
            xor a		; Hyp.cls 8131
            ld (asm_1_6183_n_es_cap), a		; Hyp.cls 8132
asm_1_6183_n_es_f9:		; Hyp.cls 8133
            ld hl, asm_1_6183_n_nt_pk + 192		; Hyp.cls 8134
            ld de, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 8135
            ld bc, 64		; Hyp.cls 8136
            call asm_1_6183_n_sv_out		; Hyp.cls 8137
            ld a, (asm_1_6183_n_nt_pk + 192)		; Hyp.cls 8138
            jp asm_1_6183_n_nt_ret		; Hyp.cls 8139

; 20/9: the network joined - Word(2), Byte(4): name,password -> AT+CWJAP_DEF="name","password"
; (kept by the ESP; in the background: IPCONFIG shows it when joined)
asm_1_6183_n_es_set:		; Hyp.cls 8143
            ld a, (asm_1_6183_n_sv_blk + 4)		; Hyp.cls 8144
            cp 100		; Hyp.cls 8145
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 8146
            ld c, a		; Hyp.cls 8147
            ld b, 0		; Hyp.cls 8148
            ld hl, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 8149
            ld de, asm_1_6183_n_nt_pk		; Hyp.cls 8150
            push bc		; Hyp.cls 8151
            call asm_1_6183_n_sv_in		; Hyp.cls 8152
            pop bc		; Hyp.cls 8153
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 8154
            add hl, bc		; Hyp.cls 8155
            ld (hl), 0		; Hyp.cls 8156
            call asm_1_6183_n_es_idle		; Hyp.cls 8157
            jp nz, asm_1_6183_n_sv_err		; Hyp.cls 8158
            ld hl, asm_1_6183_n_es_s_join		; Hyp.cls 8159
            call asm_1_6183_n_es_puts		; Hyp.cls 8160
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 8161
asm_1_6183_n_es_j1:		; Hyp.cls 8162
            ld a, (hl)		; Hyp.cls 8163
            or a		; Hyp.cls 8164
            jr z, asm_1_6183_n_es_j2		; Hyp.cls 8165
            cp ','		; Hyp.cls 8166
            jr nz, asm_1_6183_n_es_j3		; Hyp.cls 8167
            ld a, '"'		; Hyp.cls 8168
            call asm_1_6183_n_es_put		; Hyp.cls 8169
            ld a, ','		; Hyp.cls 8170
            call asm_1_6183_n_es_put		; Hyp.cls 8171
            ld a, '"'		; Hyp.cls 8172
asm_1_6183_n_es_j3:		; Hyp.cls 8173
            call asm_1_6183_n_es_put		; Hyp.cls 8174
            inc hl		; Hyp.cls 8175
            jr asm_1_6183_n_es_j1		; Hyp.cls 8176
asm_1_6183_n_es_j2:		; Hyp.cls 8177
            ld a, '"'		; Hyp.cls 8178
            call asm_1_6183_n_es_put		; Hyp.cls 8179
            call asm_1_6183_n_es_crlf		; Hyp.cls 8180
            ld a, 1		; Hyp.cls 8181
            call asm_1_6183_n_es_start		; Hyp.cls 8182
            jp asm_1_6183_n_sv_ok		; Hyp.cls 8183

; 20/10: the sockets (NETSTAT) - 8 bytes each to Word(2): the slot, the state, the bytes
; waiting, the IP - A how many in use
asm_1_6183_n_es_list:		; Hyp.cls 8187
            ld hl, asm_1_6183_n_nt_pk + 192		; Hyp.cls 8188
            ld b, 64		; Hyp.cls 8189
asm_1_6183_n_es_l0:		; Hyp.cls 8190
            ld (hl), 0		; Hyp.cls 8191
            inc hl		; Hyp.cls 8192
            djnz asm_1_6183_n_es_l0		; Hyp.cls 8193
            ld c, 0		; Hyp.cls 8194
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 8195
            inc a		; Hyp.cls 8196
            jr z, asm_1_6183_n_es_l9		; Hyp.cls 8197
            ld b, 0		; Hyp.cls 8198
asm_1_6183_n_es_l1:		; Hyp.cls 8199
            push bc		; Hyp.cls 8200
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 8201
            ld e, b		; Hyp.cls 8202
            ld d, 0		; Hyp.cls 8203
            add hl, de		; Hyp.cls 8204
            ld a, (hl)		; Hyp.cls 8205
            or a		; Hyp.cls 8206
            jr z, asm_1_6183_n_es_l2		; Hyp.cls 8207
            ld l, b		; Hyp.cls 8208
            ld h, 0		; Hyp.cls 8209
            add hl, hl		; Hyp.cls 8210
            add hl, hl		; Hyp.cls 8211
            add hl, hl		; Hyp.cls 8212
            ld de, asm_1_6183_n_nt_pk + 192		; Hyp.cls 8213
            add hl, de		; Hyp.cls 8214
            ld (hl), a              ; the slot [8215]
            inc hl		; Hyp.cls 8216
            push hl		; Hyp.cls 8217
            ld a, b		; Hyp.cls 8218
            call asm_1_6183_n_es_ent		; Hyp.cls 8219
            pop de		; Hyp.cls 8220
            ldi                     ; the state [8221]
            inc hl		; Hyp.cls 8222
            ldi                     ; the bytes waiting [8223]
            ldi		; Hyp.cls 8224
            ldi                     ; the IP [8225]
            ldi		; Hyp.cls 8226
            ldi		; Hyp.cls 8227
            ldi		; Hyp.cls 8228
            pop bc		; Hyp.cls 8229
            inc c		; Hyp.cls 8230
            push bc		; Hyp.cls 8231
asm_1_6183_n_es_l2:		; Hyp.cls 8232
            pop bc		; Hyp.cls 8233
            inc b		; Hyp.cls 8234
            ld a, b		; Hyp.cls 8235
            cp asm_1_6183_n_ES_NL		; Hyp.cls 8236
            jr c, asm_1_6183_n_es_l1		; Hyp.cls 8237
asm_1_6183_n_es_l9:		; Hyp.cls 8238
            ld a, c		; Hyp.cls 8239
            ld (asm_1_6183_n_sv_tmp), a		; Hyp.cls 8240
            ld hl, asm_1_6183_n_nt_pk + 192		; Hyp.cls 8241
            ld de, (asm_1_6183_n_sv_blk + 2)		; Hyp.cls 8242
            ld bc, 64		; Hyp.cls 8243
            call asm_1_6183_n_sv_out		; Hyp.cls 8244
            ld a, (asm_1_6183_n_sv_tmp)		; Hyp.cls 8245
            jp asm_1_6183_n_nt_ret		; Hyp.cls 8246

; es_close - link A closed (nt_close's, on the Next): no longer anyone's; AT+CIPCLOSE=n if it was
; connected (in the background)
asm_1_6183_n_es_close:		; Hyp.cls 8250
            cp asm_1_6183_n_ES_NL		; Hyp.cls 8251
            ret nc		; Hyp.cls 8252
            ld c, a		; Hyp.cls 8253
            ld e, a		; Hyp.cls 8254
            ld d, 0		; Hyp.cls 8255
            ld hl, asm_1_6183_n_nt_own		; Hyp.cls 8256
            add hl, de		; Hyp.cls 8257
            ld (hl), 0		; Hyp.cls 8258
            ld a, c		; Hyp.cls 8259
            call asm_1_6183_n_es_ent		; Hyp.cls 8260
            ld a, (hl)		; Hyp.cls 8261
            ld (hl), 0		; Hyp.cls 8262
            inc hl		; Hyp.cls 8263
            ld (hl), 0		; Hyp.cls 8264
            inc hl		; Hyp.cls 8265
            ld (hl), 0		; Hyp.cls 8266
            inc hl		; Hyp.cls 8267
            ld (hl), 0		; Hyp.cls 8268
            cp 3		; Hyp.cls 8269
            ret z                   ; (closed already) [8270]
            ld a, (asm_1_6183_n_nt_rom)		; Hyp.cls 8271
            inc a		; Hyp.cls 8272
            ret z		; Hyp.cls 8273
            push bc		; Hyp.cls 8274
            call asm_1_6183_n_es_idle		; Hyp.cls 8275
            pop bc		; Hyp.cls 8276
            ret nz		; Hyp.cls 8277
            ld hl, asm_1_6183_n_es_s_close		; Hyp.cls 8278
            call asm_1_6183_n_es_puts		; Hyp.cls 8279
            ld a, c		; Hyp.cls 8280
            add a, '0'		; Hyp.cls 8281
            call asm_1_6183_n_es_put		; Hyp.cls 8282
            call asm_1_6183_n_es_crlf		; Hyp.cls 8283
            ld a, 6		; Hyp.cls 8284
            jp asm_1_6183_n_es_start		; Hyp.cls 8285

; ---- the ESP's talk
; es_start - a command sent (kind A: 1 OK / ERROR awaited, 2 a lookup, 3 a connect, 4 a send's >,
; 6 a close): in flight from now (es_pump moves it on); its clock started
asm_1_6183_n_es_start:		; Hyp.cls 8290
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8291
            ld hl, (ntc_ticks)		; Hyp.cls 8292
            ld (asm_1_6183_n_es_t0), hl		; Hyp.cls 8293
            ret		; Hyp.cls 8294
; es_now - HL = frames counted from the raster (a service runs with interrupts off: the clock
; stands still, so a wait here counts the raster's returns to its top - called often enough to see
; each: every wait below calls it each time round)
asm_1_6183_n_es_now:		; Hyp.cls 8298
            push bc		; Hyp.cls 8299
            push de		; Hyp.cls 8300
            ld bc, #243B		; Hyp.cls 8301
asm_1_6183_n_es_nw1:		; Hyp.cls 8302
            ld a, #1E		; Hyp.cls 8303
            out (c), a		; Hyp.cls 8304
            inc b		; Hyp.cls 8305
            in d, (c)		; Hyp.cls 8306
            dec b		; Hyp.cls 8307
            ld a, #1F		; Hyp.cls 8308
            out (c), a		; Hyp.cls 8309
            inc b		; Hyp.cls 8310
            in e, (c)		; Hyp.cls 8311
            dec b		; Hyp.cls 8312
            ld a, #1E		; Hyp.cls 8313
            out (c), a		; Hyp.cls 8314
            inc b		; Hyp.cls 8315
            in a, (c)		; Hyp.cls 8316
            dec b		; Hyp.cls 8317
            cp d		; Hyp.cls 8318
            jr nz, asm_1_6183_n_es_nw1		; Hyp.cls 8319
            and 1		; Hyp.cls 8320
            ld d, a                 ; DE = the line now [8321]
            ld hl, (asm_1_6183_n_es_lln)		; Hyp.cls 8322
            ld (asm_1_6183_n_es_lln), de		; Hyp.cls 8323
            or a		; Hyp.cls 8324
            sbc hl, de		; Hyp.cls 8325
            jr c, asm_1_6183_n_es_nw2		; Hyp.cls 8326
            jr z, asm_1_6183_n_es_nw2		; Hyp.cls 8327
            ld hl, (asm_1_6183_n_es_frm)         ; (lower than before: a new frame) [8328]
            inc hl		; Hyp.cls 8329
            ld (asm_1_6183_n_es_frm), hl		; Hyp.cls 8330
asm_1_6183_n_es_nw2:		; Hyp.cls 8331
            ld hl, (asm_1_6183_n_es_frm)		; Hyp.cls 8332
            pop de		; Hyp.cls 8333
            pop bc		; Hyp.cls 8334
            ret		; Hyp.cls 8335
; es_since - HL = frames since es_f0
asm_1_6183_n_es_since:		; Hyp.cls 8337
            call asm_1_6183_n_es_now		; Hyp.cls 8338
            ld de, (asm_1_6183_n_es_f0)		; Hyp.cls 8339
            or a		; Hyp.cls 8340
            sbc hl, de		; Hyp.cls 8341
            ret		; Hyp.cls 8342
; es_idle - NZ when a command is still in flight after waiting (0.3 s) for it
asm_1_6183_n_es_idle:		; Hyp.cls 8344
            call asm_1_6183_n_es_now		; Hyp.cls 8345
            ld (asm_1_6183_n_es_f0), hl		; Hyp.cls 8346
asm_1_6183_n_es_id1:		; Hyp.cls 8347
            call asm_1_6183_n_es_pump		; Hyp.cls 8348
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8349
            or a		; Hyp.cls 8350
            ret z		; Hyp.cls 8351
            call asm_1_6183_n_es_since		; Hyp.cls 8352
            ld de, 15		; Hyp.cls 8353
            or a		; Hyp.cls 8354
            sbc hl, de		; Hyp.cls 8355
            jr c, asm_1_6183_n_es_id1		; Hyp.cls 8356
            or 1		; Hyp.cls 8357
            ret		; Hyp.cls 8358
; es_sync - command HL sent, its OK / ERROR waited for (1 s): Z when OK
asm_1_6183_n_es_sync:		; Hyp.cls 8360
            call asm_1_6183_n_es_puts		; Hyp.cls 8361
            call asm_1_6183_n_es_crlf		; Hyp.cls 8362
            ld a, 1		; Hyp.cls 8363
            call asm_1_6183_n_es_start		; Hyp.cls 8364
            call asm_1_6183_n_es_now		; Hyp.cls 8365
            ld (asm_1_6183_n_es_f0), hl		; Hyp.cls 8366
asm_1_6183_n_es_sy1:		; Hyp.cls 8367
            call asm_1_6183_n_es_pump		; Hyp.cls 8368
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8369
            or a		; Hyp.cls 8370
            jr z, asm_1_6183_n_es_sy2		; Hyp.cls 8371
            call asm_1_6183_n_es_since		; Hyp.cls 8372
            ld de, 50		; Hyp.cls 8373
            or a		; Hyp.cls 8374
            sbc hl, de		; Hyp.cls 8375
            jr c, asm_1_6183_n_es_sy1		; Hyp.cls 8376
            xor a		; Hyp.cls 8377
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8378
            or 1		; Hyp.cls 8379
            ret		; Hyp.cls 8380
asm_1_6183_n_es_sy2:		; Hyp.cls 8381
            ld a, (asm_1_6183_n_es_res)		; Hyp.cls 8382
            or a		; Hyp.cls 8383
            ret		; Hyp.cls 8384
; es_pump - what the ESP has said read: lines (es_line); a send's > (its data sent); a
; receive's data (es_busy 7: the count after +CIPRECVDATA, then that many bytes); and a command
; that has waited 15 s given up
asm_1_6183_n_es_pump:		; Hyp.cls 8388
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8389
            or a		; Hyp.cls 8390
            jr z, asm_1_6183_n_es_pu1		; Hyp.cls 8391
            ld hl, (ntc_ticks)		; Hyp.cls 8392
            ld de, (asm_1_6183_n_es_t0)		; Hyp.cls 8393
            or a		; Hyp.cls 8394
            sbc hl, de		; Hyp.cls 8395
            ld de, 4500		; Hyp.cls 8396
            or a		; Hyp.cls 8397
            sbc hl, de		; Hyp.cls 8398
            jr c, asm_1_6183_n_es_pu1		; Hyp.cls 8399
            call asm_1_6183_n_es_fail            ; (15 s: no answer) [8400]
asm_1_6183_n_es_pu1:		; Hyp.cls 8401
            ld bc, asm_1_6183_n_ES_TX		; Hyp.cls 8402
            in a, (c)		; Hyp.cls 8403
            and 1		; Hyp.cls 8404
            ret z		; Hyp.cls 8405
            ld bc, asm_1_6183_n_ES_RX		; Hyp.cls 8406
            in a, (c)		; Hyp.cls 8407
            ld c, a		; Hyp.cls 8408
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8409
            cp 4		; Hyp.cls 8410
            jr nz, asm_1_6183_n_es_pu2		; Hyp.cls 8411
            ld a, c		; Hyp.cls 8412
            cp '>'		; Hyp.cls 8413
            jr nz, asm_1_6183_n_es_pu2		; Hyp.cls 8414
            call asm_1_6183_n_es_data            ; the send's data, now [8415]
            jr asm_1_6183_n_es_pu1		; Hyp.cls 8416
asm_1_6183_n_es_pu2:		; Hyp.cls 8417
            ld a, c		; Hyp.cls 8418
            cp 13		; Hyp.cls 8419
            jr z, asm_1_6183_n_es_pu1		; Hyp.cls 8420
            cp 10		; Hyp.cls 8421
            jr z, asm_1_6183_n_es_pu4		; Hyp.cls 8422
            ld hl, asm_1_6183_n_es_lp		; Hyp.cls 8423
            ld e, (hl)		; Hyp.cls 8424
            ld a, e		; Hyp.cls 8425
            cp 95		; Hyp.cls 8426
            jr nc, asm_1_6183_n_es_pu1		; Hyp.cls 8427
            inc (hl)		; Hyp.cls 8428
            ld d, 0		; Hyp.cls 8429
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8430
            add hl, de		; Hyp.cls 8431
            ld (hl), c		; Hyp.cls 8432
            inc hl		; Hyp.cls 8433
            ld (hl), 0		; Hyp.cls 8434
            ld a, (asm_1_6183_n_es_busy)         ; a receive: +CIPRECVDATA,n: (or :n,) - the data follows now [8435]
            cp 7		; Hyp.cls 8436
            jr nz, asm_1_6183_n_es_pu1		; Hyp.cls 8437
            ld a, c		; Hyp.cls 8438
            cp ':'		; Hyp.cls 8439
            jr z, asm_1_6183_n_es_pu3		; Hyp.cls 8440
            cp ','		; Hyp.cls 8441
            jr nz, asm_1_6183_n_es_pu1		; Hyp.cls 8442
asm_1_6183_n_es_pu3:		; Hyp.cls 8443
            call asm_1_6183_n_es_rhead		; Hyp.cls 8444
            jr asm_1_6183_n_es_pu1		; Hyp.cls 8445
asm_1_6183_n_es_pu4:		; Hyp.cls 8446
            ld a, (asm_1_6183_n_es_lp)		; Hyp.cls 8447
            or a		; Hyp.cls 8448
            call nz, asm_1_6183_n_es_line		; Hyp.cls 8449
            xor a		; Hyp.cls 8450
            ld (asm_1_6183_n_es_lp), a		; Hyp.cls 8451
            ld (asm_1_6183_n_es_ln), a		; Hyp.cls 8452
            jr asm_1_6183_n_es_pu1		; Hyp.cls 8453
; es_rhead - in a receive, es_ln so far "+CIPRECVDATA,n:" or "+CIPRECVDATA:n," : n read, then
; that many bytes into nt_pk (es_rn)
asm_1_6183_n_es_rhead:		; Hyp.cls 8456
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8457
            ld de, asm_1_6183_n_es_k_rdat		; Hyp.cls 8458
            call asm_1_6183_n_es_pfx		; Hyp.cls 8459
            ret nz		; Hyp.cls 8460
            ld a, (hl)              ; the count: after , or : [8461]
            cp ','		; Hyp.cls 8462
            jr z, asm_1_6183_n_es_rh1		; Hyp.cls 8463
            cp ':'		; Hyp.cls 8464
            ret nz		; Hyp.cls 8465
asm_1_6183_n_es_rh1:		; Hyp.cls 8466
            inc hl		; Hyp.cls 8467
            ld a, (hl)		; Hyp.cls 8468
            cp '0'		; Hyp.cls 8469
            ret c		; Hyp.cls 8470
            cp '9' + 1		; Hyp.cls 8471
            ret nc		; Hyp.cls 8472
            call asm_1_6183_n_es_num             ; DE = n, HL past it [8473]
            ld a, (hl)		; Hyp.cls 8474
            or a		; Hyp.cls 8475
            jr nz, asm_1_6183_n_es_rh2           ; (no separator yet: not all there) [8476]
            ret		; Hyp.cls 8477
asm_1_6183_n_es_rh2:		; Hyp.cls 8478
            ld a, (asm_1_6183_n_es_lp)           ; ("+CIPRECVDATA:n," ends with , ; ",n:" with : - the last character) [8479]
            dec a		; Hyp.cls 8480
            ld c, a		; Hyp.cls 8481
            ld b, 0		; Hyp.cls 8482
            push hl		; Hyp.cls 8483
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8484
            add hl, bc		; Hyp.cls 8485
            ld a, (hl)		; Hyp.cls 8486
            pop hl		; Hyp.cls 8487
            ld b, a		; Hyp.cls 8488
            ld a, (asm_1_6183_n_es_ln + 12)      ; the character after +CIPRECVDATA [8489]
            cp ','		; Hyp.cls 8490
            jr nz, asm_1_6183_n_es_rh3		; Hyp.cls 8491
            ld a, b		; Hyp.cls 8492
            cp ':'		; Hyp.cls 8493
            ret nz		; Hyp.cls 8494
            jr asm_1_6183_n_es_rh4		; Hyp.cls 8495
asm_1_6183_n_es_rh3:		; Hyp.cls 8496
            ld a, b		; Hyp.cls 8497
            cp ','		; Hyp.cls 8498
            ret nz		; Hyp.cls 8499
asm_1_6183_n_es_rh4:		; Hyp.cls 8500
            ld hl, 160              ; (no more than asked: 160) [8501]
            or a		; Hyp.cls 8502
            sbc hl, de		; Hyp.cls 8503
            ret c		; Hyp.cls 8504
            ld (asm_1_6183_n_es_rn), de		; Hyp.cls 8505
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 8506
asm_1_6183_n_es_rh5:		; Hyp.cls 8507
            ld a, d		; Hyp.cls 8508
            or e		; Hyp.cls 8509
            jr z, asm_1_6183_n_es_rh7		; Hyp.cls 8510
            push hl		; Hyp.cls 8511
            push de		; Hyp.cls 8512
            call asm_1_6183_n_es_now             ; (each byte waited for - 0.5 s) [8513]
            ld (asm_1_6183_n_es_f1), hl		; Hyp.cls 8514
            pop de		; Hyp.cls 8515
            pop hl		; Hyp.cls 8516
asm_1_6183_n_es_rh6:		; Hyp.cls 8517
            ld bc, asm_1_6183_n_ES_TX		; Hyp.cls 8518
            in a, (c)		; Hyp.cls 8519
            and 1		; Hyp.cls 8520
            jr nz, asm_1_6183_n_es_rh8		; Hyp.cls 8521
            push hl		; Hyp.cls 8522
            push de		; Hyp.cls 8523
            call asm_1_6183_n_es_now		; Hyp.cls 8524
            ld de, (asm_1_6183_n_es_f1)		; Hyp.cls 8525
            or a		; Hyp.cls 8526
            sbc hl, de		; Hyp.cls 8527
            ld de, 25		; Hyp.cls 8528
            or a		; Hyp.cls 8529
            sbc hl, de		; Hyp.cls 8530
            pop de		; Hyp.cls 8531
            pop hl		; Hyp.cls 8532
            jr c, asm_1_6183_n_es_rh6		; Hyp.cls 8533
            jr asm_1_6183_n_es_rh7		; Hyp.cls 8534
asm_1_6183_n_es_rh8:		; Hyp.cls 8535
            ld bc, asm_1_6183_n_ES_RX		; Hyp.cls 8536
            in a, (c)		; Hyp.cls 8537
            ld (hl), a		; Hyp.cls 8538
            inc hl		; Hyp.cls 8539
            dec de		; Hyp.cls 8540
            jr asm_1_6183_n_es_rh5		; Hyp.cls 8541
asm_1_6183_n_es_rh7:		; Hyp.cls 8542
            xor a		; Hyp.cls 8543
            ld (asm_1_6183_n_es_lp), a		; Hyp.cls 8544
            ld (asm_1_6183_n_es_ln), a		; Hyp.cls 8545
            ret		; Hyp.cls 8546
; es_data - the send's bytes (nt_pk, es_sl) to the ESP: then SEND OK awaited (5)
asm_1_6183_n_es_data:		; Hyp.cls 8548
            ld hl, asm_1_6183_n_nt_pk		; Hyp.cls 8549
            ld de, (asm_1_6183_n_es_sl)		; Hyp.cls 8550
asm_1_6183_n_es_da1:		; Hyp.cls 8551
            ld a, d		; Hyp.cls 8552
            or e		; Hyp.cls 8553
            jr z, asm_1_6183_n_es_da2		; Hyp.cls 8554
            ld a, (hl)		; Hyp.cls 8555
            call asm_1_6183_n_es_put		; Hyp.cls 8556
            inc hl		; Hyp.cls 8557
            dec de		; Hyp.cls 8558
            jr asm_1_6183_n_es_da1		; Hyp.cls 8559
asm_1_6183_n_es_da2:		; Hyp.cls 8560
            ld a, 5		; Hyp.cls 8561
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8562
            ret		; Hyp.cls 8563
; es_line - a line the ESP said (es_ln, es_lp long)
asm_1_6183_n_es_line:		; Hyp.cls 8565
            ld a, (asm_1_6183_n_es_cap)          ; (IPCONFIG's: its lines first) [8566]
            or a		; Hyp.cls 8567
            call nz, asm_1_6183_n_es_capl		; Hyp.cls 8568
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8569
            ld de, asm_1_6183_n_es_k_ok		; Hyp.cls 8570
            call asm_1_6183_n_es_pfz		; Hyp.cls 8571
            jp z, asm_1_6183_n_es_ok		; Hyp.cls 8572
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8573
            ld de, asm_1_6183_n_es_k_sendok		; Hyp.cls 8574
            call asm_1_6183_n_es_pfz		; Hyp.cls 8575
            jp z, asm_1_6183_n_es_sendok		; Hyp.cls 8576
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8577
            ld de, asm_1_6183_n_es_k_err		; Hyp.cls 8578
            call asm_1_6183_n_es_pfz		; Hyp.cls 8579
            jp z, asm_1_6183_n_es_err		; Hyp.cls 8580
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8581
            ld de, asm_1_6183_n_es_k_fail		; Hyp.cls 8582
            call asm_1_6183_n_es_pfx		; Hyp.cls 8583
            jp z, asm_1_6183_n_es_err		; Hyp.cls 8584
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8585
            ld de, asm_1_6183_n_es_k_sfail		; Hyp.cls 8586
            call asm_1_6183_n_es_pfz		; Hyp.cls 8587
            jp z, asm_1_6183_n_es_err		; Hyp.cls 8588
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8589
            ld de, asm_1_6183_n_es_k_dom		; Hyp.cls 8590
            call asm_1_6183_n_es_pfx		; Hyp.cls 8591
            jp z, asm_1_6183_n_es_dom		; Hyp.cls 8592
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8593
            ld de, asm_1_6183_n_es_k_ipd		; Hyp.cls 8594
            call asm_1_6183_n_es_pfx		; Hyp.cls 8595
            jp z, asm_1_6183_n_es_ipd		; Hyp.cls 8596
            ld a, (asm_1_6183_n_es_ln)           ; n,CONNECT / n,CLOSED / n,CONNECT FAIL [8597]
            sub '0'		; Hyp.cls 8598
            cp asm_1_6183_n_ES_NL		; Hyp.cls 8599
            ret nc		; Hyp.cls 8600
            ld c, a		; Hyp.cls 8601
            ld a, (asm_1_6183_n_es_ln + 1)		; Hyp.cls 8602
            cp ','		; Hyp.cls 8603
            ret nz		; Hyp.cls 8604
            ld hl, asm_1_6183_n_es_ln + 2		; Hyp.cls 8605
            ld de, asm_1_6183_n_es_k_conn		; Hyp.cls 8606
            call asm_1_6183_n_es_pfz		; Hyp.cls 8607
            jp z, asm_1_6183_n_es_lconn		; Hyp.cls 8608
            ld hl, asm_1_6183_n_es_ln + 2		; Hyp.cls 8609
            ld de, asm_1_6183_n_es_k_closed		; Hyp.cls 8610
            call asm_1_6183_n_es_pfz		; Hyp.cls 8611
            ret nz		; Hyp.cls 8612
            ld a, c                 ; closed: by the other end (or by us) [8613]
            call asm_1_6183_n_es_ent		; Hyp.cls 8614
            ld (hl), 3		; Hyp.cls 8615
            ret		; Hyp.cls 8616
asm_1_6183_n_es_lconn:		; Hyp.cls 8617
            ld a, c		; Hyp.cls 8618
            call asm_1_6183_n_es_ent		; Hyp.cls 8619
            ld (hl), 0              ; connected: ready [8620]
            ret		; Hyp.cls 8621
asm_1_6183_n_es_ok:		; Hyp.cls 8622
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8623
            cp 4		; Hyp.cls 8624
            ret z                   ; (a send: its > comes next) [8625]
            cp 5		; Hyp.cls 8626
            ret z                   ; (a send: SEND OK comes next) [8627]
            cp 7		; Hyp.cls 8628
            jr z, asm_1_6183_n_es_ok7		; Hyp.cls 8629
            cp 2		; Hyp.cls 8630
            jr nz, asm_1_6183_n_es_ok1		; Hyp.cls 8631
            ld a, (asm_1_6183_n_es_tab + 40)     ; a lookup ended without an address: not found [8632]
            cp 5		; Hyp.cls 8633
            jr nz, asm_1_6183_n_es_ok1		; Hyp.cls 8634
            ld a, 255		; Hyp.cls 8635
            ld (asm_1_6183_n_es_tab + 40), a		; Hyp.cls 8636
asm_1_6183_n_es_ok1:		; Hyp.cls 8637
            cp 3		; Hyp.cls 8638
            jr nz, asm_1_6183_n_es_ok2		; Hyp.cls 8639
            ld a, (asm_1_6183_n_es_bl)           ; a connect's OK: ready (its n,CONNECT may come first) [8640]
            call asm_1_6183_n_es_ent		; Hyp.cls 8641
            ld (hl), 0		; Hyp.cls 8642
asm_1_6183_n_es_ok2:		; Hyp.cls 8643
            xor a		; Hyp.cls 8644
            ld (asm_1_6183_n_es_res), a		; Hyp.cls 8645
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8646
            ret		; Hyp.cls 8647
asm_1_6183_n_es_ok7:		; Hyp.cls 8648
            xor a		; Hyp.cls 8649
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8650
            ret		; Hyp.cls 8651
asm_1_6183_n_es_sendok:		; Hyp.cls 8652
            ld a, (asm_1_6183_n_es_bl)		; Hyp.cls 8653
            call asm_1_6183_n_es_ent		; Hyp.cls 8654
            ld (hl), 0              ; sent: ready [8655]
            xor a		; Hyp.cls 8656
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8657
            ret		; Hyp.cls 8658
asm_1_6183_n_es_err:		; Hyp.cls 8659
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8660
            or a		; Hyp.cls 8661
            ret z		; Hyp.cls 8662
asm_1_6183_n_es_fail:                            ; the command in flight failed [8663]
            ld a, (asm_1_6183_n_es_busy)		; Hyp.cls 8664
            cp 1		; Hyp.cls 8665
            jr z, asm_1_6183_n_es_e1		; Hyp.cls 8666
            cp 6		; Hyp.cls 8667
            jr z, asm_1_6183_n_es_e1		; Hyp.cls 8668
            cp 7		; Hyp.cls 8669
            jr z, asm_1_6183_n_es_e1		; Hyp.cls 8670
            ld a, (asm_1_6183_n_es_bl)		; Hyp.cls 8671
            call asm_1_6183_n_es_ent		; Hyp.cls 8672
            ld (hl), 255		; Hyp.cls 8673
asm_1_6183_n_es_e1:		; Hyp.cls 8674
            ld a, 1		; Hyp.cls 8675
            ld (asm_1_6183_n_es_res), a		; Hyp.cls 8676
            xor a		; Hyp.cls 8677
            ld (asm_1_6183_n_es_busy), a		; Hyp.cls 8678
            ret		; Hyp.cls 8679
asm_1_6183_n_es_dom:                             ; +CIPDOMAIN:a.b.c.d (or "a.b.c.d") [8680]
            ld de, asm_1_6183_n_es_tab + 44		; Hyp.cls 8681
            call asm_1_6183_n_es_ip		; Hyp.cls 8682
            xor a		; Hyp.cls 8683
            ld (asm_1_6183_n_es_tab + 40), a     ; found [8684]
            ret		; Hyp.cls 8685
asm_1_6183_n_es_ipd:                             ; +IPD,n,len: len more bytes waiting on link n [8686]
            ld a, (hl)		; Hyp.cls 8687
            sub '0'		; Hyp.cls 8688
            cp asm_1_6183_n_ES_NL		; Hyp.cls 8689
            ret nc		; Hyp.cls 8690
            ld c, a		; Hyp.cls 8691
            inc hl		; Hyp.cls 8692
            inc hl                  ; (past n,) [8693]
            call asm_1_6183_n_es_num             ; DE = len [8694]
            ld a, c		; Hyp.cls 8695
            push de		; Hyp.cls 8696
            call asm_1_6183_n_es_ent		; Hyp.cls 8697
            inc hl		; Hyp.cls 8698
            inc hl		; Hyp.cls 8699
            ld e, (hl)		; Hyp.cls 8700
            inc hl		; Hyp.cls 8701
            ld d, (hl)		; Hyp.cls 8702
            ex (sp), hl		; Hyp.cls 8703
            add hl, de		; Hyp.cls 8704
            ex de, hl		; Hyp.cls 8705
            pop hl		; Hyp.cls 8706
            ld (hl), d		; Hyp.cls 8707
            dec hl		; Hyp.cls 8708
            ld (hl), e		; Hyp.cls 8709
            ret		; Hyp.cls 8710
; es_capl - IPCONFIG's lines: +CWJAP_CUR:"name","bssid",ch,rssi - connected, its name and signal;
; +CIPSTA_CUR:ip:"a.b.c.d" (gateway:, netmask:); +CIPSTAMAC_CUR:"aa:bb:..."
asm_1_6183_n_es_capl:		; Hyp.cls 8713
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8714
            ld de, asm_1_6183_n_es_k_jap		; Hyp.cls 8715
            call asm_1_6183_n_es_pfx		; Hyp.cls 8716
            jr nz, asm_1_6183_n_es_cp2		; Hyp.cls 8717
            ld a, 2		; Hyp.cls 8718
            ld (asm_1_6183_n_nt_pk + 192), a     ; connected [8719]
            ld de, asm_1_6183_n_nt_pk + 220      ; "Connected to " and the name [8720]
            push hl		; Hyp.cls 8721
            ld hl, asm_1_6183_n_es_k_conto		; Hyp.cls 8722
            ld bc, 13		; Hyp.cls 8723
            ldir		; Hyp.cls 8724
            pop hl		; Hyp.cls 8725
            inc hl                  ; (past ") [8726]
            ld b, 17		; Hyp.cls 8727
asm_1_6183_n_es_cp1:		; Hyp.cls 8728
            ld a, (hl)		; Hyp.cls 8729
            cp '"'		; Hyp.cls 8730
            jr z, asm_1_6183_n_es_cp1b		; Hyp.cls 8731
            or a		; Hyp.cls 8732
            jr z, asm_1_6183_n_es_cp1b		; Hyp.cls 8733
            ld (de), a		; Hyp.cls 8734
            inc hl		; Hyp.cls 8735
            inc de		; Hyp.cls 8736
            djnz asm_1_6183_n_es_cp1		; Hyp.cls 8737
asm_1_6183_n_es_cp1b:		; Hyp.cls 8738
            ld hl, asm_1_6183_n_es_ln            ; the signal: after the last comma, -n [8739]
            ld a, (asm_1_6183_n_es_lp)		; Hyp.cls 8740
            ld e, a		; Hyp.cls 8741
            ld d, 0		; Hyp.cls 8742
            add hl, de		; Hyp.cls 8743
asm_1_6183_n_es_cp1c:		; Hyp.cls 8744
            dec hl		; Hyp.cls 8745
            ld a, (hl)		; Hyp.cls 8746
            cp ','		; Hyp.cls 8747
            jr nz, asm_1_6183_n_es_cp1c		; Hyp.cls 8748
            inc hl		; Hyp.cls 8749
            ld a, (hl)		; Hyp.cls 8750
            cp '-'		; Hyp.cls 8751
            ret nz		; Hyp.cls 8752
            inc hl		; Hyp.cls 8753
            call asm_1_6183_n_es_num		; Hyp.cls 8754
            ld a, e		; Hyp.cls 8755
            ld (asm_1_6183_n_nt_pk + 193), a		; Hyp.cls 8756
            ret		; Hyp.cls 8757
asm_1_6183_n_es_cp2:		; Hyp.cls 8758
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8759
            ld de, asm_1_6183_n_es_k_sta		; Hyp.cls 8760
            call asm_1_6183_n_es_pfx		; Hyp.cls 8761
            jr nz, asm_1_6183_n_es_cp5		; Hyp.cls 8762
            ld de, asm_1_6183_n_es_k_ip		; Hyp.cls 8763
            push hl		; Hyp.cls 8764
            call asm_1_6183_n_es_pfx		; Hyp.cls 8765
            pop bc		; Hyp.cls 8766
            jr nz, asm_1_6183_n_es_cp3		; Hyp.cls 8767
            ld de, asm_1_6183_n_nt_pk + 194		; Hyp.cls 8768
            jp asm_1_6183_n_es_ip		; Hyp.cls 8769
asm_1_6183_n_es_cp3:		; Hyp.cls 8770
            ld h, b		; Hyp.cls 8771
            ld l, c		; Hyp.cls 8772
            ld de, asm_1_6183_n_es_k_mask		; Hyp.cls 8773
            push hl		; Hyp.cls 8774
            call asm_1_6183_n_es_pfx		; Hyp.cls 8775
            pop bc		; Hyp.cls 8776
            jr nz, asm_1_6183_n_es_cp4		; Hyp.cls 8777
            ld de, asm_1_6183_n_nt_pk + 198		; Hyp.cls 8778
            jp asm_1_6183_n_es_ip		; Hyp.cls 8779
asm_1_6183_n_es_cp4:		; Hyp.cls 8780
            ld h, b		; Hyp.cls 8781
            ld l, c		; Hyp.cls 8782
            ld de, asm_1_6183_n_es_k_gw		; Hyp.cls 8783
            call asm_1_6183_n_es_pfx		; Hyp.cls 8784
            ret nz		; Hyp.cls 8785
            ld de, asm_1_6183_n_nt_pk + 202		; Hyp.cls 8786
            jp asm_1_6183_n_es_ip		; Hyp.cls 8787
asm_1_6183_n_es_cp5:		; Hyp.cls 8788
            ld hl, asm_1_6183_n_es_ln		; Hyp.cls 8789
            ld de, asm_1_6183_n_es_k_mac		; Hyp.cls 8790
            call asm_1_6183_n_es_pfx		; Hyp.cls 8791
            ret nz		; Hyp.cls 8792
            inc hl                  ; (past ") [8793]
            ld de, asm_1_6183_n_nt_pk + 214		; Hyp.cls 8794
            ld b, 6		; Hyp.cls 8795
asm_1_6183_n_es_cp6:		; Hyp.cls 8796
            call asm_1_6183_n_es_hex2		; Hyp.cls 8797
            ld (de), a		; Hyp.cls 8798
            inc de		; Hyp.cls 8799
            inc hl                  ; (past :) [8800]
            djnz asm_1_6183_n_es_cp6		; Hyp.cls 8801
            ret		; Hyp.cls 8802
; ---- the pieces
; es_pfx - Z when the text at HL starts with DE's (0 at its end); HL then past it
asm_1_6183_n_es_pfx:		; Hyp.cls 8805
            ld a, (de)		; Hyp.cls 8806
            or a		; Hyp.cls 8807
            ret z		; Hyp.cls 8808
            cp (hl)		; Hyp.cls 8809
            ret nz		; Hyp.cls 8810
            inc hl		; Hyp.cls 8811
            inc de		; Hyp.cls 8812
            jr asm_1_6183_n_es_pfx		; Hyp.cls 8813
; es_pfz - Z when the text at HL is DE's, all of it
asm_1_6183_n_es_pfz:		; Hyp.cls 8815
            call asm_1_6183_n_es_pfx		; Hyp.cls 8816
            ret nz		; Hyp.cls 8817
            ld a, (hl)		; Hyp.cls 8818
            or a		; Hyp.cls 8819
            ret		; Hyp.cls 8820
; es_num - DE = the decimal number at HL (HL past it)
asm_1_6183_n_es_num:		; Hyp.cls 8822
            ld de, 0		; Hyp.cls 8823
asm_1_6183_n_es_nu1:		; Hyp.cls 8824
            ld a, (hl)		; Hyp.cls 8825
            sub '0'		; Hyp.cls 8826
            ret c		; Hyp.cls 8827
            cp 10		; Hyp.cls 8828
            ret nc		; Hyp.cls 8829
            push hl		; Hyp.cls 8830
            ld h, d		; Hyp.cls 8831
            ld l, e		; Hyp.cls 8832
            add hl, hl		; Hyp.cls 8833
            add hl, hl		; Hyp.cls 8834
            add hl, de		; Hyp.cls 8835
            add hl, hl		; Hyp.cls 8836
            ld e, a		; Hyp.cls 8837
            ld d, 0		; Hyp.cls 8838
            add hl, de		; Hyp.cls 8839
            ex de, hl		; Hyp.cls 8840
            pop hl		; Hyp.cls 8841
            inc hl		; Hyp.cls 8842
            jr asm_1_6183_n_es_nu1		; Hyp.cls 8843
; es_ip - a.b.c.d at HL (a " before it skipped) into the 4 bytes at DE
asm_1_6183_n_es_ip:		; Hyp.cls 8845
            ld a, (hl)		; Hyp.cls 8846
            cp '"'		; Hyp.cls 8847
            jr nz, asm_1_6183_n_es_ip1		; Hyp.cls 8848
            inc hl		; Hyp.cls 8849
asm_1_6183_n_es_ip1:		; Hyp.cls 8850
            ld b, 4		; Hyp.cls 8851
asm_1_6183_n_es_ip2:		; Hyp.cls 8852
            push de		; Hyp.cls 8853
            call asm_1_6183_n_es_num		; Hyp.cls 8854
            ld a, e		; Hyp.cls 8855
            pop de		; Hyp.cls 8856
            ld (de), a		; Hyp.cls 8857
            inc de		; Hyp.cls 8858
            inc hl                  ; (past .) [8859]
            djnz asm_1_6183_n_es_ip2		; Hyp.cls 8860
            ret		; Hyp.cls 8861
; es_hex2 - A = the two hex digits at HL (HL past them)
asm_1_6183_n_es_hex2:		; Hyp.cls 8863
            call asm_1_6183_n_es_hex1		; Hyp.cls 8864
            add a, a		; Hyp.cls 8865
            add a, a		; Hyp.cls 8866
            add a, a		; Hyp.cls 8867
            add a, a		; Hyp.cls 8868
            ld c, a		; Hyp.cls 8869
            call asm_1_6183_n_es_hex1		; Hyp.cls 8870
            or c		; Hyp.cls 8871
            ret		; Hyp.cls 8872
asm_1_6183_n_es_hex1:		; Hyp.cls 8873
            ld a, (hl)		; Hyp.cls 8874
            inc hl		; Hyp.cls 8875
            or #20		; Hyp.cls 8876
            sub '0'		; Hyp.cls 8877
            cp 10		; Hyp.cls 8878
            ret c		; Hyp.cls 8879
            sub 'a' - '0' - 10		; Hyp.cls 8880
            and 15		; Hyp.cls 8881
            ret		; Hyp.cls 8882
; es_ent - HL = link A's 8 bytes in es_tab (255: the lookup's, the sixth)
asm_1_6183_n_es_ent:		; Hyp.cls 8884
            cp 255		; Hyp.cls 8885
            jr nz, asm_1_6183_n_es_en1		; Hyp.cls 8886
            ld a, 5		; Hyp.cls 8887
asm_1_6183_n_es_en1:		; Hyp.cls 8888
            ld l, a		; Hyp.cls 8889
            ld h, 0		; Hyp.cls 8890
            add hl, hl		; Hyp.cls 8891
            add hl, hl		; Hyp.cls 8892
            add hl, hl		; Hyp.cls 8893
            ld de, asm_1_6183_n_es_tab		; Hyp.cls 8894
            add hl, de		; Hyp.cls 8895
            ret		; Hyp.cls 8896
; es_put - A to the ESP (when its send buffer has room); es_puts - the text at HL (0 at its end)
asm_1_6183_n_es_put:		; Hyp.cls 8898
            push bc		; Hyp.cls 8899
            push af		; Hyp.cls 8900
            ld bc, asm_1_6183_n_ES_TX		; Hyp.cls 8901
asm_1_6183_n_es_pt1:		; Hyp.cls 8902
            in a, (c)		; Hyp.cls 8903
            and 2		; Hyp.cls 8904
            jr nz, asm_1_6183_n_es_pt1		; Hyp.cls 8905
            pop af		; Hyp.cls 8906
            out (c), a		; Hyp.cls 8907
            pop bc		; Hyp.cls 8908
            ret		; Hyp.cls 8909
asm_1_6183_n_es_puts:		; Hyp.cls 8910
            ld a, (hl)		; Hyp.cls 8911
            or a		; Hyp.cls 8912
            ret z		; Hyp.cls 8913
            call asm_1_6183_n_es_put		; Hyp.cls 8914
            inc hl		; Hyp.cls 8915
            jr asm_1_6183_n_es_puts		; Hyp.cls 8916
asm_1_6183_n_es_crlf:		; Hyp.cls 8917
            ld a, 13		; Hyp.cls 8918
            call asm_1_6183_n_es_put		; Hyp.cls 8919
            ld a, 10		; Hyp.cls 8920
            jr asm_1_6183_n_es_put		; Hyp.cls 8921
; es_putdec - HL in decimal to the ESP
asm_1_6183_n_es_putdec:		; Hyp.cls 8923
            ld de, 10000		; Hyp.cls 8924
            ld b, 0                 ; (B: a digit sent - the noughts after it too) [8925]
            call asm_1_6183_n_es_pd1		; Hyp.cls 8926
            ld de, 1000		; Hyp.cls 8927
            call asm_1_6183_n_es_pd1		; Hyp.cls 8928
            ld de, 100		; Hyp.cls 8929
            call asm_1_6183_n_es_pd1		; Hyp.cls 8930
            ld de, 10		; Hyp.cls 8931
            call asm_1_6183_n_es_pd1		; Hyp.cls 8932
            ld a, l		; Hyp.cls 8933
            add a, '0'		; Hyp.cls 8934
            jr asm_1_6183_n_es_put		; Hyp.cls 8935
asm_1_6183_n_es_pd1:		; Hyp.cls 8936
            ld a, '0' - 1		; Hyp.cls 8937
asm_1_6183_n_es_pd2:		; Hyp.cls 8938
            inc a		; Hyp.cls 8939
            or a		; Hyp.cls 8940
            sbc hl, de		; Hyp.cls 8941
            jr nc, asm_1_6183_n_es_pd2		; Hyp.cls 8942
            add hl, de		; Hyp.cls 8943
            cp '0'		; Hyp.cls 8944
            jr nz, asm_1_6183_n_es_pd3		; Hyp.cls 8945
            inc b		; Hyp.cls 8946
            dec b		; Hyp.cls 8947
            ret z		; Hyp.cls 8948
asm_1_6183_n_es_pd3:		; Hyp.cls 8949
            ld b, 1		; Hyp.cls 8950
            jr asm_1_6183_n_es_put		; Hyp.cls 8951
; es_flush - what the ESP has said so far thrown away
asm_1_6183_n_es_flush:		; Hyp.cls 8953
            ld bc, asm_1_6183_n_ES_TX		; Hyp.cls 8954
            in a, (c)		; Hyp.cls 8955
            and 1		; Hyp.cls 8956
            ret z		; Hyp.cls 8957
            ld bc, asm_1_6183_n_ES_RX		; Hyp.cls 8958
            in a, (c)		; Hyp.cls 8959
            jr asm_1_6183_n_es_flush		; Hyp.cls 8960
asm_1_6183_n_es_s_at:    db "AT", 0		; Hyp.cls 8961
asm_1_6183_n_es_s_e0:    db "ATE0", 0		; Hyp.cls 8962
asm_1_6183_n_es_s_cl5:   db "AT+CIPCLOSE=5", 0		; Hyp.cls 8963
asm_1_6183_n_es_s_mux:   db "AT+CIPMUX=1", 0		; Hyp.cls 8964
asm_1_6183_n_es_s_rcv:   db "AT+CIPRECVMODE=1", 0		; Hyp.cls 8965
asm_1_6183_n_es_s_dom:   db "AT+CIPDOMAIN=", 34, 0		; Hyp.cls 8966
asm_1_6183_n_es_s_start: db "AT+CIPSTART=", 0		; Hyp.cls 8967
asm_1_6183_n_es_s_tcp:   db ",", 34, "TCP", 34, ",", 34, 0		; Hyp.cls 8968
asm_1_6183_n_es_s_send:  db "AT+CIPSEND=", 0		; Hyp.cls 8969
asm_1_6183_n_es_s_rdat:  db "AT+CIPRECVDATA=", 0		; Hyp.cls 8970
asm_1_6183_n_es_s_close: db "AT+CIPCLOSE=", 0		; Hyp.cls 8971
asm_1_6183_n_es_s_jap:   db "AT+CWJAP_CUR?", 0		; Hyp.cls 8972
asm_1_6183_n_es_s_sta:   db "AT+CIPSTA_CUR?", 0		; Hyp.cls 8973
asm_1_6183_n_es_s_mac:   db "AT+CIPSTAMAC_CUR?", 0		; Hyp.cls 8974
asm_1_6183_n_es_s_join:  db "AT+CWJAP_DEF=", 34, 0		; Hyp.cls 8975
asm_1_6183_n_es_k_ok:    db "OK", 0		; Hyp.cls 8976
asm_1_6183_n_es_k_sendok: db "SEND OK", 0		; Hyp.cls 8977
asm_1_6183_n_es_k_err:   db "ERROR", 0		; Hyp.cls 8978
asm_1_6183_n_es_k_fail:  db "FAIL", 0		; Hyp.cls 8979
asm_1_6183_n_es_k_sfail: db "SEND FAIL", 0		; Hyp.cls 8980
asm_1_6183_n_es_k_dom:   db "+CIPDOMAIN:", 0		; Hyp.cls 8981
asm_1_6183_n_es_k_ipd:   db "+IPD,", 0		; Hyp.cls 8982
asm_1_6183_n_es_k_conn:  db "CONNECT", 0		; Hyp.cls 8983
asm_1_6183_n_es_k_closed: db "CLOSED", 0		; Hyp.cls 8984
asm_1_6183_n_es_k_rdat:  db "+CIPRECVDATA", 0		; Hyp.cls 8985
asm_1_6183_n_es_k_jap:   db "+CWJAP_CUR:", 0		; Hyp.cls 8986
asm_1_6183_n_es_k_sta:   db "+CIPSTA_CUR:", 0		; Hyp.cls 8987
asm_1_6183_n_es_k_ip:    db "ip:", 0		; Hyp.cls 8988
asm_1_6183_n_es_k_mask:  db "netmask:", 0		; Hyp.cls 8989
asm_1_6183_n_es_k_gw:    db "gateway:", 0		; Hyp.cls 8990
asm_1_6183_n_es_k_mac:   db "+CIPSTAMAC_CUR:", 0		; Hyp.cls 8991
asm_1_6183_n_es_k_conto: db "Connected to "		; Hyp.cls 8992
asm_1_6183_n_es_busy:    db 0                    ; the command in flight: 0 none, 1 OK awaited, 2 a lookup, 3 a connect, [8993]
asm_1_6183_n_es_bl:      db 0                    ; 4 a send's >, 5 its SEND OK, 6 a close, 7 a receive; es_bl its link [8994]
asm_1_6183_n_es_res:     db 0                    ; the last one's end: 0 OK, 1 an error [8995]
asm_1_6183_n_es_cap:     db 0                    ; 1: IPCONFIG's lines to es_capl [8996]
asm_1_6183_n_es_lp:      db 0                    ; the line so far: its length, its text [8997]
asm_1_6183_n_es_ln:      ds 96		; Hyp.cls 8998
asm_1_6183_n_es_tab:     ds 48                   ; links 0-4 and the lookup's: 8 bytes each [8999]
asm_1_6183_n_es_sl:      dw 0                    ; a send's length (its data in nt_pk) [9000]
asm_1_6183_n_es_rn:      dw 0                    ; a receive's: how many came (in nt_pk) [9001]
asm_1_6183_n_es_t0:      dw 0                    ; the clock when the command in flight was sent [9002]
asm_1_6183_n_es_f0:      dw 0                    ; frames (es_now) when a wait began [9003]
asm_1_6183_n_es_f1:      dw 0		; Hyp.cls 9004
asm_1_6183_n_es_frm:     dw 0                    ; frames counted [9005]
asm_1_6183_n_es_lln:     dw 0                    ; the raster's line last seen [9006]
    ENDIF		; Hyp.cls 9007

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
asm_1_6183_n_PT_N:       equ 8		; Hyp.cls 9024
asm_1_6183_n_PT_SZ:      equ 140		; Hyp.cls 9025
asm_1_6183_n_sv_port:		; Hyp.cls 9026
            ld (asm_1_6183_n_pt_op), a		; Hyp.cls 9027
            call asm_1_6183_n_pt_find            ; Z: HL = the port named Byte(2-9); pt_fr: a free record (0: none) [9028]
            ld (asm_1_6183_n_pt_rec), hl		; Hyp.cls 9029
            ld a, 0		; Hyp.cls 9030
            jr z, asm_1_6183_n_sp_f		; Hyp.cls 9031
            inc a		; Hyp.cls 9032
asm_1_6183_n_sp_f:		; Hyp.cls 9033
            ld (asm_1_6183_n_pt_has), a          ; 0 there, 1 not [9034]
            ld a, (var_hyp_svc_t)		; Hyp.cls 9035
            ld (asm_1_6183_n_pt_me), a		; Hyp.cls 9036
            ld a, (asm_1_6183_n_sv_blk + 12)     ; the length: 128 at most [9037]
            cp 129		; Hyp.cls 9038
            jr c, asm_1_6183_n_sp_l		; Hyp.cls 9039
            ld a, 128		; Hyp.cls 9040
            ld (asm_1_6183_n_sv_blk + 12), a		; Hyp.cls 9041
asm_1_6183_n_sp_l:		; Hyp.cls 9042
            ld a, (asm_1_6183_n_pt_op)		; Hyp.cls 9043
            cp 28		; Hyp.cls 9044
            jr z, asm_1_6183_n_pt_open		; Hyp.cls 9045
            ld a, (asm_1_6183_n_pt_has)		; Hyp.cls 9046
            or a		; Hyp.cls 9047
            jr nz, asm_1_6183_n_pt_two           ; (no such port) [9048]
            ld hl, (asm_1_6183_n_pt_rec)		; Hyp.cls 9049
            ld a, (asm_1_6183_n_pt_op)		; Hyp.cls 9050
            cp 29		; Hyp.cls 9051
            jr z, asm_1_6183_n_pt_close		; Hyp.cls 9052
            cp 30		; Hyp.cls 9053
            jp z, asm_1_6183_n_pt_call		; Hyp.cls 9054
            cp 31		; Hyp.cls 9055
            jp z, asm_1_6183_n_pt_poll		; Hyp.cls 9056
            cp 32		; Hyp.cls 9057
            jp z, asm_1_6183_n_pt_recv		; Hyp.cls 9058
            jp asm_1_6183_n_pt_reply		; Hyp.cls 9059
asm_1_6183_n_pt_two:		; Hyp.cls 9060
            ld a, 2		; Hyp.cls 9061
            jr asm_1_6183_n_pt_ret		; Hyp.cls 9062
asm_1_6183_n_pt_one:		; Hyp.cls 9063
            ld a, 1		; Hyp.cls 9064
asm_1_6183_n_pt_ret:		; Hyp.cls 9065
            ld sp, (asm_1_6183_n_sv_sp)		; Hyp.cls 9066
            ret		; Hyp.cls 9067
; 28: open
asm_1_6183_n_pt_open:		; Hyp.cls 9069
            ld a, (asm_1_6183_n_pt_has)		; Hyp.cls 9070
            or a		; Hyp.cls 9071
            jr nz, asm_1_6183_n_po_new		; Hyp.cls 9072
            ld hl, (asm_1_6183_n_pt_rec)		; Hyp.cls 9073
            ld a, (asm_1_6183_n_pt_me)		; Hyp.cls 9074
            cp (hl)		; Hyp.cls 9075
            jp z, asm_1_6183_n_sv_ok		; Hyp.cls 9076
            jr asm_1_6183_n_pt_two		; Hyp.cls 9077
asm_1_6183_n_po_new:		; Hyp.cls 9078
            ld hl, (asm_1_6183_n_pt_fr)		; Hyp.cls 9079
            ld a, h		; Hyp.cls 9080
            or l		; Hyp.cls 9081
            jp z, asm_1_6183_n_sv_err		; Hyp.cls 9082
            ld a, (asm_1_6183_n_pt_me)		; Hyp.cls 9083
            ld (hl), a		; Hyp.cls 9084
            inc hl		; Hyp.cls 9085
            ex de, hl		; Hyp.cls 9086
            ld hl, asm_1_6183_n_sv_blk + 2		; Hyp.cls 9087
            ld bc, 8		; Hyp.cls 9088
            ldir		; Hyp.cls 9089
            ex de, hl		; Hyp.cls 9090
            xor a		; Hyp.cls 9091
            ld (hl), a              ; free [9092]
            inc hl		; Hyp.cls 9093
            ld (hl), a              ; no caller [9094]
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9095
; 29: close
asm_1_6183_n_pt_close:		; Hyp.cls 9097
            ld a, (asm_1_6183_n_pt_me)		; Hyp.cls 9098
            cp (hl)		; Hyp.cls 9099
            jr nz, asm_1_6183_n_pt_two		; Hyp.cls 9100
            ld (hl), 0		; Hyp.cls 9101
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9102
; 30: call - the message into the box (the box busy: 1)
asm_1_6183_n_pt_call:		; Hyp.cls 9104
            ld de, 9		; Hyp.cls 9105
            add hl, de		; Hyp.cls 9106
            ld a, (hl)		; Hyp.cls 9107
            or a		; Hyp.cls 9108
            jr nz, asm_1_6183_n_pt_one		; Hyp.cls 9109
            inc hl		; Hyp.cls 9110
            ld a, (asm_1_6183_n_pt_me)		; Hyp.cls 9111
            ld (hl), a              ; the caller [9112]
            inc hl		; Hyp.cls 9113
            ld a, (asm_1_6183_n_sv_blk + 12)		; Hyp.cls 9114
            ld (hl), a              ; the length [9115]
            inc hl		; Hyp.cls 9116
            ex de, hl               ; DE = the box [9117]
            ld c, a		; Hyp.cls 9118
            ld b, 0		; Hyp.cls 9119
            ld a, b		; Hyp.cls 9120
            or c		; Hyp.cls 9121
            jr z, asm_1_6183_n_pc_0		; Hyp.cls 9122
            ld hl, (asm_1_6183_n_sv_blk + 10)		; Hyp.cls 9123
            call asm_1_6183_n_sv_in		; Hyp.cls 9124
asm_1_6183_n_pc_0:		; Hyp.cls 9125
            ld hl, (asm_1_6183_n_pt_rec)		; Hyp.cls 9126
            ld de, 9		; Hyp.cls 9127
            add hl, de		; Hyp.cls 9128
            ld (hl), 1              ; a message in [9129]
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9130
; 31: the answer to this slot's call
asm_1_6183_n_pt_poll:		; Hyp.cls 9132
            ld de, 9		; Hyp.cls 9133
            add hl, de		; Hyp.cls 9134
            ld a, (hl)		; Hyp.cls 9135
            or a		; Hyp.cls 9136
            jp z, asm_1_6183_n_pt_two            ; (no call) [9137]
            inc hl		; Hyp.cls 9138
            ld a, (asm_1_6183_n_pt_me)		; Hyp.cls 9139
            cp (hl)		; Hyp.cls 9140
            jp nz, asm_1_6183_n_pt_two           ; (not this slot's call) [9141]
            dec hl		; Hyp.cls 9142
            ld a, (hl)		; Hyp.cls 9143
            cp 3		; Hyp.cls 9144
            jp nz, asm_1_6183_n_pt_one           ; not answered yet [9145]
            ld (hl), 0              ; the box free again [9146]
            inc hl		; Hyp.cls 9147
            ld (hl), 0		; Hyp.cls 9148
            call asm_1_6183_n_pt_give            ; the answer to the slot, its length to Byte(12) [9149]
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9150
; 32: the server's next message
asm_1_6183_n_pt_recv:		; Hyp.cls 9152
            ld a, (asm_1_6183_n_pt_me)		; Hyp.cls 9153
            cp (hl)		; Hyp.cls 9154
            jp nz, asm_1_6183_n_pt_two		; Hyp.cls 9155
            ld de, 9		; Hyp.cls 9156
            add hl, de		; Hyp.cls 9157
            ld a, (hl)		; Hyp.cls 9158
            cp 1		; Hyp.cls 9159
            jp nz, asm_1_6183_n_pt_one           ; nothing in [9160]
            ld (hl), 2              ; received [9161]
            call asm_1_6183_n_pt_give		; Hyp.cls 9162
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9163
; 33: the server's reply
asm_1_6183_n_pt_reply:		; Hyp.cls 9165
            ld a, (asm_1_6183_n_pt_me)		; Hyp.cls 9166
            cp (hl)		; Hyp.cls 9167
            jp nz, asm_1_6183_n_pt_two		; Hyp.cls 9168
            ld de, 9		; Hyp.cls 9169
            add hl, de		; Hyp.cls 9170
            ld a, (hl)		; Hyp.cls 9171
            cp 2		; Hyp.cls 9172
            jp nz, asm_1_6183_n_pt_two           ; (nothing received to reply to) [9173]
            inc hl		; Hyp.cls 9174
            ld a, (hl)		; Hyp.cls 9175
            dec hl		; Hyp.cls 9176
            or a		; Hyp.cls 9177
            jr nz, asm_1_6183_n_pr_1		; Hyp.cls 9178
            ld (hl), a              ; its caller gone: dropped, the box free [9179]
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9180
asm_1_6183_n_pr_1:		; Hyp.cls 9181
            ld (hl), 3              ; answered [9182]
            inc hl		; Hyp.cls 9183
            inc hl		; Hyp.cls 9184
            ld a, (asm_1_6183_n_sv_blk + 12)		; Hyp.cls 9185
            ld (hl), a		; Hyp.cls 9186
            inc hl		; Hyp.cls 9187
            ex de, hl		; Hyp.cls 9188
            ld c, a		; Hyp.cls 9189
            ld b, 0		; Hyp.cls 9190
            ld a, b		; Hyp.cls 9191
            or c		; Hyp.cls 9192
            jp z, asm_1_6183_n_sv_ok		; Hyp.cls 9193
            ld hl, (asm_1_6183_n_sv_blk + 10)		; Hyp.cls 9194
            call asm_1_6183_n_sv_in		; Hyp.cls 9195
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9196
; 34: port Byte(1) (0-7) - its name to the request's Byte(2-9), its slot to Byte(10) (0: free);
; 255 no such port number (PROBE lists the services with it)
asm_1_6183_n_pt_list:		; Hyp.cls 9199
            ld a, (asm_1_6183_n_sv_blk + 1)		; Hyp.cls 9200
            cp asm_1_6183_n_PT_N		; Hyp.cls 9201
            jp nc, asm_1_6183_n_sv_err		; Hyp.cls 9202
            ld hl, asm_1_6183_n_pt_tab		; Hyp.cls 9203
            ld de, asm_1_6183_n_PT_SZ		; Hyp.cls 9204
            or a		; Hyp.cls 9205
            jr z, asm_1_6183_n_pl_2		; Hyp.cls 9206
            ld b, a		; Hyp.cls 9207
asm_1_6183_n_pl_1:		; Hyp.cls 9208
            add hl, de		; Hyp.cls 9209
            djnz asm_1_6183_n_pl_1		; Hyp.cls 9210
asm_1_6183_n_pl_2:		; Hyp.cls 9211
            ld a, (hl)              ; the slot (0 free) [9212]
            inc hl		; Hyp.cls 9213
            ld de, asm_1_6183_n_sv_rec		; Hyp.cls 9214
            ld bc, 8		; Hyp.cls 9215
            ldir		; Hyp.cls 9216
            ld (de), a		; Hyp.cls 9217
            ld hl, (var_hyp_svc_p)		; Hyp.cls 9218
            ld de, 2		; Hyp.cls 9219
            add hl, de		; Hyp.cls 9220
            ex de, hl		; Hyp.cls 9221
            ld hl, asm_1_6183_n_sv_rec		; Hyp.cls 9222
            ld bc, 9		; Hyp.cls 9223
            call asm_1_6183_n_sv_out		; Hyp.cls 9224
            jp asm_1_6183_n_sv_ok		; Hyp.cls 9225
; pt_give - the port's box (pt_rec) to the slot's Word(10); its length and the caller to the
; request's Byte(12), Byte(13)
asm_1_6183_n_pt_give:		; Hyp.cls 9228
            ld hl, (asm_1_6183_n_pt_rec)		; Hyp.cls 9229
            ld de, 10		; Hyp.cls 9230
            add hl, de		; Hyp.cls 9231
            ld a, (hl)		; Hyp.cls 9232
            ld (asm_1_6183_n_pt_tmp + 1), a      ; the caller [9233]
            inc hl		; Hyp.cls 9234
            ld a, (hl)		; Hyp.cls 9235
            ld (asm_1_6183_n_pt_tmp), a          ; the length [9236]
            inc hl		; Hyp.cls 9237
            ld c, a		; Hyp.cls 9238
            ld b, 0		; Hyp.cls 9239
            or a		; Hyp.cls 9240
            jr z, asm_1_6183_n_pg_0		; Hyp.cls 9241
            ld de, (asm_1_6183_n_sv_blk + 10)		; Hyp.cls 9242
            call asm_1_6183_n_sv_out		; Hyp.cls 9243
asm_1_6183_n_pg_0:		; Hyp.cls 9244
            ld hl, (var_hyp_svc_p)		; Hyp.cls 9245
            ld de, 12		; Hyp.cls 9246
            add hl, de		; Hyp.cls 9247
            ex de, hl		; Hyp.cls 9248
            ld hl, asm_1_6183_n_pt_tmp		; Hyp.cls 9249
            ld bc, 2		; Hyp.cls 9250
            jp asm_1_6183_n_sv_out		; Hyp.cls 9251
; pt_find - Z: HL = the port named sv_blk's Byte(2-9), else NZ; pt_fr: a free record (0 none)
asm_1_6183_n_pt_find:		; Hyp.cls 9253
            ld hl, 0		; Hyp.cls 9254
            ld (asm_1_6183_n_pt_fr), hl		; Hyp.cls 9255
            ld hl, asm_1_6183_n_pt_tab		; Hyp.cls 9256
            ld b, asm_1_6183_n_PT_N		; Hyp.cls 9257
asm_1_6183_n_pf_1:		; Hyp.cls 9258
            ld a, (hl)		; Hyp.cls 9259
            or a		; Hyp.cls 9260
            jr nz, asm_1_6183_n_pf_2		; Hyp.cls 9261
            ld a, (asm_1_6183_n_pt_fr + 1)		; Hyp.cls 9262
            or a		; Hyp.cls 9263
            jr nz, asm_1_6183_n_pf_n		; Hyp.cls 9264
            ld (asm_1_6183_n_pt_fr), hl		; Hyp.cls 9265
            jr asm_1_6183_n_pf_n		; Hyp.cls 9266
asm_1_6183_n_pf_2:		; Hyp.cls 9267
            push hl		; Hyp.cls 9268
            push bc		; Hyp.cls 9269
            inc hl		; Hyp.cls 9270
            ld de, asm_1_6183_n_sv_blk + 2		; Hyp.cls 9271
            ld b, 8		; Hyp.cls 9272
asm_1_6183_n_pf_3:		; Hyp.cls 9273
            ld a, (de)		; Hyp.cls 9274
            cp (hl)		; Hyp.cls 9275
            jr nz, asm_1_6183_n_pf_4		; Hyp.cls 9276
            inc hl		; Hyp.cls 9277
            inc de		; Hyp.cls 9278
            djnz asm_1_6183_n_pf_3		; Hyp.cls 9279
asm_1_6183_n_pf_4:		; Hyp.cls 9280
            pop bc		; Hyp.cls 9281
            pop hl		; Hyp.cls 9282
            ret z		; Hyp.cls 9283
asm_1_6183_n_pf_n:		; Hyp.cls 9284
            ld de, asm_1_6183_n_PT_SZ		; Hyp.cls 9285
            add hl, de		; Hyp.cls 9286
            djnz asm_1_6183_n_pf_1		; Hyp.cls 9287
            or 1		; Hyp.cls 9288
            ret		; Hyp.cls 9289
; pt_free - slot C's ports closed; its calls forgotten (a message not received yet, an answer not
; taken: the box free; one being worked on: its reply dropped). Keeps C
asm_1_6183_n_pt_free:		; Hyp.cls 9292
            ld hl, asm_1_6183_n_pt_tab		; Hyp.cls 9293
            ld b, asm_1_6183_n_PT_N		; Hyp.cls 9294
asm_1_6183_n_pt_fr1:		; Hyp.cls 9295
            ld a, (hl)		; Hyp.cls 9296
            cp c		; Hyp.cls 9297
            jr nz, asm_1_6183_n_pt_fr2		; Hyp.cls 9298
            ld (hl), 0		; Hyp.cls 9299
asm_1_6183_n_pt_fr2:		; Hyp.cls 9300
            push hl		; Hyp.cls 9301
            ld de, 10		; Hyp.cls 9302
            add hl, de		; Hyp.cls 9303
            ld a, (hl)		; Hyp.cls 9304
            cp c		; Hyp.cls 9305
            jr nz, asm_1_6183_n_pt_fr4		; Hyp.cls 9306
            ld (hl), 0              ; no caller [9307]
            dec hl		; Hyp.cls 9308
            ld a, (hl)		; Hyp.cls 9309
            cp 2		; Hyp.cls 9310
            jr z, asm_1_6183_n_pt_fr4            ; (being worked on: its reply dropped then) [9311]
            ld (hl), 0		; Hyp.cls 9312
asm_1_6183_n_pt_fr4:		; Hyp.cls 9313
            pop hl		; Hyp.cls 9314
            ld de, asm_1_6183_n_PT_SZ		; Hyp.cls 9315
            add hl, de		; Hyp.cls 9316
            djnz asm_1_6183_n_pt_fr1		; Hyp.cls 9317
            ret		; Hyp.cls 9318
asm_1_6183_n_pt_op:      db 0		; Hyp.cls 9319
asm_1_6183_n_pt_has:     db 0		; Hyp.cls 9320
asm_1_6183_n_pt_me:      db 0		; Hyp.cls 9321
asm_1_6183_n_pt_rec:     dw 0		; Hyp.cls 9322
asm_1_6183_n_pt_fr:      dw 0		; Hyp.cls 9323
asm_1_6183_n_pt_tmp:     dw 0		; Hyp.cls 9324
asm_1_6183_n_nt_rom:     db 255		; Hyp.cls 9325
asm_1_6183_n_nt_old:     dw 0		; Hyp.cls 9326
asm_1_6183_n_nt_rsp:     dw 0		; Hyp.cls 9327
asm_1_6183_n_nt_skt:     dw 0		; Hyp.cls 9328
asm_1_6183_n_nt_own:     ds asm_1_6183_n_NT_N		; Hyp.cls 9329
asm_1_6183_n_sv_sp:      dw 0		; Hyp.cls 9330
asm_1_6183_n_sv_n:       dw 0		; Hyp.cls 9331
asm_1_6183_n_sv_c:       dw 0		; Hyp.cls 9332
asm_1_6183_n_sv_sk:      db 0		; Hyp.cls 9333
asm_1_6183_n_sv_ss:      dw 0		; Hyp.cls 9334
asm_1_6183_n_sv_sa:      dw 0		; Hyp.cls 9335
asm_1_6183_n_sv_dk:      db 0		; Hyp.cls 9336
asm_1_6183_n_sv_ds:      dw 0		; Hyp.cls 9337
asm_1_6183_n_sv_da:      dw 0		; Hyp.cls 9338
asm_1_6183_n_sv_stop:    db 0		; Hyp.cls 9339
asm_1_6183_n_sv_tj:      db 0		; Hyp.cls 9340
asm_1_6183_n_sv_tn:      db 0		; Hyp.cls 9341
asm_1_6183_n_sv_tsg:     dw 0		; Hyp.cls 9342
asm_1_6183_n_sv_blk:     ds 16		; Hyp.cls 9343
asm_1_6183_n_sv_tmp:     ds 16		; Hyp.cls 9344
asm_1_6183_n_sv_rec:     ds 128		; Hyp.cls 9345
asm_1_6183_n_sv_cl:      ds asm_1_6183_n_CL_N * 10            ; the claims (16-19; table 4) [9346]
asm_1_6183_n_nt_pk:      ds 256                  ; a packet to the M4 (21-27) [9347]
asm_1_6183_n_pt_tab:     ds asm_1_6183_n_PT_N * asm_1_6183_n_PT_SZ         ; the ports (28-33) [9348]
asm_1_6183_n_sv_end:		; Hyp.cls 9349
            ASSERT asm_1_6183_n_sv_end <= #8000, "the service page's code"		; Hyp.cls 9350
			ENDM
ntc_oom = 0		; 1 = out of memory (the fill reached the top range): said once
; ============================================================
; NTC program - generated by NTC BASIC (VB style BASIC to NTC)
; platform: zxn (ZX Spectrum Next - direct hardware (native)), starts in normal mode
; ============================================================

			DEVICE ZXSPECTRUMNEXT		; for SAVENEX at the end
			MMU 0 5, 16			; #0000-#BFFF: pages 16-21 (banks 8, 9, 10)
			org #0040

NTC_TERM	equ 0		; Option Terminal: 0 none, 1 VT52, 2 ANSI (CP/M)
NTC_STRMAX	equ 72		; the longest string (library buffers, temps)
NTC_MEMBANKS	equ 64		; Option Memory: the most 64K banks the Memory class looks for
NTC_ROMENABLE	equ 0		; Option RomEnable (cpcfw, cpcmin): the start code starts the ROMs
NTC_ROMLIB	equ 0		; 1 = the library is the keyword ROM (Library: ROM; ntcRomAsm builds it)
NTC_WINHOLE	equ 1		; 1 = the program is built round an Option Reserve range over the window #4000-#7FFF
NTC_WINPAGED	equ 0		; 1 = page 0 code may sit under the window (Option Memory Paged, not Reserved): the Memory class never hands out page 1 (main RAM's own #4000-#7FFF) when the code reaches past #4000
NTC_BUFSIZE	equ 128		; the library's buffer (ntc_buf: FileSystem, Memory.Copy): Option Buffer
NTC_ISLN	equ 1		; interrupt classes (Option Class Interrupt): the slots ntc_isl has (8 bytes each)
NTC_INTS	equ 1		; 0 = the platform never lets interrupts in (;@ints 0: ntc_xn's safe point has no ei)
NTC_PLATRSV	equ 1		; 1 = the platform's fixed areas (;@reserved) are Reserved in the memory map: the build goes round them (the old top-of-RAM asserts are off)
NTC_ZXIRQ	equ 1		; 1 = the interrupt handler (ntc_irq) is in the program: Frame catches up its lost ticks
; the ZX Spectrum Next: NTC_ZXN defined (a DEFINE - sjasmplus's IFDEF tests those, not labels)
			DEFINE NTC_ZXN
ZXN_FIRSTBANK	equ 26		; first free 16K bank (page 52), above the program/screen/low banks and Option NexData's blocks
ZXN_MAXBANK	equ 86		; scan range: banks 26-111 (a 2MB Next has 112 16K banks, pages 0-223; the MMU has no page past 223 - a higher page number is not RAM)
; the interrupt handler passes 1 in C at a frame's interrupt (ntc_isl_tick: not the CPC's vertical sync)
			DEFINE NTC_ISLC
NTC_CPMGFX	equ 0		; 1 = CP/M: Graphics draws on an Amstrad CPC's screen (2.2: #C000, Plus: block 1 from common memory)

ntc_start:
			jr ntc_start2		; #0040 (2 bytes): over the glue
ntc_bk_sp:		dw 0			; #0042: this bank's SP while another runs
ntc_bk_out:
			db #08			; #0044: ex af, af - stash A + FLAGS (carry = far-call / interrupt) to the alternate set, before the port flip clobbers A
			ld bc, #243B		; PIVOT via the MMU ports (no Z80N opcode): select MMU slot 0 (#50)
			ld a, #50
			out (c), a
			inc b			; #253B
			ld a, 16		; the hypervisor's slot-0 page; slot 0 flips HERE - next byte is the receiver
			out (c), a
ntc_bk_recv:			; now running in the hypervisor's slot 0 (A + FLAGS already in the alternate set)
			ld (ntc_bk_svd), de	; DE / HL message to slot-0 scratch (slot 0 stays the hypervisor here)
			ld (ntc_bk_svh), hl
			ld hl, ntc_bk_hpg	; the hypervisor's resting pages, slots 1-7
			ld bc, #243B		; NextReg select port (#253B = value)
			ld d, #51		; slot register 1
ntc_bk_rc1:
			ld a, d
			out (c), a		; select the slot register
			inc b			; #253B
			ld a, (hl)
			out (c), a		; = its resting page
			dec b			; #243B
			inc hl
			inc d
			ld a, d
			cp #58			; slots #51..#57 (1..7) done? (clobbers flags - carry safe in AF\')
			jr nz, ntc_bk_rc1
			ld de, (ntc_bk_svd)
			ld hl, (ntc_bk_svh)
			db #08			; ex af, af - A + FLAGS back (IX untouched throughout = also preserved)
ntc_bk_land:
			ld sp, (ntc_bk_sp)	; the hypervisor's own SP
			ret				; to where it handed over (Run's rn_back), A/DE/IX + carry intact
			ASSERT ntc_bk_out == #0044, "the bank switch must be at #0044"
ntc_bk_svd:		dw 0		; DE / HL message held across the slot 1-7 remap
ntc_bk_svh:		dw 0
ntc_bk_hpg:		db 17, 18, 19, 20, 21, 10, 11	; hypervisor resting pages, slots 1-7 (boot MMU map)
ntc_start2:
ntc_bk_cold:
			di
			ld sp, #C000		; the platform's own real stack
			ld (ntc_csp), sp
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

			IF ($ < 32768) && (ntc_rg1_e - ntc_rg1 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg1_e - ntc_rg1 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg1:
; ============================================================
; Main Thread
; ============================================================

main_thread:
			dw kw_scrinit		; mode 1, ROMs off, clear screen
			dw kw_bssinit, ntc_bss, ntc_bss_size		; the arrays: do they fit, clear them

			; Main.bas 78: Mode 2
			dw kw_model, 2

			; Main.bas 79: #asm
			dw asm_0_79_n

			; Main.bas 114: Hyp.Vdu 0                         ' the firmware's text off (TXT VDU DISABLE): AMSDOS says "NAME.CYB not
			dw p_hyp_vdu_c, lit_0

			; Main.bas 116: Poke &HBE78, &HFF                 ' AMSDOS's disc error messages off: with AMSDOS in (UniDOS's DFA:/DFB:)
			dw kw_ltolptr8, 255, -16776

			; Main.bas 119: k = Memory.Banks()
			dw fn_memory_banks, var_k

			; Main.bas 121: If k < 4 Then Hyp.Vdu 1 : Print "CyborgOS needs 320K" : End
			dw kw_scpltvl, var_k, 4
			dw kw_goto_iffalse_n, if1_1
			dw p_hyp_vdu_c, lit_1
			dw kw_printzoscii
			dw glyph_43, glyph_79, glyph_62, glyph_6F, glyph_72, glyph_67, glyph_4F, glyph_53
			dw glyph_20, glyph_6E, glyph_65, glyph_65, glyph_64, glyph_73, glyph_20, glyph_33
			dw glyph_32, glyph_30, glyph_4B, 1, 0		; "CyborgOS needs 320K\n"
			dw kw_printnl0
			dw kw_printzoscii
			dw glyph_50, glyph_72, glyph_65, glyph_73, glyph_73, glyph_20, glyph_61, glyph_20
			dw glyph_6B, glyph_65, glyph_79, 0		; "Press a key"
			dw kw_waitkey
			dw kw_stop
if1_1:

			; Main.bas 125: ns = k \ 2                                      ' half the banks are slots (the first bank never:
			dw kw_divvl, var_k, 2, var_ns

			; Main.bas 126: If ns > MAXS Then ns = MAXS                     ' its pages are the hypervisor's)
			dw kw_scpgtvl, var_ns, 20
			dw kw_goto_iffalse_n, if2_1
			dw kw_ltov, 20, var_ns
if2_1:

			; Main.bas 127: Hot.Slots ns                                    ' (more than 10: Control + a number twice is 11-20)
			dw p_hot_slots_c, var_ns

			; Main.bas 131: i = Memory.AllocPage(Memory.TypeUser)           ' (page 1)
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 132: hp = Memory.AllocPage(Memory.TypeUser)          ' bank 1's page 0 (C4): the disc buffers ...
			dw fn_memory_allocpage, lit_85, var_hp

			; Main.bas 133: Memory.SelectPage hp
			dw fn_memory_selectpage, var_hp, var_memory_selectpage_selectpage

			; Main.bas 134: Hyp.UsePage                                     ' (its RAM setting, for Hyp.FileCall)
			dw fn_hyp_usepage

			; Main.bas 135: Hyp.FontInit                                    ' (the font into it, at #5000)
			dw fn_hyp_fontinit

			; Main.bas 136: i = Memory.AllocPage(Memory.TypeUser)           ' bank 1's page 1 (C5): the services (Hyp.Svc: BDOS
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 137: Memory.SelectPage i                             ' 131 ops 10-15), out of main RAM
			dw fn_memory_selectpage, var_i, var_memory_selectpage_selectpage

			; Main.bas 138: Hyp.UseSvc
			dw fn_hyp_usesvc

			; Main.bas 139: Hyp.SvcVars VarPtr(st), VarPtr(sg), VarPtr(ns), VarPtr(front), VarPtr(dp)
			dw p_hyp_svcvars_c, vp_arr_st, vp_arr_sg, vp_var_ns, vp_var_front, vp_var_dp

			; Main.bas 140: bz = Hyp.FileCall(99, 0, 0, 0, 0, 0, VarPtr(rb)) ' (the bank image and FileCall's page code into it,
			dw p_hyp_filecall_c, lit_99, lit_0, lit_0, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_bz

			; Main.bas 143: i = Hyp.Svc(0, 0, 0, VarPtr(rb))                ' (the services' code into the service page: #6000 on)
			dw p_hyp_svc_c, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_i

			; Main.bas 144: For i = 0 To ns                                 ' the kernel's bank (0), then the slots'
			dw kw_ztov, var_i
			dw kw_vtov, var_ns, for3_l
			dw kw_forupv_n, var_i, for3_l, for3_e
for3_t:

			; Main.bas 145: bk(i) = Memory.AllocBank()
			dw fn_memory_allocbank, var_memory_allocbank_allocbank
			dw kw_aset, arr_bk, var_i, var_memory_allocbank_allocbank

			; Main.bas 146: Memory.SelectPage Memory.BankPage(bk(i), 0)
			dw kw_aget, arr_bk, var_i, tmp0
			dw p_memory_bankpage_c, tmp0, lit_0
			dw kw_vtov, var_memory_bankpage_bankpage, tmp0
			dw fn_memory_selectpage, tmp0, var_memory_selectpage_selectpage

			; Main.bas 147: sg(i) = Hyp.Setting()
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_aset, arr_sg, var_i, var_hyp_setting_setting

			; Main.bas 148: wp(i) = (sg(i) And &HFFF8) Or 7                ' its page 3 (#C000-#FFFF: OBUF, the console) in the window
			dw kw_aget, arr_sg, var_i, tmp1
			dw kw_andvl, tmp1, -8, tmp1
			dw kw_orvl, tmp1, 7, tmp1
			dw kw_aset, arr_wp, var_i, tmp1

			; Main.bas 149: For k = 0 To 3
			dw kw_ztov, var_k
for4_t:

			; Main.bas 150: bpg(i * 4 + k) = Memory.BankPage(bk(i), k)
			dw kw_4x, var_i, tmp0
			dw kw_add, tmp0, var_k, tmp0
			dw kw_aget, arr_bk, var_i, tmp1
			dw p_memory_bankpage_c, tmp1, var_k
			dw kw_aset, arr_bpg, tmp0, var_memory_bankpage_bankpage

			; Main.bas 151: Next
			dw kw_next1l_n, var_k, 3, for4_t
for4_e:

			; Main.bas 158: Next
			dw kw_next1v_n, var_i, for3_l, for3_t
for3_e:

			; Main.bas 159: kwp = wp(0)
			dw kw_vtov, arr_wp, var_kwp

			; Main.bas 162: a = ""
			dw kw_strcpy, var_a, str0

			; Main.bas 163: If Peek(&HBE80) = 67 And Peek(&HBE81) = 89 And Peek(&HBE82) = 66 And Peek(&HBE83) = 32 Then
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
			dw kw_goto_ifzero_n, tmp0, if5_1

			; Main.bas 164: i = &HBE84
			dw kw_ltov, -16764, var_i

			; Main.bas 165: Do While Peek(i) <> 0 And i < &HBEC0
do6_t:
			dw kw_vptrtov8, var_i, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_i, -16704
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do6_e

			; Main.bas 166: a = a + Chr$(Peek(i))
			dw kw_vptrtov8, var_i, tmp1
			dw kw_strchr, stmp1, tmp1
			dw kw_strcat, var_a, stmp1

			; Main.bas 167: i = i + 1
			dw kw_inc, var_i

			; Main.bas 168: Loop
			dw do6_t_go
do6_e:

			; Main.bas 169: a = UCase$(a)
			dw kw_strucase, var_a, var_a

			; Main.bas 170: End If
if5_1:

			; Main.bas 171: i = InStr(a, " KEYREP ")
			dw kw_strinstr, lit_1, var_a, str1, var_i

			; Main.bas 172: If i > 0 Then
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if7_1

			; Main.bas 173: k = Val(Mid$(a, i + 8))
			dw kw_addl, var_i, 8, tmp1
			dw kw_strmid, stmp0, var_a, tmp1, lit_255
			dw kw_strval, stmp0, var_k

			; Main.bas 174: If k > 1 Then Hyp.KeyRep k : Hot.Speed k             ' (the double tap's time too: real time, not ticks)
			dw kw_scpgtvl, var_k, 1
			dw kw_goto_iffalse_n, if8_1
			dw p_hyp_keyrep_c, var_k
			dw p_hot_speed_c, var_k
if8_1:

			; Main.bas 175: End If
if7_1:

			; Main.bas 176: bd = 65                                         ' the boot drive: "CYB d" (A without it)
			dw kw_ltov, 65, var_bd

			; Main.bas 177: If a <> "" Then bd = Asc(a)
			dw kw_strcmpne, var_a, str0
			dw kw_goto_iffalse_n, if9_1
			dw kw_strasc, var_a, var_bd
if9_1:

			; Main.bas 178: mz = 0 : nz = 0
			dw kw_ztov, var_mz
			dw kw_ztov, var_nz

			; Main.bas 185: If ProbeDiscs() = 0 And Memory.Banks() >= 4 Then mz = -1   ' zxn: no RAM discs survived a reset: Z from the
			dw p_probediscs_c
			dw kw_vtov, var_probediscs_probediscs, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_ftov, tmp0
			dw fn_memory_banks, var_memory_banks_banks
			dw kw_vtov, var_memory_banks_banks, tmp1
			dw kw_scpgevl, tmp1, 4
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if10_1
			dw kw_ltov, -1, var_mz
if10_1:

			; Main.bas 205: i = Hyp.Drive(65)
			dw p_hyp_drive_c, lit_65
			dw kw_vtov, var_hyp_drive_drive, var_i

			; Main.bas 209: dn = "KERNEL.CYB"
			dw kw_strcpy, var_dn, str2

			; Main.bas 210: If Hyp.FileCall(100, VarPtr(dn), 0, 0, Len(dn), 0, 0) <> 0 Then
			dw kw_strlen, var_dn, tmp4
			dw p_hyp_filecall_c, lit_100, vp_var_dn, lit_0, lit_0, tmp4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if11_1

			; Main.bas 211: Hyp.Vdu 1 : Mode 1
			dw p_hyp_vdu_c, lit_1
			dw kw_model, 1

			; Main.bas 212: Print "CyborgOS: no KERNEL.CYB"
			dw kw_printzoscii
			dw glyph_43, glyph_79, glyph_62, glyph_6F, glyph_72, glyph_67, glyph_4F, glyph_53
			dw glyph_3A, glyph_20, glyph_6E, glyph_6F, glyph_20, glyph_4B, glyph_45, glyph_52
			dw glyph_4E, glyph_45, glyph_4C, glyph_2E, glyph_43, glyph_59, glyph_42, 1
			dw 0		; "CyborgOS: no KERNEL.CYB\n"

			; Main.bas 213: End
			dw kw_printnl0
			dw kw_printzoscii
			dw glyph_50, glyph_72, glyph_65, glyph_73, glyph_73, glyph_20, glyph_61, glyph_20
			dw glyph_6B, glyph_65, glyph_79, 0		; "Press a key"
			dw kw_waitkey
			dw kw_stop

			; Main.bas 214: End If
if11_1:

			; Main.bas 215: stamp = BankStamp()                               ' (the bank image's: REVIVE takes a bank DUMP wrote only from this build)
			dw p_bankstamp_c
			dw kw_vtov, var_bankstamp_bankstamp, var_stamp

			; Main.bas 216: Install 0
			dw p_install_c, lit_0

			; Main.bas 217: i = Hyp.FileCall(103, KB - &H100, 0, sg(0), &H100, 0, VarPtr(rb))   ' (#0100 to its block)
			dw p_hyp_filecall_c, lit_103, lit_m4864, lit_0, arr_sg, lit_256, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 218: i = Hyp.FileCall(102, 0, 0, 0, 0, 0, 0)
			dw p_hyp_filecall_c, lit_102, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 219: Launch 0
			dw p_launch_c, lit_0

			; Main.bas 220: Memory.WriteByte Far(0, &H80), 0                ' (no command tail)
			dw p_far_c, lit_0, lit_128
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 221: kra = 0
			dw kw_ztov, var_kra

			; Main.bas 222: Do
do12_t:

			; Main.bas 223: Hyp.Reply kra, kra
			dw p_hyp_reply_c, var_kra, var_kra

			; Main.bas 224: k = Hyp.Run(sg(0))
			dw p_hyp_run_c, arr_sg
			dw kw_vtov, var_hyp_run_run, var_k

			; Main.bas 225: kra = 0
			dw kw_ztov, var_kra

			; Main.bas 226: i = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, var_i

			; Main.bas 227: If i > 0 Then KShow i
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if13_1
			dw p_kshow_c, var_i
if13_1:

			; Main.bas 228: If k = 1 Then
			dw kw_cpeqvl, var_k, 1
			dw kw_goto_iffalse_n, do12_t

			; Main.bas 229: i = Hyp.Fn()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_i

			; Main.bas 230: If i = 132 Then
			dw kw_cpeqvl, var_i, 132
			dw kw_goto_iffalse_n, if15_1

			; Main.bas 231: Serve
			dw p_serve_c

			; Main.bas 232: ElseIf i = 0 Then
			dw do12_t_go
if15_1:
			dw kw_cpeqvl, var_i, 0
			dw kw_goto_iffalse_n, if15_2

			; Main.bas 233: Quit -1                     ' (the kernel ended: a fault in it)
			dw p_quit_c, lit_m1

			; Main.bas 234: ElseIf i <> 128 And i <> 129 Then
			dw do12_t_go
if15_2:
			dw kw_cpnevl, var_i, 128
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_i, 129
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do12_t

			; Main.bas 235: kra = 255
			dw kw_ltov, 255, var_kra

			; Main.bas 236: End If
if15_3:
if15_e:

			; Main.bas 237: End If
if14_1:

			; Main.bas 238: Loop
			dw do12_t_go
do12_e:
			dw kw_printnl0
			dw kw_printzoscii
			dw glyph_50, glyph_72, glyph_65, glyph_73, glyph_73, glyph_20, glyph_61, glyph_20
			dw glyph_6B, glyph_65, glyph_79, 0		; "Press a key"
			dw kw_waitkey
			dw kw_stop

ntc_rg1_e:
			IF ($ < 32768) && (ntc_rg2_e - ntc_rg2 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg2_e - ntc_rg2 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg2:
; ============================================================
; sub serve (normal mode)
; ============================================================

p_serve:

			; Main.bas 253: Dim t As Integer, c As Integer

			; Main.bas 254: KIn
			dw fn_kin

			; Main.bas 255: t = kw(1)
			dw kw_vtov, arr_kw+2, var_serve_t

			; Main.bas 256: Select Case kw(0)                               ' (the op: the kernel's word, high byte 0)
			dw kw_vtov, arr_kw, var_serve___sel18

			; Main.bas 257: Case 12                                       ' RUN t a k n: up to n And 255 slices, n \ 256 calls here
			dw kw_cpeqvl, var_serve___sel18, 12
			dw kw_goto_iffalse_n, sel18_1
sel18_b1:

			; Main.bas 258: Hyp.Reply kw(2), kw(2)
			dw p_hyp_reply_c, arr_kw+4, arr_kw+4

			; Main.bas 259: kw(11) = 0 : kw(13) = 0 : kw(14) = 0
			dw kw_ztov, arr_kw+22
			dw kw_ztov, arr_kw+26
			dw kw_ztov, arr_kw+28

			; Main.bas 260: c = kw(4) \ 256
			dw kw_divvl, arr_kw+8, 256, var_serve_c

			; Main.bas 261: Do
do19_t:

			; Main.bas 262: kw(8) = Hyp.Run(sg(t))
			dw kw_aget, arr_sg, var_serve_t, tmp0
			dw p_hyp_run_c, tmp0
			dw kw_vtov, var_hyp_run_run, arr_kw+16

			; Main.bas 263: kw(13) = kw(13) + 1
			dw kw_inc, arr_kw+26

			; Main.bas 265: TickPoll                                  ' the clock after every turn a slot takes, not once a
			dw fn_tickpoll

			; Main.bas 270: kw(9) = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, arr_kw+18

			; Main.bas 271: If kw(9) > 0 Then Hyp.Con wp(t), 0, kw(9), IIf(t = front, 1, 0) : kw(11) = kw(11) + kw(9)   ' straight from the bank
			dw kw_scpgtvl, arr_kw+18, 0
			dw kw_goto_iffalse_n, if20_1
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw kw_cpeqvv, var_serve_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch21_0
			dw kw_ltov, 1, tmp3
			dw ch21_e_go
ch21_0:
			dw kw_ztov, tmp3
			dw ch21_e_go
ch21_1:
			dw kw_ztov, tmp3
ch21_e:
			dw p_hyp_con_c, tmp0, lit_0, arr_kw+18, tmp3
			dw kw_add, arr_kw+22, arr_kw+18, arr_kw+22
if20_1:

			; Main.bas 272: If kw(8) = 0 Then
			dw kw_cpeqvl, arr_kw+16, 0
			dw kw_goto_iffalse_n, if22_1

			; Main.bas 273: kw(14) = kw(14) + 1                     ' a slice used
			dw kw_inc, arr_kw+28

			; Main.bas 274: If kw(14) >= (kw(4) And 255) Then Exit Do
			dw kw_andvl, arr_kw+8, 255, tmp1
			dw kw_scpgevv, arr_kw+28, tmp1
			dw kw_goto_iffalse_n, do19_t
			dw do19_e_go
if23_1:

			; Main.bas 275: Else
			dw do19_t_go
if22_1:

			; Main.bas 276: OwnCall t                               ' a BDOS call: answered here if it is C0's (cw 0 on,
			dw p_owncall_c, var_serve_t

			; Main.bas 277: If cw = 1 Then                          ' 2 the turn over, 3 a port's wait), else the kernel's
			dw kw_cpeqvl, var_cw, 1
			dw kw_goto_iffalse_n, if24_1

			; Main.bas 278: kw(9) = Hyp.Fn() : kw(10) = Hyp.Arg()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, arr_kw+18
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, arr_kw+20

			; Main.bas 279: Exit Do
			dw do19_e_go

			; Main.bas 280: End If
if24_1:

			; Main.bas 281: Hyp.Reply ca, ca
			dw p_hyp_reply_c, var_ca, var_ca

			; Main.bas 282: c = c - 1
			dw kw_dec, var_serve_c

			; Main.bas 283: If cw <> 0 Or c <= 0 Then
			dw kw_cpnevl, var_cw, 0
			dw kw_ftov, tmp0
			dw kw_scplevl, var_serve_c, 0
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do19_t

			; Main.bas 284: kw(8) = cw : kw(9) = ca
			dw kw_vtov, var_cw, arr_kw+16
			dw kw_vtov, var_ca, arr_kw+18

			; Main.bas 285: If cw = 0 Then kw(8) = 2
			dw kw_cpeqvl, var_cw, 0
			dw kw_goto_iffalse_n, do19_e
			dw kw_ltov, 2, arr_kw+16
if26_1:

			; Main.bas 286: Exit Do
			dw do19_e_go

			; Main.bas 287: End If
if25_1:

			; Main.bas 288: End If
if22_e:

			; Main.bas 289: Loop
			dw do19_t_go
do19_e:

			; Main.bas 290: If kw(3) <> 0 Then kw(12) = Memory.ReadByte(Far(t, Hyp.KEY))
			dw kw_cpnevl, arr_kw+6, 0
			dw kw_goto_iffalse_n, sel18_e
			dw p_far_c, var_serve_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, arr_kw+24
if27_1:

			; Main.bas 291: Case 22                                       ' HOT w (once a pass of the kernel's loop)
			dw sel18_e_go
sel18_1:
			dw kw_cpeqvl, var_serve___sel18, 22
			dw kw_goto_iffalse_n, sel18_2
sel18_b2:

			; Main.bas 293: TickPoll                                    ' a tick whose pulse was lost (JNEXT: none taken while
			dw fn_tickpoll

			; Main.bas 294: Hot.Poll                                    ' slots run) made up; the system keys once a frame from
			dw p_hot_poll_c

			; Main.bas 299: kw(8) = Hot.Take()
			dw p_hot_take_c
			dw kw_vtov, var_hot_take_take, arr_kw+16

			; Main.bas 300: If kw(8) = 0 And t <> 0 Then kw(9) = Inkey : kw(10) = Hot.Control() : kw(11) = Hot.Held()
			dw kw_cpeqvl, arr_kw+16, 0
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_serve_t, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, sel18_e
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, arr_kw+18
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, arr_kw+20
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, arr_kw+22
if28_1:

			; Main.bas 301: Case 1
			dw sel18_e_go
sel18_2:
			dw kw_cpeqvl, var_serve___sel18, 1
			dw kw_goto_iffalse_n, sel18_3
sel18_b3:

			; Main.bas 302: kw(8) = Memory.ReadByte(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, arr_kw+16

			; Main.bas 303: Case 2
			dw sel18_e_go
sel18_3:
			dw kw_cpeqvl, var_serve___sel18, 2
			dw kw_goto_iffalse_n, sel18_4
sel18_b4:

			; Main.bas 304: Memory.WriteByte Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, arr_kw+6

			; Main.bas 305: Case 7                                        ' CON t n f
			dw sel18_e_go
sel18_4:
			dw kw_cpeqvl, var_serve___sel18, 7
			dw kw_goto_iffalse_n, sel18_5
sel18_b5:

			; Main.bas 306: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 307: Hyp.Con wp(t), VarPtr(kd), kw(2), kw(3)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, vp_arr_kd, arr_kw+4, arr_kw+6

			; Main.bas 308: Case 32
			dw sel18_e_go
sel18_5:
			dw kw_cpeqvl, var_serve___sel18, 32
			dw kw_goto_iffalse_n, sel18_6
sel18_b6:

			; Main.bas 309: kw(8) = Inkey : kw(9) = Hot.Control() : kw(10) = Hot.Held()
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, arr_kw+16
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, arr_kw+18
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, arr_kw+20

			; Main.bas 310: Case 3
			dw sel18_e_go
sel18_6:
			dw kw_cpeqvl, var_serve___sel18, 3
			dw kw_goto_iffalse_n, sel18_7
sel18_b7:

			; Main.bas 311: kw(8) = Memory.ReadWord(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readword, ltmp0, arr_kw+16

			; Main.bas 312: Case 4
			dw sel18_e_go
sel18_7:
			dw kw_cpeqvl, var_serve___sel18, 4
			dw kw_goto_iffalse_n, sel18_8
sel18_b8:

			; Main.bas 313: Memory.WriteWord Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, arr_kw+6

			; Main.bas 314: Case 5                                        ' TOSLOT t a n
			dw sel18_e_go
sel18_8:
			dw kw_cpeqvl, var_serve___sel18, 5
			dw kw_goto_iffalse_n, sel18_9
sel18_b9:

			; Main.bas 315: KDIn VarPtr(kd), kw(3)
			dw p_kdin_c, vp_arr_kd, arr_kw+6

			; Main.bas 316: Memory.Copy NearP(VarPtr(kd)), Far(t, kw(2)), kw(3)
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 317: Case 6                                        ' FROMSLOT t a n
			dw sel18_e_go
sel18_9:
			dw kw_cpeqvl, var_serve___sel18, 6
			dw kw_goto_iffalse_n, sel18_10
sel18_b10:

			; Main.bas 318: Memory.Copy Far(t, kw(2)), NearP(VarPtr(kd)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 319: KDOut VarPtr(kd), kw(3)
			dw p_kdout_c, vp_arr_kd, arr_kw+6

			; Main.bas 320: Case 8
			dw sel18_e_go
sel18_10:
			dw kw_cpeqvl, var_serve___sel18, 8
			dw kw_goto_iffalse_n, sel18_11
sel18_b11:

			; Main.bas 321: Hyp.Con wp(t), kw(2), kw(3), kw(4)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, arr_kw+4, arr_kw+6, arr_kw+8

			; Main.bas 322: Case 9
			dw sel18_e_go
sel18_11:
			dw kw_cpeqvl, var_serve___sel18, 9
			dw kw_goto_iffalse_n, sel18_12
sel18_b12:

			; Main.bas 323: kw(8) = Hyp.Scr(t, kw(2))
			dw p_hyp_scr_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_hyp_scr_scr, arr_kw+16

			; Main.bas 324: Case 13                                       ' FILE f x t d
			dw sel18_e_go
sel18_12:
			dw kw_cpeqvl, var_serve___sel18, 13
			dw kw_goto_iffalse_n, sel18_13
sel18_b13:

			; Main.bas 325: If t = 100 Then
			dw kw_cpeqvl, var_serve_t, 100
			dw kw_goto_iffalse_n, if29_1

			; Main.bas 326: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 327: kw(8) = Hyp.FileCall(100, VarPtr(kd), 0, 0, kw(2), 0, 0)
			dw p_hyp_filecall_c, lit_100, vp_arr_kd, lit_0, lit_0, arr_kw+4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 328: KDOut VarPtr(kd), kw(2)                  ' (NAME.CYB not there, NAME.COM: the name back)
			dw p_kdout_c, vp_arr_kd, arr_kw+4

			; Main.bas 329: ElseIf t >= 100 Then
			dw sel18_e_go
if29_1:
			dw kw_scpgevl, var_serve_t, 100
			dw kw_goto_iffalse_n, if29_2

			; Main.bas 330: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), kw(4), 0, VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, arr_kw+8, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 331: Else
			dw sel18_e_go
if29_2:

			; Main.bas 332: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), dm(kw(3)), dv(kw(3)), VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw kw_aget, arr_dm, arr_kw+6, tmp4
			dw kw_aget, arr_dv, arr_kw+6, tmp5
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 333: End If
if29_e:

			; Main.bas 334: Case 14
			dw sel18_e_go
sel18_13:
			dw kw_cpeqvl, var_serve___sel18, 14
			dw kw_goto_iffalse_n, sel18_14
sel18_b14:

			; Main.bas 335: kw(8) = Hyp.Drive(t)
			dw p_hyp_drive_c, var_serve_t
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 336: Case 28
			dw sel18_e_go
sel18_14:
			dw kw_cpeqvl, var_serve___sel18, 28
			dw kw_goto_iffalse_n, sel18_15
sel18_b15:

			; Main.bas 337: kw(8) = dv(t)
			dw kw_aget, arr_dv, var_serve_t, arr_kw+16

			; Main.bas 338: Case 29
			dw sel18_e_go
sel18_15:
			dw kw_cpeqvl, var_serve___sel18, 29
			dw kw_goto_iffalse_n, sel18_16
sel18_b16:

			; Main.bas 339: dv(t) = kw(2)
			dw kw_aset, arr_dv, var_serve_t, arr_kw+4

			; Main.bas 340: Case 31                                       ' OWNDRIVE t
			dw sel18_e_go
sel18_16:
			dw kw_cpeqvl, var_serve___sel18, 31
			dw kw_goto_iffalse_n, sel18_17
sel18_b17:

			; Main.bas 341: If dv(t) = 0 Then dv(t) = bd
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if30_1
			dw kw_aset, arr_dv, var_serve_t, var_bd
if30_1:

			; Main.bas 342: kw(8) = Hyp.Drive(dv(t))
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw p_hyp_drive_c, tmp0
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 343: Case 16
			dw sel18_e_go
sel18_17:
			dw kw_cpeqvl, var_serve___sel18, 16
			dw kw_goto_iffalse_n, sel18_18
sel18_b18:

			; Main.bas 344: kw(8) = Hyp.Svc(t, kw(2), sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_serve_t, tmp2
			dw p_hyp_svc_c, var_serve_t, arr_kw+4, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, arr_kw+16

			; Main.bas 345: Case 11                                       ' SAY n col row
			dw sel18_e_go
sel18_18:
			dw kw_cpeqvl, var_serve___sel18, 11
			dw kw_goto_iffalse_n, sel18_19
sel18_b19:

			; Main.bas 346: KDIn VarPtr(kd), t
			dw p_kdin_c, vp_arr_kd, var_serve_t

			; Main.bas 347: Hyp.Say VarPtr(kd), t, kw(2), kw(3)
			dw p_hyp_say_c, vp_arr_kd, var_serve_t, arr_kw+4, arr_kw+6

			; Main.bas 348: Case 10
			dw sel18_e_go
sel18_19:
			dw kw_cpeqvl, var_serve___sel18, 10
			dw kw_goto_iffalse_n, sel18_20
sel18_b20:

			; Main.bas 353: Case 23
			dw sel18_e_go
sel18_20:
			dw kw_cpeqvl, var_serve___sel18, 23
			dw kw_goto_iffalse_n, sel18_21
sel18_b21:

			; Main.bas 354: Frame
			dw kw_frame

			; Main.bas 355: Case 24
			dw sel18_e_go
sel18_21:
			dw kw_cpeqvl, var_serve___sel18, 24
			dw kw_goto_iffalse_n, sel18_22
sel18_b22:

			; Main.bas 356: st(t) = kw(2)
			dw kw_aset, arr_st, var_serve_t, arr_kw+4

			; Main.bas 357: Case 25
			dw sel18_e_go
sel18_22:
			dw kw_cpeqvl, var_serve___sel18, 25
			dw kw_goto_iffalse_n, sel18_23
sel18_b23:

			; Main.bas 358: front = t
			dw kw_vtov, var_serve_t, var_front

			; Main.bas 359: Case 19
			dw sel18_e_go
sel18_23:
			dw kw_cpeqvl, var_serve___sel18, 19
			dw kw_goto_iffalse_n, sel18_24
sel18_b24:

			; Main.bas 360: Install t
			dw p_install_c, var_serve_t

			; Main.bas 361: Case 30
			dw sel18_e_go
sel18_24:
			dw kw_cpeqvl, var_serve___sel18, 30
			dw kw_goto_iffalse_n, sel18_25
sel18_b25:

			; Main.bas 362: Launch t
			dw p_launch_c, var_serve_t

			; Main.bas 363: Case 15
			dw sel18_e_go
sel18_25:
			dw kw_cpeqvl, var_serve___sel18, 15
			dw kw_goto_iffalse_n, sel18_26
sel18_b26:

			; Main.bas 364: Hyp.FileShut t
			dw p_hyp_fileshut_c, var_serve_t

			; Main.bas 365: c = Hyp.Svc(t, 0, 0, VarPtr(rb))           ' its claims freed (the service page)
			dw p_hyp_svc_c, var_serve_t, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_serve_c

			; Main.bas 366: Case 17
			dw sel18_e_go
sel18_26:
			dw kw_cpeqvl, var_serve___sel18, 17
			dw kw_goto_iffalse_n, sel18_27
sel18_b27:

			; Main.bas 367: kw(8) = RamDisc(t, kw(2))
			dw p_ramdisc_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_ramdisc_ramdisc, arr_kw+16

			; Main.bas 368: Case 18
			dw sel18_e_go
sel18_27:
			dw kw_cpeqvl, var_serve___sel18, 18
			dw kw_goto_iffalse_n, sel18_28
sel18_b28:

			; Main.bas 369: kw(8) = StoreSize(t, kw(2))
			dw p_storesize_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_storesize_storesize, arr_kw+16

			; Main.bas 370: Case 43                                       ' PAGE p: p 0 a free page for the kernel's lists (r0 its number, 0 none),
			dw sel18_e_go
sel18_28:
			dw kw_cpeqvl, var_serve___sel18, 43
			dw kw_goto_iffalse_n, sel18_29
sel18_b29:

			; Main.bas 371: If kw(2) = 0 Then kw(8) = Memory.AllocPage(Memory.TypeUser) Else kw(8) = Memory.FreePage(kw(2))   ' else page p given back
			dw kw_cpeqvl, arr_kw+4, 0
			dw kw_goto_iffalse_n, if31_1
			dw fn_memory_allocpage, lit_85, arr_kw+16
			dw sel18_e_go
if31_1:
			dw fn_memory_freepage, arr_kw+4, arr_kw+16
if31_e:

			; Main.bas 372: Case 44, 45                                   ' COPY (44: page p at o to slot t at a; 45: the other way): n bytes (1K at
			dw sel18_e_go
sel18_29:
			dw kw_cpeqvl, var_serve___sel18, 44
			dw kw_goto_iftrue_n, sel18_b30
			dw kw_cpeqvl, var_serve___sel18, 45
			dw kw_goto_iffalse_n, sel18_30
sel18_b30:

			; Main.bas 373: c = (kw(1) \ 32) And &H3FF                  ' most) - p1 = t + 32 * n (t 0: the kernel's bank), p2 p, p3 o, p4 a
			dw kw_divvl, arr_kw+2, 32, tmp0
			dw kw_andvl, tmp0, 1023, var_serve_c

			; Main.bas 374: If c = 0 Then c = 1024
			dw kw_cpeqvl, var_serve_c, 0
			dw kw_goto_iffalse_n, if32_1
			dw kw_ltov, 1024, var_serve_c
if32_1:

			; Main.bas 375: t = kw(1) And 31
			dw kw_andvl, arr_kw+2, 31, var_serve_t

			; Main.bas 376: If kw(0) = 44 Then                          ' read: the page -> the slot (Memory.Copy is src, dst, n)
			dw kw_cpeqvl, arr_kw, 44
			dw kw_goto_iffalse_n, if33_1

			; Main.bas 377: Memory.Copy Hyp.FarPtr(kw(2), kw(3)), Far(t, kw(4)), c
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 378: Else                                        ' write: the slot -> the page
			dw sel18_e_go
if33_1:

			; Main.bas 379: Memory.Copy Far(t, kw(4)), Hyp.FarPtr(kw(2), kw(3)), c
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 380: End If
if33_e:

			; Main.bas 381: Case 20                                       ' MEMINFO
			dw sel18_e_go
sel18_30:
			dw kw_cpeqvl, var_serve___sel18, 20
			dw kw_goto_iffalse_n, sel18_31
sel18_b31:

			; Main.bas 382: kw(8) = Memory.TableEnd() : kw(9) = Memory.Top() : kw(10) = Memory.Pages()
			dw fn_memory_tableend, arr_kw+16
			dw fn_memory_top, arr_kw+18
			dw fn_memory_pages, arr_kw+20

			; Main.bas 383: kw(11) = Memory.RamSize() : kw(12) = Memory.FreePages()
			dw fn_memory_ramsize, arr_kw+22
			dw fn_memory_freepages, arr_kw+24

			; Main.bas 384: Case 21                                       ' MEMMAP p
			dw sel18_e_go
sel18_31:
			dw kw_cpeqvl, var_serve___sel18, 21
			dw kw_goto_iffalse_n, sel18_32
sel18_b32:

			; Main.bas 385: en = Memory.Map(t, 32)
			dw fn_memory_map, var_serve_t, lit_32, var_memory_map_map
			dw kw_strcpy, var_en, var_memory_map_map

			; Main.bas 386: kw(8) = Len(en)
			dw kw_strlen, var_en, arr_kw+16

			; Main.bas 387: KDOut VarPtr(en), Len(en)
			dw kw_strlen, var_en, tmp1
			dw p_kdout_c, vp_var_en, tmp1

			; Main.bas 388: Case 26                                       ' BOOT
			dw sel18_e_go
sel18_32:
			dw kw_cpeqvl, var_serve___sel18, 26
			dw kw_goto_iffalse_n, sel18_33
sel18_b33:

			; Main.bas 389: kw(8) = ns : kw(9) = bd : kw(11) = mz : kw(12) = LNMAX : kw(13) = nz
			dw kw_vtov, var_ns, arr_kw+16
			dw kw_vtov, var_bd, arr_kw+18
			dw kw_vtov, var_mz, arr_kw+22
			dw kw_ltov, 65, arr_kw+24
			dw kw_vtov, var_nz, arr_kw+26

			; Main.bas 391: kw(10) = 1                                  ' (the host: the Next)
			dw kw_ltov, 1, arr_kw+20

			; Main.bas 395: Case 33                                       ' BOOTDONE
			dw sel18_e_go
sel18_33:
			dw kw_cpeqvl, var_serve___sel18, 33
			dw kw_goto_iffalse_n, sel18_34
sel18_b34:

			; Main.bas 397: If bz = 0 Then bd = 68 : dv(1) = 0          ' zxn: D: is C:CYBORGOS/ when that folder is on the card
			dw kw_cpeqvl, var_bz, 0
			dw kw_goto_iffalse_n, if34_1
			dw kw_ltov, 68, var_bd
			dw kw_ztov, arr_dv+2
if34_1:

			; Main.bas 399: Hyp.BootDrive bd, VarPtr(dv)                ' Z, which is made from the archive (RAMDISC.CYB is on A).
			dw p_hyp_bootdrive_c, var_bd, vp_arr_dv

			; Main.bas 400: kw(8) = bd                                  ' (CybSys.BootDrive: CD on it takes a free letter, as on A)
			dw kw_vtov, var_bd, arr_kw+16

			; Main.bas 401: kw(9) = IIf(Keys.Down(Keys.KeyShift), 1, 0)  ' (Shift held: no AUTOEXEC)
			dw fn_keys_down, lit_0, var_keys_down_down
			dw kw_vtov, var_keys_down_down, tmp0
			dw kw_goto_ifzero_n, tmp0, ch35_0
			dw kw_ltov, 1, arr_kw+18
			dw sel18_e_go
ch35_0:
			dw kw_ztov, arr_kw+18
			dw sel18_e_go
ch35_1:
			dw kw_ztov, arr_kw+18
ch35_e:

			; Main.bas 402: Case 27
			dw sel18_e_go
sel18_34:
			dw kw_cpeqvl, var_serve___sel18, 27
			dw kw_goto_iffalse_n, sel18_35
sel18_b35:

			; Main.bas 403: Quit t
			dw p_quit_c, var_serve_t

			; Main.bas 404: Case 37                                       ' SLOT t g v: r0 its DMA, r1 True when it has a file open,
			dw sel18_e_go
sel18_35:
			dw kw_cpeqvl, var_serve___sel18, 37
			dw kw_goto_iffalse_n, sel18_36
sel18_b36:

			; Main.bas 405: If kw(2) = 1 Then dm(t) = kw(3)             ' r2 the build's stamp (DUMP / REVIVE); g 1: its DMA = v, 3:
			dw kw_cpeqvl, arr_kw+4, 1
			dw kw_goto_iffalse_n, if36_1
			dw kw_aset, arr_dm, var_serve_t, arr_kw+6
if36_1:

			; Main.bas 406: If kw(2) = 3 Then SlotKeep t                ' its own words kept (the scrollback's, #FF20-#FF27), 2: its
			dw kw_cpeqvl, arr_kw+4, 3
			dw kw_goto_iffalse_n, if37_1
			dw p_slotkeep_c, var_serve_t
if37_1:

			; Main.bas 407: If kw(2) = 2 Then SlotBack t                ' bank made its own again after REVIVE wrote a dumped one
			dw kw_cpeqvl, arr_kw+4, 2
			dw kw_goto_iffalse_n, if38_1
			dw p_slotback_c, var_serve_t
if38_1:

			; Main.bas 408: kw(8) = dm(t) : kw(9) = Hyp.FileOwns(t) : kw(10) = stamp
			dw kw_aget, arr_dm, var_serve_t, arr_kw+16
			dw p_hyp_fileowns_c, var_serve_t
			dw kw_vtov, var_hyp_fileowns_fileowns, arr_kw+18
			dw kw_vtov, var_stamp, arr_kw+20

			; Main.bas 409: End Select
sel18_36:
sel18_e:

			; Main.bas 410: kw(15) = Ticks
			dw kw_ticks, tmp0
			dw kw_vtov, tmp0, arr_kw+30

			; Main.bas 411: KOut
			dw fn_kout
			dw p_serve_r

ntc_rg2_e:
			IF ($ < 32768) && (ntc_rg3_e - ntc_rg3 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg3_e - ntc_rg3 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg3:
; ============================================================
; sub kdin (normal mode)
; ============================================================

p_kdin:

			; Main.bas 479: #asm
			dw asm_0_479_n
			dw p_kdin_r

ntc_rg3_e:
			IF ($ < 32768) && (ntc_rg4_e - ntc_rg4 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg4_e - ntc_rg4 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg4:
; ============================================================
; sub kdout (normal mode)
; ============================================================

p_kdout:

			; Main.bas 510: #asm
			dw asm_0_510_n
			dw p_kdout_r

ntc_rg4_e:
			IF ($ < 32768) && (ntc_rg5_e - ntc_rg5 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg5_e - ntc_rg5 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg5:
; ============================================================
; sub kshow (normal mode)
; ============================================================

p_kshow:

			; Main.bas 540: Dim t As Integer

			; Main.bas 541: t = front
			dw kw_vtov, var_front, var_kshow_t

			; Main.bas 542: If t = 0 Then t = 1
			dw kw_cpeqvl, var_kshow_t, 0
			dw kw_goto_iffalse_n, if39_1
			dw kw_ltov, 1, var_kshow_t
if39_1:

			; Main.bas 543: Memory.Copy Far(0, Hyp.OBUF), NearP(VarPtr(kd)), n
			dw p_far_c, lit_0, lit_m2560
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_kshow_n, var_memory_copy_copy

			; Main.bas 544: Hyp.Con wp(t), VarPtr(kd), n, IIf(t = front, 1, 0)
			dw kw_aget, arr_wp, var_kshow_t, tmp0
			dw kw_cpeqvv, var_kshow_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch40_0
			dw kw_ltov, 1, tmp3
			dw ch40_e_go
ch40_0:
			dw kw_ztov, tmp3
			dw ch40_e_go
ch40_1:
			dw kw_ztov, tmp3
ch40_e:
			dw p_hyp_con_c, tmp0, vp_arr_kd, var_kshow_n, tmp3
			dw p_kshow_r

ntc_rg5_e:
			IF ($ < 32768) && (ntc_rg6_e - ntc_rg6 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg6_e - ntc_rg6 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg6:
; ============================================================
; sub quit (normal mode)
; ============================================================

p_quit:

			; Main.bas 549: i = Hyp.Scr(0, 2)               ' the screen as at the start (80 x 25)
			dw p_hyp_scr_c, lit_0, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_i

			; Main.bas 550: Hyp.Vdu 1
			dw p_hyp_vdu_c, lit_1

			; Main.bas 551: Mode 1
			dw kw_model, 1

			; Main.bas 552: If n < 0 Then
			dw kw_scpltvl, var_quit_n, 0
			dw kw_goto_iffalse_n, if41_1

			; Main.bas 553: Print "CyborgOS: the kernel ended"
			dw kw_printzoscii
			dw glyph_43, glyph_79, glyph_62, glyph_6F, glyph_72, glyph_67, glyph_4F, glyph_53
			dw glyph_3A, glyph_20, glyph_74, glyph_68, glyph_65, glyph_20, glyph_6B, glyph_65
			dw glyph_72, glyph_6E, glyph_65, glyph_6C, glyph_20, glyph_65, glyph_6E, glyph_64
			dw glyph_65, glyph_64, 1, 0		; "CyborgOS: the kernel ended\n"

			; Main.bas 554: Else
			dw if41_e_go
if41_1:

			; Main.bas 555: Print "CyborgOS ended, "; n; " programs ran"
			dw kw_printzoscii
			dw glyph_43, glyph_79, glyph_62, glyph_6F, glyph_72, glyph_67, glyph_4F, glyph_53
			dw glyph_20, glyph_65, glyph_6E, glyph_64, glyph_65, glyph_64, glyph_2C, glyph_20
			dw 0		; "CyborgOS ended, "
			dw kw_printint, var_quit_n
			dw kw_printzoscii
			dw glyph_20, glyph_70, glyph_72, glyph_6F, glyph_67, glyph_72, glyph_61, glyph_6D
			dw glyph_73, glyph_20, glyph_72, glyph_61, glyph_6E, 1, 0		; " programs ran\n"

			; Main.bas 556: End If
if41_e:

			; Main.bas 557: End
			dw kw_printnl0
			dw kw_printzoscii
			dw glyph_50, glyph_72, glyph_65, glyph_73, glyph_73, glyph_20, glyph_61, glyph_20
			dw glyph_6B, glyph_65, glyph_79, 0		; "Press a key"
			dw kw_waitkey
			dw kw_stop

ntc_rg6_e:
			IF ($ < 32768) && (ntc_rg7_e - ntc_rg7 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg7_e - ntc_rg7 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg7:
; ============================================================
; sub owncall (normal mode)
; ============================================================

p_owncall:

			; Main.bas 564: Dim q As Integer                                ' (not i: the main loop's)

			; Main.bas 565: Dim f As Integer, e As Integer, j As Integer, o As Integer

			; Main.bas 566: f = Hyp.Fn() : e = Hyp.Arg()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_owncall_f
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, var_owncall_e

			; Main.bas 567: ca = 0 : cw = 0
			dw kw_ztov, var_ca
			dw kw_ztov, var_cw

			; Main.bas 568: Select Case f
			dw kw_vtov, var_owncall_f, var_owncall___sel42

			; Main.bas 569: Case 128                                      ' only the characters (already shown)
			dw kw_cpeqvl, var_owncall___sel42, 128
			dw kw_goto_iffalse_n, sel42_1
sel42_b1:

			; Main.bas 570: Case 26                                       ' the DMA address (CP/M's record buffer)
			dw sel42_e_go
sel42_1:
			dw kw_cpeqvl, var_owncall___sel42, 26
			dw kw_goto_iffalse_n, sel42_2
sel42_b2:

			; Main.bas 571: dm(t) = e
			dw kw_aset, arr_dm, var_owncall_t, var_owncall_e

			; Main.bas 572: Case 14                                       ' select a disc: the slot's drive (as CD)
			dw sel42_e_go
sel42_2:
			dw kw_cpeqvl, var_owncall___sel42, 14
			dw kw_goto_iffalse_n, sel42_3
sel42_b3:

			; Main.bas 573: dv(t) = 65 + (e And 255)
			dw kw_andvl, var_owncall_e, 255, tmp2
			dw kw_addl, tmp2, 65, tmp1
			dw kw_aset, arr_dv, var_owncall_t, tmp1

			; Main.bas 574: Case 25
			dw sel42_e_go
sel42_3:
			dw kw_cpeqvl, var_owncall___sel42, 25
			dw kw_goto_iffalse_n, sel42_4
sel42_b4:

			; Main.bas 575: If dv(t) <> 0 Then ca = dv(t) - 65
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel42_e
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, var_ca
if43_1:

			; Main.bas 576: Case 24                                       ' the login vector: the slot's drive (a bit a drive:
			dw sel42_e_go
sel42_4:
			dw kw_cpeqvl, var_owncall___sel42, 24
			dw kw_goto_iffalse_n, sel42_5
sel42_b5:

			; Main.bas 577: ca = 1                                      ' A 1, B 2, C 4 - A to H: the low byte)
			dw kw_ltov, 1, var_ca

			; Main.bas 578: If dv(t) <> 0 Then
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel42_e

			; Main.bas 579: For j = 1 To (dv(t) - 65) And 7
			dw kw_ltov, 1, var_owncall_j
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, tmp0
			dw kw_andvl, tmp0, 7, for45_l
			dw kw_forupv_n, var_owncall_j, for45_l, sel42_e
for45_t:

			; Main.bas 580: ca = ca * 2
			dw kw_2x, var_ca, var_ca

			; Main.bas 581: Next
			dw kw_next1v_n, var_owncall_j, for45_l, for45_t
for45_e:

			; Main.bas 582: End If
if44_1:

			; Main.bas 583: Case 13, 32                                   ' reset the discs; user number: nothing to do
			dw sel42_e_go
sel42_5:
			dw kw_cpeqvl, var_owncall___sel42, 13
			dw kw_goto_iftrue_n, sel42_e
			dw kw_cpeqvl, var_owncall___sel42, 32
			dw kw_goto_iffalse_n, sel42_6
sel42_b6:

			; Main.bas 584: Case 15 To 36                                 ' files: Hyp.FileCall
			dw sel42_e_go
sel42_6:
			dw kw_scpltvl, var_owncall___sel42, 15
			dw kw_goto_iftrue_n, sel42_7
			dw kw_scplevl, var_owncall___sel42, 36
			dw kw_goto_iffalse_n, sel42_7
sel42_b7:

			; Main.bas 585: ca = Hyp.FileCall(f, e, t, sg(t), dm(t), dv(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, var_owncall_f, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca

			; Main.bas 586: Case 131                                      ' CyborgOS's own: memory, the pointer, the store's
			dw sel42_e_go
sel42_7:
			dw kw_cpeqvl, var_owncall___sel42, 131
			dw kw_goto_iffalse_n, sel42_8
sel42_b8:

			; Main.bas 587: o = Memory.ReadByte(Far(t, e))              ' blocks, tables, the claims (16-19), the network,
			dw p_far_c, var_owncall_t, var_owncall_e
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_owncall_o

			; Main.bas 588: If o = 42 Then                              ' the stubs' frame resume points (SlotFrame)
			dw kw_cpeqvl, var_owncall_o, 42
			dw kw_goto_iffalse_n, if46_1

			; Main.bas 589: Memory.WriteWord Far(t, e + 2), Hyp.Info(7)   ' (5, 6 here: the switch-back receiver's)
			dw kw_addl, var_owncall_e, 2, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_7, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 590: Memory.WriteWord Far(t, e + 4), Hyp.Info(8)
			dw kw_addl, var_owncall_e, 4, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_8, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 591: ca = 0
			dw kw_ztov, var_ca

			; Main.bas 592: ElseIf o = 41 Then                              ' LANG's characters 160-255 (768 bytes at Word(2)) into
			dw sel42_e_go
if46_1:
			dw kw_cpeqvl, var_owncall_o, 41
			dw kw_goto_iffalse_n, if46_2

			; Main.bas 593: For q = 0 To 5                            ' the tilemap's characters, 128 at a time
			dw kw_ztov, var_owncall_q
for47_t:

			; Main.bas 594: Memory.Copy Far(t, Memory.ReadWord(Far(t, e + 2)) + q * 128), NearP(VarPtr(kd)), 128
			dw kw_addl, var_owncall_e, 2, tmp2
			dw p_far_c, var_owncall_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw kw_mulvl, var_owncall_q, 128, tmp2
			dw kw_add, tmp1, tmp2, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_128, var_memory_copy_copy

			; Main.bas 595: Hyp.Tiles VarPtr(kd), 1280 + q * 128, 128
			dw kw_mulvl, var_owncall_q, 128, tmp2
			dw kw_addl, tmp2, 1280, tmp1
			dw p_hyp_tiles_c, vp_arr_kd, tmp1, lit_128

			; Main.bas 596: Next
			dw kw_next1l_n, var_owncall_q, 5, for47_t
for47_e:

			; Main.bas 597: ca = 0
			dw kw_ztov, var_ca

			; Main.bas 598: ElseIf o = 43 Then                          ' the console's font (32-127, 768 bytes) to Word(2): LANG
			dw sel42_e_go
if46_2:
			dw kw_cpeqvl, var_owncall_o, 43
			dw kw_goto_iffalse_n, if46_3

			; Main.bas 599: For q = 0 To 5                            ' builds 160-255 from it (the Next has no copy at #F300)
			dw kw_ztov, var_owncall_q
for48_t:

			; Main.bas 600: Memory.Copy NearP(Hyp.ZxFont() + q * 128), Far(t, Memory.ReadWord(Far(t, e + 2)) + q * 128), 128
			dw p_hyp_zxfont_c
			dw kw_vtov, var_hyp_zxfont_zxfont, tmp0
			dw kw_mulvl, var_owncall_q, 128, tmp1
			dw kw_add, tmp0, tmp1, tmp0
			dw p_nearp_c, tmp0
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw kw_addl, var_owncall_e, 2, tmp3
			dw p_far_c, var_owncall_t, tmp3
			dw kw_l_mov, var_far_far, ltmp2
			dw fn_memory_readword, ltmp2, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp2
			dw kw_mulvl, var_owncall_q, 128, tmp3
			dw kw_add, tmp2, tmp3, tmp2
			dw p_far_c, var_owncall_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_128, var_memory_copy_copy

			; Main.bas 601: Next
			dw kw_next1l_n, var_owncall_q, 5, for48_t
for48_e:

			; Main.bas 602: ca = 0
			dw kw_ztov, var_ca

			; Main.bas 603: ElseIf o >= 48 And o < 64 Then          ' the lists (48-63): the kernel's
			dw sel42_e_go
if46_3:
			dw kw_scpgevl, var_owncall_o, 48
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_owncall_o, 64
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if46_4

			; Main.bas 604: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 605: ElseIf o = 10 Or o = 11 Or o >= 13 Then    ' the ports (28-33): in the service page
			dw sel42_e_go
if46_4:
			dw kw_cpeqvl, var_owncall_o, 10
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_owncall_o, 11
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_scpgevl, var_owncall_o, 13
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if46_5

			; Main.bas 606: ca = Hyp.Svc(t, e, sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp2
			dw p_hyp_svc_c, var_owncall_t, var_owncall_e, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_ca

			; Main.bas 607: If ca = 1 And o >= 30 Then cw = 3         ' (a port's "not yet": the slot sleeps a tick)
			dw kw_cpeqvl, var_ca, 1
			dw kw_ftov, tmp0
			dw kw_scpgevl, var_owncall_o, 30
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, sel42_e
			dw kw_ltov, 3, var_cw
if49_1:

			; Main.bas 608: ElseIf o = 12 Then                          ' the slot's store: Word(2) K
			dw sel42_e_go
if46_5:
			dw kw_cpeqvl, var_owncall_o, 12
			dw kw_goto_iffalse_n, if46_6

			; Main.bas 609: ca = StoreSize(t, Memory.ReadWord(Far(t, e + 2)))
			dw kw_addl, var_owncall_e, 2, tmp2
			dw p_far_c, var_owncall_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_storesize_c, var_owncall_t, tmp1
			dw kw_vtov, var_storesize_storesize, var_ca

			; Main.bas 610: Else
			dw sel42_e_go
if46_6:

			; Main.bas 611: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 612: End If
if46_e:

			; Main.bas 613: Case 12
			dw sel42_e_go
sel42_8:
			dw kw_cpeqvl, var_owncall___sel42, 12
			dw kw_goto_iffalse_n, sel42_9
sel42_b9:

			; Main.bas 614: ca = &H22 : cw = 2                          ' CP/M 2.2
			dw kw_ltov, 34, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 615: Case 40                                       ' write random with zero fill: as 34
			dw sel42_e_go
sel42_9:
			dw kw_cpeqvl, var_owncall___sel42, 40
			dw kw_goto_iffalse_n, sel42_10
sel42_b10:

			; Main.bas 616: ca = Hyp.FileCall(34, e, t, sg(t), dm(t), dv(t), VarPtr(rb)) : cw = 2
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, lit_34, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 617: Case 130                                      ' RAMDISC.CYB: the RAM discs' driver
			dw sel42_e_go
sel42_10:
			dw kw_cpeqvl, var_owncall___sel42, 130
			dw kw_goto_iffalse_n, sel42_11
sel42_b11:

			; Main.bas 618: ca = RamDisc(t, e) : cw = 2
			dw p_ramdisc_c, var_owncall_t, var_owncall_e
			dw kw_vtov, var_ramdisc_ramdisc, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 619: Case Else
			dw sel42_e_go
sel42_11:

			; Main.bas 620: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 621: End Select
sel42_e:
			dw p_owncall_r

ntc_rg7_e:
			IF ($ < 32768) && (ntc_rg8_e - ntc_rg8 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg8_e - ntc_rg8 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg8:
; ============================================================
; function ramdisc (normal mode)
; ============================================================

p_ramdisc:

			; Main.bas 631: Dim g As Integer, o As Integer, f As Long

			; Main.bas 632: o = Memory.ReadByte(Far(t, p))
			dw p_far_c, var_ramdisc_t, var_ramdisc_p
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_ramdisc_o

			; Main.bas 633: If dp = 0 Then
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if50_1

			; Main.bas 634: RamDisc = 255
			dw kw_ltov, 255, var_ramdisc_ramdisc

			; Main.bas 635: If o = 3 Then Exit Function                              ' (the list: none)
			dw kw_cpeqvl, var_ramdisc_o, 3
			dw kw_goto_iffalse_n, if51_1
			dw p_ramdisc_r
if51_1:

			; Main.bas 636: dp = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_dp

			; Main.bas 637: If dp = 0 Then RamDisc = 2 : Exit Function
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if52_1
			dw kw_ltov, 2, var_ramdisc_ramdisc
			dw p_ramdisc_r
if52_1:

			; Main.bas 638: f = Far(t, Memory.ReadWord(Far(t, p + 2)))                 ' (Far's FarPtr: one result for all calls)
			dw kw_addl, var_ramdisc_p, 2, tmp2
			dw p_far_c, var_ramdisc_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_far_c, var_ramdisc_t, tmp1
			dw kw_l_mov, var_far_far, var_ramdisc_f

			; Main.bas 639: Memory.Copy f, Hyp.FarPtr(dp, 0), Memory.ReadWord(Far(t, p + 4))
			dw fn_hyp_farptr, var_dp, lit_0, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw kw_addl, var_ramdisc_p, 4, tmp3
			dw p_far_c, var_ramdisc_t, tmp3
			dw kw_l_mov, var_far_far, ltmp2
			dw fn_memory_readword, ltmp2, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp2
			dw fn_memory_copy, var_ramdisc_f, ltmp1, tmp2, var_memory_copy_copy

			; Main.bas 640: g = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_ramdisc_g

			; Main.bas 641: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 642: g = Hyp.FileCall(110, 0, 0, 0, 0, 0, 0)                    ' (its tables cleared)
			dw p_hyp_filecall_c, lit_110, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_g

			; Main.bas 643: End If
if50_1:

			; Main.bas 644: g = 0
			dw kw_ztov, var_ramdisc_g

			; Main.bas 645: If o = 2 Then
			dw kw_cpeqvl, var_ramdisc_o, 2
			dw kw_goto_iffalse_n, if53_1

			; Main.bas 646: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_ramdisc_g

			; Main.bas 647: RamDisc = 2
			dw kw_ltov, 2, var_ramdisc_ramdisc

			; Main.bas 648: If g = 0 Then Exit Function
			dw kw_cpeqvl, var_ramdisc_g, 0
			dw kw_goto_iffalse_n, if54_1
			dw p_ramdisc_r
if54_1:

			; Main.bas 649: RamDisc = Memory.SelectPage(g)
			dw fn_memory_selectpage, var_ramdisc_g, var_ramdisc_ramdisc

			; Main.bas 650: End If
if53_1:

			; Main.bas 651: RamDisc = Hyp.FileCall(116, p, t, sg(t), g, Hyp.Setting(), 0)
			dw kw_aget, arr_sg, var_ramdisc_t, tmp3
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_vtov, var_hyp_setting_setting, tmp5
			dw p_hyp_filecall_c, lit_116, var_ramdisc_p, var_ramdisc_t, tmp3, var_ramdisc_g, tmp5, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_ramdisc

			; Main.bas 652: If RamDisc < 0 Then RamDisc = Memory.FreePage(RamDisc And &H7FFF) : RamDisc = 0   ' (a page back: + #8000)
			dw kw_scpltvl, var_ramdisc_ramdisc, 0
			dw kw_goto_iffalse_n, if55_1
			dw kw_andvl, var_ramdisc_ramdisc, 32767, tmp0
			dw fn_memory_freepage, tmp0, var_ramdisc_ramdisc
			dw kw_ztov, var_ramdisc_ramdisc
if55_1:

			; Main.bas 653: If g <> 0 And RamDisc <> 0 Then RamDisc = Memory.FreePage(g) : RamDisc = 2
			dw kw_cpnevl, var_ramdisc_g, 0
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_ramdisc_ramdisc, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if56_1
			dw fn_memory_freepage, var_ramdisc_g, var_ramdisc_ramdisc
			dw kw_ltov, 2, var_ramdisc_ramdisc
if56_1:
			dw p_ramdisc_r

ntc_rg8_e:
			IF ($ < 32768) && (ntc_rg9_e - ntc_rg9 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg9_e - ntc_rg9 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg9:
; ============================================================
; function storesize (normal mode)
; ============================================================

p_storesize:

			; Main.bas 661: Dim n As Integer, j As Integer, g As Integer

			; Main.bas 662: n = (kb + 15) \ 16
			dw kw_addl, var_storesize_kb, 15, tmp0
			dw kw_divvl, tmp0, 16, var_storesize_n

			; Main.bas 663: If kb < 0 Or n > 32 Then n = 32
			dw kw_scpltvl, var_storesize_kb, 0
			dw kw_ftov, tmp0
			dw kw_scpgtvl, var_storesize_n, 32
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if57_1
			dw kw_ltov, 32, var_storesize_n
if57_1:

			; Main.bas 664: For j = 0 To 31
			dw kw_ztov, var_storesize_j
for58_t:

			; Main.bas 665: g = Memory.ReadByte(Far(t, STORE + j))
			dw kw_addl, var_storesize_j, -256, tmp1
			dw p_far_c, var_storesize_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_storesize_g

			; Main.bas 666: If j < n And g = 0 Then
			dw kw_scpltvv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if59_1

			; Main.bas 667: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_storesize_g

			; Main.bas 668: If g = 0 Then StoreSize = 2 : Exit Function
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_goto_iffalse_n, if60_1
			dw kw_ltov, 2, var_storesize_storesize
			dw p_storesize_r
if60_1:

			; Main.bas 669: Memory.WriteByte Far(t, STORE + j), g
			dw kw_addl, var_storesize_j, -256, tmp1
			dw p_far_c, var_storesize_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_storesize_g

			; Main.bas 670: ElseIf j >= n And g <> 0 Then
			dw if59_e_go
if59_1:
			dw kw_scpgevv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if59_2

			; Main.bas 671: g = Memory.FreePage(g)
			dw fn_memory_freepage, var_storesize_g, var_memory_freepage_freepage
			dw kw_vtov, var_memory_freepage_freepage, var_storesize_g

			; Main.bas 672: Memory.WriteByte Far(t, STORE + j), 0
			dw kw_addl, var_storesize_j, -256, tmp1
			dw p_far_c, var_storesize_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 673: End If
if59_2:
if59_e:

			; Main.bas 674: Next
			dw kw_next1l_n, var_storesize_j, 31, for58_t
for58_e:
			dw p_storesize_r

ntc_rg9_e:
			IF ($ < 32768) && (ntc_rg10_e - ntc_rg10 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg10_e - ntc_rg10 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg10:
; ============================================================
; function probediscs (normal mode)
; ============================================================

p_probediscs:

			; Main.bas 681: Dim p As Integer, su As Integer, j As Integer, a As Integer, pg As Integer, r As Integer

			; Main.bas 682: ProbeDiscs = 0
			dw kw_ztov, var_probediscs_probediscs

			; Main.bas 683: For p = 2 To Memory.Pages()
			dw kw_ltov, 2, var_probediscs_p
			dw fn_memory_pages, for61_l
			dw kw_forupv_n, var_probediscs_p, for61_l, for61_e
for61_t:

			; Main.bas 684: If Memory.PageType(p) = Memory.TypeFree Then
			dw fn_memory_pagetype, var_probediscs_p, var_memory_pagetype_pagetype
			dw kw_vtov, var_memory_pagetype_pagetype, tmp0
			dw kw_cpeqvl, tmp0, 45
			dw kw_goto_iffalse_n, if62_1

			; Main.bas 685: r = Memory.SelectPage(p)
			dw fn_memory_selectpage, var_probediscs_p, var_probediscs_r

			; Main.bas 686: If Peek(&H7F00) = 67 And Peek(&H7F01) = 89 And Peek(&H7F02) = 66 And Peek(&H7F03) = 68 And Peek(&H7F04) = &H5A And Peek(&H7F05) = &HCB Then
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
			dw kw_goto_ifzero_n, tmp0, if63_1

			; Main.bas 687: su = 0
			dw kw_ztov, var_probediscs_su

			; Main.bas 688: For j = &H5400 To &H59FF
			dw kw_ltov, 21504, var_probediscs_j
for64_t:

			; Main.bas 689: su = (su + Peek(j)) And &HFFFF
			dw kw_vptrtov8, var_probediscs_j, tmp1
			dw kw_add, var_probediscs_su, tmp1, tmp0
			dw kw_vtov, tmp0, var_probediscs_su

			; Main.bas 690: Next
			dw kw_next1l_n, var_probediscs_j, 23039, for64_t
for64_e:

			; Main.bas 691: If su = Peek(&H7F06) + Peek(&H7F07) * 256 Then
			dw kw_lptrtov8, 32518, tmp1
			dw kw_lptrtov8, 32519, tmp2
			dw kw_mulvl, tmp2, 256, tmp2
			dw kw_add, tmp1, tmp2, tmp1
			dw kw_cpeqvv, var_probediscs_su, tmp1
			dw kw_goto_iffalse_n, if65_1

			; Main.bas 692: dp = Hyp.ClaimPage(p)
			dw p_hyp_claimpage_c, var_probediscs_p
			dw kw_vtov, var_hyp_claimpage_claimpage, var_dp

			; Main.bas 693: For j = 0 To 255                       ' the pages D_POOL lists (owner <> 0) back too
			dw kw_ztov, var_probediscs_j
for66_t:

			; Main.bas 694: a = &H5400 + j * 6
			dw kw_mulvl, var_probediscs_j, 6, tmp1
			dw kw_addl, tmp1, 21504, var_probediscs_a

			; Main.bas 695: If Peek(a) <> 0 Then
			dw kw_vptrtov8, var_probediscs_a, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if67_1

			; Main.bas 696: pg = Peek(a + 2) + Peek(a + 3) * 256
			dw kw_addl, var_probediscs_a, 2, tmp0
			dw kw_vptrtov8, tmp0, tmp0
			dw kw_addl, var_probediscs_a, 3, tmp1
			dw kw_vptrtov8, tmp1, tmp1
			dw kw_mulvl, tmp1, 256, tmp1
			dw kw_add, tmp0, tmp1, var_probediscs_pg

			; Main.bas 697: r = Hyp.ClaimPage(pg)
			dw p_hyp_claimpage_c, var_probediscs_pg
			dw kw_vtov, var_hyp_claimpage_claimpage, var_probediscs_r

			; Main.bas 698: End If
if67_1:

			; Main.bas 699: Next
			dw kw_next1l_n, var_probediscs_j, 255, for66_t
for66_e:

			; Main.bas 700: r = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_probediscs_r

			; Main.bas 701: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 702: ProbeDiscs = -1
			dw kw_ltov, -1, var_probediscs_probediscs

			; Main.bas 703: Exit Function
			dw p_probediscs_r

			; Main.bas 704: End If
if65_1:

			; Main.bas 705: End If
if63_1:

			; Main.bas 706: End If
if62_1:

			; Main.bas 707: Next
			dw kw_next1v_n, var_probediscs_p, for61_l, for61_t
for61_e:
			dw p_probediscs_r

ntc_rg10_e:
			IF ($ < 32768) && (ntc_rg11_e - ntc_rg11 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg11_e - ntc_rg11 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg11:
; ============================================================
; function nearp (normal mode)
; ============================================================

p_nearp:

			; Main.bas 713: NearP = CLng(p)
			dw kw_l_itol, var_nearp_p, var_nearp_nearp

			; Main.bas 714: If p < 0 Then NearP = NearP + 65536
			dw kw_scpltvl, var_nearp_p, 0
			dw kw_goto_iffalse_n, if68_1
			dw kw_l_add, var_nearp_nearp, llit_65536, var_nearp_nearp
if68_1:
			dw p_nearp_r

ntc_rg11_e:
			IF ($ < 32768) && (ntc_rg12_e - ntc_rg12 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg12_e - ntc_rg12 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg12:
; ============================================================
; function far (normal mode)
; ============================================================

p_far:

			; Main.bas 721: #asm
			dw asm_0_721_n
			dw p_far_r

ntc_rg12_e:
			IF ($ < 32768) && (ntc_rg13_e - ntc_rg13 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg13_e - ntc_rg13 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg13:
; ============================================================
; sub install (normal mode)
; ============================================================

p_install:

			; Main.bas 751: Dim p As Integer, n As Integer

			; Main.bas 752: p = Hyp.Info(0) : n = Hyp.Info(1)             ' (one Info result each: it is one variable)
			dw fn_hyp_info, lit_0, var_install_p
			dw fn_hyp_info, lit_1, var_install_n

			; Main.bas 753: Memory.Copy Hyp.FarPtr(hp, p), Far(t, 0), n   ' (from the hypervisor's page)
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_0
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 754: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_install_p
			dw fn_hyp_info, lit_3, var_install_n

			; Main.bas 755: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.STUB), n
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m4352
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 756: Memory.Copy Hyp.FarPtr(hp, Hyp.HFONT), Far(t, Hyp.FONT), 768   ' the font (Con draws from it)
			dw fn_hyp_farptr, var_hp, lit_4096, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m3328
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_768, var_memory_copy_copy

			; Main.bas 758: p = Hyp.Info(5) : n = Hyp.Info(6)
			dw fn_hyp_info, lit_5, var_install_p
			dw fn_hyp_info, lit_6, var_install_n

			; Main.bas 759: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.HISW), n   ' the hyp->task switch-back receiver, below #FFFE
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m48
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 761: Memory.WriteByte Far(t, Hyp.OBUF + 128), 0      ' no characters collected
			dw p_far_c, var_install_t, lit_m2432
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 762: Memory.WriteByte Far(t, Hyp.KEY), 0             ' no key waiting
			dw p_far_c, var_install_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 763: For n = 0 To 31                                 ' no store yet
			dw kw_ztov, var_install_n
for69_t:

			; Main.bas 764: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_install_n, -256, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 765: Next
			dw kw_next1l_n, var_install_n, 31, for69_t
for69_e:
			dw p_install_r

ntc_rg13_e:
			IF ($ < 32768) && (ntc_rg14_e - ntc_rg14 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg14_e - ntc_rg14 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg14:
; ============================================================
; sub slotkeep (normal mode)
; ============================================================

p_slotkeep:

			; Main.bas 772: Dim n As Integer

			; Main.bas 773: For n = 0 To 7
			dw kw_ztov, var_slotkeep_n
for70_t:

			; Main.bas 774: pk(t * 8 + n) = Memory.ReadByte(Far(t, &HFF20 + n))
			dw kw_mulvl, var_slotkeep_t, 8, tmp0
			dw kw_add, tmp0, var_slotkeep_n, tmp0
			dw kw_addl, var_slotkeep_n, -224, tmp2
			dw p_far_c, var_slotkeep_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_aset8, arr_pk, tmp0, var_memory_readbyte_readbyte

			; Main.bas 775: Next
			dw kw_next1l_n, var_slotkeep_n, 7, for70_t
for70_e:
			dw p_slotkeep_r

ntc_rg14_e:
			IF ($ < 32768) && (ntc_rg15_e - ntc_rg15 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg15_e - ntc_rg15 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg15:
; ============================================================
; sub slotback (normal mode)
; ============================================================

p_slotback:

			; Main.bas 779: Dim n As Integer, p As Integer

			; Main.bas 780: For n = 0 To 7
			dw kw_ztov, var_slotback_n
for71_t:

			; Main.bas 781: Memory.WriteByte Far(t, &HFF20 + n), pk(t * 8 + n)
			dw kw_addl, var_slotback_n, -224, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_mulvl, var_slotback_t, 8, tmp1
			dw kw_add, tmp1, var_slotback_n, tmp1
			dw kw_aget8, arr_pk, tmp1, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 782: Next
			dw kw_next1l_n, var_slotback_n, 7, for71_t
for71_e:

			; Main.bas 783: For n = 0 To 31
			dw kw_ztov, var_slotback_n
for72_t:

			; Main.bas 784: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_slotback_n, -256, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 785: Next
			dw kw_next1l_n, var_slotback_n, 31, for72_t
for72_e:

			; Main.bas 787: p = Hyp.Info(5) : n = Hyp.Info(6)                ' the switch-back receiver Install puts below #FFFE
			dw fn_hyp_info, lit_5, var_slotback_p
			dw fn_hyp_info, lit_6, var_slotback_n

			; Main.bas 788: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.HISW), n
			dw fn_hyp_farptr, var_hp, var_slotback_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_slotback_t, lit_m48
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_slotback_n, var_memory_copy_copy
			dw p_slotback_r

ntc_rg15_e:
			IF ($ < 32768) && (ntc_rg16_e - ntc_rg16 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg16_e - ntc_rg16 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg16:
; ============================================================
; function bankstamp (normal mode)
; ============================================================

p_bankstamp:

			; Main.bas 795: Dim p As Integer, n As Integer, i As Integer, s As Integer

			; Main.bas 796: s = 5381
			dw kw_ltov, 5381, var_bankstamp_s

			; Main.bas 797: p = Hyp.Info(0) : n = Hyp.Info(1)
			dw fn_hyp_info, lit_0, var_bankstamp_p
			dw fn_hyp_info, lit_1, var_bankstamp_n

			; Main.bas 798: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for73_l
			dw kw_forupv_n, var_bankstamp_i, for73_l, for73_e
for73_t:

			; Main.bas 799: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 800: Next
			dw kw_next1v_n, var_bankstamp_i, for73_l, for73_t
for73_e:

			; Main.bas 801: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_bankstamp_p
			dw fn_hyp_info, lit_3, var_bankstamp_n

			; Main.bas 802: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for74_l
			dw kw_forupv_n, var_bankstamp_i, for74_l, for74_e
for74_t:

			; Main.bas 803: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 804: Next
			dw kw_next1v_n, var_bankstamp_i, for74_l, for74_t
for74_e:

			; Main.bas 805: BankStamp = s
			dw kw_vtov, var_bankstamp_s, var_bankstamp_bankstamp
			dw p_bankstamp_r

ntc_rg16_e:
			IF ($ < 32768) && (ntc_rg17_e - ntc_rg17 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg17_e - ntc_rg17 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg17:
; ============================================================
; sub launch (normal mode)
; ============================================================

p_launch:

			; Main.bas 812: dm(s) = &H80                                   ' CP/M's record buffer to start with
			dw kw_asetl, arr_dm, var_launch_s, 128

			; Main.bas 813: Memory.WriteByte Far(s, &HF685), 0             ' no escape sequence rest half done (its console)
			dw p_far_c, var_launch_s, lit_m2427
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 814: Memory.WriteWord Far(s, &HF2FC), Hyp.Info(4)
			dw p_far_c, var_launch_s, lit_m3332
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_4, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 815: Memory.WriteWord Far(s, &HF2FE), 0
			dw p_far_c, var_launch_s, lit_m3330
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_0

			; Main.bas 816: Memory.WriteWord Far(s, &HFFFE), &HF2FC
			dw p_far_c, var_launch_s, lit_m2
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_m3332
			dw p_launch_r

ntc_rg17_e:
			IF ($ < 32768) && (ntc_rg18_e - ntc_rg18 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg18_e - ntc_rg18 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg18:
; ============================================================
; sub usedriver (normal mode)
; ============================================================

p_hyp_usedriver:

			; Hyp.cls 68: dxb = b
			dw kw_vtov, var_hyp_usedriver_b, var_hyp_dxb

			; Hyp.cls 69: #asm
			dw asm_1_69_n
			dw p_hyp_usedriver_r

ntc_rg18_e:
			IF ($ < 32768) && (ntc_rg19_e - ntc_rg19 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg19_e - ntc_rg19 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg19:
; ============================================================
; function claimpage (normal mode)
; ============================================================

p_hyp_claimpage:

			; Hyp.cls 79: #asm
			dw asm_1_79_n
			dw p_hyp_claimpage_r

ntc_rg19_e:
			IF ($ < 32768) && (ntc_rg20_e - ntc_rg20 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg20_e - ntc_rg20 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg20:
; ============================================================
; function zxfont (normal mode)
; ============================================================

p_hyp_zxfont:

			; Hyp.cls 125: #asm
			dw asm_1_125_n
			dw p_hyp_zxfont_r

ntc_rg20_e:
			IF ($ < 32768) && (ntc_rg21_e - ntc_rg21 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg21_e - ntc_rg21 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg21:
; ============================================================
; sub tiles (normal mode)
; ============================================================

p_hyp_tiles:

			; Hyp.cls 135: #asm
			dw asm_1_135_n
			dw p_hyp_tiles_r

ntc_rg21_e:
			IF ($ < 32768) && (ntc_rg22_e - ntc_rg22 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg22_e - ntc_rg22 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg22:
; ============================================================
; sub con (normal mode)
; ============================================================

p_hyp_con:

			; Hyp.cls 443: #asm
			dw asm_1_443_n
			dw p_hyp_con_r

ntc_rg22_e:
			IF ($ < 32768) && (ntc_rg23_e - ntc_rg23 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg23_e - ntc_rg23 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg23:
; ============================================================
; sub say (normal mode)
; ============================================================

p_hyp_say:

			; Hyp.cls 1762: #asm
			dw asm_1_1762_n
			dw p_hyp_say_r

ntc_rg23_e:
			IF ($ < 32768) && (ntc_rg24_e - ntc_rg24 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg24_e - ntc_rg24 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg24:
; ============================================================
; function scr (normal mode)
; ============================================================

p_hyp_scr:

			; Hyp.cls 1898: #asm
			dw asm_1_1898_n
			dw p_hyp_scr_r

ntc_rg24_e:
			IF ($ < 32768) && (ntc_rg25_e - ntc_rg25 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg25_e - ntc_rg25 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg25:
; ============================================================
; sub keyrep (normal mode)
; ============================================================

p_hyp_keyrep:

			; Hyp.cls 2065: #asm
			dw asm_1_2065_n
			dw p_hyp_keyrep_r

ntc_rg25_e:
			IF ($ < 32768) && (ntc_rg26_e - ntc_rg26 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg26_e - ntc_rg26 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg26:
; ============================================================
; sub reply (normal mode)
; ============================================================

p_hyp_reply:

			; Hyp.cls 2115: ra = a : rhl = hl
			dw kw_vtov, var_hyp_reply_a, var_hyp_ra
			dw kw_vtov, var_hyp_reply_hl, var_hyp_rhl
			dw p_hyp_reply_r

ntc_rg26_e:
			IF ($ < 32768) && (ntc_rg27_e - ntc_rg27 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg27_e - ntc_rg27 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg27:
; ============================================================
; function fn (normal mode)
; ============================================================

p_hyp_fn:

			; Hyp.cls 2119: Fn = rfn And 255
			dw kw_andvl, var_hyp_rfn, 255, var_hyp_fn_fn
			dw p_hyp_fn_r

ntc_rg27_e:
			IF ($ < 32768) && (ntc_rg28_e - ntc_rg28 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg28_e - ntc_rg28 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg28:
; ============================================================
; function arg (normal mode)
; ============================================================

p_hyp_arg:

			; Hyp.cls 2123: Arg = rde
			dw kw_vtov, var_hyp_rde, var_hyp_arg_arg
			dw p_hyp_arg_r

ntc_rg28_e:
			IF ($ < 32768) && (ntc_rg29_e - ntc_rg29 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg29_e - ntc_rg29 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg29:
; ============================================================
; function count (normal mode)
; ============================================================

p_hyp_count:

			; Hyp.cls 2128: Count = rcnt
			dw kw_vtov, var_hyp_rcnt, var_hyp_count_count
			dw p_hyp_count_r

ntc_rg29_e:
			IF ($ < 32768) && (ntc_rg30_e - ntc_rg30 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg30_e - ntc_rg30 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg30:
; ============================================================
; function run (normal mode)
; ============================================================

p_hyp_run:

			; Hyp.cls 2133: #asm
			dw asm_1_2133_n
			dw p_hyp_run_r

ntc_rg30_e:
			IF ($ < 32768) && (ntc_rg31_e - ntc_rg31 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg31_e - ntc_rg31 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg31:
; ============================================================
; sub vdu (normal mode)
; ============================================================

p_hyp_vdu:

			; Hyp.cls 3959: #asm
			dw asm_1_3959_n
			dw p_hyp_vdu_r

ntc_rg31_e:
			IF ($ < 32768) && (ntc_rg32_e - ntc_rg32 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg32_e - ntc_rg32 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg32:
; ============================================================
; function filecall (normal mode)
; ============================================================

p_hyp_filecall:

			; Hyp.cls 3995: #asm
			dw asm_1_3995_n
			dw p_hyp_filecall_r

ntc_rg32_e:
			IF ($ < 32768) && (ntc_rg33_e - ntc_rg33 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg33_e - ntc_rg33 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg33:
; ============================================================
; function fileowns (normal mode)
; ============================================================

p_hyp_fileowns:

			; Hyp.cls 6088: FileOwns = (fin = slot) Or (fout = slot)
			dw kw_cpeqvv, var_hyp_fin, var_hyp_fileowns_slot
			dw kw_ftov, tmp0
			dw kw_cpeqvv, var_hyp_fout, var_hyp_fileowns_slot
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, var_hyp_fileowns_fileowns
			dw p_hyp_fileowns_r

ntc_rg33_e:
			IF ($ < 32768) && (ntc_rg34_e - ntc_rg34 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg34_e - ntc_rg34 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg34:
; ============================================================
; sub fileshut (normal mode)
; ============================================================

p_hyp_fileshut:

			; Hyp.cls 6093: #asm
			dw asm_1_6093_n
			dw p_hyp_fileshut_r

ntc_rg34_e:
			IF ($ < 32768) && (ntc_rg35_e - ntc_rg35 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg35_e - ntc_rg35 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg35:
; ============================================================
; sub svcvars (normal mode)
; ============================================================

p_hyp_svcvars:

			; Hyp.cls 6171: svst = vst : svsg = vsg : svns = vns : svfr = vfr : svdp = vdp
			dw kw_vtov, var_hyp_svcvars_vst, var_hyp_svst
			dw kw_vtov, var_hyp_svcvars_vsg, var_hyp_svsg
			dw kw_vtov, var_hyp_svcvars_vns, var_hyp_svns
			dw kw_vtov, var_hyp_svcvars_vfr, var_hyp_svfr
			dw kw_vtov, var_hyp_svcvars_vdp, var_hyp_svdp
			dw p_hyp_svcvars_r

ntc_rg35_e:
			IF ($ < 32768) && (ntc_rg36_e - ntc_rg36 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg36_e - ntc_rg36 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg36:
; ============================================================
; sub bootdrive (normal mode)
; ============================================================

p_hyp_bootdrive:

			; Hyp.cls 6176: svbd = d : svdv = vdv                         ' (and the slots' drives, dv(): 20/7)
			dw kw_vtov, var_hyp_bootdrive_d, var_hyp_svbd
			dw kw_vtov, var_hyp_bootdrive_vdv, var_hyp_svdv
			dw p_hyp_bootdrive_r

ntc_rg36_e:
			IF ($ < 32768) && (ntc_rg37_e - ntc_rg37 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg37_e - ntc_rg37 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg37:
; ============================================================
; function svc (normal mode)
; ============================================================

p_hyp_svc:

			; Hyp.cls 6183: #asm
			dw asm_1_6183_n
			dw p_hyp_svc_r

ntc_rg37_e:
			IF ($ < 32768) && (ntc_rg38_e - ntc_rg38 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg38_e - ntc_rg38 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg38:
; ============================================================
; function drive (normal mode)
; ============================================================

p_hyp_drive:

			; Hyp.cls 9364: #asm
			dw asm_1_9364_n
			dw p_hyp_drive_r

ntc_rg38_e:
			IF ($ < 32768) && (ntc_rg39_e - ntc_rg39 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg39_e - ntc_rg39 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg39:
; ============================================================
; sub speed (normal mode)
; ============================================================

p_hot_speed:

			; Hot.cls 24: If f < 1 Then f = 1
			dw kw_scpltvl, var_hot_speed_f, 1
			dw kw_goto_iffalse_n, if75_1
			dw kw_ltov, 1, var_hot_speed_f
if75_1:

			; Hot.cls 25: If f > 40 Then f = 40
			dw kw_scpgtvl, var_hot_speed_f, 40
			dw kw_goto_iffalse_n, if76_1
			dw kw_ltov, 40, var_hot_speed_f
if76_1:

			; Hot.cls 26: dbl = DOUBLE * f
			dw kw_mulvl, var_hot_speed_f, 15, var_hot_dbl
			dw p_hot_speed_r

ntc_rg39_e:
			IF ($ < 32768) && (ntc_rg40_e - ntc_rg40 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg40_e - ntc_rg40 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg40:
; ============================================================
; sub slots (normal mode)
; ============================================================

p_hot_slots:

			; Hot.cls 30: ns = n
			dw kw_vtov, var_hot_slots_n, var_hot_ns
			dw p_hot_slots_r

ntc_rg40_e:
			IF ($ < 32768) && (ntc_rg41_e - ntc_rg41 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg41_e - ntc_rg41 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg41:
; ============================================================
; sub tick (normal mode)
; ============================================================

p_hot_tick:

			; Hot.cls 34: Dim k As Integer

			; Hot.cls 44: k = Chord()
			dw fn_hot_chord, var_hot_tick_k

			; Hot.cls 45: ctl = (k <> 0)
			dw kw_cpnevl, var_hot_tick_k, 0
			dw kw_ftov, var_hot_ctl

			; Hot.cls 46: tk = 1
			dw kw_ltov, 1, var_hot_tk

			; Hot.cls 47: If k <> kk Then kk = k : k = 0                ' (the first read of a chord: not yet)
			dw kw_cpnevv, var_hot_tick_k, var_hot_kk
			dw kw_goto_iffalse_n, if77_1
			dw kw_vtov, var_hot_tick_k, var_hot_kk
			dw kw_ztov, var_hot_tick_k
if77_1:

			; Hot.cls 64: If k <> 0 And k <> last Then
			dw kw_cpnevl, var_hot_tick_k, 0
			dw kw_ftov, tmp6
			dw kw_cpnevv, var_hot_tick_k, var_hot_last
			dw kw_ftov, tmp7
			dw kw_andvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if78_1

			; Hot.cls 67: If k = TOPKEY Then
			dw kw_cpeqvl, var_hot_tick_k, 99
			dw kw_goto_iffalse_n, if79_1

			; Hot.cls 71: If one <> 0 Then one = 0
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if80_1
			dw kw_ztov, var_hot_one
if80_1:

			; Hot.cls 72: pend = k                          ' at once (no double taps to wait for)
			dw kw_vtov, var_hot_tick_k, var_hot_pend

			; Hot.cls 73: ElseIf one = k Then
			dw if79_e_go
if79_1:
			dw kw_cpeqvv, var_hot_one, var_hot_tick_k
			dw kw_goto_iffalse_n, if79_2

			; Hot.cls 74: one = 0
			dw kw_ztov, var_hot_one

			; Hot.cls 75: If k + 10 <= ns Then pend = k + 10 Else pend = k  ' the second press: slot 11-20
			dw kw_addl, var_hot_tick_k, 10, tmp6
			dw kw_scplevv, tmp6, var_hot_ns
			dw kw_goto_iffalse_n, if81_1
			dw kw_addl, var_hot_tick_k, 10, var_hot_pend
			dw if79_e_go
if81_1:
			dw kw_vtov, var_hot_tick_k, var_hot_pend
if81_e:

			; Hot.cls 76: Else
			dw if79_e_go
if79_2:

			; Hot.cls 77: If one <> 0 Then pend = one       ' another number: the waiting one counts now
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if82_1
			dw kw_vtov, var_hot_one, var_hot_pend
if82_1:

			; Hot.cls 78: one = k : age = 0
			dw kw_vtov, var_hot_tick_k, var_hot_one
			dw kw_ztov, var_hot_age

			; Hot.cls 79: End If
if79_e:

			; Hot.cls 80: End If
if78_1:

			; Hot.cls 81: If one <> 0 Then
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if83_1

			; Hot.cls 82: age = age + 1
			dw kw_inc, var_hot_age

			; Hot.cls 83: If dbl = 0 Then dbl = DOUBLE
			dw kw_cpeqvl, var_hot_dbl, 0
			dw kw_goto_iffalse_n, if84_1
			dw kw_ltov, 15, var_hot_dbl
if84_1:

			; Hot.cls 84: If age > dbl Or ctl = 0 Then pend = one : one = 0       ' no second press (or Control let go)
			dw kw_scpgtvv, var_hot_age, var_hot_dbl
			dw kw_ftov, tmp6
			dw kw_cpeqvl, var_hot_ctl, 0
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if85_1
			dw kw_vtov, var_hot_one, var_hot_pend
			dw kw_ztov, var_hot_one
if85_1:

			; Hot.cls 85: End If
if83_1:

			; Hot.cls 86: last = k
			dw kw_vtov, var_hot_tick_k, var_hot_last
			dw p_hot_tick_r

ntc_rg41_e:
			IF ($ < 32768) && (ntc_rg42_e - ntc_rg42 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg42_e - ntc_rg42 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg42:
; ============================================================
; sub poll (normal mode)
; ============================================================

p_hot_poll:

			; Hot.cls 100: Dim r As Integer

			; Hot.cls 101: #asm
			dw asm_4_101_n

			; Hot.cls 120: If r < rl Then                                ' a new frame
			dw kw_scpltvv, var_hot_poll_r, var_hot_rl
			dw kw_goto_iffalse_n, if86_1

			; Hot.cls 121: If tk = 0 Then Tick                         ' (no tick came in the last one)
			dw kw_cpeqvl, var_hot_tk, 0
			dw kw_goto_iffalse_n, if87_1
			dw p_hot_tick_c
if87_1:

			; Hot.cls 122: tk = 0
			dw kw_ztov, var_hot_tk

			; Hot.cls 123: End If
if86_1:

			; Hot.cls 124: rl = r
			dw kw_vtov, var_hot_poll_r, var_hot_rl
			dw p_hot_poll_r

ntc_rg42_e:
			IF ($ < 32768) && (ntc_rg43_e - ntc_rg43 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg43_e - ntc_rg43 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg43:
; ============================================================
; function take (normal mode)
; ============================================================

p_hot_take:

			; Hot.cls 167: Take = pend
			dw kw_vtov, var_hot_pend, var_hot_take_take

			; Hot.cls 168: pend = 0
			dw kw_ztov, var_hot_pend
			dw p_hot_take_r

ntc_rg43_e:
			IF ($ < 32768) && (ntc_rg44_e - ntc_rg44 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg44_e - ntc_rg44 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg44:
; ============================================================
; function control (normal mode)
; ============================================================

p_hot_control:

			; Hot.cls 173: Control = ctl
			dw kw_vtov, var_hot_ctl, var_hot_control_control
			dw p_hot_control_r

ntc_rg44_e:
			IF ($ < 32768) && (ntc_rg45_e - ntc_rg45 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg45_e - ntc_rg45 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg45:
; ============================================================
; function held (normal mode)
; ============================================================

p_hot_held:

			; Hot.cls 179: Held = last
			dw kw_vtov, var_hot_last, var_hot_held_held
			dw p_hot_held_r

ntc_rg45_e:
			IF ($ < 32768) && (ntc_rg46_e - ntc_rg46 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg46_e - ntc_rg46 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg46:
; ============================================================
; function bankpage (normal mode)
; ============================================================

p_memory_bankpage:

			; Memory.cls 449: BankPage = 4 * bank - 2 + n
			dw kw_4x, var_memory_bankpage_bank, tmp1
			dw kw_addl, tmp1, -2, tmp1
			dw kw_add, tmp1, var_memory_bankpage_n, var_memory_bankpage_bankpage
			dw p_memory_bankpage_r

ntc_rg46_e:
			IF ($ < 32768) && (ntc_rg47_e - ntc_rg47 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg47_e - ntc_rg47 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg47:
; ============================================================
; Jump stubs (code, ROMable)
;   label_go: GOTO label
;   label_gs: GOSUB label, return point -> label_rs (RAM)
;   label_rt: RETURN from label
;   p_name_c: call a procedure, p_name_r: end of it
;   turbo mode ends with ret, normal mode with jp ntc_xn
; ============================================================

do6_t_go:			ld sp, do6_t
			jp ntc_xn
do12_t_go:			ld sp, do12_t
			jp ntc_xn
ch21_e_go:			ld sp, ch21_e
			jp ntc_xn
do19_e_go:			ld sp, do19_e
			jp ntc_xn
do19_t_go:			ld sp, do19_t
			jp ntc_xn
sel18_e_go:			ld sp, sel18_e
			jp ntc_xn
ch40_e_go:			ld sp, ch40_e
			jp ntc_xn
if41_e_go:			ld sp, if41_e
			jp ntc_xn
sel42_e_go:			ld sp, sel42_e
			jp ntc_xn
if59_e_go:			ld sp, if59_e
			jp ntc_xn
if79_e_go:			ld sp, if79_e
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
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_kshow_n), de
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
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_quit_n), de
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
			ld (var_owncall_q), hl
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
			ld de, var_storesize_t		; (the block of 2 parameters)
			ldi
			ldi
			pop hl			; kb
			ldi
			ldi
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
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_slotkeep_t), de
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
p_hyp_zxfont_c:		; call zxfont (normal)
			ld hl, 0
			ld (var_hyp_zxfont_zxfont), hl
			ld (p_hyp_zxfont_rs), sp
			ld sp, p_hyp_zxfont
			jp ntc_xn
p_hyp_zxfont_r:		; end of zxfont
			ld sp, (p_hyp_zxfont_rs)
			jp ntc_xn
p_hyp_tiles_c:		; call tiles (normal)
			pop hl			; src
			ld de, var_hyp_tiles_src		; (the block of 3 parameters)
			ldi
			ldi
			pop hl			; off
			ldi
			ldi
			pop hl			; n
			ldi
			ldi
			ld (p_hyp_tiles_rs), sp
			ld sp, p_hyp_tiles
			jp ntc_xn
p_hyp_tiles_r:		; end of tiles
			ld sp, (p_hyp_tiles_rs)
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
			ld e, (hl)
			inc hl
			ld d, (hl)
			ld (var_hot_slots_n), de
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
p_hot_poll_c:		; call poll (normal)
			ld hl, 0
			ld (var_hot_poll_r), hl
			ld (p_hot_poll_rs), sp
			ld sp, p_hot_poll
			jp ntc_xn
p_hot_poll_r:		; end of poll
			ld sp, (p_hot_poll_rs)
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

ntc_rg47_e:
			IF ($ < 32768) && (ntc_rg48_e - ntc_rg48 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg48_e - ntc_rg48 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg48:
; ============================================================
; Inline assembly (#asm ... #endasm)
; ============================================================

asm_0_79_n:		; #asm, Main.bas line 79 (normal)
    IFDEF NTC_ZXN		; Main.bas 80
            ld (ntc_ip), sp        ; (SP is the thread: the real stack for the call) [81]
            ld sp, (ntc_csp)		; Main.bas 82
            call gfx_on            ; zxn: Layer 2 on under the tilemap (graphics later; the text is the tilemap) [83]
            ; the background CPC blue: with Layer 2 on the tilemap's paper is see-through and
            ; Layer 2's cleared colour (its palette's index 0) is what shows - that index the CPC's
            ; blue (9-bit RGB 0 0 4: #44 takes RRRGGGBB then the blue's low bit), as gfx_on does
            ; its registers (gfx_nr: A = the register, E = the value); the tilemap's palette back after
            ld hl, asm_0_79_n_l2blue		; Main.bas 88
            ld d, 5		; Main.bas 89
asm_0_79_n_l2bl:       ld a, (hl)		; Main.bas 90
            inc hl		; Main.bas 91
            ld e, (hl)		; Main.bas 92
            inc hl		; Main.bas 93
            call gfx_nr		; Main.bas 94
            dec d		; Main.bas 95
            jr nz, asm_0_79_n_l2bl		; Main.bas 96
            jr asm_0_79_n_l2bdone		; Main.bas 97
asm_0_79_n_l2blue:     db #43, #10, #40, 0, #44, #02, #44, 0, #43, #30		; Main.bas 98
asm_0_79_n_l2bdone:		; Main.bas 99
            call ntc_zxn_inthold   ; the line interrupt held until taken (the Next's interrupt controller, [100]
            ld sp, (ntc_ip)        ; core 3.02+): a slot computing with interrupts off between keywords [101]
    ENDIF                          ; can't miss a tick - the keys, the slices, the ports stay live [102]
			ret			; end of #asm

fn_tickpoll:		; sub tickpoll (asm keyword), Main.bas line 418
            ld (ntc_ip), sp		; Main.bas 419
            ld sp, (ntc_csp)		; Main.bas 420
            call ntc_zxn_tickpoll		; Main.bas 421
            ld sp, (ntc_ip)		; Main.bas 422
			ret			; end of #asm

fn_kin:		; sub kin (asm keyword), Main.bas line 429
            ld (var_ksp), sp          ; (the real stack: the Next's window is a call) [430]
            ld sp, (ntc_csp)		; Main.bas 431
            ld bc, (var_kwp)          ; the kernel's page 3 in the window: its #EE00 at #6E00 [432]
    IFDEF NTC_ZXN		; Main.bas 433
            call nxt_win		; Main.bas 434
    ELSE		; Main.bas 435
            out (c), c		; Main.bas 436
    ENDIF		; Main.bas 437
            ld hl, 60928 - #8000		; Main.bas 438
            ld de, arr_kw		; Main.bas 439
            ld bc, 32		; Main.bas 440
            ldir		; Main.bas 441
            ld bc, (ntc_rampt)      ; the page that was in the window back [442]
    IFDEF NTC_ZXN		; Main.bas 443
            call nxt_win		; Main.bas 444
    ELSE		; Main.bas 445
            out (c), c		; Main.bas 446
    ENDIF		; Main.bas 447
            ld sp, (var_ksp)		; Main.bas 448
			ret			; end of #asm

fn_kout:		; sub kout (asm keyword), Main.bas line 454
            ld (var_ksp), sp		; Main.bas 455
            ld sp, (ntc_csp)		; Main.bas 456
            ld bc, (var_kwp)		; Main.bas 457
    IFDEF NTC_ZXN		; Main.bas 458
            call nxt_win		; Main.bas 459
    ELSE		; Main.bas 460
            out (c), c		; Main.bas 461
    ENDIF		; Main.bas 462
            ld hl, arr_kw + 16		; Main.bas 463
            ld de, 60928 - #8000 + 16		; Main.bas 464
            ld bc, 16		; Main.bas 465
            ldir		; Main.bas 466
            ld bc, (ntc_rampt)		; Main.bas 467
    IFDEF NTC_ZXN		; Main.bas 468
            call nxt_win		; Main.bas 469
    ELSE		; Main.bas 470
            out (c), c		; Main.bas 471
    ENDIF		; Main.bas 472
            ld sp, (var_ksp)		; Main.bas 473
			ret			; end of #asm

asm_0_479_n:		; #asm, Main.bas line 479 (normal)
            ld (var_ksp), sp		; Main.bas 480
            ld sp, (ntc_csp)		; Main.bas 481
            ld bc, (var_kwp)		; Main.bas 482
    IFDEF NTC_ZXN		; Main.bas 483
            call nxt_win		; Main.bas 484
    ELSE		; Main.bas 485
            out (c), c		; Main.bas 486
    ENDIF		; Main.bas 487
            ld hl, 60928 - #8000 + 32		; Main.bas 488
            ld de, (var_kdin_p)		; Main.bas 489
            ld bc, (var_kdin_n)		; Main.bas 490
            ld a, b		; Main.bas 491
            or c		; Main.bas 492
            jr z, asm_0_479_n_kdi_none		; Main.bas 493
            ldir		; Main.bas 494
asm_0_479_n_kdi_none:		; Main.bas 495
            xor a		; Main.bas 496
            ld (de), a		; Main.bas 497
            ld bc, (ntc_rampt)		; Main.bas 498
    IFDEF NTC_ZXN		; Main.bas 499
            call nxt_win		; Main.bas 500
    ELSE		; Main.bas 501
            out (c), c		; Main.bas 502
    ENDIF		; Main.bas 503
            ld sp, (var_ksp)		; Main.bas 504
			ret			; end of #asm

asm_0_510_n:		; #asm, Main.bas line 510 (normal)
            ld (var_ksp), sp		; Main.bas 511
            ld sp, (ntc_csp)		; Main.bas 512
            ld bc, (var_kwp)		; Main.bas 513
    IFDEF NTC_ZXN		; Main.bas 514
            call nxt_win		; Main.bas 515
    ELSE		; Main.bas 516
            out (c), c		; Main.bas 517
    ENDIF		; Main.bas 518
            ld hl, (var_kdout_p)		; Main.bas 519
            ld de, 60928 - #8000 + 32		; Main.bas 520
            ld bc, (var_kdout_n)		; Main.bas 521
            ld a, b		; Main.bas 522
            or c		; Main.bas 523
            jr z, asm_0_510_n_kdo_none		; Main.bas 524
            ldir		; Main.bas 525
asm_0_510_n_kdo_none:		; Main.bas 526
            ld bc, (ntc_rampt)		; Main.bas 527
    IFDEF NTC_ZXN		; Main.bas 528
            call nxt_win		; Main.bas 529
    ELSE		; Main.bas 530
            out (c), c		; Main.bas 531
    ENDIF		; Main.bas 532
            ld sp, (var_ksp)		; Main.bas 533
			ret			; end of #asm

asm_0_721_n:		; #asm, Main.bas line 721 (normal)
            ld a, (var_far_t)		; Main.bas 722
            add a, a		; Main.bas 723
            add a, a                ; t * 4 [724]
            ld e, a		; Main.bas 725
            ld a, (var_far_a + 1)		; Main.bas 726
            rlca		; Main.bas 727
            rlca		; Main.bas 728
            and 3                   ; + the address's 16K page [729]
            add a, e		; Main.bas 730
            ld e, a		; Main.bas 731
            ld d, 0		; Main.bas 732
            ld hl, arr_bpg		; Main.bas 733
            add hl, de		; Main.bas 734
            add hl, de		; Main.bas 735
            ld c, (hl)		; Main.bas 736
            inc hl		; Main.bas 737
            ld b, (hl)              ; BC = the page [738]
            ld hl, (var_far_a)		; Main.bas 739
            ld a, h		; Main.bas 740
            and #3F		; Main.bas 741
            or #40		; Main.bas 742
            ld h, a                 ; HL = #4000 + the low 14 bits [743]
            ld (var_far_far), hl		; Main.bas 744
            ld (var_far_far + 2), bc		; Main.bas 745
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
            ld de, (ntc_rampt)      ; (zxn: the Next's setting is shaped as the CPC's - B = ZXN_SETB, C = the [108]
            ld a, e                 ; 64K bank's ordinal * 8 + 4 + page - so this arithmetic holds there too) [109]
            and #F8		; Hyp.cls 110
            or 2		; Hyp.cls 111
            ld e, a		; Hyp.cls 112
            pop hl		; Hyp.cls 113
            ld (hl), e		; Hyp.cls 114
            inc hl		; Hyp.cls 115
            ld (hl), d		; Hyp.cls 116
			ret			; end of #asm

asm_1_125_n:		; #asm, Hyp.cls line 125 (normal)
            ld hl, ntc_zxfont		; Hyp.cls 126
            ld (var_hyp_zxfont_zxfont), hl		; Hyp.cls 127
			ret			; end of #asm

asm_1_135_n:		; #asm, Hyp.cls line 135 (normal)
            ld a, i                 ; (P/V = IFF2: kept in a byte - SP here is the thread, no push) [136]
            ld a, 0		; Hyp.cls 137
            jp po, asm_1_135_n_tl_s		; Hyp.cls 138
            inc a		; Hyp.cls 139
asm_1_135_n_tl_s:       ld (asm_1_135_n_tl_iff), a		; Hyp.cls 140
            di		; Hyp.cls 141
            ld bc, #243B		; Hyp.cls 142
            ld a, #52		; Hyp.cls 143
            out (c), a		; Hyp.cls 144
            inc b		; Hyp.cls 145
            in a, (c)		; Hyp.cls 146
            ld (asm_1_135_n_tl_old), a          ; slot 2's page now [147]
            ld a, 11		; Hyp.cls 148
            out (c), a              ; bank 5's upper 8K at #4000 [149]
            ld hl, (var_hyp_tiles_off)		; Hyp.cls 150
            ld de, #4C00		; Hyp.cls 151
            add hl, de		; Hyp.cls 152
            ex de, hl               ; DE = #4C00 + off [153]
            ld hl, (var_hyp_tiles_src)		; Hyp.cls 154
            ld bc, (var_hyp_tiles_n)		; Hyp.cls 155
            ldir		; Hyp.cls 156
            ld bc, #243B		; Hyp.cls 157
            ld a, #52		; Hyp.cls 158
            out (c), a		; Hyp.cls 159
            inc b		; Hyp.cls 160
            ld a, (asm_1_135_n_tl_old)		; Hyp.cls 161
            out (c), a              ; slot 2's own page back [162]
            ld a, (asm_1_135_n_tl_iff)		; Hyp.cls 163
            or a		; Hyp.cls 164
            jr z, asm_1_135_n_tl_end		; Hyp.cls 165
            ei		; Hyp.cls 166
            jr asm_1_135_n_tl_end		; Hyp.cls 167
asm_1_135_n_tl_old:     db 0		; Hyp.cls 168
asm_1_135_n_tl_iff:     db 0		; Hyp.cls 169
asm_1_135_n_tl_end:		; Hyp.cls 170
			ret			; end of #asm

fn_hyp_farptr:		; function farptr (asm keyword), Hyp.cls line 175
            pop hl		; Hyp.cls 176
            ld c, (hl)		; Hyp.cls 177
            inc hl		; Hyp.cls 178
            ld b, (hl)              ; BC = page [179]
            pop hl		; Hyp.cls 180
            ld e, (hl)		; Hyp.cls 181
            inc hl		; Hyp.cls 182
            ld a, (hl)		; Hyp.cls 183
            and #3F		; Hyp.cls 184
            or #40		; Hyp.cls 185
            ld d, a                 ; DE = #4000 + the address's low 14 bits [186]
            pop hl		; Hyp.cls 187
            ld (hl), e		; Hyp.cls 188
            inc hl		; Hyp.cls 189
            ld (hl), d		; Hyp.cls 190
            inc hl		; Hyp.cls 191
            ld (hl), c		; Hyp.cls 192
            inc hl		; Hyp.cls 193
            ld (hl), b		; Hyp.cls 194
			ret			; end of #asm

fn_hyp_fontinit:		; sub fontinit (asm keyword), Hyp.cls line 228
    IFDEF NTC_ZXN		; Hyp.cls 229
            ret                     ; ZX Next: the tilemap renders char codes via its own tiles; [230]
                                    ; no CPC font needed, and #F300 would clobber the tiles
    ELSE		; Hyp.cls 232
            ld (var_hyp_hsp), sp		; Hyp.cls 233
            ld sp, (ntc_csp)		; Hyp.cls 234
            ld bc, (var_hyp_hps)		; Hyp.cls 235
            out (c), c		; Hyp.cls 236
            ld de, 32               ; D = 0: a table, E = its first character [237]
            ld hl, #4000 + 4096		; Hyp.cls 238
            call #BBAB              ; TXT SET M TABLE (the matrices from 32 on, copied there) [239]
            di		; Hyp.cls 240
            ld de, #FF00            ; D <> 0: no table of its own any more [241]
            call #BBAB		; Hyp.cls 242
            di		; Hyp.cls 243
            ld bc, (ntc_rampt)		; Hyp.cls 244
            out (c), c		; Hyp.cls 245
            ld sp, (var_hyp_hsp)		; Hyp.cls 246
    ENDIF		; Hyp.cls 247
			ret			; end of #asm

asm_1_443_n:		; #asm, Hyp.cls line 443 (normal)
; CN_SB 1: the scrollback (Shift + Up / Down: 48 rows a slot, kept in a 16K page Main gives - #If
; SCROLLBACK in Main.bas, set the two together). Off for now: 526 bytes of main RAM (2026-10-16)
asm_1_443_n_CN_SB:      equ 0		; Hyp.cls 446
            ld (var_hyp_hsp), sp		; Hyp.cls 447
            ld sp, (ntc_csp)		; Hyp.cls 448
            ld bc, (var_hyp_con_pg)		; Hyp.cls 449
    IFNDEF NTC_ZXN		; Hyp.cls 450
            out (c), c              ; the slot's page 3 at #4000: OBUF #7600, state #7682, page #7700 [451]
    ELSE		; Hyp.cls 452
            call nxt_win            ; zxn: the slot's page 3 (its setting or 7, as the CPC's) into the window via the MMU [453]
    ENDIF		; Hyp.cls 454
            IF asm_1_443_n_CN_SB		; Hyp.cls 455
            ld (asm_1_443_n_cn_pg), bc		; Hyp.cls 456
            ENDIF		; Hyp.cls 457
            xor a		; Hyp.cls 458
            ld (asm_1_443_n_cn_pv), a		; Hyp.cls 459
            ld a, (var_hyp_con_front)		; Hyp.cls 460
            ld (asm_1_443_n_cn_front), a		; Hyp.cls 461
            ld a, (#7687)           ; its columns and rows (MODE) [462]
            ld (asm_1_443_n_cn_c), a		; Hyp.cls 463
            ld a, (#7688)		; Hyp.cls 464
            ld (asm_1_443_n_cn_r), a		; Hyp.cls 465
            ld a, (var_hyp_ccu)           ; the cursor off first, whatever comes (it was on: cn_was) [466]
            ld (asm_1_443_n_cn_was), a		; Hyp.cls 467
            or a		; Hyp.cls 468
            call nz, asm_1_443_n_cn_cuxor		; Hyp.cls 469
            ld hl, (var_hyp_con_n)		; Hyp.cls 470
            bit 7, h		; Hyp.cls 471
            jp nz, asm_1_443_n_cn_neg		; Hyp.cls 472
            ld (asm_1_443_n_cn_left), hl		; Hyp.cls 473
            IF asm_1_443_n_CN_SB		; Hyp.cls 474
            ld a, (asm_1_443_n_cn_front)        ; in front and looking back (scrollback): the page again first [475]
            or a		; Hyp.cls 476
            jr z, asm_1_443_n_cn_live		; Hyp.cls 477
            ld a, (#7F26)		; Hyp.cls 478
            or a		; Hyp.cls 479
            jr z, asm_1_443_n_cn_live		; Hyp.cls 480
            xor a		; Hyp.cls 481
            ld (#7F26), a		; Hyp.cls 482
            call asm_1_443_n_cn_cls		; Hyp.cls 483
            call asm_1_443_n_cn_strip		; Hyp.cls 484
            call asm_1_443_n_cn_draw		; Hyp.cls 485
            ld hl, (asm_1_443_n_cn_left)		; Hyp.cls 486
asm_1_443_n_cn_live:		; Hyp.cls 487
            ENDIF		; Hyp.cls 488
            ld hl, (var_hyp_con_src)		; Hyp.cls 489
            ld a, h		; Hyp.cls 490
            or l		; Hyp.cls 491
            jr nz, asm_1_443_n_cn_src		; Hyp.cls 492
            ld hl, #7600            ; src 0: the characters the program collected (OBUF) [493]
asm_1_443_n_cn_src:		; Hyp.cls 494
            ld (asm_1_443_n_cn_ptr), hl		; Hyp.cls 495
asm_1_443_n_cn_lp:		; Hyp.cls 496
            ld hl, (asm_1_443_n_cn_left)		; Hyp.cls 497
            ld a, h		; Hyp.cls 498
            or l		; Hyp.cls 499
            jr z, asm_1_443_n_cn_done		; Hyp.cls 500
            dec hl		; Hyp.cls 501
            ld (asm_1_443_n_cn_left), hl		; Hyp.cls 502
            ld hl, (asm_1_443_n_cn_ptr)		; Hyp.cls 503
            ld a, (hl)		; Hyp.cls 504
            inc hl		; Hyp.cls 505
            ld (asm_1_443_n_cn_ptr), hl		; Hyp.cls 506
            call asm_1_443_n_cn_char		; Hyp.cls 507
            jr asm_1_443_n_cn_lp		; Hyp.cls 508
asm_1_443_n_cn_done:		; Hyp.cls 509
            ld bc, (ntc_rampt)      ; the window's page back [510]
    IFDEF NTC_ZXN		; Hyp.cls 511
            call nxt_win		; Hyp.cls 512
    ELSE		; Hyp.cls 513
            out (c), c		; Hyp.cls 514
    ENDIF		; Hyp.cls 515
            ld sp, (var_hyp_hsp)		; Hyp.cls 516
            jp asm_1_443_n_cn_end		; Hyp.cls 517

; n < 0: -1 the whole page to the screen (it was cleared: Show), not looking back any more; -2
; the scrollback (src: the key - #F4 Shift + Up a screen back, #F5 Shift + Down one on), drawn
asm_1_443_n_cn_neg:		; Hyp.cls 521
            ld a, l		; Hyp.cls 522
            cp #FD                  ; -3: the cursor flashes - on (it was off), an underline XORed [523]
            jr nz, asm_1_443_n_cn_neg1          ; where the next character goes; off (it was on: done above) [524]
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 525
            or a		; Hyp.cls 526
            jr z, asm_1_443_n_cn_done		; Hyp.cls 527
            ld a, (var_hyp_nta)           ; the network blink: advance it (0.5s) while there's traffic [528]
            or a		; Hyp.cls 529
            jr z, asm_1_443_n_cn_nt1		; Hyp.cls 530
            dec a		; Hyp.cls 531
            ld (var_hyp_nta), a		; Hyp.cls 532
            ld a, (var_hyp_ntb)		; Hyp.cls 533
            xor 1		; Hyp.cls 534
            ld (var_hyp_ntb), a		; Hyp.cls 535
asm_1_443_n_cn_nt1:		; Hyp.cls 536
            call asm_1_443_n_cn_net		; Hyp.cls 537
            ld a, (asm_1_443_n_cn_was)		; Hyp.cls 538
            or a		; Hyp.cls 539
            jr nz, asm_1_443_n_cn_done		; Hyp.cls 540
            ld a, (#7682)		; Hyp.cls 541
            ld d, a		; Hyp.cls 542
            ld a, (#7683)		; Hyp.cls 543
            ld e, a		; Hyp.cls 544
            call asm_1_443_n_cn_scr		; Hyp.cls 545
    IFNDEF NTC_ZXN		; Hyp.cls 546
            ld a, h		; Hyp.cls 547
            add a, #38              ; (its cell's last pixel line) [548]
            ld h, a		; Hyp.cls 549
    ENDIF		; Hyp.cls 550
            ld (asm_1_443_n_cn_ca), hl          ; zxn: cn_ca = the logical cell address as is [551]
            call asm_1_443_n_cn_cuxor		; Hyp.cls 552
            jr asm_1_443_n_cn_done		; Hyp.cls 553
asm_1_443_n_cn_neg1:		; Hyp.cls 554
            IF asm_1_443_n_CN_SB		; Hyp.cls 555
            inc hl		; Hyp.cls 556
            ld a, h		; Hyp.cls 557
            or l		; Hyp.cls 558
            jr nz, asm_1_443_n_cn_view		; Hyp.cls 559
            ld (#7F26), a		; Hyp.cls 560
            ENDIF		; Hyp.cls 561
asm_1_443_n_cn_show:		; Hyp.cls 562
            call asm_1_443_n_cn_strip		; Hyp.cls 563
            call asm_1_443_n_cn_draw		; Hyp.cls 564
            jr asm_1_443_n_cn_done		; Hyp.cls 565
            IF asm_1_443_n_CN_SB		; Hyp.cls 566
asm_1_443_n_cn_view:		; Hyp.cls 567
            ld a, (#7F21)           ; (no history page: nothing) [568]
            or a		; Hyp.cls 569
            jr z, asm_1_443_n_cn_done		; Hyp.cls 570
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 571
            dec a		; Hyp.cls 572
            ld b, a                 ; a screen: its rows - 1 [573]
            ld a, (var_hyp_con_src)		; Hyp.cls 574
            cp #F4		; Hyp.cls 575
            ld a, (#7F26)		; Hyp.cls 576
            jr nz, asm_1_443_n_cn_vw_dn		; Hyp.cls 577
            add a, b		; Hyp.cls 578
            ld hl, #7F25		; Hyp.cls 579
            cp (hl)		; Hyp.cls 580
            jr c, asm_1_443_n_cn_vw_set		; Hyp.cls 581
            ld a, (hl)              ; (not past the oldest row kept) [582]
            jr asm_1_443_n_cn_vw_set		; Hyp.cls 583
asm_1_443_n_cn_vw_dn:		; Hyp.cls 584
            sub b		; Hyp.cls 585
            jr nc, asm_1_443_n_cn_vw_set		; Hyp.cls 586
            xor a		; Hyp.cls 587
asm_1_443_n_cn_vw_set:		; Hyp.cls 588
            ld hl, #7F26		; Hyp.cls 589
            cp (hl)		; Hyp.cls 590
            jr z, asm_1_443_n_cn_done		; Hyp.cls 591
            ld (hl), a		; Hyp.cls 592
            call asm_1_443_n_cn_cls		; Hyp.cls 593
            jr asm_1_443_n_cn_show		; Hyp.cls 594

            ENDIF		; Hyp.cls 596

; the screen's rows: the page's - or, looking back (#FF26 rows), the history's first, then the
; page's. Row e shows line count + e - back of history + page (count the rows kept, #FF25)
asm_1_443_n_cn_draw:		; Hyp.cls 600
            ld e, 0		; Hyp.cls 601
            IF asm_1_443_n_CN_SB		; Hyp.cls 602
asm_1_443_n_cn_dr_row:		; Hyp.cls 603
            push de		; Hyp.cls 604
            ld a, (#7F25)		; Hyp.cls 605
            add a, e		; Hyp.cls 606
            ld hl, #7F26		; Hyp.cls 607
            sub (hl)                ; the line: count + e - back [608]
            ld hl, #7F25		; Hyp.cls 609
            sub (hl)		; Hyp.cls 610
            jr c, asm_1_443_n_cn_dr_h		; Hyp.cls 611
            call asm_1_443_n_cn_rowa            ; HL = row (line - count) of the page [612]
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 613
            jr asm_1_443_n_cn_dr_go		; Hyp.cls 614
asm_1_443_n_cn_dr_h:		; Hyp.cls 615
            add a, (hl)		; Hyp.cls 616
            call asm_1_443_n_cn_hget            ; HL = the history's row (copied in), 80 characters at most [617]
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 618
            cp asm_1_443_n_HW		; Hyp.cls 619
            jr c, asm_1_443_n_cn_dr_go		; Hyp.cls 620
            ld a, asm_1_443_n_HW		; Hyp.cls 621
asm_1_443_n_cn_dr_go:		; Hyp.cls 622
            ld b, a		; Hyp.cls 623
            pop de		; Hyp.cls 624
            push de		; Hyp.cls 625
            ld d, 0		; Hyp.cls 626
asm_1_443_n_cn_dr_col:		; Hyp.cls 627
            ld a, (hl)		; Hyp.cls 628
            inc hl		; Hyp.cls 629
            cp 33		; Hyp.cls 630
            jr c, asm_1_443_n_cn_dr_sk		; Hyp.cls 631
            push hl		; Hyp.cls 632
            push de		; Hyp.cls 633
            push bc		; Hyp.cls 634
            call asm_1_443_n_cn_glyph		; Hyp.cls 635
            pop bc		; Hyp.cls 636
            pop de		; Hyp.cls 637
            pop hl		; Hyp.cls 638
asm_1_443_n_cn_dr_sk:		; Hyp.cls 639
            inc d		; Hyp.cls 640
            djnz asm_1_443_n_cn_dr_col		; Hyp.cls 641
            pop de		; Hyp.cls 642
            inc e		; Hyp.cls 643
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 644
            dec a		; Hyp.cls 645
            cp e		; Hyp.cls 646
            jr nc, asm_1_443_n_cn_dr_row		; Hyp.cls 647
            ret		; Hyp.cls 648
            ELSE		; Hyp.cls 649
asm_1_443_n_cn_sh_row:                          ; (no scrollback: the page's rows as they are) [650]
            push de		; Hyp.cls 651
            ld a, e		; Hyp.cls 652
            call asm_1_443_n_cn_rowa            ; HL = row e of the page [653]
            pop de		; Hyp.cls 654
            ld d, 0		; Hyp.cls 655
asm_1_443_n_cn_sh_col:		; Hyp.cls 656
            ld a, (hl)		; Hyp.cls 657
            inc hl		; Hyp.cls 658
            cp 33		; Hyp.cls 659
            jr c, asm_1_443_n_cn_sh_skip		; Hyp.cls 660
            push hl		; Hyp.cls 661
            push de		; Hyp.cls 662
            call asm_1_443_n_cn_glyph		; Hyp.cls 663
            pop de		; Hyp.cls 664
            pop hl		; Hyp.cls 665
asm_1_443_n_cn_sh_skip:		; Hyp.cls 666
            inc d		; Hyp.cls 667
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 668
            dec a		; Hyp.cls 669
            cp d		; Hyp.cls 670
            jr nc, asm_1_443_n_cn_sh_col		; Hyp.cls 671
            inc e		; Hyp.cls 672
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 673
            dec a		; Hyp.cls 674
            cp e		; Hyp.cls 675
            jr nc, asm_1_443_n_cn_sh_row		; Hyp.cls 676
            ret		; Hyp.cls 677
            ENDIF		; Hyp.cls 678

            IF asm_1_443_n_CN_SB		; Hyp.cls 680
; the scrollback: each row that scrolls off the top of the page - its first HW characters - goes
; to the slot's history: HROWS rows (a ring) in a 16K page of its own that Main gave it (#FF20:
; its RAM setting, 0 none; #FF22 where in it; #FF24 the next row written, #FF25 how many, #FF26
; how far back the screen looks). Copied 8 bytes at a time through the stack - only the window
; changes, so no main RAM for a buffer
asm_1_443_n_HW:         equ 80		; Hyp.cls 686
asm_1_443_n_HROWS:      equ 48		; Hyp.cls 687
asm_1_443_n_cn_hput:                            ; HL = the row going (the page) [688]
            ld a, (#7F21)		; Hyp.cls 689
            or a		; Hyp.cls 690
            ret z		; Hyp.cls 691
            ld (asm_1_443_n_cn_hs), hl		; Hyp.cls 692
            ld hl, (asm_1_443_n_cn_pg)		; Hyp.cls 693
            ld (asm_1_443_n_cn_h1), hl		; Hyp.cls 694
            ld hl, (#7F20)		; Hyp.cls 695
            ld (asm_1_443_n_cn_h2), hl		; Hyp.cls 696
            ld a, (#7F24)		; Hyp.cls 697
            call asm_1_443_n_cn_haddr		; Hyp.cls 698
            ld (asm_1_443_n_cn_hd), hl		; Hyp.cls 699
            ld hl, #7F24            ; the next row on, one more kept [700]
            ld a, (hl)		; Hyp.cls 701
            inc a		; Hyp.cls 702
            cp asm_1_443_n_HROWS		; Hyp.cls 703
            jr c, asm_1_443_n_cn_hp_h		; Hyp.cls 704
            xor a		; Hyp.cls 705
asm_1_443_n_cn_hp_h:		; Hyp.cls 706
            ld (hl), a		; Hyp.cls 707
            inc hl		; Hyp.cls 708
            ld a, (hl)		; Hyp.cls 709
            cp asm_1_443_n_HROWS		; Hyp.cls 710
            jr nc, asm_1_443_n_cn_hcp		; Hyp.cls 711
            inc (hl)		; Hyp.cls 712
; cn_hcp: HW bytes from cn_hs in RAM setting cn_h1 to cn_hd in cn_h2, then the slot's page back
asm_1_443_n_cn_hcp:		; Hyp.cls 714
            ld a, asm_1_443_n_HW / 8		; Hyp.cls 715
asm_1_443_n_cn_hc_lp:		; Hyp.cls 716
            ld (asm_1_443_n_cn_hn), a		; Hyp.cls 717
            ld bc, (asm_1_443_n_cn_h1)		; Hyp.cls 718
    IFDEF NTC_ZXN		; Hyp.cls 719
            call nxt_win		; Hyp.cls 720
    ELSE		; Hyp.cls 721
            out (c), c		; Hyp.cls 722
    ENDIF		; Hyp.cls 723
            ld hl, (asm_1_443_n_cn_hs)		; Hyp.cls 724
            ld b, 4		; Hyp.cls 725
asm_1_443_n_cn_hc_in:		; Hyp.cls 726
            ld e, (hl)		; Hyp.cls 727
            inc hl		; Hyp.cls 728
            ld d, (hl)		; Hyp.cls 729
            inc hl		; Hyp.cls 730
            push de		; Hyp.cls 731
            djnz asm_1_443_n_cn_hc_in		; Hyp.cls 732
            ld (asm_1_443_n_cn_hs), hl		; Hyp.cls 733
            ld bc, (asm_1_443_n_cn_h2)		; Hyp.cls 734
    IFDEF NTC_ZXN		; Hyp.cls 735
            call nxt_win		; Hyp.cls 736
    ELSE		; Hyp.cls 737
            out (c), c		; Hyp.cls 738
    ENDIF		; Hyp.cls 739
            ld hl, (asm_1_443_n_cn_hd)		; Hyp.cls 740
            ld de, 8		; Hyp.cls 741
            add hl, de		; Hyp.cls 742
            ld (asm_1_443_n_cn_hd), hl		; Hyp.cls 743
            ld b, 4		; Hyp.cls 744
asm_1_443_n_cn_hc_out:		; Hyp.cls 745
            pop de		; Hyp.cls 746
            dec hl		; Hyp.cls 747
            ld (hl), d		; Hyp.cls 748
            dec hl		; Hyp.cls 749
            ld (hl), e		; Hyp.cls 750
            djnz asm_1_443_n_cn_hc_out		; Hyp.cls 751
            ld a, (asm_1_443_n_cn_hn)		; Hyp.cls 752
            dec a		; Hyp.cls 753
            jr nz, asm_1_443_n_cn_hc_lp		; Hyp.cls 754
            ld bc, (asm_1_443_n_cn_pg)		; Hyp.cls 755
    IFDEF NTC_ZXN		; Hyp.cls 756
            call nxt_win		; Hyp.cls 757
    ELSE		; Hyp.cls 758
            out (c), c		; Hyp.cls 759
    ENDIF		; Hyp.cls 760
            ret		; Hyp.cls 761
asm_1_443_n_cn_hget:                            ; A = a line of the history (0 the oldest kept): copied to [762]
            ld hl, #7F24            ; #FF30 in the slot's page (HL) [763]
            add a, (hl)		; Hyp.cls 764
            inc hl		; Hyp.cls 765
            sub (hl)		; Hyp.cls 766
            jr nc, asm_1_443_n_cn_hg_r		; Hyp.cls 767
            add a, asm_1_443_n_HROWS		; Hyp.cls 768
asm_1_443_n_cn_hg_r:		; Hyp.cls 769
            call asm_1_443_n_cn_haddr		; Hyp.cls 770
            ld (asm_1_443_n_cn_hs), hl		; Hyp.cls 771
            ld hl, (#7F20)		; Hyp.cls 772
            ld (asm_1_443_n_cn_h1), hl		; Hyp.cls 773
            ld hl, (asm_1_443_n_cn_pg)		; Hyp.cls 774
            ld (asm_1_443_n_cn_h2), hl		; Hyp.cls 775
            ld hl, #7F30		; Hyp.cls 776
            ld (asm_1_443_n_cn_hd), hl		; Hyp.cls 777
            call asm_1_443_n_cn_hcp		; Hyp.cls 778
            ld hl, #7F30		; Hyp.cls 779
            ret		; Hyp.cls 780
asm_1_443_n_cn_haddr:                           ; A = a history row: HL = its address in the history page [781]
            ld e, a		; Hyp.cls 782
            ld a, asm_1_443_n_HW		; Hyp.cls 783
            call asm_1_443_n_cn_mul		; Hyp.cls 784
            ld de, (#7F22)		; Hyp.cls 785
            add hl, de		; Hyp.cls 786
            ret		; Hyp.cls 787
; cn_cls: the screen cleared (written only: the Library: ROM build's keyword ROM may be over it)
asm_1_443_n_cn_cls:		; Hyp.cls 789
    IFDEF NTC_ZXN		; Hyp.cls 790
            ld hl, #E000            ; zxn: clear the tilemap (80 x 32 = #E000-#E9FF) to blank (space) [791]
            ld bc, 80 * 32		; Hyp.cls 792
asm_1_443_n_cn_cl_zx:		; Hyp.cls 793
            ld (hl), ' '		; Hyp.cls 794
            inc hl		; Hyp.cls 795
            dec bc		; Hyp.cls 796
            ld a, b		; Hyp.cls 797
            or c		; Hyp.cls 798
            jr nz, asm_1_443_n_cn_cl_zx		; Hyp.cls 799
            ret		; Hyp.cls 800
    ENDIF		; Hyp.cls 801
            ld hl, #C000		; Hyp.cls 802
            ld bc, #4000		; Hyp.cls 803
asm_1_443_n_cn_cl_lp:		; Hyp.cls 804
            ld (hl), 0		; Hyp.cls 805
            inc hl		; Hyp.cls 806
            dec bc		; Hyp.cls 807
            ld a, b		; Hyp.cls 808
            or c		; Hyp.cls 809
            jr nz, asm_1_443_n_cn_cl_lp		; Hyp.cls 810
            ret		; Hyp.cls 811
            ENDIF		; Hyp.cls 812

; cn_char: A = one character
asm_1_443_n_cn_char:		; Hyp.cls 815
            ld b, a		; Hyp.cls 816
            ld a, (#7685)           ; in an escape sequence? [817]
            or a		; Hyp.cls 818
            jr nz, asm_1_443_n_cn_esc0		; Hyp.cls 819
            ld a, b		; Hyp.cls 820
            cp 32		; Hyp.cls 821
            jp nc, asm_1_443_n_cn_print		; Hyp.cls 822
            ld hl, asm_1_443_n_cn_pv            ; a control code: the cursor may move (the pointers redone) [823]
            ld (hl), 0		; Hyp.cls 824
            cp 27		; Hyp.cls 825
            jr z, asm_1_443_n_cn_setesc		; Hyp.cls 826
            cp 13		; Hyp.cls 827
            jr z, asm_1_443_n_cn_cr		; Hyp.cls 828
            cp 10		; Hyp.cls 829
            jp z, asm_1_443_n_cn_nl		; Hyp.cls 830
            cp 9		; Hyp.cls 831
            jr z, asm_1_443_n_cn_tab		; Hyp.cls 832
            cp 8		; Hyp.cls 833
            ret nz                  ; other control codes: nothing [834]
            ld a, (#7682)           ; BS: back one (not past the start of the row) [835]
            or a		; Hyp.cls 836
            ret z		; Hyp.cls 837
            dec a		; Hyp.cls 838
            ld (#7682), a		; Hyp.cls 839
            ret		; Hyp.cls 840
asm_1_443_n_cn_tab:                             ; TAB: spaces to the next column of 8 [841]
            ld b, ' '		; Hyp.cls 842
            call asm_1_443_n_cn_print		; Hyp.cls 843
            ld a, (#7682)		; Hyp.cls 844
            and 7		; Hyp.cls 845
            jr nz, asm_1_443_n_cn_tab		; Hyp.cls 846
            ret		; Hyp.cls 847
asm_1_443_n_cn_setesc:		; Hyp.cls 848
            ld a, 1		; Hyp.cls 849
            ld (#7685), a		; Hyp.cls 850
            ret		; Hyp.cls 851
asm_1_443_n_cn_cr:		; Hyp.cls 852
            xor a		; Hyp.cls 853
            ld (#7682), a		; Hyp.cls 854
            ret		; Hyp.cls 855
asm_1_443_n_cn_esc0:		; Hyp.cls 856
            ld hl, asm_1_443_n_cn_pv		; Hyp.cls 857
            ld (hl), 0		; Hyp.cls 858
asm_1_443_n_cn_esc:		; Hyp.cls 859
            cp 1		; Hyp.cls 860
            jr nz, asm_1_443_n_cn_esc2		; Hyp.cls 861
            xor a                   ; ESC x [862]
            ld (#7685), a		; Hyp.cls 863
            ld a, b		; Hyp.cls 864
            cp 'E'		; Hyp.cls 865
            jp z, asm_1_443_n_cn_clear		; Hyp.cls 866
            cp 'H'		; Hyp.cls 867
            jr z, asm_1_443_n_cn_home		; Hyp.cls 868
            cp 'I'		; Hyp.cls 869
            jp z, asm_1_443_n_cn_rev		; Hyp.cls 870
            cp 'Y'		; Hyp.cls 871
            jr z, asm_1_443_n_cn_sety		; Hyp.cls 872
            cp 'A'		; Hyp.cls 873
            jr z, asm_1_443_n_cn_up		; Hyp.cls 874
            cp 'B'		; Hyp.cls 875
            jr z, asm_1_443_n_cn_down		; Hyp.cls 876
            cp 'C'		; Hyp.cls 877
            jr z, asm_1_443_n_cn_right		; Hyp.cls 878
            cp 'D'		; Hyp.cls 879
            jr z, asm_1_443_n_cn_lft		; Hyp.cls 880
            cp 'K'		; Hyp.cls 881
            jp z, asm_1_443_n_cn_eol		; Hyp.cls 882
            cp 'J'		; Hyp.cls 883
            jp z, asm_1_443_n_cn_eos		; Hyp.cls 884
            cp 'l'		; Hyp.cls 885
            jp z, asm_1_443_n_cn_eln		; Hyp.cls 886
            cp 'o'		; Hyp.cls 887
            jp z, asm_1_443_n_cn_sol		; Hyp.cls 888
            cp 'd'		; Hyp.cls 889
            jp z, asm_1_443_n_cn_sos		; Hyp.cls 890
            cp 'M'		; Hyp.cls 891
            jp z, asm_1_443_n_cn_dell		; Hyp.cls 892
            cp 'L'		; Hyp.cls 893
            jp z, asm_1_443_n_cn_insl		; Hyp.cls 894
            ret                     ; (the rest - e f j k p q ...: nothing) [895]
asm_1_443_n_cn_sety:		; Hyp.cls 896
            ld a, 2		; Hyp.cls 897
            ld (#7685), a		; Hyp.cls 898
            ret		; Hyp.cls 899
asm_1_443_n_cn_up:                              ; ESC A, B, C, D: up, down, right, left (not past the edge) [900]
            ld hl, #7683		; Hyp.cls 901
            jr asm_1_443_n_cn_dec		; Hyp.cls 902
asm_1_443_n_cn_lft:		; Hyp.cls 903
            ld hl, #7682		; Hyp.cls 904
asm_1_443_n_cn_dec:		; Hyp.cls 905
            ld a, (hl)		; Hyp.cls 906
            or a		; Hyp.cls 907
            ret z		; Hyp.cls 908
            dec (hl)		; Hyp.cls 909
            ret		; Hyp.cls 910
asm_1_443_n_cn_down:		; Hyp.cls 911
            ld de, #7683		; Hyp.cls 912
            ld hl, asm_1_443_n_cn_r		; Hyp.cls 913
            jr asm_1_443_n_cn_inc		; Hyp.cls 914
asm_1_443_n_cn_right:		; Hyp.cls 915
            ld de, #7682		; Hyp.cls 916
            ld hl, asm_1_443_n_cn_c		; Hyp.cls 917
asm_1_443_n_cn_inc:		; Hyp.cls 918
            ld a, (de)		; Hyp.cls 919
            inc a		; Hyp.cls 920
            cp (hl)		; Hyp.cls 921
            ret nc		; Hyp.cls 922
            ld (de), a		; Hyp.cls 923
            ret		; Hyp.cls 924
asm_1_443_n_cn_home:		; Hyp.cls 925
            xor a		; Hyp.cls 926
            ld (#7682), a		; Hyp.cls 927
            ld (#7683), a		; Hyp.cls 928
            ret		; Hyp.cls 929
asm_1_443_n_cn_esc2:		; Hyp.cls 930
            cp 2		; Hyp.cls 931
            jr nz, asm_1_443_n_cn_esc3		; Hyp.cls 932
            ld a, b                 ; ESC Y row [933]
            sub 32		; Hyp.cls 934
            ld (#7686), a		; Hyp.cls 935
            ld a, 3		; Hyp.cls 936
            ld (#7685), a		; Hyp.cls 937
            ret		; Hyp.cls 938
asm_1_443_n_cn_esc3:		; Hyp.cls 939
            xor a                   ; ESC Y row col [940]
            ld (#7685), a		; Hyp.cls 941
            ld a, b		; Hyp.cls 942
            sub 32		; Hyp.cls 943
            ld hl, asm_1_443_n_cn_c		; Hyp.cls 944
            cp (hl)		; Hyp.cls 945
            jr c, asm_1_443_n_cn_e3_col		; Hyp.cls 946
            xor a		; Hyp.cls 947
asm_1_443_n_cn_e3_col:		; Hyp.cls 948
            ld (#7682), a		; Hyp.cls 949
            ld a, (#7686)		; Hyp.cls 950
            ld hl, asm_1_443_n_cn_r		; Hyp.cls 951
            cp (hl)		; Hyp.cls 952
            jr c, asm_1_443_n_cn_e3_row		; Hyp.cls 953
            xor a		; Hyp.cls 954
asm_1_443_n_cn_e3_row:		; Hyp.cls 955
            ld (#7683), a		; Hyp.cls 956
            ret		; Hyp.cls 957

; a printable character (B): into the page, on the screen if in front, the column on. The page
; and screen pointers are worked out at the first character after the cursor moved (cn_pv 0),
; then just stepped on - a run of characters costs the 8 screen bytes each, not a sum each
asm_1_443_n_cn_print:		; Hyp.cls 962
            ld a, (asm_1_443_n_cn_pv)		; Hyp.cls 963
            or a		; Hyp.cls 964
            jr nz, asm_1_443_n_cn_pr_have		; Hyp.cls 965
            ld a, (#7683)		; Hyp.cls 966
            call asm_1_443_n_cn_rowa		; Hyp.cls 967
            ld a, (#7682)		; Hyp.cls 968
            ld e, a		; Hyp.cls 969
            ld d, 0		; Hyp.cls 970
            add hl, de		; Hyp.cls 971
            ld (asm_1_443_n_cn_pp), hl		; Hyp.cls 972
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 973
            or a		; Hyp.cls 974
            jr z, asm_1_443_n_cn_pr_set		; Hyp.cls 975
            ld a, (#7682)		; Hyp.cls 976
            ld d, a		; Hyp.cls 977
            ld a, (#7683)		; Hyp.cls 978
            ld e, a		; Hyp.cls 979
            push bc                 ; (B: the character) [980]
            call asm_1_443_n_cn_scr		; Hyp.cls 981
            pop bc		; Hyp.cls 982
            ld (asm_1_443_n_cn_sp), hl		; Hyp.cls 983
asm_1_443_n_cn_pr_set:		; Hyp.cls 984
            ld a, 1		; Hyp.cls 985
            ld (asm_1_443_n_cn_pv), a		; Hyp.cls 986
asm_1_443_n_cn_pr_have:		; Hyp.cls 987
            ld hl, (asm_1_443_n_cn_pp)          ; the page [988]
            ld (hl), b		; Hyp.cls 989
            inc hl		; Hyp.cls 990
            ld (asm_1_443_n_cn_pp), hl		; Hyp.cls 991
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 992
            or a		; Hyp.cls 993
            jr z, asm_1_443_n_cn_pr_adv		; Hyp.cls 994
            ld hl, (asm_1_443_n_cn_sp)          ; the screen [995]
            push hl		; Hyp.cls 996
            ld a, b		; Hyp.cls 997
            call asm_1_443_n_cn_glyph8		; Hyp.cls 998
            pop hl		; Hyp.cls 999
            call asm_1_443_n_cn_next		; Hyp.cls 1000
            ld (asm_1_443_n_cn_sp), hl		; Hyp.cls 1001
asm_1_443_n_cn_pr_adv:		; Hyp.cls 1002
            ld hl, #7682		; Hyp.cls 1003
            inc (hl)		; Hyp.cls 1004
            ld a, (hl)		; Hyp.cls 1005
            ld hl, asm_1_443_n_cn_c		; Hyp.cls 1006
            cp (hl)		; Hyp.cls 1007
            ret c		; Hyp.cls 1008
            xor a                   ; past the last column: the next row [1009]
            ld (#7682), a		; Hyp.cls 1010
            ld (asm_1_443_n_cn_pv), a		; Hyp.cls 1011
; a line feed: the next row, or the page (and the screen) scroll
asm_1_443_n_cn_nl:		; Hyp.cls 1013
            ld a, (#7683)		; Hyp.cls 1014
            inc a		; Hyp.cls 1015
            ld hl, asm_1_443_n_cn_r		; Hyp.cls 1016
            cp (hl)		; Hyp.cls 1017
            jr nc, asm_1_443_n_cn_scroll		; Hyp.cls 1018
            ld (#7683), a		; Hyp.cls 1019
            ret		; Hyp.cls 1020
asm_1_443_n_cn_scroll:		; Hyp.cls 1021
            ld a, (#7684)           ; the ring's top row moves on (no copy) [1022]
            inc a		; Hyp.cls 1023
            cp (hl)		; Hyp.cls 1024
            jr c, asm_1_443_n_cn_sc_top		; Hyp.cls 1025
            xor a		; Hyp.cls 1026
asm_1_443_n_cn_sc_top:		; Hyp.cls 1027
            ld (#7684), a		; Hyp.cls 1028
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 1029
            dec a		; Hyp.cls 1030
            call asm_1_443_n_cn_rowa            ; the new last row cleared (the old top row: kept first) [1031]
            IF asm_1_443_n_CN_SB		; Hyp.cls 1032
            push hl		; Hyp.cls 1033
            call asm_1_443_n_cn_hput		; Hyp.cls 1034
            pop hl		; Hyp.cls 1035
            ENDIF		; Hyp.cls 1036
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1037
            ld b, a		; Hyp.cls 1038
asm_1_443_n_cn_sc_cl:		; Hyp.cls 1039
            ld (hl), ' '		; Hyp.cls 1040
            inc hl		; Hyp.cls 1041
            djnz asm_1_443_n_cn_sc_cl		; Hyp.cls 1042
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 1043
            or a		; Hyp.cls 1044
            ret z		; Hyp.cls 1045
    IFDEF NTC_ZXN		; Hyp.cls 1046
            ld a, (asm_1_443_n_cn_r)            ; zxn: the tilemap's rows (scc bytes each, linear) moved up one, the [1047]
            dec a                   ; last cleared, the status strip again (it moved up too) [1048]
            ld e, a		; Hyp.cls 1049
            ld a, (var_hyp_scc)		; Hyp.cls 1050
            call asm_1_443_n_cn_mul             ; HL = scc * (rows - 1) [1051]
            ld b, h		; Hyp.cls 1052
            ld c, l		; Hyp.cls 1053
            ld hl, (var_hyp_scc)		; Hyp.cls 1054
            ld de, #E000		; Hyp.cls 1055
            add hl, de		; Hyp.cls 1056
            ld a, b		; Hyp.cls 1057
            or c		; Hyp.cls 1058
            jr z, asm_1_443_n_cn_sc_z1		; Hyp.cls 1059
            ldir		; Hyp.cls 1060
asm_1_443_n_cn_sc_z1:		; Hyp.cls 1061
            ld hl, (var_hyp_scc)		; Hyp.cls 1062
            ld b, h		; Hyp.cls 1063
            ld c, l		; Hyp.cls 1064
            ex de, hl		; Hyp.cls 1065
asm_1_443_n_cn_sc_z2:		; Hyp.cls 1066
            ld (hl), ' '		; Hyp.cls 1067
            inc hl		; Hyp.cls 1068
            dec bc		; Hyp.cls 1069
            ld a, b		; Hyp.cls 1070
            or c		; Hyp.cls 1071
            jr nz, asm_1_443_n_cn_sc_z2		; Hyp.cls 1072
            jp asm_1_443_n_cn_strip		; Hyp.cls 1073
    ENDIF		; Hyp.cls 1074
            ld hl, (var_hyp_sco)          ; the screen: its start a row on (R12, R13), the new last row [1075]
            ld de, (var_hyp_scc)          ; cleared, the status strip again (it went off the top) [1076]
            add hl, de		; Hyp.cls 1077
            ld a, h		; Hyp.cls 1078
            and #07		; Hyp.cls 1079
            ld h, a		; Hyp.cls 1080
            ld (var_hyp_sco), hl		; Hyp.cls 1081
            call asm_1_443_n_cn_crtc		; Hyp.cls 1082
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 1083
            dec a		; Hyp.cls 1084
            ld e, a		; Hyp.cls 1085
asm_1_443_n_cn_sc_clr:                          ; E = a screen row: cleared, then the status strip again [1086]
            ld d, 0		; Hyp.cls 1087
            call asm_1_443_n_cn_scr		; Hyp.cls 1088
            ld b, 8		; Hyp.cls 1089
asm_1_443_n_cn_sc_ln:		; Hyp.cls 1090
            push bc		; Hyp.cls 1091
            push hl		; Hyp.cls 1092
            ld a, (var_hyp_scc)		; Hyp.cls 1093
            ld b, a		; Hyp.cls 1094
asm_1_443_n_cn_sc_b:		; Hyp.cls 1095
            ld (hl), 0		; Hyp.cls 1096
            call asm_1_443_n_cn_next		; Hyp.cls 1097
            djnz asm_1_443_n_cn_sc_b		; Hyp.cls 1098
            pop hl		; Hyp.cls 1099
            ld a, h		; Hyp.cls 1100
            add a, 8		; Hyp.cls 1101
            ld h, a		; Hyp.cls 1102
            pop bc		; Hyp.cls 1103
            djnz asm_1_443_n_cn_sc_ln		; Hyp.cls 1104
            jp asm_1_443_n_cn_strip		; Hyp.cls 1105

; ESC I (reverse line feed): the row before, or on the top row the page (and the screen) scroll
; back: the ring's top row a row back, the new top row cleared; on the screen its start a row
; back (R12, R13) and the new top row cleared - the line feed's scroll the other way
asm_1_443_n_cn_rev:		; Hyp.cls 1110
            ld a, (#7683)		; Hyp.cls 1111
            or a		; Hyp.cls 1112
            jr z, asm_1_443_n_cn_rv_sc		; Hyp.cls 1113
            dec a		; Hyp.cls 1114
            ld (#7683), a		; Hyp.cls 1115
            ret		; Hyp.cls 1116
asm_1_443_n_cn_rv_sc:		; Hyp.cls 1117
            ld a, (#7684)		; Hyp.cls 1118
            or a		; Hyp.cls 1119
            jr nz, asm_1_443_n_cn_rv_top		; Hyp.cls 1120
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 1121
asm_1_443_n_cn_rv_top:		; Hyp.cls 1122
            dec a		; Hyp.cls 1123
            ld (#7684), a		; Hyp.cls 1124
            xor a		; Hyp.cls 1125
            call asm_1_443_n_cn_rowa            ; (row 0 of the page now) [1126]
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1127
            ld b, a		; Hyp.cls 1128
asm_1_443_n_cn_rv_cl:		; Hyp.cls 1129
            ld (hl), ' '		; Hyp.cls 1130
            inc hl		; Hyp.cls 1131
            djnz asm_1_443_n_cn_rv_cl		; Hyp.cls 1132
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 1133
            or a		; Hyp.cls 1134
            ret z		; Hyp.cls 1135
            ld hl, (var_hyp_sco)		; Hyp.cls 1136
            ld de, (var_hyp_scc)		; Hyp.cls 1137
            or a		; Hyp.cls 1138
            sbc hl, de		; Hyp.cls 1139
            ld a, h		; Hyp.cls 1140
            and #07		; Hyp.cls 1141
            ld h, a		; Hyp.cls 1142
            ld (var_hyp_sco), hl		; Hyp.cls 1143
            call asm_1_443_n_cn_crtc		; Hyp.cls 1144
            ld e, 0		; Hyp.cls 1145
            jp asm_1_443_n_cn_sc_clr		; Hyp.cls 1146

; ESC K the row from the cursor on cleared, J the rest of the page too, l the whole row, o the
; row up to the cursor, d the page up to it; M the cursor's row deleted (those below up a row, a
; blank one at the end), L a blank one put in (those below down, the last gone) - the column 0.
; The page changed first, then its rows drawn again on the screen when in front
asm_1_443_n_cn_eol:		; Hyp.cls 1152
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1153
            ld hl, #7682		; Hyp.cls 1154
            sub (hl)		; Hyp.cls 1155
            ld b, a		; Hyp.cls 1156
            ld d, (hl)		; Hyp.cls 1157
            ld a, (#7683)		; Hyp.cls 1158
            ld e, a		; Hyp.cls 1159
            jp asm_1_443_n_cn_wipen		; Hyp.cls 1160
asm_1_443_n_cn_eos:		; Hyp.cls 1161
            call asm_1_443_n_cn_eol		; Hyp.cls 1162
            ld a, (#7683)		; Hyp.cls 1163
asm_1_443_n_cn_eos_lp:		; Hyp.cls 1164
            inc a		; Hyp.cls 1165
            ld hl, asm_1_443_n_cn_r		; Hyp.cls 1166
            cp (hl)		; Hyp.cls 1167
            ret nc		; Hyp.cls 1168
            push af		; Hyp.cls 1169
            ld e, a		; Hyp.cls 1170
            call asm_1_443_n_cn_wrow		; Hyp.cls 1171
            pop af		; Hyp.cls 1172
            jr asm_1_443_n_cn_eos_lp		; Hyp.cls 1173
asm_1_443_n_cn_eln:		; Hyp.cls 1174
            ld a, (#7683)		; Hyp.cls 1175
            ld e, a		; Hyp.cls 1176
            jp asm_1_443_n_cn_wrow		; Hyp.cls 1177
asm_1_443_n_cn_sol:		; Hyp.cls 1178
            ld a, (#7682)		; Hyp.cls 1179
            inc a		; Hyp.cls 1180
            ld b, a		; Hyp.cls 1181
            ld d, 0		; Hyp.cls 1182
            ld a, (#7683)		; Hyp.cls 1183
            ld e, a		; Hyp.cls 1184
            jp asm_1_443_n_cn_wipen		; Hyp.cls 1185
asm_1_443_n_cn_sos:		; Hyp.cls 1186
            call asm_1_443_n_cn_sol		; Hyp.cls 1187
            ld a, (#7683)		; Hyp.cls 1188
asm_1_443_n_cn_sos_lp:		; Hyp.cls 1189
            or a		; Hyp.cls 1190
            ret z		; Hyp.cls 1191
            dec a		; Hyp.cls 1192
            push af		; Hyp.cls 1193
            ld e, a		; Hyp.cls 1194
            call asm_1_443_n_cn_wrow		; Hyp.cls 1195
            pop af		; Hyp.cls 1196
            jr asm_1_443_n_cn_sos_lp		; Hyp.cls 1197
asm_1_443_n_cn_dell:		; Hyp.cls 1198
            xor a		; Hyp.cls 1199
            ld (#7682), a		; Hyp.cls 1200
            ld a, (#7683)		; Hyp.cls 1201
            ld b, a                 ; B: the row filled from the one below [1202]
asm_1_443_n_cn_dl_lp:		; Hyp.cls 1203
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 1204
            dec a		; Hyp.cls 1205
            cp b		; Hyp.cls 1206
            jr z, asm_1_443_n_cn_dl_end		; Hyp.cls 1207
            ld c, b		; Hyp.cls 1208
            inc c		; Hyp.cls 1209
            ld a, b		; Hyp.cls 1210
            push bc		; Hyp.cls 1211
            call asm_1_443_n_cn_cpr		; Hyp.cls 1212
            pop bc		; Hyp.cls 1213
            inc b		; Hyp.cls 1214
            jr asm_1_443_n_cn_dl_lp		; Hyp.cls 1215
asm_1_443_n_cn_dl_end:		; Hyp.cls 1216
            ld e, b		; Hyp.cls 1217
            call asm_1_443_n_cn_wrow            ; the last row blank [1218]
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 1219
            dec a		; Hyp.cls 1220
            ld c, a		; Hyp.cls 1221
            ld a, (#7683)		; Hyp.cls 1222
            jr asm_1_443_n_cn_redr		; Hyp.cls 1223
asm_1_443_n_cn_insl:		; Hyp.cls 1224
            xor a		; Hyp.cls 1225
            ld (#7682), a		; Hyp.cls 1226
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 1227
            dec a		; Hyp.cls 1228
            ld b, a                 ; B: the row filled from the one above [1229]
asm_1_443_n_cn_il_lp:		; Hyp.cls 1230
            ld a, (#7683)		; Hyp.cls 1231
            cp b		; Hyp.cls 1232
            jr z, asm_1_443_n_cn_il_end		; Hyp.cls 1233
            ld c, b		; Hyp.cls 1234
            dec c		; Hyp.cls 1235
            ld a, b		; Hyp.cls 1236
            push bc		; Hyp.cls 1237
            call asm_1_443_n_cn_cpr		; Hyp.cls 1238
            pop bc		; Hyp.cls 1239
            dec b		; Hyp.cls 1240
            jr asm_1_443_n_cn_il_lp		; Hyp.cls 1241
asm_1_443_n_cn_il_end:		; Hyp.cls 1242
            ld e, b		; Hyp.cls 1243
            call asm_1_443_n_cn_wrow            ; the cursor's row blank [1244]
            ld a, (asm_1_443_n_cn_r)		; Hyp.cls 1245
            ld c, a		; Hyp.cls 1246
            ld a, (#7683)		; Hyp.cls 1247
            inc a		; Hyp.cls 1248
; cn_redr: rows A to C - 1 drawn again from the page
asm_1_443_n_cn_redr:		; Hyp.cls 1250
            cp c		; Hyp.cls 1251
            ret nc		; Hyp.cls 1252
            push af		; Hyp.cls 1253
            push bc		; Hyp.cls 1254
            ld e, a		; Hyp.cls 1255
            ld d, 0		; Hyp.cls 1256
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1257
            ld b, a		; Hyp.cls 1258
            call asm_1_443_n_cn_drwn		; Hyp.cls 1259
            pop bc		; Hyp.cls 1260
            pop af		; Hyp.cls 1261
            inc a		; Hyp.cls 1262
            jr asm_1_443_n_cn_redr		; Hyp.cls 1263
; cn_cpr: the page's row C copied to its row A
asm_1_443_n_cn_cpr:		; Hyp.cls 1265
            push af		; Hyp.cls 1266
            ld a, c		; Hyp.cls 1267
            call asm_1_443_n_cn_rowa		; Hyp.cls 1268
            pop af		; Hyp.cls 1269
            push hl		; Hyp.cls 1270
            call asm_1_443_n_cn_rowa		; Hyp.cls 1271
            ex de, hl		; Hyp.cls 1272
            pop hl		; Hyp.cls 1273
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1274
            ld c, a		; Hyp.cls 1275
            ld b, 0		; Hyp.cls 1276
            ldir		; Hyp.cls 1277
            ret		; Hyp.cls 1278
; cn_wrow: row E blank; cn_wipen: B characters of row E from column D blank (B > 0) - in the page,
; then drawn (cn_drwn: B characters of row E from column D, from the page, when in front)
asm_1_443_n_cn_wrow:		; Hyp.cls 1281
            ld d, 0		; Hyp.cls 1282
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1283
            ld b, a		; Hyp.cls 1284
asm_1_443_n_cn_wipen:		; Hyp.cls 1285
            push de		; Hyp.cls 1286
            push bc		; Hyp.cls 1287
            ld a, e		; Hyp.cls 1288
            call asm_1_443_n_cn_rowa		; Hyp.cls 1289
            pop bc		; Hyp.cls 1290
            pop de		; Hyp.cls 1291
            push bc		; Hyp.cls 1292
            ld a, l		; Hyp.cls 1293
            add a, d		; Hyp.cls 1294
            ld l, a		; Hyp.cls 1295
            jr nc, asm_1_443_n_cn_wn_lp		; Hyp.cls 1296
            inc h		; Hyp.cls 1297
asm_1_443_n_cn_wn_lp:		; Hyp.cls 1298
            ld (hl), ' '		; Hyp.cls 1299
            inc hl		; Hyp.cls 1300
            djnz asm_1_443_n_cn_wn_lp		; Hyp.cls 1301
            pop bc		; Hyp.cls 1302
asm_1_443_n_cn_drwn:		; Hyp.cls 1303
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 1304
            or a		; Hyp.cls 1305
            ret z		; Hyp.cls 1306
            push de		; Hyp.cls 1307
            push bc		; Hyp.cls 1308
            ld a, e		; Hyp.cls 1309
            call asm_1_443_n_cn_rowa		; Hyp.cls 1310
            pop bc		; Hyp.cls 1311
            pop de		; Hyp.cls 1312
            ld a, l		; Hyp.cls 1313
            add a, d		; Hyp.cls 1314
            ld l, a		; Hyp.cls 1315
            jr nc, asm_1_443_n_cn_dw_p		; Hyp.cls 1316
            inc h		; Hyp.cls 1317
asm_1_443_n_cn_dw_p:                            ; the screen address worked out once, then stepped on (as [1318]
            push hl                 ; cn_print: a sum each character was a fifth of the time [1319]
            push bc                 ; a screen of text took - ESC K's) [1320]
            call asm_1_443_n_cn_scr		; Hyp.cls 1321
            pop bc		; Hyp.cls 1322
            pop de                  ; DE: the page's characters, HL the screen [1323]
asm_1_443_n_cn_dw_lp:		; Hyp.cls 1324
            ld a, (de)		; Hyp.cls 1325
            inc de		; Hyp.cls 1326
            push hl		; Hyp.cls 1327
            push de		; Hyp.cls 1328
            push bc		; Hyp.cls 1329
            call asm_1_443_n_cn_glyph8		; Hyp.cls 1330
            pop bc		; Hyp.cls 1331
            pop de		; Hyp.cls 1332
            pop hl		; Hyp.cls 1333
            call asm_1_443_n_cn_next		; Hyp.cls 1334
            djnz asm_1_443_n_cn_dw_lp		; Hyp.cls 1335
            ret		; Hyp.cls 1336

; ESC E: the page cleared, column, row and ring back to 0; the screen too if in front (written,
; not copied: the Library: ROM build may have the keyword ROM over it for reads)
asm_1_443_n_cn_clear:		; Hyp.cls 1340
            ld hl, #7700		; Hyp.cls 1341
            ld de, #7701		; Hyp.cls 1342
            ld (hl), ' '		; Hyp.cls 1343
            ld bc, 2047		; Hyp.cls 1344
            ldir		; Hyp.cls 1345
            xor a		; Hyp.cls 1346
            ld (#7682), a		; Hyp.cls 1347
            ld (#7683), a		; Hyp.cls 1348
            ld (#7684), a		; Hyp.cls 1349
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 1350
            or a		; Hyp.cls 1351
            ret z		; Hyp.cls 1352
            ld hl, 0		; Hyp.cls 1353
            ld (var_hyp_sco), hl		; Hyp.cls 1354
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1355]
            call asm_1_443_n_cn_crtc		; Hyp.cls 1356
    IFDEF NTC_ZXN		; Hyp.cls 1357
            ld hl, #E000            ; zxn: clear the tilemap (80 x 32 = #E000-#E9FF) to blank (space) [1358]
            ld bc, 80 * 32		; Hyp.cls 1359
asm_1_443_n_cn_cle_zx:		; Hyp.cls 1360
            ld (hl), ' '		; Hyp.cls 1361
            inc hl		; Hyp.cls 1362
            dec bc		; Hyp.cls 1363
            ld a, b		; Hyp.cls 1364
            or c		; Hyp.cls 1365
            jr nz, asm_1_443_n_cn_cle_zx		; Hyp.cls 1366
    ELSE		; Hyp.cls 1367
            xor a		; Hyp.cls 1368
            ld hl, #C000		; Hyp.cls 1369
            ld c, #40		; Hyp.cls 1370
asm_1_443_n_cn_cl_l:		; Hyp.cls 1371
            ld b, 0		; Hyp.cls 1372
asm_1_443_n_cn_cl_b:		; Hyp.cls 1373
            ld (hl), a		; Hyp.cls 1374
            inc hl		; Hyp.cls 1375
            djnz asm_1_443_n_cn_cl_b		; Hyp.cls 1376
            dec c		; Hyp.cls 1377
            jr nz, asm_1_443_n_cn_cl_l		; Hyp.cls 1378
    ENDIF		; Hyp.cls 1379
; cn_strip: MODE S (the screen wider than the console): the status strip's 4 characters (#F68A)
; at the top of the columns right of the console
asm_1_443_n_cn_strip:		; Hyp.cls 1382
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 1383
            or a		; Hyp.cls 1384
            ret z		; Hyp.cls 1385
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1386
            ld d, a		; Hyp.cls 1387
            ld a, (var_hyp_scc)		; Hyp.cls 1388
            cp d		; Hyp.cls 1389
            ret z		; Hyp.cls 1390
            ret c		; Hyp.cls 1391
            ld e, 0		; Hyp.cls 1392
            ld hl, #768A		; Hyp.cls 1393
            ld b, 4		; Hyp.cls 1394
asm_1_443_n_cn_st_lp:		; Hyp.cls 1395
            ld a, (hl)		; Hyp.cls 1396
            push hl		; Hyp.cls 1397
            push de		; Hyp.cls 1398
            push bc		; Hyp.cls 1399
            call asm_1_443_n_cn_glyph		; Hyp.cls 1400
            pop bc		; Hyp.cls 1401
            pop de		; Hyp.cls 1402
            pop hl		; Hyp.cls 1403
            inc hl		; Hyp.cls 1404
            inc d		; Hyp.cls 1405
            djnz asm_1_443_n_cn_st_lp		; Hyp.cls 1406
            jp asm_1_443_n_cn_net                       ; then the network indicator, two rows down [1407]

; cn_net: the network indicator - the status strip's row 2 (row 1 left blank under [1]). 'N' when
; the network's up and idle; it blinks N / blank while there's traffic (nta, counted down by the
; 0.5s cursor-flash tick); the cell is left BLANK when the network's off, so nothing shows until a
; network is turned on (the screen is unchanged from before this feature). The cell is system-wide
; (not a slot's), so its state is in class vars (ntu / nta / ntb), reachable from the NET service
asm_1_443_n_cn_net:		; Hyp.cls 1414
            ld a, (asm_1_443_n_cn_front)		; Hyp.cls 1415
            or a		; Hyp.cls 1416
            ret z		; Hyp.cls 1417
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1418
            ld d, a		; Hyp.cls 1419
            ld a, (var_hyp_scc)		; Hyp.cls 1420
            cp d		; Hyp.cls 1421
            ret z		; Hyp.cls 1422
            ret c		; Hyp.cls 1423
            ld hl, asm_1_443_n_cn_nblk                  ; the network's off: a blank cell (nothing shown) [1424]
            ld a, (var_hyp_ntu)		; Hyp.cls 1425
            or a		; Hyp.cls 1426
            jr z, asm_1_443_n_cn_net_draw		; Hyp.cls 1427
            ld a, (var_hyp_nta)                   ; up: steady 'N', or blank on the odd blink while busy [1428]
            or a		; Hyp.cls 1429
            ld a, 78		; Hyp.cls 1430
            jr z, asm_1_443_n_cn_net_put		; Hyp.cls 1431
            ld a, (var_hyp_ntb)		; Hyp.cls 1432
            and 1		; Hyp.cls 1433
            ld a, 78		; Hyp.cls 1434
            jr z, asm_1_443_n_cn_net_put		; Hyp.cls 1435
            ld a, 32		; Hyp.cls 1436
asm_1_443_n_cn_net_put:		; Hyp.cls 1437
            ld (asm_1_443_n_cn_nbuf + 1), a		; Hyp.cls 1438
            ld hl, asm_1_443_n_cn_nbuf		; Hyp.cls 1439
asm_1_443_n_cn_net_draw:		; Hyp.cls 1440
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1441
            ld d, a                         ; the first strip column [1442]
            ld e, 2                         ; row 2 (row 1 blank, under [1] at row 0) [1443]
            ld b, 4		; Hyp.cls 1444
asm_1_443_n_cn_net_lp:		; Hyp.cls 1445
            ld a, (hl)		; Hyp.cls 1446
            push hl		; Hyp.cls 1447
            push de		; Hyp.cls 1448
            push bc		; Hyp.cls 1449
            call asm_1_443_n_cn_glyph		; Hyp.cls 1450
            pop bc		; Hyp.cls 1451
            pop de		; Hyp.cls 1452
            pop hl		; Hyp.cls 1453
            inc hl		; Hyp.cls 1454
            inc d		; Hyp.cls 1455
            djnz asm_1_443_n_cn_net_lp		; Hyp.cls 1456
            ret		; Hyp.cls 1457
asm_1_443_n_cn_nbuf:    db 91, 78, 93, 32               ; "[N] " when up; +1 overwritten with N / blank (blink) [1458]
asm_1_443_n_cn_nblk:    db 32, 32, 32, 32               ; a blank cell (network off: nothing shown) [1459]

; cn_crtc: the screen's start (sco, bytes) to the CRTC: R12 = #30 + its words' high 2 bits, R13
; the low 8 (#C000, MA10 / MA11 clear: kept within 2K, never the carry into the next 16K)
asm_1_443_n_cn_crtc:		; Hyp.cls 1463
    IFDEF NTC_ZXN		; Hyp.cls 1464
            ret                     ; zxn: no CRTC hardware scroll (the tilemap is the screen) [1465]
    ENDIF		; Hyp.cls 1466
            ld hl, (var_hyp_sco)		; Hyp.cls 1467
            srl h		; Hyp.cls 1468
            rr l		; Hyp.cls 1469
            ld a, h		; Hyp.cls 1470
            and 3		; Hyp.cls 1471
            or #30		; Hyp.cls 1472
            ld bc, #BC0C		; Hyp.cls 1473
            out (c), c		; Hyp.cls 1474
            inc b		; Hyp.cls 1475
            out (c), a		; Hyp.cls 1476
            ld bc, #BC0D		; Hyp.cls 1477
            out (c), c		; Hyp.cls 1478
            inc b		; Hyp.cls 1479
            out (c), l		; Hyp.cls 1480
            ret		; Hyp.cls 1481

; cn_rowa: A = row of the screen -> HL = its row in the page ring (#7700 + ((top + A) mod rows)
; * columns)
asm_1_443_n_cn_rowa:		; Hyp.cls 1485
            ld hl, #7684		; Hyp.cls 1486
            add a, (hl)		; Hyp.cls 1487
            ld hl, asm_1_443_n_cn_r		; Hyp.cls 1488
            cp (hl)		; Hyp.cls 1489
            jr c, asm_1_443_n_cn_ra_in		; Hyp.cls 1490
            sub (hl)		; Hyp.cls 1491
asm_1_443_n_cn_ra_in:		; Hyp.cls 1492
            ld e, a		; Hyp.cls 1493
            ld a, (asm_1_443_n_cn_c)		; Hyp.cls 1494
            call asm_1_443_n_cn_mul		; Hyp.cls 1495
            ld de, #7700		; Hyp.cls 1496
            add hl, de		; Hyp.cls 1497
            ret		; Hyp.cls 1498

; cn_mul: HL = A * E (BC kept; D = 0 after)
asm_1_443_n_cn_mul:		; Hyp.cls 1501
            push bc		; Hyp.cls 1502
            ld hl, 0		; Hyp.cls 1503
            ld d, 0		; Hyp.cls 1504
            ld b, 8		; Hyp.cls 1505
asm_1_443_n_cn_mu_lp:		; Hyp.cls 1506
            add hl, hl		; Hyp.cls 1507
            rlca		; Hyp.cls 1508
            jr nc, asm_1_443_n_cn_mu_n		; Hyp.cls 1509
            add hl, de		; Hyp.cls 1510
asm_1_443_n_cn_mu_n:		; Hyp.cls 1511
            djnz asm_1_443_n_cn_mu_lp		; Hyp.cls 1512
            pop bc		; Hyp.cls 1513
            ret		; Hyp.cls 1514

; cn_next: HL = the next screen byte: + 1 within its 2K line block (BC kept)
asm_1_443_n_cn_next:		; Hyp.cls 1517
    IFDEF NTC_ZXN		; Hyp.cls 1518
            inc l                   ; ZX Next: the tilemap is linear - plain 16-bit increment [1519]
            ret nz		; Hyp.cls 1520
            inc h		; Hyp.cls 1521
            ret		; Hyp.cls 1522
    ENDIF		; Hyp.cls 1523
            inc l		; Hyp.cls 1524
            ret nz		; Hyp.cls 1525
            ld a, h		; Hyp.cls 1526
            inc a		; Hyp.cls 1527
            and #07		; Hyp.cls 1528
            push bc		; Hyp.cls 1529
            ld c, a		; Hyp.cls 1530
            ld a, h		; Hyp.cls 1531
            and #F8		; Hyp.cls 1532
            or c		; Hyp.cls 1533
            ld h, a		; Hyp.cls 1534
            pop bc		; Hyp.cls 1535
            ret		; Hyp.cls 1536

; cn_glyph: A = character, D = column, E = row: drawn (cn_show)
asm_1_443_n_cn_glyph:		; Hyp.cls 1539
            push af		; Hyp.cls 1540
            call asm_1_443_n_cn_scr		; Hyp.cls 1541
            pop af		; Hyp.cls 1542
; cn_glyph8: A = character, HL = its screen address: its 8 bytes into screen memory (mode 2, pen
; 1 on paper 0), one per pixel line (#800 apart; unrolled)
asm_1_443_n_cn_glyph8:		; Hyp.cls 1545
    IFDEF NTC_ZXN		; Hyp.cls 1546
            ; ZX Next: write the character code straight to the tilemap cell - its tile IS that
            ; glyph (ntc_plat_mode loaded the font into the tiles). HL = cn_scr's tilemap address
            ; (#E000 + row*scc + col), scc = 80. This is the 80-column text console.
            ; The Layer 2 bitmap blit (cn_l2b, below) is kept for the 40-column graphics modes.
            ld (hl), a		; Hyp.cls 1551
            ret		; Hyp.cls 1552
asm_1_443_n_cn_l2ch:    db 0		; Hyp.cls 1553
; cn_l2b - A = character, D = col (0-39), E = row (0-31): 8x8 font cell blitted into Layer 2
; (320 x 256, column by column: byte at x*256+y). Page = 24 + D/4 into slot 6; high byte base
; = #C0 + (D and 3)*8; low byte = E*8 + font row. White (#FF) where the font bit is set, else 0.
asm_1_443_n_cn_l2b:		; Hyp.cls 1557
            push iy		; Hyp.cls 1558
            push ix		; Hyp.cls 1559
            sub 32		; Hyp.cls 1560
            jr nc, asm_1_443_n_cn_l2_ok		; Hyp.cls 1561
            xor a		; Hyp.cls 1562
asm_1_443_n_cn_l2_ok:		; Hyp.cls 1563
            cp 95		; Hyp.cls 1564
            jr c, asm_1_443_n_cn_l2_g		; Hyp.cls 1565
            ld a, '?' - 32		; Hyp.cls 1566
asm_1_443_n_cn_l2_g:		; Hyp.cls 1567
            ld l, a                 ; font src = ntc_zxfont + a*8 [1568]
            ld h, 0		; Hyp.cls 1569
            add hl, hl		; Hyp.cls 1570
            add hl, hl		; Hyp.cls 1571
            add hl, hl		; Hyp.cls 1572
            ld bc, ntc_zxfont		; Hyp.cls 1573
            add hl, bc		; Hyp.cls 1574
            push hl		; Hyp.cls 1575
            ld a, d                 ; page = 24 + D/4 -> slot 6 [1576]
            srl a		; Hyp.cls 1577
            srl a		; Hyp.cls 1578
            add a, 24		; Hyp.cls 1579
            call gfx_map		; Hyp.cls 1580
            ld a, d                 ; high byte base = #C0 + (D and 3)*8 [1581]
            and 3		; Hyp.cls 1582
            add a, a		; Hyp.cls 1583
            add a, a		; Hyp.cls 1584
            add a, a		; Hyp.cls 1585
            add a, #C0		; Hyp.cls 1586
            ld c, a                 ; C = base high byte (leftmost pixel column of the cell) [1587]
            ld a, e                 ; low base = E*8 [1588]
            add a, a		; Hyp.cls 1589
            add a, a		; Hyp.cls 1590
            add a, a		; Hyp.cls 1591
            ld b, a                 ; B = E*8 (low byte base, += font row below) [1592]
            pop hl                  ; font ptr [1593]
            ld iy, 0		; Hyp.cls 1594
asm_1_443_n_cn_l2_row:		; Hyp.cls 1595
            ld a, (hl)              ; font byte (bit 7 leftmost) [1596]
            inc hl		; Hyp.cls 1597
            ld d, a		; Hyp.cls 1598
            ld e, 8                 ; 8 pixels across [1599]
            ld a, c		; Hyp.cls 1600
            ld (asm_1_443_n_cn_l2_h + 2), a     ; high byte = leftmost column of this cell [1601]
            push bc		; Hyp.cls 1602
asm_1_443_n_cn_l2_col:		; Hyp.cls 1603
            sla d                   ; top bit -> carry [1604]
            ld a, 0		; Hyp.cls 1605
            jr nc, asm_1_443_n_cn_l2_pap		; Hyp.cls 1606
            ld a, #FF		; Hyp.cls 1607
asm_1_443_n_cn_l2_pap:		; Hyp.cls 1608
            push hl		; Hyp.cls 1609
asm_1_443_n_cn_l2_h:		; Hyp.cls 1610
            ld hl, #C000            ; (high byte self-modified; low set next) [1611]
            ld l, b                 ; low byte = E*8 + font row [1612]
            ld (hl), a		; Hyp.cls 1613
            pop hl		; Hyp.cls 1614
            ld a, (asm_1_443_n_cn_l2_h + 2)     ; next pixel column: high byte += 1 [1615]
            inc a		; Hyp.cls 1616
            ld (asm_1_443_n_cn_l2_h + 2), a		; Hyp.cls 1617
            dec e		; Hyp.cls 1618
            jr nz, asm_1_443_n_cn_l2_col		; Hyp.cls 1619
            pop bc		; Hyp.cls 1620
            inc b                   ; next font row: low byte += 1 [1621]
            inc iyl		; Hyp.cls 1622
            ld a, iyl		; Hyp.cls 1623
            cp 8		; Hyp.cls 1624
            jr c, asm_1_443_n_cn_l2_row		; Hyp.cls 1625
            pop ix		; Hyp.cls 1626
            pop iy		; Hyp.cls 1627
            ret		; Hyp.cls 1628
    ENDIF		; Hyp.cls 1629
            sub 32		; Hyp.cls 1630
            cp 96		; Hyp.cls 1631
            jr c, asm_1_443_n_cn_gl_ok		; Hyp.cls 1632
            ld a, '?' - 32		; Hyp.cls 1633
asm_1_443_n_cn_gl_ok:		; Hyp.cls 1634
            push hl		; Hyp.cls 1635
            ld l, a		; Hyp.cls 1636
            ld h, 0		; Hyp.cls 1637
            add hl, hl		; Hyp.cls 1638
            add hl, hl		; Hyp.cls 1639
            add hl, hl		; Hyp.cls 1640
            ld de, 62208 - #8000   ; (the bank's page 3 in the window: FONT - #C000 + #4000) [1641]
            add hl, de		; Hyp.cls 1642
            ex de, hl               ; DE = its matrix [1643]
            pop hl		; Hyp.cls 1644
            ld a, (de)		; Hyp.cls 1645
            ld (hl), a		; Hyp.cls 1646
            inc de		; Hyp.cls 1647
            ld a, h		; Hyp.cls 1648
            add a, 8		; Hyp.cls 1649
            ld h, a		; Hyp.cls 1650
            ld a, (de)		; Hyp.cls 1651
            ld (hl), a		; Hyp.cls 1652
            inc de		; Hyp.cls 1653
            ld a, h		; Hyp.cls 1654
            add a, 8		; Hyp.cls 1655
            ld h, a		; Hyp.cls 1656
            ld a, (de)		; Hyp.cls 1657
            ld (hl), a		; Hyp.cls 1658
            inc de		; Hyp.cls 1659
            ld a, h		; Hyp.cls 1660
            add a, 8		; Hyp.cls 1661
            ld h, a		; Hyp.cls 1662
            ld a, (de)		; Hyp.cls 1663
            ld (hl), a		; Hyp.cls 1664
            inc de		; Hyp.cls 1665
            ld a, h		; Hyp.cls 1666
            add a, 8		; Hyp.cls 1667
            ld h, a		; Hyp.cls 1668
            ld a, (de)		; Hyp.cls 1669
            ld (hl), a		; Hyp.cls 1670
            inc de		; Hyp.cls 1671
            ld a, h		; Hyp.cls 1672
            add a, 8		; Hyp.cls 1673
            ld h, a		; Hyp.cls 1674
            ld a, (de)		; Hyp.cls 1675
            ld (hl), a		; Hyp.cls 1676
            inc de		; Hyp.cls 1677
            ld a, h		; Hyp.cls 1678
            add a, 8		; Hyp.cls 1679
            ld h, a		; Hyp.cls 1680
            ld a, (de)		; Hyp.cls 1681
            ld (hl), a		; Hyp.cls 1682
            inc de		; Hyp.cls 1683
            ld a, h		; Hyp.cls 1684
            add a, 8		; Hyp.cls 1685
            ld h, a		; Hyp.cls 1686
            ld a, (de)		; Hyp.cls 1687
            ld (hl), a		; Hyp.cls 1688
            ret		; Hyp.cls 1689
; cn_scr: D = column, E = row -> HL = the screen address: the screen's start (sco) + row *
; columns (scc) + column, within each 2K line block, at #C000
asm_1_443_n_cn_scr:		; Hyp.cls 1692
            push de		; Hyp.cls 1693
            ld a, (var_hyp_scc)		; Hyp.cls 1694
            call asm_1_443_n_cn_mul		; Hyp.cls 1695
            pop de		; Hyp.cls 1696
            ld c, d		; Hyp.cls 1697
            ld b, 0		; Hyp.cls 1698
            add hl, bc		; Hyp.cls 1699
    IFDEF NTC_ZXN		; Hyp.cls 1700
            ld bc, #E000            ; ZX Next: the tilemap, linear (#E000 + row * cols + col) [1701]
            add hl, bc		; Hyp.cls 1702
            ret		; Hyp.cls 1703
    ENDIF		; Hyp.cls 1704
            ld bc, (var_hyp_sco)		; Hyp.cls 1705
            add hl, bc		; Hyp.cls 1706
            ld a, h		; Hyp.cls 1707
            and #07		; Hyp.cls 1708
            or #C0		; Hyp.cls 1709
            ld h, a		; Hyp.cls 1710
            ret		; Hyp.cls 1711
asm_1_443_n_cn_cuxor:                           ; the cursor's underline XORed at cn_ca, on <-> off [1712]
    IFDEF NTC_ZXN		; Hyp.cls 1713
            ld hl, (asm_1_443_n_cn_ca)          ; zxn: the cell's tile - on: the character there kept (cn_cuch), [1714]
            ld a, (var_hyp_ccu)           ; an underline shown; off: the character back (no XOR on tiles) [1715]
            xor 1		; Hyp.cls 1716
            ld (var_hyp_ccu), a		; Hyp.cls 1717
            jr z, asm_1_443_n_cn_cuoff		; Hyp.cls 1718
            ld a, (hl)		; Hyp.cls 1719
            ld (asm_1_443_n_cn_cuch), a		; Hyp.cls 1720
            ld (hl), '_'		; Hyp.cls 1721
            ret		; Hyp.cls 1722
asm_1_443_n_cn_cuoff:   ld a, (asm_1_443_n_cn_cuch)		; Hyp.cls 1723
            ld (hl), a		; Hyp.cls 1724
            ret		; Hyp.cls 1725
asm_1_443_n_cn_cuch:    db ' '		; Hyp.cls 1726
    ENDIF		; Hyp.cls 1727
            ld hl, (asm_1_443_n_cn_ca)		; Hyp.cls 1728
            ld a, (hl)		; Hyp.cls 1729
            cpl		; Hyp.cls 1730
            ld (hl), a		; Hyp.cls 1731
            ld a, (var_hyp_ccu)		; Hyp.cls 1732
            xor 1		; Hyp.cls 1733
            ld (var_hyp_ccu), a		; Hyp.cls 1734
            ret		; Hyp.cls 1735
asm_1_443_n_cn_was:     db 0		; Hyp.cls 1736
asm_1_443_n_cn_ca:      dw 0		; Hyp.cls 1737
asm_1_443_n_cn_front:   db 0		; Hyp.cls 1738
asm_1_443_n_cn_c:       db 80                   ; the slot's columns, rows [1739]
asm_1_443_n_cn_r:       db 25		; Hyp.cls 1740
asm_1_443_n_cn_pv:      db 0                    ; cn_pp / cn_sp valid (0: the cursor moved) [1741]
asm_1_443_n_cn_pp:      dw 0                    ; the page byte for the next character [1742]
asm_1_443_n_cn_sp:      dw 0                    ; its screen address [1743]
asm_1_443_n_cn_left:    dw 0		; Hyp.cls 1744
asm_1_443_n_cn_ptr:     dw 0		; Hyp.cls 1745
            IF asm_1_443_n_CN_SB		; Hyp.cls 1746
asm_1_443_n_cn_pg:      dw 0                    ; the slot's page 3 setting (pg) [1747]
asm_1_443_n_cn_h1:      dw 0                    ; cn_hcp: from (its setting, address), to, 8-byte runs left [1748]
asm_1_443_n_cn_hs:      dw 0		; Hyp.cls 1749
asm_1_443_n_cn_h2:      dw 0		; Hyp.cls 1750
asm_1_443_n_cn_hd:      dw 0		; Hyp.cls 1751
asm_1_443_n_cn_hn:      db 0		; Hyp.cls 1752
            ENDIF		; Hyp.cls 1753
asm_1_443_n_cn_end:		; Hyp.cls 1754
			ret			; end of #asm

asm_1_1762_n:		; #asm, Hyp.cls line 1762 (normal)
    IFDEF NTC_ZXN		; Hyp.cls 1763
            ; zxn: the text screen is the tilemap (80 x 32 at #E000: a byte a cell, the character
            ; its tile) - the characters straight into row, col on; no font, no window
            ld a, (var_hyp_say_n)             ; (SP is the thread here: no push) [1766]
            or a		; Hyp.cls 1767
            jr z, asm_1_1762_n_sy_zdone		; Hyp.cls 1768
            ld b, a		; Hyp.cls 1769
            ld a, (var_hyp_say_row)		; Hyp.cls 1770
            ld l, a		; Hyp.cls 1771
            ld h, 0		; Hyp.cls 1772
            add hl, hl		; Hyp.cls 1773
            add hl, hl		; Hyp.cls 1774
            add hl, hl		; Hyp.cls 1775
            add hl, hl              ; row * 16 [1776]
            ld e, l		; Hyp.cls 1777
            ld d, h		; Hyp.cls 1778
            add hl, hl		; Hyp.cls 1779
            add hl, hl              ; row * 64 [1780]
            add hl, de              ; row * 80 [1781]
            ld a, (var_hyp_say_col)		; Hyp.cls 1782
            ld e, a		; Hyp.cls 1783
            ld d, 0		; Hyp.cls 1784
            add hl, de		; Hyp.cls 1785
            ld de, #E000		; Hyp.cls 1786
            add hl, de		; Hyp.cls 1787
            ex de, hl               ; DE = the cell [1788]
            ld hl, (var_hyp_say_p)            ; HL = the text [1789]
            ld a, (var_hyp_say_col)		; Hyp.cls 1790
            ld c, a		; Hyp.cls 1791
asm_1_1762_n_sy_zlp:		; Hyp.cls 1792
            ld a, c		; Hyp.cls 1793
            cp 80		; Hyp.cls 1794
            jr nc, asm_1_1762_n_sy_zdone		; Hyp.cls 1795
            ld a, (hl)		; Hyp.cls 1796
            ld (de), a		; Hyp.cls 1797
            inc hl		; Hyp.cls 1798
            inc de		; Hyp.cls 1799
            inc c		; Hyp.cls 1800
            djnz asm_1_1762_n_sy_zlp		; Hyp.cls 1801
asm_1_1762_n_sy_zdone:		; Hyp.cls 1802
            jp asm_1_1762_n_sy_end		; Hyp.cls 1803
    ENDIF		; Hyp.cls 1804
            ld (var_hyp_hsp), sp		; Hyp.cls 1805
            ld sp, (ntc_csp)		; Hyp.cls 1806
            ld bc, (var_hyp_hps)          ; the hypervisor's page in the window: the font [1807]
            out (c), c		; Hyp.cls 1808
            ld hl, (var_hyp_sco)          ; the screen's start (TOP is shown in MODE 2: 80 columns) [1809]
            ld (asm_1_1762_n_sy_off), hl		; Hyp.cls 1810
            ld hl, (var_hyp_say_p)		; Hyp.cls 1811
            ld a, (var_hyp_say_n)		; Hyp.cls 1812
            ld b, a		; Hyp.cls 1813
            ld a, (var_hyp_say_col)		; Hyp.cls 1814
            ld d, a		; Hyp.cls 1815
            ld a, (var_hyp_say_row)		; Hyp.cls 1816
            ld e, a		; Hyp.cls 1817
            inc b		; Hyp.cls 1818
asm_1_1762_n_sy_lp:		; Hyp.cls 1819
            dec b		; Hyp.cls 1820
            jr z, asm_1_1762_n_sy_done		; Hyp.cls 1821
            ld a, d		; Hyp.cls 1822
            cp 80		; Hyp.cls 1823
            jr nc, asm_1_1762_n_sy_done		; Hyp.cls 1824
            ld a, (hl)		; Hyp.cls 1825
            inc hl		; Hyp.cls 1826
            push hl		; Hyp.cls 1827
            push bc		; Hyp.cls 1828
            push de		; Hyp.cls 1829
            sub 32                  ; the character's matrix [1830]
            cp 96		; Hyp.cls 1831
            jr c, asm_1_1762_n_sy_ok		; Hyp.cls 1832
            ld a, '?' - 32		; Hyp.cls 1833
asm_1_1762_n_sy_ok:		; Hyp.cls 1834
            ld l, a		; Hyp.cls 1835
            ld h, 0		; Hyp.cls 1836
            add hl, hl		; Hyp.cls 1837
            add hl, hl		; Hyp.cls 1838
            add hl, hl		; Hyp.cls 1839
            ld bc, #4000 + 4096  ; (the hypervisor's page in the window) [1840]
            add hl, bc		; Hyp.cls 1841
            push hl		; Hyp.cls 1842
            ld l, e                 ; its screen address: start + row * 80 + column, in 2K [1843]
            ld h, 0		; Hyp.cls 1844
            add hl, hl		; Hyp.cls 1845
            add hl, hl		; Hyp.cls 1846
            add hl, hl		; Hyp.cls 1847
            add hl, hl		; Hyp.cls 1848
            push hl		; Hyp.cls 1849
            add hl, hl		; Hyp.cls 1850
            add hl, hl		; Hyp.cls 1851
            pop bc		; Hyp.cls 1852
            add hl, bc		; Hyp.cls 1853
            ld c, d		; Hyp.cls 1854
            ld b, 0		; Hyp.cls 1855
            add hl, bc		; Hyp.cls 1856
            ld bc, (asm_1_1762_n_sy_off)		; Hyp.cls 1857
            add hl, bc		; Hyp.cls 1858
            ld a, h		; Hyp.cls 1859
            and #07		; Hyp.cls 1860
            or #C0		; Hyp.cls 1861
            ld h, a		; Hyp.cls 1862
            pop de		; Hyp.cls 1863
            ld b, 8		; Hyp.cls 1864
asm_1_1762_n_sy_ln:		; Hyp.cls 1865
            ld a, (de)		; Hyp.cls 1866
            ld (hl), a		; Hyp.cls 1867
            inc de		; Hyp.cls 1868
            ld a, h		; Hyp.cls 1869
            add a, 8		; Hyp.cls 1870
            ld h, a		; Hyp.cls 1871
            djnz asm_1_1762_n_sy_ln		; Hyp.cls 1872
            pop de		; Hyp.cls 1873
            pop bc		; Hyp.cls 1874
            pop hl		; Hyp.cls 1875
            inc d		; Hyp.cls 1876
            jr asm_1_1762_n_sy_lp		; Hyp.cls 1877
asm_1_1762_n_sy_done:		; Hyp.cls 1878
            ld bc, (ntc_rampt)		; Hyp.cls 1879
            out (c), c		; Hyp.cls 1880
            ld sp, (var_hyp_hsp)		; Hyp.cls 1881
            jr asm_1_1762_n_sy_end		; Hyp.cls 1882
asm_1_1762_n_sy_off:     dw 0		; Hyp.cls 1883
asm_1_1762_n_sy_end:		; Hyp.cls 1884
			ret			; end of #asm

asm_1_1898_n:		; #asm, Hyp.cls line 1898 (normal)
            ld (var_hyp_hsp), sp          ; (the real stack: SP is the thread) [1899]
            ld sp, (ntc_csp)		; Hyp.cls 1900
            xor a		; Hyp.cls 1901
            ld (var_hyp_ccu), a           ; (the screen cleared: no cursor on it) [1902]
            ld a, (var_hyp_scr_m)		; Hyp.cls 1903
            cp 6		; Hyp.cls 1904
            jr c, asm_1_1898_n_sm_ok		; Hyp.cls 1905
            xor a		; Hyp.cls 1906
asm_1_1898_n_sm_ok:		; Hyp.cls 1907
            ld l, a                 ; the mode's row of the table (6 bytes) [1908]
            add a, a		; Hyp.cls 1909
            add a, l		; Hyp.cls 1910
            add a, a		; Hyp.cls 1911
            ld e, a		; Hyp.cls 1912
            ld d, 0		; Hyp.cls 1913
            ld hl, asm_1_1898_n_sm_tab		; Hyp.cls 1914
    IFDEF NTC_ZXN		; Hyp.cls 1915
            ld hl, asm_1_1898_n_zxn_sm_tab       ; zxn: the Layer 2 bitmap is 40 x 32, so every mode is 40 x 32 [1916]
    ENDIF		; Hyp.cls 1917
            add hl, de		; Hyp.cls 1918
            ld a, (var_hyp_scr_k)		; Hyp.cls 1919
            or a		; Hyp.cls 1920
            jr z, asm_1_1898_n_sm_cols		; Hyp.cls 1921
            dec a		; Hyp.cls 1922
            jr z, asm_1_1898_n_sm_rows		; Hyp.cls 1923
            push hl                 ; 2: the screen [1924]
            ld e, (hl)              ; its columns [1925]
            ld d, 0		; Hyp.cls 1926
            ld (var_hyp_scc), de		; Hyp.cls 1927
            srl e		; Hyp.cls 1928
            ld (var_hyp_scw), de		; Hyp.cls 1929
            ld hl, 0		; Hyp.cls 1930
            ld (var_hyp_sco), hl		; Hyp.cls 1931
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1932]
            pop hl		; Hyp.cls 1933
    IFNDEF NTC_ZXN		; Hyp.cls 1934
            inc hl		; Hyp.cls 1935
            inc hl                  ; R1, R2, R6, R7 [1936]
            di		; Hyp.cls 1937
            ld d, 1		; Hyp.cls 1938
            call asm_1_1898_n_sm_crtc		; Hyp.cls 1939
            ld d, 2		; Hyp.cls 1940
            call asm_1_1898_n_sm_crtc		; Hyp.cls 1941
            ld d, 6		; Hyp.cls 1942
            call asm_1_1898_n_sm_crtc		; Hyp.cls 1943
            ld d, 7		; Hyp.cls 1944
            call asm_1_1898_n_sm_crtc		; Hyp.cls 1945
            ld hl, asm_1_1898_n_sm_start         ; R12, R13: #C000 [1946]
            ld d, 12		; Hyp.cls 1947
            call asm_1_1898_n_sm_crtc		; Hyp.cls 1948
            ld d, 13		; Hyp.cls 1949
            call asm_1_1898_n_sm_crtc		; Hyp.cls 1950
            xor a                   ; cleared (written, not copied: the Library: ROM build may [1951]
            ld hl, #C000            ; have the keyword ROM over it for reads) [1952]
            ld c, #40		; Hyp.cls 1953
asm_1_1898_n_sm_cl:		; Hyp.cls 1954
            ld b, 0		; Hyp.cls 1955
asm_1_1898_n_sm_cl1:		; Hyp.cls 1956
            ld (hl), a		; Hyp.cls 1957
            inc hl		; Hyp.cls 1958
            djnz asm_1_1898_n_sm_cl1		; Hyp.cls 1959
            dec c		; Hyp.cls 1960
            jr nz, asm_1_1898_n_sm_cl		; Hyp.cls 1961
    ELSE                            ; zxn: no CRTC; the tilemap (the text screen) cleared [1962]
            ld hl, #E000		; Hyp.cls 1963
            ld de, #E001		; Hyp.cls 1964
            ld bc, 80 * 32 - 1		; Hyp.cls 1965
            ld (hl), ' '		; Hyp.cls 1966
            ldir		; Hyp.cls 1967
    ENDIF		; Hyp.cls 1968
            ld hl, 0		; Hyp.cls 1969
            jr asm_1_1898_n_sm_res		; Hyp.cls 1970
asm_1_1898_n_sm_cols:		; Hyp.cls 1971
            ld a, (hl)              ; the console's: the screen's, less the status strip's 4 (S) [1972]
            inc hl		; Hyp.cls 1973
            sub (hl)		; Hyp.cls 1974
            jr asm_1_1898_n_sm_a		; Hyp.cls 1975
asm_1_1898_n_sm_rows:		; Hyp.cls 1976
            inc hl		; Hyp.cls 1977
            inc hl		; Hyp.cls 1978
            inc hl		; Hyp.cls 1979
            inc hl		; Hyp.cls 1980
            ld a, (hl)		; Hyp.cls 1981
asm_1_1898_n_sm_a:		; Hyp.cls 1982
            ld l, a		; Hyp.cls 1983
            ld h, 0		; Hyp.cls 1984
asm_1_1898_n_sm_res:		; Hyp.cls 1985
            ld (var_hyp_scr_scr), hl		; Hyp.cls 1986
            ld sp, (var_hyp_hsp)		; Hyp.cls 1987
            ret                     ; (on with the thread) [1988]
asm_1_1898_n_sm_crtc:                            ; CRTC register D = (HL), HL on [1989]
            ld bc, #BC00		; Hyp.cls 1990
            out (c), d		; Hyp.cls 1991
            ld b, #BD		; Hyp.cls 1992
            ld a, (hl)		; Hyp.cls 1993
            out (c), a		; Hyp.cls 1994
            inc hl		; Hyp.cls 1995
            ret		; Hyp.cls 1996
asm_1_1898_n_sm_start:   db #30, 0		; Hyp.cls 1997
; columns, the status strip's, R1 (words a row), R2 (horizontal sync), R6 (rows), R7 (vertical sync)
asm_1_1898_n_sm_tab:     db 80, 0, 40, 46, 25, 30		; Hyp.cls 1999
            db 84, 4, 42, 47, 24, 30		; Hyp.cls 2000
            db 88, 0, 44, 48, 23, 29		; Hyp.cls 2001
            db 96, 0, 48, 50, 21, 28		; Hyp.cls 2002
            db 64, 0, 32, 42, 32, 34		; Hyp.cls 2003
            db 84, 0, 42, 47, 24, 30		; Hyp.cls 2004
    IFDEF NTC_ZXN		; Hyp.cls 2005
; zxn: the tilemap text screen, 80 x 32 at most (cn_scr: #E000 + row * cols + col, the tilemap
; 80 wide - NextReg #6B #E9). cols (the status strip's in them), the strip's, (R1 R2 unused),
; rows, (R7 unused). The CPC's wider modes (88, 96 columns) are 80 here
asm_1_1898_n_zxn_sm_tab: db 80, 0, 0, 0, 25, 0   ; MODE 2  80 x 25 [2009]
            db 80, 4, 0, 0, 24, 0   ; MODE S  console 76 + 4 status, 24 rows [2010]
            db 80, 0, 0, 0, 23, 0   ; MODE W  (88 x 23 on the CPC) [2011]
            db 80, 0, 0, 0, 21, 0   ; MODE UW (96 x 21) [2012]
            db 64, 0, 0, 0, 32, 0   ; MODE P  64 x 32 [2013]
            db 80, 0, 0, 0, 24, 0   ; MODE F  (84 x 24) [2014]
    ENDIF		; Hyp.cls 2015
			ret			; end of #asm

asm_1_2065_n:		; #asm, Hyp.cls line 2065 (normal)
    IFDEF NTC_ZXN		; Hyp.cls 2066
            ret                     ; ZX Next: no CPC firmware key-repeat (platform-specific) [2067]
    ELSE		; Hyp.cls 2068
            ld (var_hyp_hsp), sp		; Hyp.cls 2069
            ld sp, (ntc_csp)		; Hyp.cls 2070
            call #BB42              ; KM GET DELAY: H the start delay, L the repeat [2071]
            di		; Hyp.cls 2072
            ld a, h		; Hyp.cls 2073
            call asm_1_2065_n_kr_mul		; Hyp.cls 2074
            ld h, a		; Hyp.cls 2075
            ld a, l		; Hyp.cls 2076
            call asm_1_2065_n_kr_mul		; Hyp.cls 2077
            ld l, a		; Hyp.cls 2078
            call #BB3F              ; KM SET DELAY [2079]
            di		; Hyp.cls 2080
            ld sp, (var_hyp_hsp)		; Hyp.cls 2081
            jr asm_1_2065_n_kr_end		; Hyp.cls 2082
asm_1_2065_n_kr_mul:                             ; A = A x f, 255 at most (0: 256 to the firmware - kept) [2083]
            or a		; Hyp.cls 2084
            ret z		; Hyp.cls 2085
            push hl		; Hyp.cls 2086
            ld e, a		; Hyp.cls 2087
            ld d, 0		; Hyp.cls 2088
            ld hl, 0		; Hyp.cls 2089
            ld a, (var_hyp_keyrep_f)		; Hyp.cls 2090
            ld b, a		; Hyp.cls 2091
asm_1_2065_n_kr_lp:		; Hyp.cls 2092
            add hl, de		; Hyp.cls 2093
            djnz asm_1_2065_n_kr_lp		; Hyp.cls 2094
            ld a, h		; Hyp.cls 2095
            or a		; Hyp.cls 2096
            ld a, l		; Hyp.cls 2097
            pop hl		; Hyp.cls 2098
            ret z		; Hyp.cls 2099
            ld a, 255		; Hyp.cls 2100
            ret		; Hyp.cls 2101
asm_1_2065_n_kr_end:		; Hyp.cls 2102
    ENDIF		; Hyp.cls 2103
			ret			; end of #asm

asm_1_2133_n:		; #asm, Hyp.cls line 2133 (normal)
            ld (var_hyp_sps), sp		; Hyp.cls 2134
            ld sp, (ntc_csp)		; Hyp.cls 2135
    IFNDEF NTC_ZXN		; Hyp.cls 2136
            call #B903              ; KL U ROM DISABLE: the task's top 16K, not a ROM (Library: [2137]
    ELSE		; Hyp.cls 2138
            xor a                   ; zxn: no ROMs to disable [2139]
    ENDIF		; Hyp.cls 2140
            di                      ; ROM has the keyword ROM on), while it runs [2141]
            ld (var_hyp_rrom), a		; Hyp.cls 2142
            ld a, 6		; Hyp.cls 2143
            ld (var_hyp_slc), a		; Hyp.cls 2144
            ld a, 1                 ; from BASIC: it has taken the characters (Collected) [2145]
            ld (var_hyp_rclr), a		; Hyp.cls 2146
asm_1_2133_n_rn_again:		; Hyp.cls 2147
            push ix                 ; IX, IY and [2148]
            push iy		; Hyp.cls 2149
            db #08                  ; ex af, af': the alternate registers kept - the [2150]
            exx                     ; firmware's (BC' = its ROM / mode setting); a task [2151]
            push af                 ; may use them [2152]
            push bc		; Hyp.cls 2153
            push de		; Hyp.cls 2154
            push hl		; Hyp.cls 2155
            exx		; Hyp.cls 2156
            db #08		; Hyp.cls 2157
            ld hl, asm_1_2133_n_rn_back		; Hyp.cls 2158
            push hl                 ; where main RAM carries on [2159]
            ld (ntc_bk_sp), sp		; Hyp.cls 2160
            ld a, (var_hyp_rclr)		; Hyp.cls 2161
            ld e, a                 ; E = 1: the bank empties its characters out (BASIC has them) [2162]
            ld a, (var_hyp_ra)		; Hyp.cls 2163
            ld hl, (var_hyp_rhl)		; Hyp.cls 2164
            ld bc, (var_hyp_run_setting)		; Hyp.cls 2165
    IFDEF NTC_ZXN		; Hyp.cls 2166
            ; hyp -> task: PIVOT on the HIGH slot (7). The task preserved all its registers on its own
            ; stack, so nothing has to ride the multi-step flip. The result (ra/rhl), rclr and the
            ; slot-0 base page are handed to the task through its own slot 7 - which the nextreg below
            ; exposes at #E000-#FFFF - before sb_hin maps slots 0-6 and sb_land pops the task back.
            push af                             ; ra + flags [2171]
            push de                             ; E = rclr [2172]
            push hl                             ; rhl [2173]
            call nxt_mem_bank                   ; A = the bank's first 16K Next bank (from its C2 setting) [2174]
            add a, a                            ; * 2 = the task's slot-0 base page [2175]
            ld e, a		; Hyp.cls 2176
            add a, 7                            ; its slot-7 page (the top 8K) [2177]
            ld d, a		; Hyp.cls 2178
            ld bc, #243B                        ; map the task's slot 7 in via the MMU ports (#243B/#253B - no Z80N opcode) [2179]
            ld a, #57		; Hyp.cls 2180
            out (c), a		; Hyp.cls 2181
            inc b		; Hyp.cls 2182
            out (c), d		; Hyp.cls 2183
            ld a, e		; Hyp.cls 2184
            ld (63185 + 0), a                  ; base page -> the task's own slot 7, for sb_hin [2185]
            pop hl		; Hyp.cls 2186
            ld (63185 + 3), hl                 ; rhl (far-call result) [2187]
            pop de		; Hyp.cls 2188
            ld a, e		; Hyp.cls 2189
            ld (63185 + 2), a                  ; rclr (sb_land's E) [2190]
            pop af		; Hyp.cls 2191
            ld (63185 + 1), a                  ; ra (far-call result) [2192]
            jp 65488                           ; into the task's own slot 7 (sb_hin at HISW): it maps slots 0-6, then -> sb_land [2193]
    ELSE		; Hyp.cls 2194
            jp ntc_bk_out           ; out (c), c: the task's bank; its #0046 lands it [2195]
    ENDIF		; Hyp.cls 2196
asm_1_2133_n_rn_back:		; Hyp.cls 2197
            ld (var_hyp_rcnt), ix         ; the characters it collected (the stubs put them in IX) [2198]
            db #08                  ; ex af, af' [2199]
            exx		; Hyp.cls 2200
            pop hl                  ; the alternate registers back [2201]
            pop de		; Hyp.cls 2202
            pop bc		; Hyp.cls 2203
            pop af		; Hyp.cls 2204
            exx		; Hyp.cls 2205
            db #08		; Hyp.cls 2206
            pop iy		; Hyp.cls 2207
            pop ix		; Hyp.cls 2208
            push af                 ; carry: a BDOS call (A = C, DE = DE) [2209]
            push bc		; Hyp.cls 2210
            ld bc, (ntc_rampt)      ; the window's page back [2211]
    IFDEF NTC_ZXN		; Hyp.cls 2212
            call nxt_win		; Hyp.cls 2213
    ELSE		; Hyp.cls 2214
            out (c), c		; Hyp.cls 2215
    ENDIF		; Hyp.cls 2216
            pop bc		; Hyp.cls 2217
            pop af		; Hyp.cls 2218
            jr c, asm_1_2133_n_rn_far		; Hyp.cls 2219
            rst #38                 ; an interrupt stopped the task: the firmware's handler [2220]
            di		; Hyp.cls 2221
            ld hl, var_hyp_slc            ; a time slice is SLICE interrupts: until it is used up the [2222]
            dec (hl)                ; task carries on straight away (no trip through BASIC) [2223]
            jr z, asm_1_2133_n_rn_int		; Hyp.cls 2224
            ld a, (ntc_isldue)      ; ... unless an interrupt class (the system keys) is due [2225]
            or a		; Hyp.cls 2226
            jr nz, asm_1_2133_n_rn_int		; Hyp.cls 2227
            xor a                   ; its characters stay in its bank (and the count goes on) [2228]
            ld (var_hyp_rclr), a		; Hyp.cls 2229
            jp asm_1_2133_n_rn_again		; Hyp.cls 2230
asm_1_2133_n_rn_int:		; Hyp.cls 2231
            ld hl, 0		; Hyp.cls 2232
            jr asm_1_2133_n_rn_end		; Hyp.cls 2233
asm_1_2133_n_rn_far:		; Hyp.cls 2234
            ld (var_hyp_rfn), a		; Hyp.cls 2235
            ld (var_hyp_rde), de		; Hyp.cls 2236
            ld hl, 1		; Hyp.cls 2237
asm_1_2133_n_rn_end:		; Hyp.cls 2238
            ld (var_hyp_run_run), hl		; Hyp.cls 2239
            ld a, (var_hyp_rrom)		; Hyp.cls 2240
    IFNDEF NTC_ZXN		; Hyp.cls 2241
            call #B90C              ; KL ROM RESTORE [2242]
    ENDIF		; Hyp.cls 2243
            di		; Hyp.cls 2244
            ld sp, (var_hyp_sps)		; Hyp.cls 2245

			ret			; end of #asm

fn_hyp_info:		; function info (asm keyword), Hyp.cls line 2255
            pop hl		; Hyp.cls 2256
            ld a, (hl)		; Hyp.cls 2257
            ld hl, fn_hyp_info_hi_p0		; Hyp.cls 2258
            or a		; Hyp.cls 2259
            jr z, fn_hyp_info_in_e		; Hyp.cls 2260
            ld hl, fn_hyp_info_hi_p0e - fn_hyp_info_hi_p0		; Hyp.cls 2261
            dec a		; Hyp.cls 2262
            jr z, fn_hyp_info_in_e		; Hyp.cls 2263
            ld hl, fn_hyp_info_sb_img		; Hyp.cls 2264
            dec a		; Hyp.cls 2265
            jr z, fn_hyp_info_in_e		; Hyp.cls 2266
            ld hl, fn_hyp_info_sb_end - fn_hyp_info_sb_start		; Hyp.cls 2267
            dec a		; Hyp.cls 2268
            jr z, fn_hyp_info_in_e		; Hyp.cls 2269
            ld hl, fn_hyp_info_sb_init		; Hyp.cls 2270
    IFDEF NTC_ZXN		; Hyp.cls 2271
            dec a		; Hyp.cls 2272
            jr z, fn_hyp_info_in_e		; Hyp.cls 2273
            ld hl, fn_hyp_info_hi_sw                        ; 5: the switch-back receiver's source (window image) [2274]
            dec a		; Hyp.cls 2275
            jr z, fn_hyp_info_in_e		; Hyp.cls 2276
            ld hl, fn_hyp_info_hi_swe - fn_hyp_info_hi_sw               ; 6: its length (copied below #FFFE: HISW) [2277]
    ENDIF		; Hyp.cls 2278
            dec a		; Hyp.cls 2279
            jr z, fn_hyp_info_in_e		; Hyp.cls 2280
            ld hl, fn_hyp_info_sb_rest                      ; 7: an interrupt frame's resume point (SlotFrame) [2281]
            dec a		; Hyp.cls 2282
            jr z, fn_hyp_info_in_e		; Hyp.cls 2283
            ld hl, fn_hyp_info_sb_far                       ; 8: a call frame's [2284]
fn_hyp_info_in_e:		; Hyp.cls 2285
            ex de, hl		; Hyp.cls 2286
            pop hl		; Hyp.cls 2287
            ld (hl), e		; Hyp.cls 2288
            inc hl		; Hyp.cls 2289
            ld (hl), d		; Hyp.cls 2290
            ret		; Hyp.cls 2291

			ret			; end of #asm

asm_1_3959_n:		; #asm, Hyp.cls line 3959 (normal)
    IFDEF NTC_ZXN		; Hyp.cls 3960
            ret                     ; ZX Next: no CPC firmware text layer to enable/disable [3961]
    ELSE		; Hyp.cls 3962
            ld (var_hyp_hsp), sp		; Hyp.cls 3963
            ld sp, (ntc_csp)		; Hyp.cls 3964
            ld a, (var_hyp_vdu_on)		; Hyp.cls 3965
            or a		; Hyp.cls 3966
            jr z, asm_1_3959_n_vd_off		; Hyp.cls 3967
            call #BB54              ; TXT VDU ENABLE [3968]
            jr asm_1_3959_n_vd_done		; Hyp.cls 3969
asm_1_3959_n_vd_off:		; Hyp.cls 3970
            call #BB57              ; TXT VDU DISABLE [3971]
asm_1_3959_n_vd_done:		; Hyp.cls 3972
            di		; Hyp.cls 3973
            ld sp, (var_hyp_hsp)		; Hyp.cls 3974
    ENDIF		; Hyp.cls 3975
			ret			; end of #asm

asm_1_3995_n:		; #asm, Hyp.cls line 3995 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 3996
            ld sp, (ntc_csp)		; Hyp.cls 3997
            ld (asm_1_3995_n_fl_ix), ix		; Hyp.cls 3998
            ld (asm_1_3995_n_fl_iy), iy		; Hyp.cls 3999
            ld a, 255		; Hyp.cls 4000
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 4001
            ld a, (var_hyp_filecall_slot)		; Hyp.cls 4002
            ld (asm_1_3995_n_fl_slot), a		; Hyp.cls 4003
            ld a, (var_hyp_filecall_f)		; Hyp.cls 4004
            cp 99		; Hyp.cls 4005
            jp z, asm_1_3995_n_fl_inst		; Hyp.cls 4006
            IF NTC_ROMLIB = 0		; Hyp.cls 4007
; the RAM discs' driver (RAMDISC.CYB's, in a page of its own at #4000) sees the call first:
; carry - it was one of its drives' (HL the answer), else on to the disc ROM. It gets IX = the
; call (f, fcb, slot, setting, dma, drive, buf; 100-105: drive = the hypervisor's drive), at
; #4003 a jump to fl_dx (its copies: it runs in the window, so can't switch it itself), at
; #4006 its page's RAM setting
            ASSERT var_hyp_filecall_buf - var_hyp_filecall_f = 12, "FileCall's parameters, one after another"		; Hyp.cls 4013
            ld a, (var_hyp_drs + 1)		; Hyp.cls 4014
            or a		; Hyp.cls 4015
            jr z, asm_1_3995_n_fl_nodrv		; Hyp.cls 4016
            di		; Hyp.cls 4017
            ld a, (var_hyp_filecall_f)		; Hyp.cls 4018
            cp 100		; Hyp.cls 4019
            jr c, asm_1_3995_n_fl_dr_go		; Hyp.cls 4020
            cp 106		; Hyp.cls 4021
            jr nc, asm_1_3995_n_fl_dr_go		; Hyp.cls 4022
            ld hl, (var_hyp_hdr)		; Hyp.cls 4023
            ld (var_hyp_filecall_drive), hl		; Hyp.cls 4024
asm_1_3995_n_fl_dr_go:		; Hyp.cls 4025
            ld bc, (var_hyp_drs)		; Hyp.cls 4026
    IFDEF NTC_ZXN		; Hyp.cls 4027
            call nxt_win		; Hyp.cls 4028
    ELSE		; Hyp.cls 4029
            out (c), c		; Hyp.cls 4030
    ENDIF		; Hyp.cls 4031
            ld hl, asm_1_3995_n_fl_dx		; Hyp.cls 4032
            ld (#4004), hl		; Hyp.cls 4033
            ld hl, (var_hyp_drs)		; Hyp.cls 4034
            ld (#4006), hl		; Hyp.cls 4035
            ld ix, var_hyp_filecall_f		; Hyp.cls 4036
            call #4000		; Hyp.cls 4037
            jr nc, asm_1_3995_n_fl_nodrv		; Hyp.cls 4038
            ld (asm_1_3995_n_fl_res16), hl		; Hyp.cls 4039
            ld a, 1		; Hyp.cls 4040
            ld (asm_1_3995_n_fl_r16), a		; Hyp.cls 4041
            jp asm_1_3995_n_fl_done		; Hyp.cls 4042
; fl_dx - A bytes (1-128) from HL to DE through dxb: IX = HL's RAM setting, IY = DE's (0:
; main RAM, no switch); the driver's page back in the window after. HL, DE on past them
asm_1_3995_n_fl_dx:		; Hyp.cls 4045
            ld (asm_1_3995_n_fl_dxn), a		; Hyp.cls 4046
            push de		; Hyp.cls 4047
            ld de, (var_hyp_dxb)		; Hyp.cls 4048
            push ix		; Hyp.cls 4049
            pop bc		; Hyp.cls 4050
            inc b		; Hyp.cls 4051
            dec b		; Hyp.cls 4052
            jr z, asm_1_3995_n_fl_dx1		; Hyp.cls 4053
    IFDEF NTC_ZXN		; Hyp.cls 4054
            call nxt_win		; Hyp.cls 4055
    ELSE		; Hyp.cls 4056
            out (c), c		; Hyp.cls 4057
    ENDIF		; Hyp.cls 4058
asm_1_3995_n_fl_dx1:		; Hyp.cls 4059
            ld c, a		; Hyp.cls 4060
            ld b, 0		; Hyp.cls 4061
            ldir		; Hyp.cls 4062
            pop de		; Hyp.cls 4063
            push hl		; Hyp.cls 4064
            push iy		; Hyp.cls 4065
            pop bc		; Hyp.cls 4066
            inc b		; Hyp.cls 4067
            dec b		; Hyp.cls 4068
            jr z, asm_1_3995_n_fl_dx2		; Hyp.cls 4069
    IFDEF NTC_ZXN		; Hyp.cls 4070
            call nxt_win		; Hyp.cls 4071
    ELSE		; Hyp.cls 4072
            out (c), c		; Hyp.cls 4073
    ENDIF		; Hyp.cls 4074
asm_1_3995_n_fl_dx2:		; Hyp.cls 4075
            ld hl, (var_hyp_dxb)		; Hyp.cls 4076
            ld a, (asm_1_3995_n_fl_dxn)		; Hyp.cls 4077
            ld c, a		; Hyp.cls 4078
            ld b, 0		; Hyp.cls 4079
            ldir		; Hyp.cls 4080
            pop hl		; Hyp.cls 4081
            ld bc, (var_hyp_drs)		; Hyp.cls 4082
    IFDEF NTC_ZXN		; Hyp.cls 4083
            call nxt_win		; Hyp.cls 4084
    ELSE		; Hyp.cls 4085
            out (c), c		; Hyp.cls 4086
    ENDIF		; Hyp.cls 4087
            ret		; Hyp.cls 4088
asm_1_3995_n_fl_dxn:     db 0		; Hyp.cls 4089
asm_1_3995_n_fl_nodrv:		; Hyp.cls 4090
            ENDIF		; Hyp.cls 4091
            di		; Hyp.cls 4092
            ld bc, (var_hyp_hps)          ; the rest runs in the hypervisor's page (window data from [4093]
    IFDEF NTC_ZXN		; Hyp.cls 4094
            call nxt_win  ; #5300: fp_go) [4095]
    ELSE		; Hyp.cls 4096
            out (c), c  ; #5300: fp_go) [4097]
    ENDIF		; Hyp.cls 4098
            call asm_1_3995_n_fp_go		; Hyp.cls 4099
            jp asm_1_3995_n_fl_done		; Hyp.cls 4100
; 99: the window data (#5300 to fp_end: the bank image, the page code) copied from main RAM's
; own #4000-#7FFF (where the file put it) into the hypervisor's page, through buf; once, at the
; start, before anything else uses main RAM's #4000-#7FFF
asm_1_3995_n_fl_inst:		; Hyp.cls 4104
    IFDEF NTC_ZXN		; Hyp.cls 4105
            ld hl, #4000            ; (zxn: the SD card's code is there) [4106]
    ELSE		; Hyp.cls 4107
            ld hl, #5300		; Hyp.cls 4108
    ENDIF		; Hyp.cls 4109
asm_1_3995_n_fl_in_lp:		; Hyp.cls 4110
            push hl		; Hyp.cls 4111
            ld bc, #7FC0            ; main RAM's own (zxn: bank 9 = the hypervisor's own pages 18, 19, holding the loaded image) [4112]
    IFDEF NTC_ZXN		; Hyp.cls 4113
            call asm_1_3995_n_fl_zxn_map		; Hyp.cls 4114
    ELSE		; Hyp.cls 4115
            out (c), c		; Hyp.cls 4116
    ENDIF		; Hyp.cls 4117
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4118
            ld bc, 128		; Hyp.cls 4119
            ldir		; Hyp.cls 4120
            ld bc, (var_hyp_hps)		; Hyp.cls 4121
    IFDEF NTC_ZXN		; Hyp.cls 4122
            call asm_1_3995_n_fl_zxn_map		; Hyp.cls 4123
    ELSE		; Hyp.cls 4124
            out (c), c		; Hyp.cls 4125
    ENDIF		; Hyp.cls 4126
            pop de		; Hyp.cls 4127
            push de		; Hyp.cls 4128
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 4129
            ld bc, 128		; Hyp.cls 4130
            ldir		; Hyp.cls 4131
            pop hl		; Hyp.cls 4132
            ld bc, 128		; Hyp.cls 4133
            add hl, bc		; Hyp.cls 4134
            ld de, asm_1_3995_n_fp_end		; Hyp.cls 4135
            or a		; Hyp.cls 4136
            sbc hl, de		; Hyp.cls 4137
            add hl, de		; Hyp.cls 4138
            jr c, asm_1_3995_n_fl_in_lp		; Hyp.cls 4139
            xor a		; Hyp.cls 4140
            ld (asm_1_3995_n_fl_res), a		; Hyp.cls 4141
    IFDEF NTC_ZXN		; Hyp.cls 4142
            ld hl, var_hyp_filecall_f              ; (the SD card: its drive set up, with where these are; then fl_done) [4143]
            ld de, var_hyp_fin		; Hyp.cls 4144
            ld bc, var_hyp_fout		; Hyp.cls 4145
            jp sd_h_init		; Hyp.cls 4146
    ELSE		; Hyp.cls 4147
            jp asm_1_3995_n_fl_done		; Hyp.cls 4148
    ENDIF		; Hyp.cls 4149
    IFDEF NTC_ZXN		; Hyp.cls 4150
; fl_zxn_map - BC = a RAM setting -> its 16K bank into the window (slots 2, 3) via the MMU
; (nxt_win), noted in ntc_rampt as the Memory class's mem_se_out notes its. Keeps every register
asm_1_3995_n_fl_zxn_map:		; Hyp.cls 4153
            ld (ntc_rampt), bc		; Hyp.cls 4154
            jp nxt_win		; Hyp.cls 4155
    ENDIF		; Hyp.cls 4156
; ---- what the page code can't do itself (it runs in the window): switch the window to a slot's
; page and back. Each puts the hypervisor's page back in the window
asm_1_3995_n_fl_sel:                             ; the slot's page holding HL in the window: HL = there [4159]
            push de		; Hyp.cls 4160
            ld a, h		; Hyp.cls 4161
            rlca		; Hyp.cls 4162
            rlca		; Hyp.cls 4163
            and 3		; Hyp.cls 4164
            add a, 4		; Hyp.cls 4165
            ld e, a		; Hyp.cls 4166
            ld bc, (var_hyp_filecall_setting)		; Hyp.cls 4167
            ld a, c		; Hyp.cls 4168
            and #F8		; Hyp.cls 4169
            or e		; Hyp.cls 4170
            ld c, a		; Hyp.cls 4171
    IFDEF NTC_ZXN		; Hyp.cls 4172
            call nxt_win		; Hyp.cls 4173
    ELSE		; Hyp.cls 4174
            out (c), c		; Hyp.cls 4175
    ENDIF		; Hyp.cls 4176
            ld a, h		; Hyp.cls 4177
            and #3F		; Hyp.cls 4178
            or #40		; Hyp.cls 4179
            ld h, a		; Hyp.cls 4180
            pop de		; Hyp.cls 4181
            ret		; Hyp.cls 4182
asm_1_3995_n_fl_peek:                            ; A = the slot's byte at HL (BC, DE, HL kept) [4183]
            push bc		; Hyp.cls 4184
            push hl		; Hyp.cls 4185
            call asm_1_3995_n_fl_sel		; Hyp.cls 4186
            ld a, (hl)		; Hyp.cls 4187
asm_1_3995_n_fl_pk_back:		; Hyp.cls 4188
            ld bc, (var_hyp_hps)		; Hyp.cls 4189
    IFDEF NTC_ZXN		; Hyp.cls 4190
            call nxt_win		; Hyp.cls 4191
    ELSE		; Hyp.cls 4192
            out (c), c		; Hyp.cls 4193
    ENDIF		; Hyp.cls 4194
            pop hl		; Hyp.cls 4195
            pop bc		; Hyp.cls 4196
            ret		; Hyp.cls 4197
asm_1_3995_n_fl_poke:                            ; the slot's byte at HL = A (BC, DE, HL kept) [4198]
            push bc		; Hyp.cls 4199
            push hl		; Hyp.cls 4200
            push af		; Hyp.cls 4201
            call asm_1_3995_n_fl_sel		; Hyp.cls 4202
            pop af		; Hyp.cls 4203
            ld (hl), a		; Hyp.cls 4204
            jr asm_1_3995_n_fl_pk_back		; Hyp.cls 4205
asm_1_3995_n_fl_toslot:                          ; BC bytes from DE (main RAM) to the slot's HL (all in one of [4206]
            push bc                 ; its pages: fl_fits) [4207]
            call asm_1_3995_n_fl_sel		; Hyp.cls 4208
            pop bc		; Hyp.cls 4209
            ex de, hl		; Hyp.cls 4210
            ldir		; Hyp.cls 4211
            jr asm_1_3995_n_fl_blk_back		; Hyp.cls 4212
asm_1_3995_n_fl_fromslot:                        ; BC bytes from the slot's HL (in one page) to DE (main RAM) [4213]
            push bc		; Hyp.cls 4214
            call asm_1_3995_n_fl_sel		; Hyp.cls 4215
            pop bc		; Hyp.cls 4216
            ldir		; Hyp.cls 4217
asm_1_3995_n_fl_blk_back:		; Hyp.cls 4218
            ld bc, (var_hyp_hps)		; Hyp.cls 4219
    IFDEF NTC_ZXN		; Hyp.cls 4220
            call nxt_win		; Hyp.cls 4221
    ELSE		; Hyp.cls 4222
            out (c), c		; Hyp.cls 4223
    ENDIF		; Hyp.cls 4224
            ret		; Hyp.cls 4225
asm_1_3995_n_fl_done:		; Hyp.cls 4226
            di		; Hyp.cls 4227
            ld bc, (ntc_rampt)      ; the page that was in the window back [4228]
    IFDEF NTC_ZXN		; Hyp.cls 4229
            call nxt_win		; Hyp.cls 4230
    ELSE		; Hyp.cls 4231
            out (c), c		; Hyp.cls 4232
    ENDIF		; Hyp.cls 4233
            ld a, (asm_1_3995_n_fl_res)		; Hyp.cls 4234
            ld l, a		; Hyp.cls 4235
            ld h, 0		; Hyp.cls 4236
            ld a, (asm_1_3995_n_fl_r16)		; Hyp.cls 4237
            or a		; Hyp.cls 4238
            jr z, asm_1_3995_n_fl_d8		; Hyp.cls 4239
            ld hl, (asm_1_3995_n_fl_res16)		; Hyp.cls 4240
            xor a		; Hyp.cls 4241
            ld (asm_1_3995_n_fl_r16), a		; Hyp.cls 4242
asm_1_3995_n_fl_d8:		; Hyp.cls 4243
            ld (var_hyp_filecall_filecall), hl		; Hyp.cls 4244
            ld ix, (asm_1_3995_n_fl_ix)		; Hyp.cls 4245
            ld iy, (asm_1_3995_n_fl_iy)		; Hyp.cls 4246
            ld sp, (var_hyp_hsp)		; Hyp.cls 4247
            jp asm_1_3995_n_fl_exit		; Hyp.cls 4248
asm_1_3995_n_fl_ix:      dw 0		; Hyp.cls 4249
asm_1_3995_n_fl_iy:      dw 0		; Hyp.cls 4250
asm_1_3995_n_fl_res:     db 0		; Hyp.cls 4251
asm_1_3995_n_fl_r16:     db 0                    ; 1: the result is fl_res16 [4252]
asm_1_3995_n_fl_res16:   dw 0		; Hyp.cls 4253
asm_1_3995_n_fl_slot:    db 0		; Hyp.cls 4254
; (main RAM: the page code calls them - no room left in the page)
asm_1_3995_n_fl_isin:                            ; Z: the file being read is this slot's, this FCB [4256]
            ld a, (var_hyp_fin)		; Hyp.cls 4257
            ld hl, asm_1_3995_n_fl_infcb		; Hyp.cls 4258
            jr asm_1_3995_n_fl_is		; Hyp.cls 4259
asm_1_3995_n_fl_isout:		; Hyp.cls 4260
            ld a, (var_hyp_fout)		; Hyp.cls 4261
            ld hl, asm_1_3995_n_fl_outfcb		; Hyp.cls 4262
asm_1_3995_n_fl_is:                              ; (its FCB: the one it was opened with - or, the first [4263]
            ld b, a                 ; call after with another, that one: a program's own copy [4264]
            ld a, (asm_1_3995_n_fl_slot)         ; of it, BBC BASIC's channels) [4265]
            cp b		; Hyp.cls 4266
            ret nz		; Hyp.cls 4267
            ld e, (hl)		; Hyp.cls 4268
            inc hl		; Hyp.cls 4269
            ld d, (hl)		; Hyp.cls 4270
            inc hl		; Hyp.cls 4271
            push hl		; Hyp.cls 4272
            call asm_1_3995_n_fl_cmpf		; Hyp.cls 4273
            pop de		; Hyp.cls 4274
            ret z		; Hyp.cls 4275
            ld a, (de)              ; (the open's FCB still: this one from now on - unless it [4276]
            xor 1                   ; is the other file's: a program reading the record it [4277]
            ret nz                  ; writes, through that file's FCB) [4278]
            push de		; Hyp.cls 4279
            ld a, (var_hyp_fin)		; Hyp.cls 4280
            ld de, (asm_1_3995_n_fl_infcb)		; Hyp.cls 4281
            call asm_1_3995_n_fl_oth		; Hyp.cls 4282
            jr z, asm_1_3995_n_fl_is_no		; Hyp.cls 4283
            ld a, (var_hyp_fout)		; Hyp.cls 4284
            ld de, (asm_1_3995_n_fl_outfcb)		; Hyp.cls 4285
            call asm_1_3995_n_fl_oth		; Hyp.cls 4286
asm_1_3995_n_fl_is_no:		; Hyp.cls 4287
            pop de		; Hyp.cls 4288
            jr nz, asm_1_3995_n_fl_is_re		; Hyp.cls 4289
            inc a                   ; (NZ: not this one) [4290]
            ret		; Hyp.cls 4291
asm_1_3995_n_fl_is_re:		; Hyp.cls 4292
            xor a		; Hyp.cls 4293
            ld (de), a		; Hyp.cls 4294
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4295
            ex de, hl		; Hyp.cls 4296
            dec hl		; Hyp.cls 4297
            ld (hl), d		; Hyp.cls 4298
            dec hl		; Hyp.cls 4299
            ld (hl), e		; Hyp.cls 4300
            ret		; Hyp.cls 4301
asm_1_3995_n_fl_oth:                             ; Z: the slot's file (A: fin / fout), its FCB DE the call's [4302]
            ld b, a		; Hyp.cls 4303
            ld a, (asm_1_3995_n_fl_slot)		; Hyp.cls 4304
            cp b		; Hyp.cls 4305
            ret nz		; Hyp.cls 4306
asm_1_3995_n_fl_cmpf:                            ; Z: the call's FCB is DE [4307]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4308
            or a		; Hyp.cls 4309
            sbc hl, de		; Hyp.cls 4310
            ret		; Hyp.cls 4311
    IFDEF NTC_ZXN		; Hyp.cls 4312
; ---- zxn: the boot archive is the drive here - the NEX's data banks (Option NexData in Main.bas,
; made by tools/nexarc/nexarc.py): block 0 the directory ("CARC", the entries as a word at 4, then
; from 16 an entry of 16 bytes each: the name 8 + 3, the length 3 bytes, the first record 2 bytes -
; 128 byte records from the archive's start), then the files. Read only, as the CPC's CAS IN:
; a file opened by name, read a record at a time. A record's page is mapped into slot 6 (#C000-
; #DFFF: page 10 there otherwise, nothing of the hypervisor's) while it is copied. In main RAM (not
; the window data: the page code calls it here - room below #6000 there)
asm_1_3995_n_fl_aopen:   db 0                    ; 1: a file is open [4320]
asm_1_3995_n_fl_arec:    dw 0                    ; its record being read (from the archive's start) [4321]
asm_1_3995_n_fl_aoff:    db 0                    ; where in that record the next byte is (0-127) [4322]
asm_1_3995_n_fl_aleft:   dw 0                    ; bytes left in it (65535 at most: a file is read to its end) [4323]
asm_1_3995_n_fl_aname:   ds 11                   ; the name looked for, 8 + 3 (spaces, capitals) [4324]
; fl_arc_pg - HL = a record number: its page into slot 6, HL = the record's address there (#C000-
; #DF80). Keeps BC, DE
asm_1_3995_n_fl_arc_pg:		; Hyp.cls 4327
            push bc		; Hyp.cls 4328
            push de		; Hyp.cls 4329
            ld a, l		; Hyp.cls 4330
            and 63		; Hyp.cls 4331
            srl a		; Hyp.cls 4332
            or #C0		; Hyp.cls 4333
            ld d, a		; Hyp.cls 4334
            ld a, l		; Hyp.cls 4335
            and 1		; Hyp.cls 4336
            rrca		; Hyp.cls 4337
            ld e, a                 ; DE = #C000 + (record and 63) * 128 [4338]
            ld a, l		; Hyp.cls 4339
            rlca		; Hyp.cls 4340
            rlca		; Hyp.cls 4341
            and 1		; Hyp.cls 4342
            ld c, a                 ; C = the 8K page of the 16K block: (record / 64) and 1 [4343]
            ld a, l		; Hyp.cls 4344
            rlca		; Hyp.cls 4345
            and 1		; Hyp.cls 4346
            ld b, a		; Hyp.cls 4347
            ld a, h		; Hyp.cls 4348
            add a, a		; Hyp.cls 4349
            or b                    ; A = the 16K block: record / 128 [4350]
            ld hl, ntc_nexdata      ; the blocks' banks (the count first; the lengths keep a read in) [4351]
            inc hl		; Hyp.cls 4352
            add a, l		; Hyp.cls 4353
            ld l, a		; Hyp.cls 4354
            jr nc, asm_1_3995_n_fl_ap_nc		; Hyp.cls 4355
            inc h		; Hyp.cls 4356
asm_1_3995_n_fl_ap_nc:		; Hyp.cls 4357
            ld a, (hl)              ; the bank [4358]
            add a, a		; Hyp.cls 4359
            add a, c                ; its page [4360]
            ex de, hl               ; HL = the address [4361]
            ld e, a		; Hyp.cls 4362
            ld bc, #243B		; Hyp.cls 4363
            ld a, #56		; Hyp.cls 4364
            out (c), a		; Hyp.cls 4365
            inc b		; Hyp.cls 4366
            out (c), e              ; slot 6 = the page [4367]
            pop de		; Hyp.cls 4368
            pop bc		; Hyp.cls 4369
            ret		; Hyp.cls 4370
; fl_arc_off - page 10 back in slot 6. Keeps BC, DE, HL
asm_1_3995_n_fl_arc_off:		; Hyp.cls 4372
            push bc		; Hyp.cls 4373
            ld bc, #243B		; Hyp.cls 4374
            ld a, #56		; Hyp.cls 4375
            out (c), a		; Hyp.cls 4376
            inc b		; Hyp.cls 4377
            ld a, 10		; Hyp.cls 4378
            out (c), a		; Hyp.cls 4379
            pop bc		; Hyp.cls 4380
            ret		; Hyp.cls 4381
; fl_arc_nm - fl_aname = fl_name_s's NAME.EXT as 8 + 3 (a drive "X:" in front skipped; no paths)
asm_1_3995_n_fl_arc_nm:		; Hyp.cls 4383
            ld hl, asm_1_3995_n_fl_aname		; Hyp.cls 4384
            ld b, 11		; Hyp.cls 4385
asm_1_3995_n_fl_an_sp:		; Hyp.cls 4386
            ld (hl), ' '		; Hyp.cls 4387
            inc hl		; Hyp.cls 4388
            djnz asm_1_3995_n_fl_an_sp		; Hyp.cls 4389
            ld hl, asm_1_3995_n_fl_name_s		; Hyp.cls 4390
            ld a, (hl)		; Hyp.cls 4391
            or a		; Hyp.cls 4392
            ret z		; Hyp.cls 4393
            ld b, a		; Hyp.cls 4394
            inc hl		; Hyp.cls 4395
            ld a, b		; Hyp.cls 4396
            cp 2		; Hyp.cls 4397
            jr c, asm_1_3995_n_fl_an_go		; Hyp.cls 4398
            inc hl		; Hyp.cls 4399
            ld a, (hl)		; Hyp.cls 4400
            dec hl		; Hyp.cls 4401
            cp ':'		; Hyp.cls 4402
            jr nz, asm_1_3995_n_fl_an_go		; Hyp.cls 4403
            inc hl                  ; "X:" skipped [4404]
            inc hl		; Hyp.cls 4405
            dec b		; Hyp.cls 4406
            dec b		; Hyp.cls 4407
            ret z		; Hyp.cls 4408
asm_1_3995_n_fl_an_go:		; Hyp.cls 4409
            ld de, asm_1_3995_n_fl_aname		; Hyp.cls 4410
            ld c, 8                 ; characters left in this part [4411]
asm_1_3995_n_fl_an_lp:		; Hyp.cls 4412
            ld a, (hl)		; Hyp.cls 4413
            inc hl		; Hyp.cls 4414
            cp '.'		; Hyp.cls 4415
            jr nz, asm_1_3995_n_fl_an_c		; Hyp.cls 4416
            ld de, asm_1_3995_n_fl_aname + 8     ; the extension [4417]
            ld c, 3		; Hyp.cls 4418
            jr asm_1_3995_n_fl_an_nx		; Hyp.cls 4419
asm_1_3995_n_fl_an_c:                            ; (capitals already: an FCB's, or Main's command line) [4420]
            inc c		; Hyp.cls 4421
            dec c		; Hyp.cls 4422
            jr z, asm_1_3995_n_fl_an_nx          ; (a part longer than its 8 / 3: the rest dropped) [4423]
            ld (de), a		; Hyp.cls 4424
            inc de		; Hyp.cls 4425
            dec c		; Hyp.cls 4426
asm_1_3995_n_fl_an_nx:		; Hyp.cls 4427
            djnz asm_1_3995_n_fl_an_lp		; Hyp.cls 4428
            ret		; Hyp.cls 4429
; (fl_inopen, fl_rdrec, fl_inclose are the SD card's sd_h_* here, which come to these - the
; archive's - for a name with no path)
asm_1_3995_n_fl_inopen: EQU sd_h_inopen		; Hyp.cls 4432
asm_1_3995_n_fl_rdrec: EQU sd_h_rdrec		; Hyp.cls 4433
asm_1_3995_n_fl_inclose: EQU sd_h_inclose		; Hyp.cls 4434
asm_1_3995_n_fl_inopen_a:                        ; open fl_name_s to read: carry = done [4435]
            call asm_1_3995_n_fl_arc_nm		; Hyp.cls 4436
            ld hl, 0		; Hyp.cls 4437
            call asm_1_3995_n_fl_arc_pg          ; the directory: HL = #C000 [4438]
            ld de, 4		; Hyp.cls 4439
            add hl, de		; Hyp.cls 4440
            ld e, (hl)		; Hyp.cls 4441
            inc hl		; Hyp.cls 4442
            ld d, (hl)              ; DE = the entries [4443]
            ld bc, 0                ; BC = this entry [4444]
asm_1_3995_n_fl_ao_lp:		; Hyp.cls 4445
            ld a, c		; Hyp.cls 4446
            cp e		; Hyp.cls 4447
            ld a, b		; Hyp.cls 4448
            sbc a, d		; Hyp.cls 4449
            jr nc, asm_1_3995_n_fl_ao_no         ; (BC = DE: all seen) [4450]
            push bc		; Hyp.cls 4451
            push de		; Hyp.cls 4452
            inc bc                  ; the entry's record: (16 + 16 * n) / 128 = (n + 1) / 8 [4453]
            ld h, b		; Hyp.cls 4454
            ld l, c		; Hyp.cls 4455
            srl h		; Hyp.cls 4456
            rr l		; Hyp.cls 4457
            srl h		; Hyp.cls 4458
            rr l		; Hyp.cls 4459
            srl h		; Hyp.cls 4460
            rr l		; Hyp.cls 4461
            call asm_1_3995_n_fl_arc_pg		; Hyp.cls 4462
            ld a, c                 ; in it: ((n + 1) and 7) * 16 [4463]
            and 7		; Hyp.cls 4464
            add a, a		; Hyp.cls 4465
            add a, a		; Hyp.cls 4466
            add a, a		; Hyp.cls 4467
            add a, a		; Hyp.cls 4468
            add a, l		; Hyp.cls 4469
            ld l, a		; Hyp.cls 4470
            ld de, asm_1_3995_n_fl_aname		; Hyp.cls 4471
            ld b, 11		; Hyp.cls 4472
asm_1_3995_n_fl_ao_cmp:		; Hyp.cls 4473
            ld a, (de)		; Hyp.cls 4474
            cp (hl)		; Hyp.cls 4475
            jr nz, asm_1_3995_n_fl_ao_nx		; Hyp.cls 4476
            inc hl		; Hyp.cls 4477
            inc de		; Hyp.cls 4478
            djnz asm_1_3995_n_fl_ao_cmp		; Hyp.cls 4479
            ld e, (hl)              ; found: the length (its third byte: 65535 at most here) [4480]
            inc hl		; Hyp.cls 4481
            ld d, (hl)		; Hyp.cls 4482
            inc hl		; Hyp.cls 4483
            ld a, (hl)		; Hyp.cls 4484
            inc hl		; Hyp.cls 4485
            or a		; Hyp.cls 4486
            jr z, asm_1_3995_n_fl_ao_ln		; Hyp.cls 4487
            ld de, 65535		; Hyp.cls 4488
asm_1_3995_n_fl_ao_ln:		; Hyp.cls 4489
            ld (asm_1_3995_n_fl_aleft), de		; Hyp.cls 4490
            ld e, (hl)		; Hyp.cls 4491
            inc hl		; Hyp.cls 4492
            ld d, (hl)		; Hyp.cls 4493
            ld (asm_1_3995_n_fl_arec), de        ; its first record [4494]
            xor a		; Hyp.cls 4495
            ld (asm_1_3995_n_fl_aoff), a		; Hyp.cls 4496
            inc a		; Hyp.cls 4497
            ld (asm_1_3995_n_fl_aopen), a		; Hyp.cls 4498
            pop de		; Hyp.cls 4499
            pop bc		; Hyp.cls 4500
            call asm_1_3995_n_fl_arc_off         ; (fl_hdr not set: BDOS 30 #C7 isn't answered here) [4501]
            call sd_h_ahdr          ; an AMSDOS header read past (as AMSDOS does on the CPC) [4502]
            scf		; Hyp.cls 4503
            ret		; Hyp.cls 4504
asm_1_3995_n_fl_ao_nx:		; Hyp.cls 4505
            pop de		; Hyp.cls 4506
            pop bc		; Hyp.cls 4507
            inc bc		; Hyp.cls 4508
            jr asm_1_3995_n_fl_ao_lp		; Hyp.cls 4509
asm_1_3995_n_fl_ao_no:		; Hyp.cls 4510
            call asm_1_3995_n_fl_arc_off		; Hyp.cls 4511
            or a		; Hyp.cls 4512
            ret		; Hyp.cls 4513
asm_1_3995_n_fl_inclose_a:		; Hyp.cls 4514
            xor a		; Hyp.cls 4515
            ld (var_hyp_fin), a		; Hyp.cls 4516
            ld (asm_1_3995_n_fl_aopen), a		; Hyp.cls 4517
            ret		; Hyp.cls 4518
asm_1_3995_n_fl_rdrec_a:                         ; read up to fl_n bytes (128) into buf: A = how many (Z [4519]
            ld a, (asm_1_3995_n_fl_aopen)        ; none), HL past them [4520]
            or a		; Hyp.cls 4521
            jr z, asm_1_3995_n_fl_rr_none		; Hyp.cls 4522
            ld a, (asm_1_3995_n_fl_n)		; Hyp.cls 4523
            ld b, a                 ; B = wanted [4524]
            ld a, (asm_1_3995_n_fl_aoff)		; Hyp.cls 4525
            ld c, a		; Hyp.cls 4526
            ld a, 128		; Hyp.cls 4527
            sub c                   ; what is left of this record [4528]
            cp b		; Hyp.cls 4529
            jr nc, asm_1_3995_n_fl_rr_w1		; Hyp.cls 4530
            ld b, a                 ; (fewer: to its end) [4531]
asm_1_3995_n_fl_rr_w1:		; Hyp.cls 4532
            ld de, (asm_1_3995_n_fl_aleft)		; Hyp.cls 4533
            ld a, d		; Hyp.cls 4534
            or a		; Hyp.cls 4535
            jr nz, asm_1_3995_n_fl_rr_w2		; Hyp.cls 4536
            ld a, e		; Hyp.cls 4537
            cp b		; Hyp.cls 4538
            jr nc, asm_1_3995_n_fl_rr_w2		; Hyp.cls 4539
            ld b, e                 ; (fewer: to the file's end) [4540]
asm_1_3995_n_fl_rr_w2:		; Hyp.cls 4541
            ld a, b		; Hyp.cls 4542
            or a		; Hyp.cls 4543
            jr z, asm_1_3995_n_fl_rr_none		; Hyp.cls 4544
            ld a, e                 ; left - B [4545]
            sub b		; Hyp.cls 4546
            ld e, a		; Hyp.cls 4547
            ld a, d		; Hyp.cls 4548
            sbc a, 0		; Hyp.cls 4549
            ld d, a		; Hyp.cls 4550
            ld (asm_1_3995_n_fl_aleft), de		; Hyp.cls 4551
            push bc		; Hyp.cls 4552
            ld hl, (asm_1_3995_n_fl_arec)		; Hyp.cls 4553
            call asm_1_3995_n_fl_arc_pg          ; HL = the record in slot 6 [4554]
            ld a, (asm_1_3995_n_fl_aoff)		; Hyp.cls 4555
            add a, l		; Hyp.cls 4556
            ld l, a                 ; (+ 0-127: no carry out of the record's 128) [4557]
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4558
            pop bc		; Hyp.cls 4559
            ld a, c                 ; the offset on: 128 = the next record [4560]
            add a, b		; Hyp.cls 4561
            ld c, b		; Hyp.cls 4562
            ld b, 0		; Hyp.cls 4563
            push bc		; Hyp.cls 4564
            ldir		; Hyp.cls 4565
            pop bc		; Hyp.cls 4566
            ex de, hl               ; HL = buf past the bytes (the caller pads from there) [4567]
            cp 128		; Hyp.cls 4568
            jr c, asm_1_3995_n_fl_rr_off		; Hyp.cls 4569
            push hl		; Hyp.cls 4570
            ld hl, (asm_1_3995_n_fl_arec)		; Hyp.cls 4571
            inc hl		; Hyp.cls 4572
            ld (asm_1_3995_n_fl_arec), hl		; Hyp.cls 4573
            pop hl		; Hyp.cls 4574
            xor a		; Hyp.cls 4575
asm_1_3995_n_fl_rr_off:		; Hyp.cls 4576
            ld (asm_1_3995_n_fl_aoff), a		; Hyp.cls 4577
            call asm_1_3995_n_fl_arc_off		; Hyp.cls 4578
            ld a, 128		; Hyp.cls 4579
            ld (asm_1_3995_n_fl_n), a            ; (128 again for the next) [4580]
            ld a, c		; Hyp.cls 4581
            or a		; Hyp.cls 4582
            ret		; Hyp.cls 4583
asm_1_3995_n_fl_rr_none:		; Hyp.cls 4584
            ld a, 128		; Hyp.cls 4585
            ld (asm_1_3995_n_fl_n), a		; Hyp.cls 4586
            xor a		; Hyp.cls 4587
            ret		; Hyp.cls 4588
    ENDIF		; Hyp.cls 4589
asm_1_3995_n_fl_exit:		; Hyp.cls 6081
			ret			; end of #asm

asm_1_6093_n:		; #asm, Hyp.cls line 6093 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 6094
            ld sp, (ntc_csp)		; Hyp.cls 6095
            ld bc, (var_hyp_hps)          ; (the buffers: the hypervisor's page) [6096]
    IFDEF NTC_ZXN		; Hyp.cls 6097
            call nxt_win		; Hyp.cls 6098
    ELSE		; Hyp.cls 6099
            out (c), c		; Hyp.cls 6100
    ENDIF		; Hyp.cls 6101
            ld a, (var_hyp_fileshut_slot)		; Hyp.cls 6102
            ld b, a		; Hyp.cls 6103
            ld a, (var_hyp_fin)		; Hyp.cls 6104
            cp b		; Hyp.cls 6105
            jr nz, asm_1_6093_n_fs_out		; Hyp.cls 6106
            xor a		; Hyp.cls 6107
            ld (var_hyp_fin), a		; Hyp.cls 6108
    IFDEF NTC_ZXN		; Hyp.cls 6109
            push bc		; Hyp.cls 6110
            call sd_shut_in         ; (the SD card's file, when it is one) [6111]
            pop bc		; Hyp.cls 6112
    ELSE		; Hyp.cls 6113
            push bc		; Hyp.cls 6114
            call #BC7A              ; CAS IN CLOSE [6115]
            di		; Hyp.cls 6116
            pop bc		; Hyp.cls 6117
    ENDIF		; Hyp.cls 6118
asm_1_6093_n_fs_out:		; Hyp.cls 6119
            ld a, (var_hyp_fout)		; Hyp.cls 6120
            cp b		; Hyp.cls 6121
            jr nz, asm_1_6093_n_fs_done		; Hyp.cls 6122
            xor a		; Hyp.cls 6123
            ld (var_hyp_fout), a		; Hyp.cls 6124
    IFDEF NTC_ZXN		; Hyp.cls 6125
            call sd_shut_out		; Hyp.cls 6126
    ELSE		; Hyp.cls 6127
            call #BC8F              ; CAS OUT CLOSE [6128]
            di		; Hyp.cls 6129
    ENDIF		; Hyp.cls 6130
asm_1_6093_n_fs_done:		; Hyp.cls 6131
            ld bc, (ntc_rampt)		; Hyp.cls 6132
    IFDEF NTC_ZXN		; Hyp.cls 6133
            call nxt_win		; Hyp.cls 6134
    ELSE		; Hyp.cls 6135
            out (c), c		; Hyp.cls 6136
    ENDIF		; Hyp.cls 6137
            ld sp, (var_hyp_hsp)		; Hyp.cls 6138
			ret			; end of #asm

fn_hyp_usesvc:		; sub usesvc (asm keyword), Hyp.cls line 6164
            ld hl, (ntc_rampt)		; Hyp.cls 6165
            ld (var_hyp_svp), hl		; Hyp.cls 6166
			ret			; end of #asm

asm_1_6183_n:		; #asm, Hyp.cls line 6183 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 6184
            ld sp, (ntc_csp)		; Hyp.cls 6185
            ld (asm_1_6183_n_sv_ix), ix		; Hyp.cls 6186
            ld (asm_1_6183_n_sv_iy), iy		; Hyp.cls 6187
            di		; Hyp.cls 6188
            ld a, (var_hyp_svc_t)		; Hyp.cls 6189
            or a		; Hyp.cls 6190
            jr z, asm_1_6183_n_sv_inst		; Hyp.cls 6191
            ld bc, (var_hyp_svp)		; Hyp.cls 6192
    IFDEF NTC_ZXN		; Hyp.cls 6193
            call nxt_win		; Hyp.cls 6194
    ELSE		; Hyp.cls 6195
            out (c), c		; Hyp.cls 6196
    ENDIF		; Hyp.cls 6197
            call asm_1_6183_n_sv_go              ; (in the service page) A = the answer [6198]
asm_1_6183_n_sv_back:		; Hyp.cls 6199
            di		; Hyp.cls 6200
            ld l, a		; Hyp.cls 6201
            ld h, 0		; Hyp.cls 6202
            ld (var_hyp_svc_svc), hl		; Hyp.cls 6203
            ld bc, (ntc_rampt)      ; the page that was in the window back [6204]
    IFDEF NTC_ZXN		; Hyp.cls 6205
            call nxt_win		; Hyp.cls 6206
    ELSE		; Hyp.cls 6207
            out (c), c		; Hyp.cls 6208
    ENDIF		; Hyp.cls 6209
            ld ix, (asm_1_6183_n_sv_ix)		; Hyp.cls 6210
            ld iy, (asm_1_6183_n_sv_iy)		; Hyp.cls 6211
            ld sp, (var_hyp_hsp)		; Hyp.cls 6212
            jp asm_1_6183_n_sv_exit		; Hyp.cls 6213
asm_1_6183_n_sv_inst:		; Hyp.cls 6214
            ld hl, #6000		; Hyp.cls 6215
asm_1_6183_n_sv_in_lp:		; Hyp.cls 6216
            push hl		; Hyp.cls 6217
            ld bc, #7FC0            ; main RAM's own [6218]
    IFDEF NTC_ZXN		; Hyp.cls 6219
            call nxt_win		; Hyp.cls 6220
    ELSE		; Hyp.cls 6221
            out (c), c		; Hyp.cls 6222
    ENDIF		; Hyp.cls 6223
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6224
            ld bc, 128		; Hyp.cls 6225
            ldir		; Hyp.cls 6226
            ld bc, (var_hyp_svp)		; Hyp.cls 6227
    IFDEF NTC_ZXN		; Hyp.cls 6228
            call nxt_win		; Hyp.cls 6229
    ELSE		; Hyp.cls 6230
            out (c), c		; Hyp.cls 6231
    ENDIF		; Hyp.cls 6232
            pop de		; Hyp.cls 6233
            push de		; Hyp.cls 6234
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6235
            ld bc, 128		; Hyp.cls 6236
            ldir		; Hyp.cls 6237
            pop hl		; Hyp.cls 6238
            ld bc, 128		; Hyp.cls 6239
            add hl, bc		; Hyp.cls 6240
            ld de, asm_1_6183_n_sv_end		; Hyp.cls 6241
            or a		; Hyp.cls 6242
            sbc hl, de		; Hyp.cls 6243
            add hl, de		; Hyp.cls 6244
            jr c, asm_1_6183_n_sv_in_lp		; Hyp.cls 6245
            xor a		; Hyp.cls 6246
            jr asm_1_6183_n_sv_back		; Hyp.cls 6247
asm_1_6183_n_sv_ix:      dw 0		; Hyp.cls 6248
asm_1_6183_n_sv_iy:      dw 0		; Hyp.cls 6249
; sv_dx - A bytes (1-128) from HL to DE through buf: IX = HL's RAM setting, IY = DE's (0: none -
; main RAM outside the window); the service page back in the window after. HL, DE on past them
asm_1_6183_n_sv_dx:		; Hyp.cls 6252
            ld (asm_1_6183_n_sv_dxn), a		; Hyp.cls 6253
            push de		; Hyp.cls 6254
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6255
            push ix		; Hyp.cls 6256
            pop bc		; Hyp.cls 6257
            inc b		; Hyp.cls 6258
            dec b		; Hyp.cls 6259
            jr z, asm_1_6183_n_sv_dx1		; Hyp.cls 6260
    IFDEF NTC_ZXN		; Hyp.cls 6261
            call nxt_win		; Hyp.cls 6262
    ELSE		; Hyp.cls 6263
            out (c), c		; Hyp.cls 6264
    ENDIF		; Hyp.cls 6265
asm_1_6183_n_sv_dx1:		; Hyp.cls 6266
            ld c, a		; Hyp.cls 6267
            ld b, 0		; Hyp.cls 6268
            ldir		; Hyp.cls 6269
            pop de		; Hyp.cls 6270
            push hl		; Hyp.cls 6271
            push iy		; Hyp.cls 6272
            pop bc		; Hyp.cls 6273
            inc b		; Hyp.cls 6274
            dec b		; Hyp.cls 6275
            jr z, asm_1_6183_n_sv_dx2		; Hyp.cls 6276
    IFDEF NTC_ZXN		; Hyp.cls 6277
            call nxt_win		; Hyp.cls 6278
    ELSE		; Hyp.cls 6279
            out (c), c		; Hyp.cls 6280
    ENDIF		; Hyp.cls 6281
asm_1_6183_n_sv_dx2:		; Hyp.cls 6282
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6283
            ld a, (asm_1_6183_n_sv_dxn)		; Hyp.cls 6284
            ld c, a		; Hyp.cls 6285
            ld b, 0		; Hyp.cls 6286
            ldir		; Hyp.cls 6287
            pop hl		; Hyp.cls 6288
            ld bc, (var_hyp_svp)		; Hyp.cls 6289
    IFDEF NTC_ZXN		; Hyp.cls 6290
            call nxt_win		; Hyp.cls 6291
    ELSE		; Hyp.cls 6292
            out (c), c		; Hyp.cls 6293
    ENDIF		; Hyp.cls 6294
            ret		; Hyp.cls 6295
asm_1_6183_n_sv_dxn:     db 0		; Hyp.cls 6296
asm_1_6183_n_sv_exit:		; Hyp.cls 9352
			ret			; end of #asm

asm_1_9364_n:		; #asm, Hyp.cls line 9364 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 9365
            ld sp, (ntc_csp)		; Hyp.cls 9366
            ld (asm_1_9364_n_dv_ix), ix		; Hyp.cls 9367
            ld (asm_1_9364_n_dv_iy), iy		; Hyp.cls 9368
            ld hl, 0		; Hyp.cls 9369
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9370
            ld hl, (var_hyp_drive_letter)		; Hyp.cls 9371
            ld (var_hyp_hdr), hl		; Hyp.cls 9372
            IF NTC_ROMLIB = 0		; Hyp.cls 9373
            ld a, (var_hyp_drs + 1)		; Hyp.cls 9374
            or a		; Hyp.cls 9375
            jr z, asm_1_9364_n_dv_rsx		; Hyp.cls 9376
            ld (asm_1_9364_n_dv_blk + 2), hl		; Hyp.cls 9377
            di		; Hyp.cls 9378
            ld bc, (var_hyp_drs)		; Hyp.cls 9379
    IFDEF NTC_ZXN		; Hyp.cls 9380
            call nxt_win		; Hyp.cls 9381
    ELSE		; Hyp.cls 9382
            out (c), c		; Hyp.cls 9383
    ENDIF		; Hyp.cls 9384
            ld ix, asm_1_9364_n_dv_blk		; Hyp.cls 9385
            call #4000		; Hyp.cls 9386
            ld bc, (ntc_rampt)		; Hyp.cls 9387
    IFDEF NTC_ZXN		; Hyp.cls 9388
            call nxt_win		; Hyp.cls 9389
    ELSE		; Hyp.cls 9390
            out (c), c		; Hyp.cls 9391
    ENDIF		; Hyp.cls 9392
            jr nc, asm_1_9364_n_dv_rsx		; Hyp.cls 9393
            ld hl, -1		; Hyp.cls 9394
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9395
            jr asm_1_9364_n_dv_done		; Hyp.cls 9396
asm_1_9364_n_dv_blk:     dw 114, 0, 0, 0, 0, 0, 0		; Hyp.cls 9397
            ENDIF		; Hyp.cls 9398
asm_1_9364_n_dv_rsx:		; Hyp.cls 9399
    IFDEF NTC_ZXN		; Hyp.cls 9400
            jr asm_1_9364_n_dv_done              ; zxn: no ROM commands (KL FIND COMMAND): False [9401]
    ENDIF		; Hyp.cls 9402
            ld a, (var_hyp_drive_letter)		; Hyp.cls 9403
            or #80                  ; a one letter command name: its last letter + #80 [9404]
            ld (asm_1_9364_n_dv_nm), a		; Hyp.cls 9405
            ld hl, asm_1_9364_n_dv_nm		; Hyp.cls 9406
            call #BCD4              ; KL FIND COMMAND: carry = found, C = its ROM, HL = its address [9407]
            di		; Hyp.cls 9408
            jr nc, asm_1_9364_n_dv_done		; Hyp.cls 9409
            xor a                   ; no parameters [9410]
            call #001B              ; KL FAR PCALL [9411]
            di		; Hyp.cls 9412
            ld hl, -1		; Hyp.cls 9413
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9414
            jr asm_1_9364_n_dv_done		; Hyp.cls 9415
asm_1_9364_n_dv_nm:      db 0		; Hyp.cls 9416
asm_1_9364_n_dv_ix:      dw 0		; Hyp.cls 9417
asm_1_9364_n_dv_iy:      dw 0		; Hyp.cls 9418
asm_1_9364_n_dv_done:		; Hyp.cls 9419
            ld ix, (asm_1_9364_n_dv_ix)		; Hyp.cls 9420
            ld iy, (asm_1_9364_n_dv_iy)		; Hyp.cls 9421
            ld sp, (var_hyp_hsp)		; Hyp.cls 9422
			ret			; end of #asm

asm_4_101_n:		; #asm, Hot.cls line 101 (normal)
            ld bc, #243B		; Hot.cls 102
            ld a, #1F		; Hot.cls 103
            out (c), a		; Hot.cls 104
            inc b		; Hot.cls 105
            in a, (c)		; Hot.cls 106
            ld e, a		; Hot.cls 107
            dec b		; Hot.cls 108
            ld a, #1E		; Hot.cls 109
            out (c), a		; Hot.cls 110
            inc b		; Hot.cls 111
            in a, (c)		; Hot.cls 112
            and 1		; Hot.cls 113
            ld d, a		; Hot.cls 114
            dec b		; Hot.cls 115
            ld a, (ntc_zxsel)		; Hot.cls 116
            out (c), a		; Hot.cls 117
            ld (var_hot_poll_r), de		; Hot.cls 118
			ret			; end of #asm

fn_hot_chord:		; function chord (asm keyword), Hot.cls line 135
            pop hl                  ; the result [136]
            ld de, 0		; Hot.cls 137
            ld bc, #FEFE		; Hot.cls 138
            in a, (c)		; Hot.cls 139
            rra		; Hot.cls 140
            jr c, fn_hot_chord_chend             ; no Caps Shift (bit 0 of half row #FE) [141]
            ld b, #EF		; Hot.cls 142
            in a, (c)               ; #EF: 0 in bit 0 [143]
            rra		; Hot.cls 144
            jr c, fn_hot_chord_chend             ; no 0 [145]
            ld bc, #243B		; Hot.cls 146
            ld a, #B1		; Hot.cls 147
            out (c), a		; Hot.cls 148
            inc b		; Hot.cls 149
            in d, (c)               ; NextReg #B1 bit 7: the Next's Delete key (the dedicated keys, raw) [150]
            dec b		; Hot.cls 151
            ld a, (ntc_zxsel)       ; (the NextReg the code had selected, back) [152]
            out (c), a		; Hot.cls 153
            bit 7, d		; Hot.cls 154
            ld de, 0		; Hot.cls 155
            jr nz, fn_hot_chord_chend            ; the Delete key: not TOP [156]
            ld e, 99                ; Caps + 0 as two keys: TOPKEY [157]
fn_hot_chord_chend:      ld d, 0		; Hot.cls 158
            ld (hl), e		; Hot.cls 159
            inc hl		; Hot.cls 160
            ld (hl), d		; Hot.cls 161
			ret			; end of #asm

fn_keys_down:		; function down (asm keyword), Keys.cls line 77
            pop hl		; Keys.cls 78
            ld e, (hl)		; Keys.cls 79
            inc hl		; Keys.cls 80
            ld d, (hl)		; Keys.cls 81
            ld a, d		; Keys.cls 82
            or a		; Keys.cls 83
            jr nz, fn_keys_down_kdno		; Keys.cls 84
            ld a, e		; Keys.cls 85
            cp 64		; Keys.cls 86
            jr nc, fn_keys_down_kdno		; Keys.cls 87
            and 7		; Keys.cls 88
            cp 5		; Keys.cls 89
            jr nc, fn_keys_down_kdno		; Keys.cls 90
            inc a		; Keys.cls 91
            ld d, a                 ; D = bit + 1 [92]
            ld a, e		; Keys.cls 93
            rrca		; Keys.cls 94
            rrca		; Keys.cls 95
            rrca		; Keys.cls 96
            and 7		; Keys.cls 97
            inc a                   ; A = half row + 1 [98]
            ld b, a		; Keys.cls 99
            ld a, #7F		; Keys.cls 100
fn_keys_down_kdrow:		; Keys.cls 101
            rlca                    ; #FE for half row 0, #FD 1 ... #7F 7 [102]
            djnz fn_keys_down_kdrow		; Keys.cls 103
            ld b, a		; Keys.cls 104
            ld c, #FE		; Keys.cls 105
            in a, (c)		; Keys.cls 106
            ld b, d		; Keys.cls 107
fn_keys_down_kdbit:		; Keys.cls 108
            rrca		; Keys.cls 109
            djnz fn_keys_down_kdbit		; Keys.cls 110
            ld de, 0		; Keys.cls 111
            jr c, fn_keys_down_kdset               ; 1 = not pressed [112]
            dec de		; Keys.cls 113
            jr fn_keys_down_kdset		; Keys.cls 114
fn_keys_down_kdno:		; Keys.cls 115
            ld de, 0		; Keys.cls 116
fn_keys_down_kdset:		; Keys.cls 117
            pop hl		; Keys.cls 118
            ld (hl), e		; Keys.cls 119
            inc hl		; Keys.cls 120
            ld (hl), d		; Keys.cls 121
			ret			; end of #asm

fn_memory_pages:		; function pages (asm keyword), Memory.cls line 69
            pop hl		; Memory.cls 70
            ld (mem_res), hl		; Memory.cls 71
            ld hl, mem_pages		; Memory.cls 72
            jp mem_go		; Memory.cls 73
			ret			; end of #asm

fn_memory_freepages:		; function freepages (asm keyword), Memory.cls line 79
            pop hl		; Memory.cls 80
            ld (mem_res), hl		; Memory.cls 81
            ld hl, mem_freepages		; Memory.cls 82
            jp mem_go		; Memory.cls 83
			ret			; end of #asm

fn_memory_ramsize:		; function ramsize (asm keyword), Memory.cls line 89
            pop hl		; Memory.cls 90
            ld (mem_res), hl		; Memory.cls 91
            ld hl, mem_ramsize		; Memory.cls 92
            jp mem_go		; Memory.cls 93
			ret			; end of #asm

fn_memory_pagetype:		; function pagetype (asm keyword), Memory.cls line 109
            pop hl		; Memory.cls 110
            ld e, (hl)		; Memory.cls 111
            inc hl		; Memory.cls 112
            ld d, (hl)		; Memory.cls 113
            ld (mem_a1), de		; Memory.cls 114
            pop hl		; Memory.cls 115
            ld (mem_res), hl		; Memory.cls 116
            ld hl, mem_pagetype		; Memory.cls 117
            jp mem_go		; Memory.cls 118
			ret			; end of #asm

fn_memory_tableend:		; function tableend (asm keyword), Memory.cls line 145
            pop hl		; Memory.cls 146
            ld (mem_res), hl		; Memory.cls 147
            ld hl, mem_tableend		; Memory.cls 148
            jp mem_go		; Memory.cls 149
			ret			; end of #asm

fn_memory_top:		; function top (asm keyword), Memory.cls line 175
            pop hl		; Memory.cls 176
            ld (mem_res), hl		; Memory.cls 177
            ld hl, mem_top		; Memory.cls 178
            jp mem_go		; Memory.cls 179
			ret			; end of #asm

fn_memory_map:		; function map (asm keyword), Memory.cls line 195
            pop hl		; Memory.cls 196
            ld e, (hl)		; Memory.cls 197
            inc hl		; Memory.cls 198
            ld d, (hl)		; Memory.cls 199
            ld (mem_a1), de		; Memory.cls 200
            pop hl		; Memory.cls 201
            ld e, (hl)		; Memory.cls 202
            inc hl		; Memory.cls 203
            ld d, (hl)		; Memory.cls 204
            ld (mem_a2), de		; Memory.cls 205
            pop hl		; Memory.cls 206
            ld (mem_res), hl		; Memory.cls 207
            ld hl, mem_map		; Memory.cls 208
            jp mem_go0		; Memory.cls 209
			ret			; end of #asm

fn_memory_allocpage:		; function allocpage (asm keyword), Memory.cls line 218
            pop hl		; Memory.cls 219
            ld e, (hl)		; Memory.cls 220
            inc hl		; Memory.cls 221
            ld d, (hl)		; Memory.cls 222
            ld (mem_a1), de		; Memory.cls 223
            pop hl		; Memory.cls 224
            ld (mem_res), hl		; Memory.cls 225
            ld hl, mem_allocpage		; Memory.cls 226
            jp mem_go		; Memory.cls 227
			ret			; end of #asm

fn_memory_freepage:		; function freepage (asm keyword), Memory.cls line 234
            pop hl		; Memory.cls 235
            ld e, (hl)		; Memory.cls 236
            inc hl		; Memory.cls 237
            ld d, (hl)		; Memory.cls 238
            ld (mem_a1), de		; Memory.cls 239
            pop hl		; Memory.cls 240
            ld (mem_res), hl		; Memory.cls 241
            ld hl, mem_freepage		; Memory.cls 242
            jp mem_go		; Memory.cls 243
			ret			; end of #asm

fn_memory_selectpage:		; function selectpage (asm keyword), Memory.cls line 249
            pop hl		; Memory.cls 250
            ld e, (hl)		; Memory.cls 251
            inc hl		; Memory.cls 252
            ld d, (hl)		; Memory.cls 253
            ld (mem_a1), de		; Memory.cls 254
            pop hl		; Memory.cls 255
            ld (mem_res), hl		; Memory.cls 256
            ld hl, mem_selpage		; Memory.cls 257
            jp mem_go		; Memory.cls 258
			ret			; end of #asm

fn_memory_readbyte:		; function readbyte (asm keyword), Memory.cls line 339
            pop hl		; Memory.cls 340
            ld (mem_a1), hl		; Memory.cls 341
            pop hl		; Memory.cls 342
            ld (mem_res), hl		; Memory.cls 343
            ld hl, mem_readbyte		; Memory.cls 344
            jp mem_go		; Memory.cls 345
			ret			; end of #asm

fn_memory_readword:		; function readword (asm keyword), Memory.cls line 350
            pop hl		; Memory.cls 351
            ld (mem_a1), hl		; Memory.cls 352
            pop hl		; Memory.cls 353
            ld (mem_res), hl		; Memory.cls 354
            ld hl, mem_readword		; Memory.cls 355
            jp mem_go		; Memory.cls 356
			ret			; end of #asm

fn_memory_writebyte:		; sub writebyte (asm keyword), Memory.cls line 361
            pop hl		; Memory.cls 362
            ld (mem_a1), hl		; Memory.cls 363
            pop hl		; Memory.cls 364
            ld e, (hl)		; Memory.cls 365
            inc hl		; Memory.cls 366
            ld d, (hl)		; Memory.cls 367
            ld (mem_a2), de		; Memory.cls 368
            ld hl, mem_writebyte		; Memory.cls 369
            jp mem_go0		; Memory.cls 370
			ret			; end of #asm

fn_memory_writeword:		; sub writeword (asm keyword), Memory.cls line 375
            pop hl		; Memory.cls 376
            ld (mem_a1), hl		; Memory.cls 377
            pop hl		; Memory.cls 378
            ld e, (hl)		; Memory.cls 379
            inc hl		; Memory.cls 380
            ld d, (hl)		; Memory.cls 381
            ld (mem_a2), de		; Memory.cls 382
            ld hl, mem_writeword		; Memory.cls 383
            jp mem_go0		; Memory.cls 384
			ret			; end of #asm

fn_memory_copy:		; function copy (asm keyword), Memory.cls line 392
            pop hl		; Memory.cls 393
            ld (mem_a1), hl		; Memory.cls 394
            pop hl		; Memory.cls 395
            ld (mem_a2), hl		; Memory.cls 396
            pop hl		; Memory.cls 397
            ld e, (hl)		; Memory.cls 398
            inc hl		; Memory.cls 399
            ld d, (hl)		; Memory.cls 400
            ld (mem_a3), de		; Memory.cls 401
            pop hl		; Memory.cls 402
            ld (mem_res), hl		; Memory.cls 403
            ld hl, mem_copy		; Memory.cls 404
            jp mem_go		; Memory.cls 405
			ret			; end of #asm

fn_memory_banks:		; function banks (asm keyword), Memory.cls line 414
            pop hl		; Memory.cls 415
            ld (mem_res), hl		; Memory.cls 416
            ld hl, mem_bankcount		; Memory.cls 417
            jp mem_go		; Memory.cls 418
			ret			; end of #asm

fn_memory_allocbank:		; function allocbank (asm keyword), Memory.cls line 424
            pop hl		; Memory.cls 425
            ld (mem_res), hl		; Memory.cls 426
            ld hl, mem_allocbank		; Memory.cls 427
            jp mem_go		; Memory.cls 428
			ret			; end of #asm


ntc_rg48_e:
			IF ($ < 32768) && (ntc_rg49_e - ntc_rg49 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg49_e - ntc_rg49 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg49:
; ============================================================
; Variables
; ============================================================

ntc_rg49_e:
			IF ($ < 32768) && (ntc_rg50_e - ntc_rg50 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg50_e - ntc_rg50 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg50:
var_k:			dw 0
ntc_rg50_e:
			IF ($ < 32768) && (ntc_rg51_e - ntc_rg51 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg51_e - ntc_rg51 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg51:
var_ns:			dw 0
ntc_rg51_e:
			IF ($ < 32768) && (ntc_rg52_e - ntc_rg52 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg52_e - ntc_rg52 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg52:
var_i:			dw 0
ntc_rg52_e:
			IF ($ < 32768) && (ntc_rg53_e - ntc_rg53 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg53_e - ntc_rg53 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg53:
var_hp:			dw 0
ntc_rg53_e:
			IF ($ < 32768) && (ntc_rg54_e - ntc_rg54 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg54_e - ntc_rg54 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg54:
var_memory_selectpage_selectpage:			dw 0
ntc_rg54_e:
			IF ($ < 32768) && (ntc_rg55_e - ntc_rg55 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg55_e - ntc_rg55 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg55:
var_front:			dw 0
ntc_rg55_e:
			IF ($ < 32768) && (ntc_rg56_e - ntc_rg56 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg56_e - ntc_rg56 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg56:
var_dp:			dw 0
ntc_rg56_e:
			IF ($ < 32768) && (ntc_rg57_e - ntc_rg57 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg57_e - ntc_rg57 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg57:
var_bz:			dw 0
ntc_rg57_e:
			IF ($ < 32768) && (ntc_rg58_e - ntc_rg58 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg58_e - ntc_rg58 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg58:
var_hyp_filecall_filecall:			dw 0
ntc_rg58_e:
			IF ($ < 32768) && (ntc_rg59_e - ntc_rg59 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg59_e - ntc_rg59 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg59:
var_hyp_svc_svc:			dw 0
ntc_rg59_e:
			IF ($ < 32768) && (ntc_rg60_e - ntc_rg60 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg60_e - ntc_rg60 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg60:
for3_l:			dw 0
ntc_rg60_e:
			IF ($ < 32768) && (ntc_rg61_e - ntc_rg61 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg61_e - ntc_rg61 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg61:
var_memory_allocbank_allocbank:			dw 0
ntc_rg61_e:
			IF ($ < 32768) && (ntc_rg62_e - ntc_rg62 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg62_e - ntc_rg62 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg62:
var_memory_bankpage_bankpage:			dw 0
ntc_rg62_e:
			IF ($ < 32768) && (ntc_rg63_e - ntc_rg63 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg63_e - ntc_rg63 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg63:
var_hyp_setting_setting:			dw 0
ntc_rg63_e:
			IF ($ < 32768) && (ntc_rg64_e - ntc_rg64 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg64_e - ntc_rg64 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg64:
var_kwp:			dw 0
ntc_rg64_e:
			IF ($ < 32768) && (ntc_rg65_e - ntc_rg65 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg65_e - ntc_rg65 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg65:
			db 72			; capacity
var_a:			ds 73
ntc_rg65_e:
			IF ($ < 32768) && (ntc_rg66_e - ntc_rg66 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg66_e - ntc_rg66 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg66:
var_bd:			dw 0
ntc_rg66_e:
			IF ($ < 32768) && (ntc_rg67_e - ntc_rg67 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg67_e - ntc_rg67 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg67:
var_mz:			dw 0
ntc_rg67_e:
			IF ($ < 32768) && (ntc_rg68_e - ntc_rg68 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg68_e - ntc_rg68 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg68:
var_nz:			dw 0
ntc_rg68_e:
			IF ($ < 32768) && (ntc_rg69_e - ntc_rg69 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg69_e - ntc_rg69 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg69:
var_probediscs_probediscs:			dw 0
ntc_rg69_e:
			IF ($ < 32768) && (ntc_rg70_e - ntc_rg70 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg70_e - ntc_rg70 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg70:
var_memory_banks_banks:			dw 0
ntc_rg70_e:
			IF ($ < 32768) && (ntc_rg71_e - ntc_rg71 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg71_e - ntc_rg71 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg71:
var_hyp_drive_drive:			dw 0
ntc_rg71_e:
			IF ($ < 32768) && (ntc_rg72_e - ntc_rg72 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg72_e - ntc_rg72 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg72:
			db 16			; capacity
var_dn:			ds 17
ntc_rg72_e:
			IF ($ < 32768) && (ntc_rg73_e - ntc_rg73 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg73_e - ntc_rg73 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg73:
var_stamp:			dw 0
ntc_rg73_e:
			IF ($ < 32768) && (ntc_rg74_e - ntc_rg74 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg74_e - ntc_rg74 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg74:
var_bankstamp_bankstamp:			dw 0
ntc_rg74_e:
			IF ($ < 32768) && (ntc_rg75_e - ntc_rg75 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg75_e - ntc_rg75 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg75:
var_far_far:			dw 0, 0
ntc_rg75_e:
			IF ($ < 32768) && (ntc_rg76_e - ntc_rg76 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg76_e - ntc_rg76 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg76:
var_kra:			dw 0
ntc_rg76_e:
			IF ($ < 32768) && (ntc_rg77_e - ntc_rg77 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg77_e - ntc_rg77 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg77:
var_hyp_run_run:			dw 0
ntc_rg77_e:
			IF ($ < 32768) && (ntc_rg78_e - ntc_rg78 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg78_e - ntc_rg78 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg78:
var_hyp_count_count:			dw 0
ntc_rg78_e:
			IF ($ < 32768) && (ntc_rg79_e - ntc_rg79 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg79_e - ntc_rg79 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg79:
var_hyp_fn_fn:			dw 0
ntc_rg79_e:
			IF ($ < 32768) && (ntc_rg80_e - ntc_rg80 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg80_e - ntc_rg80 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg80:
p_serve_rs:			dw 0
ntc_rg80_e:
			IF ($ < 32768) && (ntc_rg81_e - ntc_rg81 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg81_e - ntc_rg81 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg81:
var_serve_t:			dw 0
ntc_rg81_e:
			IF ($ < 32768) && (ntc_rg82_e - ntc_rg82 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg82_e - ntc_rg82 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg82:
var_serve_c:			dw 0
ntc_rg82_e:
			IF ($ < 32768) && (ntc_rg83_e - ntc_rg83 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg83_e - ntc_rg83 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg83:
var_serve___sel18:			dw 0
ntc_rg83_e:
			IF ($ < 32768) && (ntc_rg84_e - ntc_rg84 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg84_e - ntc_rg84 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg84:
var_cw:			dw 0
ntc_rg84_e:
			IF ($ < 32768) && (ntc_rg85_e - ntc_rg85 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg85_e - ntc_rg85 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg85:
var_hyp_arg_arg:			dw 0
ntc_rg85_e:
			IF ($ < 32768) && (ntc_rg86_e - ntc_rg86 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg86_e - ntc_rg86 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg86:
var_ca:			dw 0
ntc_rg86_e:
			IF ($ < 32768) && (ntc_rg87_e - ntc_rg87 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg87_e - ntc_rg87 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg87:
var_hot_take_take:			dw 0
ntc_rg87_e:
			IF ($ < 32768) && (ntc_rg88_e - ntc_rg88 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg88_e - ntc_rg88 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg88:
var_hot_control_control:			dw 0
ntc_rg88_e:
			IF ($ < 32768) && (ntc_rg89_e - ntc_rg89 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg89_e - ntc_rg89 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg89:
var_hot_held_held:			dw 0
ntc_rg89_e:
			IF ($ < 32768) && (ntc_rg90_e - ntc_rg90 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg90_e - ntc_rg90 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg90:
var_nearp_nearp:			dw 0, 0
ntc_rg90_e:
			IF ($ < 32768) && (ntc_rg91_e - ntc_rg91 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg91_e - ntc_rg91 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg91:
var_memory_copy_copy:			dw 0
ntc_rg91_e:
			IF ($ < 32768) && (ntc_rg92_e - ntc_rg92 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg92_e - ntc_rg92 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg92:
var_hyp_scr_scr:			dw 0
ntc_rg92_e:
			IF ($ < 32768) && (ntc_rg93_e - ntc_rg93 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg93_e - ntc_rg93 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg93:
var_ramdisc_ramdisc:			dw 0
ntc_rg93_e:
			IF ($ < 32768) && (ntc_rg94_e - ntc_rg94 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg94_e - ntc_rg94 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg94:
var_storesize_storesize:			dw 0
ntc_rg94_e:
			IF ($ < 32768) && (ntc_rg95_e - ntc_rg95 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg95_e - ntc_rg95 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg95:
var_hyp_farptr_farptr:			dw 0, 0
ntc_rg95_e:
			IF ($ < 32768) && (ntc_rg96_e - ntc_rg96 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg96_e - ntc_rg96 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg96:
			db 60			; capacity
var_en:			ds 61
ntc_rg96_e:
			IF ($ < 32768) && (ntc_rg97_e - ntc_rg97 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg97_e - ntc_rg97 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg97:
			db 72			; capacity
var_memory_map_map:			ds 73
ntc_rg97_e:
			IF ($ < 32768) && (ntc_rg98_e - ntc_rg98 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg98_e - ntc_rg98 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg98:
var_keys_down_down:			dw 0
ntc_rg98_e:
			IF ($ < 32768) && (ntc_rg99_e - ntc_rg99 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg99_e - ntc_rg99 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg99:
var_hyp_fileowns_fileowns:			dw 0
ntc_rg99_e:
			IF ($ < 32768) && (ntc_rg100_e - ntc_rg100 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg100_e - ntc_rg100 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg100:
var_ksp:			dw 0
ntc_rg100_e:
			IF ($ < 32768) && (ntc_rg101_e - ntc_rg101 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg101_e - ntc_rg101 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg101:
p_kdin_rs:			dw 0
ntc_rg101_e:
			IF ($ < 32768) && (ntc_rg102_e - ntc_rg102 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg102_e - ntc_rg102 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg102:
var_kdin_p:			dw 0, 0		; parameters, one block
ntc_rg102_e:
			IF ($ < 32768) && (ntc_rg103_e - ntc_rg103 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg103_e - ntc_rg103 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg103:
p_kdout_rs:			dw 0
ntc_rg103_e:
			IF ($ < 32768) && (ntc_rg104_e - ntc_rg104 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg104_e - ntc_rg104 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg104:
var_kdout_p:			dw 0, 0		; parameters, one block
ntc_rg104_e:
			IF ($ < 32768) && (ntc_rg105_e - ntc_rg105 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg105_e - ntc_rg105 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg105:
p_kshow_rs:			dw 0
ntc_rg105_e:
			IF ($ < 32768) && (ntc_rg106_e - ntc_rg106 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg106_e - ntc_rg106 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg106:
var_kshow_n:			dw 0
ntc_rg106_e:
			IF ($ < 32768) && (ntc_rg107_e - ntc_rg107 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg107_e - ntc_rg107 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg107:
var_kshow_t:			dw 0
ntc_rg107_e:
			IF ($ < 32768) && (ntc_rg108_e - ntc_rg108 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg108_e - ntc_rg108 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg108:
p_quit_rs:			dw 0
ntc_rg108_e:
			IF ($ < 32768) && (ntc_rg109_e - ntc_rg109 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg109_e - ntc_rg109 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg109:
var_quit_n:			dw 0
ntc_rg109_e:
			IF ($ < 32768) && (ntc_rg110_e - ntc_rg110 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg110_e - ntc_rg110 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg110:
p_owncall_rs:			dw 0
ntc_rg110_e:
			IF ($ < 32768) && (ntc_rg111_e - ntc_rg111 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg111_e - ntc_rg111 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg111:
var_owncall_t:			dw 0
ntc_rg111_e:
			IF ($ < 32768) && (ntc_rg112_e - ntc_rg112 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg112_e - ntc_rg112 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg112:
var_owncall_q:			dw 0
ntc_rg112_e:
			IF ($ < 32768) && (ntc_rg113_e - ntc_rg113 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg113_e - ntc_rg113 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg113:
var_owncall_f:			dw 0
ntc_rg113_e:
			IF ($ < 32768) && (ntc_rg114_e - ntc_rg114 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg114_e - ntc_rg114 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg114:
var_owncall_e:			dw 0
ntc_rg114_e:
			IF ($ < 32768) && (ntc_rg115_e - ntc_rg115 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg115_e - ntc_rg115 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg115:
var_owncall_j:			dw 0
ntc_rg115_e:
			IF ($ < 32768) && (ntc_rg116_e - ntc_rg116 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg116_e - ntc_rg116 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg116:
var_owncall_o:			dw 0
ntc_rg116_e:
			IF ($ < 32768) && (ntc_rg117_e - ntc_rg117 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg117_e - ntc_rg117 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg117:
var_owncall___sel42:			dw 0
ntc_rg117_e:
			IF ($ < 32768) && (ntc_rg118_e - ntc_rg118 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg118_e - ntc_rg118 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg118:
for45_l:			dw 0
ntc_rg118_e:
			IF ($ < 32768) && (ntc_rg119_e - ntc_rg119 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg119_e - ntc_rg119 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg119:
var_hyp_info_info:			dw 0
ntc_rg119_e:
			IF ($ < 32768) && (ntc_rg120_e - ntc_rg120 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg120_e - ntc_rg120 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg120:
var_memory_readword_readword:			dw 0
ntc_rg120_e:
			IF ($ < 32768) && (ntc_rg121_e - ntc_rg121 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg121_e - ntc_rg121 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg121:
var_hyp_zxfont_zxfont:			dw 0
ntc_rg121_e:
			IF ($ < 32768) && (ntc_rg122_e - ntc_rg122 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg122_e - ntc_rg122 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg122:
p_ramdisc_rs:			dw 0
ntc_rg122_e:
			IF ($ < 32768) && (ntc_rg123_e - ntc_rg123 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg123_e - ntc_rg123 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg123:
var_ramdisc_t:			dw 0, 0		; parameters, one block
ntc_rg123_e:
			IF ($ < 32768) && (ntc_rg124_e - ntc_rg124 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg124_e - ntc_rg124 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg124:
var_ramdisc_g:			dw 0
ntc_rg124_e:
			IF ($ < 32768) && (ntc_rg125_e - ntc_rg125 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg125_e - ntc_rg125 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg125:
var_ramdisc_o:			dw 0
ntc_rg125_e:
			IF ($ < 32768) && (ntc_rg126_e - ntc_rg126 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg126_e - ntc_rg126 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg126:
var_ramdisc_f:			dw 0, 0
ntc_rg126_e:
			IF ($ < 32768) && (ntc_rg127_e - ntc_rg127 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg127_e - ntc_rg127 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg127:
p_storesize_rs:			dw 0
ntc_rg127_e:
			IF ($ < 32768) && (ntc_rg128_e - ntc_rg128 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg128_e - ntc_rg128 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg128:
var_storesize_t:			dw 0, 0		; parameters, one block
ntc_rg128_e:
			IF ($ < 32768) && (ntc_rg129_e - ntc_rg129 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg129_e - ntc_rg129 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg129:
var_storesize_n:			dw 0
ntc_rg129_e:
			IF ($ < 32768) && (ntc_rg130_e - ntc_rg130 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg130_e - ntc_rg130 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg130:
var_storesize_j:			dw 0
ntc_rg130_e:
			IF ($ < 32768) && (ntc_rg131_e - ntc_rg131 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg131_e - ntc_rg131 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg131:
var_storesize_g:			dw 0
ntc_rg131_e:
			IF ($ < 32768) && (ntc_rg132_e - ntc_rg132 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg132_e - ntc_rg132 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg132:
var_memory_freepage_freepage:			dw 0
ntc_rg132_e:
			IF ($ < 32768) && (ntc_rg133_e - ntc_rg133 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg133_e - ntc_rg133 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg133:
p_probediscs_rs:			dw 0
ntc_rg133_e:
			IF ($ < 32768) && (ntc_rg134_e - ntc_rg134 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg134_e - ntc_rg134 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg134:
var_probediscs_p:			dw 0
ntc_rg134_e:
			IF ($ < 32768) && (ntc_rg135_e - ntc_rg135 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg135_e - ntc_rg135 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg135:
var_probediscs_su:			dw 0
ntc_rg135_e:
			IF ($ < 32768) && (ntc_rg136_e - ntc_rg136 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg136_e - ntc_rg136 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg136:
var_probediscs_j:			dw 0
ntc_rg136_e:
			IF ($ < 32768) && (ntc_rg137_e - ntc_rg137 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg137_e - ntc_rg137 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg137:
var_probediscs_a:			dw 0
ntc_rg137_e:
			IF ($ < 32768) && (ntc_rg138_e - ntc_rg138 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg138_e - ntc_rg138 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg138:
var_probediscs_pg:			dw 0
ntc_rg138_e:
			IF ($ < 32768) && (ntc_rg139_e - ntc_rg139 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg139_e - ntc_rg139 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg139:
var_probediscs_r:			dw 0
ntc_rg139_e:
			IF ($ < 32768) && (ntc_rg140_e - ntc_rg140 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg140_e - ntc_rg140 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg140:
for61_l:			dw 0
ntc_rg140_e:
			IF ($ < 32768) && (ntc_rg141_e - ntc_rg141 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg141_e - ntc_rg141 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg141:
var_memory_pagetype_pagetype:			dw 0
ntc_rg141_e:
			IF ($ < 32768) && (ntc_rg142_e - ntc_rg142 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg142_e - ntc_rg142 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg142:
var_hyp_claimpage_claimpage:			dw 0
ntc_rg142_e:
			IF ($ < 32768) && (ntc_rg143_e - ntc_rg143 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg143_e - ntc_rg143 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg143:
p_nearp_rs:			dw 0
ntc_rg143_e:
			IF ($ < 32768) && (ntc_rg144_e - ntc_rg144 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg144_e - ntc_rg144 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg144:
var_nearp_p:			dw 0
ntc_rg144_e:
			IF ($ < 32768) && (ntc_rg145_e - ntc_rg145 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg145_e - ntc_rg145 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg145:
p_far_rs:			dw 0
ntc_rg145_e:
			IF ($ < 32768) && (ntc_rg146_e - ntc_rg146 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg146_e - ntc_rg146 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg146:
var_far_t:			dw 0, 0		; parameters, one block
ntc_rg146_e:
			IF ($ < 32768) && (ntc_rg147_e - ntc_rg147 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg147_e - ntc_rg147 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg147:
p_install_rs:			dw 0
ntc_rg147_e:
			IF ($ < 32768) && (ntc_rg148_e - ntc_rg148 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg148_e - ntc_rg148 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg148:
var_install_t:			dw 0
ntc_rg148_e:
			IF ($ < 32768) && (ntc_rg149_e - ntc_rg149 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg149_e - ntc_rg149 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg149:
var_install_p:			dw 0
ntc_rg149_e:
			IF ($ < 32768) && (ntc_rg150_e - ntc_rg150 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg150_e - ntc_rg150 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg150:
var_install_n:			dw 0
ntc_rg150_e:
			IF ($ < 32768) && (ntc_rg151_e - ntc_rg151 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg151_e - ntc_rg151 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg151:
p_slotkeep_rs:			dw 0
ntc_rg151_e:
			IF ($ < 32768) && (ntc_rg152_e - ntc_rg152 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg152_e - ntc_rg152 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg152:
var_slotkeep_t:			dw 0
ntc_rg152_e:
			IF ($ < 32768) && (ntc_rg153_e - ntc_rg153 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg153_e - ntc_rg153 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg153:
var_slotkeep_n:			dw 0
ntc_rg153_e:
			IF ($ < 32768) && (ntc_rg154_e - ntc_rg154 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg154_e - ntc_rg154 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg154:
var_memory_readbyte_readbyte:			dw 0
ntc_rg154_e:
			IF ($ < 32768) && (ntc_rg155_e - ntc_rg155 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg155_e - ntc_rg155 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg155:
p_slotback_rs:			dw 0
ntc_rg155_e:
			IF ($ < 32768) && (ntc_rg156_e - ntc_rg156 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg156_e - ntc_rg156 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg156:
var_slotback_t:			dw 0
ntc_rg156_e:
			IF ($ < 32768) && (ntc_rg157_e - ntc_rg157 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg157_e - ntc_rg157 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg157:
var_slotback_n:			dw 0
ntc_rg157_e:
			IF ($ < 32768) && (ntc_rg158_e - ntc_rg158 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg158_e - ntc_rg158 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg158:
var_slotback_p:			dw 0
ntc_rg158_e:
			IF ($ < 32768) && (ntc_rg159_e - ntc_rg159 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg159_e - ntc_rg159 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg159:
p_bankstamp_rs:			dw 0
ntc_rg159_e:
			IF ($ < 32768) && (ntc_rg160_e - ntc_rg160 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg160_e - ntc_rg160 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg160:
var_bankstamp_p:			dw 0
ntc_rg160_e:
			IF ($ < 32768) && (ntc_rg161_e - ntc_rg161 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg161_e - ntc_rg161 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg161:
var_bankstamp_n:			dw 0
ntc_rg161_e:
			IF ($ < 32768) && (ntc_rg162_e - ntc_rg162 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg162_e - ntc_rg162 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg162:
var_bankstamp_i:			dw 0
ntc_rg162_e:
			IF ($ < 32768) && (ntc_rg163_e - ntc_rg163 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg163_e - ntc_rg163 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg163:
var_bankstamp_s:			dw 0
ntc_rg163_e:
			IF ($ < 32768) && (ntc_rg164_e - ntc_rg164 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg164_e - ntc_rg164 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg164:
for73_l:			dw 0
ntc_rg164_e:
			IF ($ < 32768) && (ntc_rg165_e - ntc_rg165 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg165_e - ntc_rg165 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg165:
for74_l:			dw 0
ntc_rg165_e:
			IF ($ < 32768) && (ntc_rg166_e - ntc_rg166 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg166_e - ntc_rg166 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg166:
p_launch_rs:			dw 0
ntc_rg166_e:
			IF ($ < 32768) && (ntc_rg167_e - ntc_rg167 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg167_e - ntc_rg167 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg167:
var_launch_s:			dw 0
ntc_rg167_e:
			IF ($ < 32768) && (ntc_rg168_e - ntc_rg168 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg168_e - ntc_rg168 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg168:
var_hyp_hps:			dw 0
ntc_rg168_e:
			IF ($ < 32768) && (ntc_rg169_e - ntc_rg169 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg169_e - ntc_rg169 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg169:
p_hyp_usedriver_rs:			dw 0
ntc_rg169_e:
			IF ($ < 32768) && (ntc_rg170_e - ntc_rg170 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg170_e - ntc_rg170 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg170:
var_hyp_usedriver_b:			dw 0
ntc_rg170_e:
			IF ($ < 32768) && (ntc_rg171_e - ntc_rg171 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg171_e - ntc_rg171 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg171:
var_hyp_dxb:			dw 0
ntc_rg171_e:
			IF ($ < 32768) && (ntc_rg172_e - ntc_rg172 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg172_e - ntc_rg172 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg172:
var_hyp_drs:			dw 0
ntc_rg172_e:
			IF ($ < 32768) && (ntc_rg173_e - ntc_rg173 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg173_e - ntc_rg173 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg173:
p_hyp_claimpage_rs:			dw 0
ntc_rg173_e:
			IF ($ < 32768) && (ntc_rg174_e - ntc_rg174 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg174_e - ntc_rg174 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg174:
var_hyp_claimpage_page:			dw 0
ntc_rg174_e:
			IF ($ < 32768) && (ntc_rg175_e - ntc_rg175 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg175_e - ntc_rg175 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg175:
p_hyp_zxfont_rs:			dw 0
ntc_rg175_e:
			IF ($ < 32768) && (ntc_rg176_e - ntc_rg176 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg176_e - ntc_rg176 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg176:
p_hyp_tiles_rs:			dw 0
ntc_rg176_e:
			IF ($ < 32768) && (ntc_rg177_e - ntc_rg177 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg177_e - ntc_rg177 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg177:
var_hyp_tiles_src:			dw 0, 0, 0		; parameters, one block
ntc_rg177_e:
			IF ($ < 32768) && (ntc_rg178_e - ntc_rg178 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg178_e - ntc_rg178 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg178:
var_hyp_hsp:			dw 0
ntc_rg178_e:
			IF ($ < 32768) && (ntc_rg179_e - ntc_rg179 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg179_e - ntc_rg179 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg179:
p_hyp_con_rs:			dw 0
ntc_rg179_e:
			IF ($ < 32768) && (ntc_rg180_e - ntc_rg180 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg180_e - ntc_rg180 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg180:
var_hyp_con_pg:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg180_e:
			IF ($ < 32768) && (ntc_rg181_e - ntc_rg181 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg181_e - ntc_rg181 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg181:
var_hyp_ccu:			dw 0
ntc_rg181_e:
			IF ($ < 32768) && (ntc_rg182_e - ntc_rg182 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg182_e - ntc_rg182 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg182:
var_hyp_nta:			dw 0
ntc_rg182_e:
			IF ($ < 32768) && (ntc_rg183_e - ntc_rg183 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg183_e - ntc_rg183 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg183:
var_hyp_ntb:			dw 0
ntc_rg183_e:
			IF ($ < 32768) && (ntc_rg184_e - ntc_rg184 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg184_e - ntc_rg184 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg184:
var_hyp_scc:			dw 0
ntc_rg184_e:
			IF ($ < 32768) && (ntc_rg185_e - ntc_rg185 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg185_e - ntc_rg185 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg185:
var_hyp_sco:			dw 0
ntc_rg185_e:
			IF ($ < 32768) && (ntc_rg186_e - ntc_rg186 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg186_e - ntc_rg186 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg186:
var_hyp_pon:			dw 0
ntc_rg186_e:
			IF ($ < 32768) && (ntc_rg187_e - ntc_rg187 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg187_e - ntc_rg187 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg187:
var_hyp_ntu:			dw 0
ntc_rg187_e:
			IF ($ < 32768) && (ntc_rg188_e - ntc_rg188 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg188_e - ntc_rg188 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg188:
p_hyp_say_rs:			dw 0
ntc_rg188_e:
			IF ($ < 32768) && (ntc_rg189_e - ntc_rg189 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg189_e - ntc_rg189 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg189:
var_hyp_say_p:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg189_e:
			IF ($ < 32768) && (ntc_rg190_e - ntc_rg190 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg190_e - ntc_rg190 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg190:
p_hyp_scr_rs:			dw 0
ntc_rg190_e:
			IF ($ < 32768) && (ntc_rg191_e - ntc_rg191 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg191_e - ntc_rg191 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg191:
var_hyp_scr_m:			dw 0, 0		; parameters, one block
ntc_rg191_e:
			IF ($ < 32768) && (ntc_rg192_e - ntc_rg192 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg192_e - ntc_rg192 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg192:
var_hyp_scw:			dw 0
ntc_rg192_e:
			IF ($ < 32768) && (ntc_rg193_e - ntc_rg193 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg193_e - ntc_rg193 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg193:
p_hyp_keyrep_rs:			dw 0
ntc_rg193_e:
			IF ($ < 32768) && (ntc_rg194_e - ntc_rg194 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg194_e - ntc_rg194 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg194:
var_hyp_keyrep_f:			dw 0
ntc_rg194_e:
			IF ($ < 32768) && (ntc_rg195_e - ntc_rg195 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg195_e - ntc_rg195 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg195:
p_hyp_reply_rs:			dw 0
ntc_rg195_e:
			IF ($ < 32768) && (ntc_rg196_e - ntc_rg196 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg196_e - ntc_rg196 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg196:
var_hyp_reply_a:			dw 0, 0		; parameters, one block
ntc_rg196_e:
			IF ($ < 32768) && (ntc_rg197_e - ntc_rg197 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg197_e - ntc_rg197 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg197:
var_hyp_ra:			dw 0
ntc_rg197_e:
			IF ($ < 32768) && (ntc_rg198_e - ntc_rg198 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg198_e - ntc_rg198 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg198:
var_hyp_rhl:			dw 0
ntc_rg198_e:
			IF ($ < 32768) && (ntc_rg199_e - ntc_rg199 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg199_e - ntc_rg199 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg199:
p_hyp_fn_rs:			dw 0
ntc_rg199_e:
			IF ($ < 32768) && (ntc_rg200_e - ntc_rg200 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg200_e - ntc_rg200 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg200:
var_hyp_rfn:			dw 0
ntc_rg200_e:
			IF ($ < 32768) && (ntc_rg201_e - ntc_rg201 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg201_e - ntc_rg201 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg201:
p_hyp_arg_rs:			dw 0
ntc_rg201_e:
			IF ($ < 32768) && (ntc_rg202_e - ntc_rg202 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg202_e - ntc_rg202 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg202:
var_hyp_rde:			dw 0
ntc_rg202_e:
			IF ($ < 32768) && (ntc_rg203_e - ntc_rg203 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg203_e - ntc_rg203 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg203:
p_hyp_count_rs:			dw 0
ntc_rg203_e:
			IF ($ < 32768) && (ntc_rg204_e - ntc_rg204 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg204_e - ntc_rg204 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg204:
var_hyp_rcnt:			dw 0
ntc_rg204_e:
			IF ($ < 32768) && (ntc_rg205_e - ntc_rg205 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg205_e - ntc_rg205 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg205:
p_hyp_run_rs:			dw 0
ntc_rg205_e:
			IF ($ < 32768) && (ntc_rg206_e - ntc_rg206 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg206_e - ntc_rg206 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg206:
var_hyp_run_setting:			dw 0
ntc_rg206_e:
			IF ($ < 32768) && (ntc_rg207_e - ntc_rg207 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg207_e - ntc_rg207 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg207:
var_hyp_sps:			dw 0
ntc_rg207_e:
			IF ($ < 32768) && (ntc_rg208_e - ntc_rg208 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg208_e - ntc_rg208 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg208:
var_hyp_rrom:			dw 0
ntc_rg208_e:
			IF ($ < 32768) && (ntc_rg209_e - ntc_rg209 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg209_e - ntc_rg209 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg209:
var_hyp_slc:			dw 0
ntc_rg209_e:
			IF ($ < 32768) && (ntc_rg210_e - ntc_rg210 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg210_e - ntc_rg210 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg210:
var_hyp_rclr:			dw 0
ntc_rg210_e:
			IF ($ < 32768) && (ntc_rg211_e - ntc_rg211 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg211_e - ntc_rg211 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg211:
p_hyp_vdu_rs:			dw 0
ntc_rg211_e:
			IF ($ < 32768) && (ntc_rg212_e - ntc_rg212 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg212_e - ntc_rg212 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg212:
var_hyp_vdu_on:			dw 0
ntc_rg212_e:
			IF ($ < 32768) && (ntc_rg213_e - ntc_rg213 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg213_e - ntc_rg213 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg213:
p_hyp_filecall_rs:			dw 0
ntc_rg213_e:
			IF ($ < 32768) && (ntc_rg214_e - ntc_rg214 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg214_e - ntc_rg214 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg214:
var_hyp_filecall_f:			dw 0, 0, 0, 0, 0, 0, 0		; parameters, one block
ntc_rg214_e:
			IF ($ < 32768) && (ntc_rg215_e - ntc_rg215 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg215_e - ntc_rg215 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg215:
var_hyp_hdr:			dw 0
ntc_rg215_e:
			IF ($ < 32768) && (ntc_rg216_e - ntc_rg216 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg216_e - ntc_rg216 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg216:
var_hyp_fin:			dw 0
ntc_rg216_e:
			IF ($ < 32768) && (ntc_rg217_e - ntc_rg217 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg217_e - ntc_rg217 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg217:
var_hyp_fout:			dw 0
ntc_rg217_e:
			IF ($ < 32768) && (ntc_rg218_e - ntc_rg218 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg218_e - ntc_rg218 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg218:
p_hyp_fileowns_rs:			dw 0
ntc_rg218_e:
			IF ($ < 32768) && (ntc_rg219_e - ntc_rg219 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg219_e - ntc_rg219 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg219:
var_hyp_fileowns_slot:			dw 0
ntc_rg219_e:
			IF ($ < 32768) && (ntc_rg220_e - ntc_rg220 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg220_e - ntc_rg220 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg220:
p_hyp_fileshut_rs:			dw 0
ntc_rg220_e:
			IF ($ < 32768) && (ntc_rg221_e - ntc_rg221 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg221_e - ntc_rg221 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg221:
var_hyp_fileshut_slot:			dw 0
ntc_rg221_e:
			IF ($ < 32768) && (ntc_rg222_e - ntc_rg222 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg222_e - ntc_rg222 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg222:
var_hyp_svp:			dw 0
ntc_rg222_e:
			IF ($ < 32768) && (ntc_rg223_e - ntc_rg223 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg223_e - ntc_rg223 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg223:
p_hyp_svcvars_rs:			dw 0
ntc_rg223_e:
			IF ($ < 32768) && (ntc_rg224_e - ntc_rg224 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg224_e - ntc_rg224 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg224:
var_hyp_svcvars_vst:			dw 0, 0, 0, 0, 0		; parameters, one block
ntc_rg224_e:
			IF ($ < 32768) && (ntc_rg225_e - ntc_rg225 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg225_e - ntc_rg225 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg225:
var_hyp_svst:			dw 0
ntc_rg225_e:
			IF ($ < 32768) && (ntc_rg226_e - ntc_rg226 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg226_e - ntc_rg226 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg226:
var_hyp_svsg:			dw 0
ntc_rg226_e:
			IF ($ < 32768) && (ntc_rg227_e - ntc_rg227 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg227_e - ntc_rg227 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg227:
var_hyp_svns:			dw 0
ntc_rg227_e:
			IF ($ < 32768) && (ntc_rg228_e - ntc_rg228 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg228_e - ntc_rg228 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg228:
var_hyp_svfr:			dw 0
ntc_rg228_e:
			IF ($ < 32768) && (ntc_rg229_e - ntc_rg229 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg229_e - ntc_rg229 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg229:
var_hyp_svdp:			dw 0
ntc_rg229_e:
			IF ($ < 32768) && (ntc_rg230_e - ntc_rg230 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg230_e - ntc_rg230 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg230:
p_hyp_bootdrive_rs:			dw 0
ntc_rg230_e:
			IF ($ < 32768) && (ntc_rg231_e - ntc_rg231 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg231_e - ntc_rg231 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg231:
var_hyp_bootdrive_d:			dw 0, 0		; parameters, one block
ntc_rg231_e:
			IF ($ < 32768) && (ntc_rg232_e - ntc_rg232 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg232_e - ntc_rg232 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg232:
var_hyp_svbd:			dw 0
ntc_rg232_e:
			IF ($ < 32768) && (ntc_rg233_e - ntc_rg233 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg233_e - ntc_rg233 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg233:
var_hyp_svdv:			dw 0
ntc_rg233_e:
			IF ($ < 32768) && (ntc_rg234_e - ntc_rg234 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg234_e - ntc_rg234 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg234:
p_hyp_svc_rs:			dw 0
ntc_rg234_e:
			IF ($ < 32768) && (ntc_rg235_e - ntc_rg235 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg235_e - ntc_rg235 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg235:
var_hyp_svc_t:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg235_e:
			IF ($ < 32768) && (ntc_rg236_e - ntc_rg236 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg236_e - ntc_rg236 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg236:
var_hyp_pox:			dw 0
ntc_rg236_e:
			IF ($ < 32768) && (ntc_rg237_e - ntc_rg237 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg237_e - ntc_rg237 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg237:
var_hyp_poy:			dw 0
ntc_rg237_e:
			IF ($ < 32768) && (ntc_rg238_e - ntc_rg238 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg238_e - ntc_rg238 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg238:
p_hyp_drive_rs:			dw 0
ntc_rg238_e:
			IF ($ < 32768) && (ntc_rg239_e - ntc_rg239 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg239_e - ntc_rg239 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg239:
var_hyp_drive_letter:			dw 0
ntc_rg239_e:
			IF ($ < 32768) && (ntc_rg240_e - ntc_rg240 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg240_e - ntc_rg240 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg240:
p_hot_speed_rs:			dw 0
ntc_rg240_e:
			IF ($ < 32768) && (ntc_rg241_e - ntc_rg241 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg241_e - ntc_rg241 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg241:
var_hot_speed_f:			dw 0
ntc_rg241_e:
			IF ($ < 32768) && (ntc_rg242_e - ntc_rg242 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg242_e - ntc_rg242 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg242:
var_hot_dbl:			dw 0
ntc_rg242_e:
			IF ($ < 32768) && (ntc_rg243_e - ntc_rg243 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg243_e - ntc_rg243 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg243:
p_hot_slots_rs:			dw 0
ntc_rg243_e:
			IF ($ < 32768) && (ntc_rg244_e - ntc_rg244 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg244_e - ntc_rg244 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg244:
var_hot_slots_n:			dw 0
ntc_rg244_e:
			IF ($ < 32768) && (ntc_rg245_e - ntc_rg245 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg245_e - ntc_rg245 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg245:
var_hot_ns:			dw 0
ntc_rg245_e:
			IF ($ < 32768) && (ntc_rg246_e - ntc_rg246 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg246_e - ntc_rg246 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg246:
p_hot_tick_rs:			dw 0
ntc_rg246_e:
			IF ($ < 32768) && (ntc_rg247_e - ntc_rg247 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg247_e - ntc_rg247 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg247:
var_hot_tick_k:			dw 0
ntc_rg247_e:
			IF ($ < 32768) && (ntc_rg248_e - ntc_rg248 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg248_e - ntc_rg248 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg248:
var_hot_ctl:			dw 0
ntc_rg248_e:
			IF ($ < 32768) && (ntc_rg249_e - ntc_rg249 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg249_e - ntc_rg249 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg249:
var_hot_tk:			dw 0
ntc_rg249_e:
			IF ($ < 32768) && (ntc_rg250_e - ntc_rg250 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg250_e - ntc_rg250 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg250:
var_hot_kk:			dw 0
ntc_rg250_e:
			IF ($ < 32768) && (ntc_rg251_e - ntc_rg251 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg251_e - ntc_rg251 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg251:
var_hot_last:			dw 0
ntc_rg251_e:
			IF ($ < 32768) && (ntc_rg252_e - ntc_rg252 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg252_e - ntc_rg252 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg252:
var_hot_one:			dw 0
ntc_rg252_e:
			IF ($ < 32768) && (ntc_rg253_e - ntc_rg253 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg253_e - ntc_rg253 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg253:
var_hot_pend:			dw 0
ntc_rg253_e:
			IF ($ < 32768) && (ntc_rg254_e - ntc_rg254 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg254_e - ntc_rg254 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg254:
var_hot_age:			dw 0
ntc_rg254_e:
			IF ($ < 32768) && (ntc_rg255_e - ntc_rg255 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg255_e - ntc_rg255 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg255:
p_hot_poll_rs:			dw 0
ntc_rg255_e:
			IF ($ < 32768) && (ntc_rg256_e - ntc_rg256 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg256_e - ntc_rg256 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg256:
var_hot_poll_r:			dw 0
ntc_rg256_e:
			IF ($ < 32768) && (ntc_rg257_e - ntc_rg257 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg257_e - ntc_rg257 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg257:
var_hot_rl:			dw 0
ntc_rg257_e:
			IF ($ < 32768) && (ntc_rg258_e - ntc_rg258 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg258_e - ntc_rg258 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg258:
p_hot_take_rs:			dw 0
ntc_rg258_e:
			IF ($ < 32768) && (ntc_rg259_e - ntc_rg259 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg259_e - ntc_rg259 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg259:
p_hot_control_rs:			dw 0
ntc_rg259_e:
			IF ($ < 32768) && (ntc_rg260_e - ntc_rg260 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg260_e - ntc_rg260 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg260:
p_hot_held_rs:			dw 0
ntc_rg260_e:
			IF ($ < 32768) && (ntc_rg261_e - ntc_rg261 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg261_e - ntc_rg261 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg261:
p_memory_bankpage_rs:			dw 0
ntc_rg261_e:
			IF ($ < 32768) && (ntc_rg262_e - ntc_rg262 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg262_e - ntc_rg262 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg262:
var_memory_bankpage_bank:			dw 0, 0		; parameters, one block
ntc_rg262_e:
			IF ($ < 32768) && (ntc_rg263_e - ntc_rg263 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg263_e - ntc_rg263 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg263:
tmp0:			dw 0
ntc_rg263_e:
			IF ($ < 32768) && (ntc_rg264_e - ntc_rg264 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg264_e - ntc_rg264 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg264:
tmp1:			dw 0
ntc_rg264_e:
			IF ($ < 32768) && (ntc_rg265_e - ntc_rg265 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg265_e - ntc_rg265 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg265:
tmp2:			dw 0
ntc_rg265_e:
			IF ($ < 32768) && (ntc_rg266_e - ntc_rg266 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg266_e - ntc_rg266 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg266:
tmp3:			dw 0
ntc_rg266_e:
			IF ($ < 32768) && (ntc_rg267_e - ntc_rg267 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg267_e - ntc_rg267 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg267:
tmp4:			dw 0
ntc_rg267_e:
			IF ($ < 32768) && (ntc_rg268_e - ntc_rg268 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg268_e - ntc_rg268 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg268:
tmp5:			dw 0
ntc_rg268_e:
			IF ($ < 32768) && (ntc_rg269_e - ntc_rg269 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg269_e - ntc_rg269 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg269:
tmp6:			dw 0
ntc_rg269_e:
			IF ($ < 32768) && (ntc_rg270_e - ntc_rg270 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg270_e - ntc_rg270 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg270:
tmp7:			dw 0
ntc_rg270_e:
			IF ($ < 32768) && (ntc_rg271_e - ntc_rg271 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg271_e - ntc_rg271 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg271:
			db 72			; capacity
stmp0:			ds 73
ntc_rg271_e:
			IF ($ < 32768) && (ntc_rg272_e - ntc_rg272 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg272_e - ntc_rg272 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg272:
			db 72			; capacity
stmp1:			ds 73
ntc_rg272_e:
			IF ($ < 32768) && (ntc_rg273_e - ntc_rg273 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg273_e - ntc_rg273 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg273:
ltmp0:			dw 0, 0
ntc_rg273_e:
			IF ($ < 32768) && (ntc_rg274_e - ntc_rg274 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg274_e - ntc_rg274 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg274:
ltmp1:			dw 0, 0
ntc_rg274_e:
			IF ($ < 32768) && (ntc_rg275_e - ntc_rg275 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg275_e - ntc_rg275 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg275:
ltmp2:			dw 0, 0

; numbers passed by address (read only)
ntc_rg275_e:
			IF ($ < 32768) && (ntc_rg276_e - ntc_rg276 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg276_e - ntc_rg276 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg276:
lit_0:			dw 0
ntc_rg276_e:
			IF ($ < 32768) && (ntc_rg277_e - ntc_rg277 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg277_e - ntc_rg277 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg277:
lit_1:			dw 1
ntc_rg277_e:
			IF ($ < 32768) && (ntc_rg278_e - ntc_rg278 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg278_e - ntc_rg278 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg278:
lit_85:			dw 85
ntc_rg278_e:
			IF ($ < 32768) && (ntc_rg279_e - ntc_rg279 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg279_e - ntc_rg279 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg279:
vp_arr_st:			dw arr_st
ntc_rg279_e:
			IF ($ < 32768) && (ntc_rg280_e - ntc_rg280 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg280_e - ntc_rg280 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg280:
vp_arr_sg:			dw arr_sg
ntc_rg280_e:
			IF ($ < 32768) && (ntc_rg281_e - ntc_rg281 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg281_e - ntc_rg281 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg281:
vp_var_ns:			dw var_ns
ntc_rg281_e:
			IF ($ < 32768) && (ntc_rg282_e - ntc_rg282 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg282_e - ntc_rg282 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg282:
vp_var_front:			dw var_front
ntc_rg282_e:
			IF ($ < 32768) && (ntc_rg283_e - ntc_rg283 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg283_e - ntc_rg283 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg283:
vp_var_dp:			dw var_dp
ntc_rg283_e:
			IF ($ < 32768) && (ntc_rg284_e - ntc_rg284 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg284_e - ntc_rg284 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg284:
vp_arr_rb:			dw arr_rb
ntc_rg284_e:
			IF ($ < 32768) && (ntc_rg285_e - ntc_rg285 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg285_e - ntc_rg285 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg285:
lit_99:			dw 99
ntc_rg285_e:
			IF ($ < 32768) && (ntc_rg286_e - ntc_rg286 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg286_e - ntc_rg286 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg286:
lit_255:			dw 255
ntc_rg286_e:
			IF ($ < 32768) && (ntc_rg287_e - ntc_rg287 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg287_e - ntc_rg287 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg287:
lit_65:			dw 65
ntc_rg287_e:
			IF ($ < 32768) && (ntc_rg288_e - ntc_rg288 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg288_e - ntc_rg288 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg288:
vp_var_dn:			dw var_dn
ntc_rg288_e:
			IF ($ < 32768) && (ntc_rg289_e - ntc_rg289 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg289_e - ntc_rg289 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg289:
lit_100:			dw 100
ntc_rg289_e:
			IF ($ < 32768) && (ntc_rg290_e - ntc_rg290 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg290_e - ntc_rg290 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg290:
lit_103:			dw 103
ntc_rg290_e:
			IF ($ < 32768) && (ntc_rg291_e - ntc_rg291 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg291_e - ntc_rg291 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg291:
lit_m4864:			dw -4864
ntc_rg291_e:
			IF ($ < 32768) && (ntc_rg292_e - ntc_rg292 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg292_e - ntc_rg292 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg292:
lit_256:			dw 256
ntc_rg292_e:
			IF ($ < 32768) && (ntc_rg293_e - ntc_rg293 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg293_e - ntc_rg293 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg293:
lit_102:			dw 102
ntc_rg293_e:
			IF ($ < 32768) && (ntc_rg294_e - ntc_rg294 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg294_e - ntc_rg294 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg294:
lit_128:			dw 128
ntc_rg294_e:
			IF ($ < 32768) && (ntc_rg295_e - ntc_rg295 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg295_e - ntc_rg295 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg295:
lit_m1:			dw -1
ntc_rg295_e:
			IF ($ < 32768) && (ntc_rg296_e - ntc_rg296 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg296_e - ntc_rg296 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg296:
lit_m2431:			dw -2431
ntc_rg296_e:
			IF ($ < 32768) && (ntc_rg297_e - ntc_rg297 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg297_e - ntc_rg297 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg297:
vp_arr_kd:			dw arr_kd
ntc_rg297_e:
			IF ($ < 32768) && (ntc_rg298_e - ntc_rg298 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg298_e - ntc_rg298 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg298:
lit_32:			dw 32
ntc_rg298_e:
			IF ($ < 32768) && (ntc_rg299_e - ntc_rg299 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg299_e - ntc_rg299 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg299:
vp_var_en:			dw var_en
ntc_rg299_e:
			IF ($ < 32768) && (ntc_rg300_e - ntc_rg300 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg300_e - ntc_rg300 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg300:
vp_arr_dv:			dw arr_dv
ntc_rg300_e:
			IF ($ < 32768) && (ntc_rg301_e - ntc_rg301 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg301_e - ntc_rg301 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg301:
lit_m2560:			dw -2560
ntc_rg301_e:
			IF ($ < 32768) && (ntc_rg302_e - ntc_rg302 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg302_e - ntc_rg302 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg302:
lit_2:			dw 2
ntc_rg302_e:
			IF ($ < 32768) && (ntc_rg303_e - ntc_rg303 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg303_e - ntc_rg303 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg303:
lit_7:			dw 7
ntc_rg303_e:
			IF ($ < 32768) && (ntc_rg304_e - ntc_rg304 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg304_e - ntc_rg304 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg304:
lit_8:			dw 8
ntc_rg304_e:
			IF ($ < 32768) && (ntc_rg305_e - ntc_rg305 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg305_e - ntc_rg305 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg305:
lit_34:			dw 34
ntc_rg305_e:
			IF ($ < 32768) && (ntc_rg306_e - ntc_rg306 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg306_e - ntc_rg306 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg306:
lit_110:			dw 110
ntc_rg306_e:
			IF ($ < 32768) && (ntc_rg307_e - ntc_rg307 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg307_e - ntc_rg307 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg307:
lit_116:			dw 116
ntc_rg307_e:
			IF ($ < 32768) && (ntc_rg308_e - ntc_rg308 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg308_e - ntc_rg308 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg308:
llit_65536:			dw 0, 1
ntc_rg308_e:
			IF ($ < 32768) && (ntc_rg309_e - ntc_rg309 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg309_e - ntc_rg309 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg309:
lit_3:			dw 3
ntc_rg309_e:
			IF ($ < 32768) && (ntc_rg310_e - ntc_rg310 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg310_e - ntc_rg310 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg310:
lit_m4352:			dw -4352
ntc_rg310_e:
			IF ($ < 32768) && (ntc_rg311_e - ntc_rg311 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg311_e - ntc_rg311 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg311:
lit_4096:			dw 4096
ntc_rg311_e:
			IF ($ < 32768) && (ntc_rg312_e - ntc_rg312 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg312_e - ntc_rg312 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg312:
lit_m3328:			dw -3328
ntc_rg312_e:
			IF ($ < 32768) && (ntc_rg313_e - ntc_rg313 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg313_e - ntc_rg313 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg313:
lit_768:			dw 768
ntc_rg313_e:
			IF ($ < 32768) && (ntc_rg314_e - ntc_rg314 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg314_e - ntc_rg314 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg314:
lit_5:			dw 5
ntc_rg314_e:
			IF ($ < 32768) && (ntc_rg315_e - ntc_rg315 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg315_e - ntc_rg315 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg315:
lit_6:			dw 6
ntc_rg315_e:
			IF ($ < 32768) && (ntc_rg316_e - ntc_rg316 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg316_e - ntc_rg316 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg316:
lit_m48:			dw -48
ntc_rg316_e:
			IF ($ < 32768) && (ntc_rg317_e - ntc_rg317 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg317_e - ntc_rg317 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg317:
lit_m2432:			dw -2432
ntc_rg317_e:
			IF ($ < 32768) && (ntc_rg318_e - ntc_rg318 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg318_e - ntc_rg318 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg318:
lit_m2427:			dw -2427
ntc_rg318_e:
			IF ($ < 32768) && (ntc_rg319_e - ntc_rg319 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg319_e - ntc_rg319 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg319:
lit_m3332:			dw -3332
ntc_rg319_e:
			IF ($ < 32768) && (ntc_rg320_e - ntc_rg320 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg320_e - ntc_rg320 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg320:
lit_4:			dw 4
ntc_rg320_e:
			IF ($ < 32768) && (ntc_rg321_e - ntc_rg321 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg321_e - ntc_rg321 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg321:
lit_m3330:			dw -3330
ntc_rg321_e:
			IF ($ < 32768) && (ntc_rg322_e - ntc_rg322 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg322_e - ntc_rg322 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg322:
lit_m2:			dw -2
ntc_rg322_e:
			IF ($ < 32768) && (ntc_rg323_e - ntc_rg323 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg323_e - ntc_rg323 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg323:
vp_arr_cybsys_b:			dw arr_cybsys_b
ntc_rg323_e:
			IF ($ < 32768) && (ntc_rg324_e - ntc_rg324 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg324_e - ntc_rg324 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg324:
lit_131:			dw 131
ntc_rg324_e:
			IF ($ < 32768) && (ntc_rg325_e - ntc_rg325 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg325_e - ntc_rg325 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg325:
vp_arr_cybsys_rn:			dw arr_cybsys_rn
ntc_rg325_e:
			IF ($ < 32768) && (ntc_rg326_e - ntc_rg326 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg326_e - ntc_rg326 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg326:
lit_35:			dw 35
ntc_rg326_e:
			IF ($ < 32768) && (ntc_rg327_e - ntc_rg327 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg327_e - ntc_rg327 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg327:
lit_36:			dw 36
ntc_rg327_e:
			IF ($ < 32768) && (ntc_rg328_e - ntc_rg328 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg328_e - ntc_rg328 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg328:
lit_20:			dw 20
ntc_rg328_e:
			IF ($ < 32768) && (ntc_rg329_e - ntc_rg329 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg329_e - ntc_rg329 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg329:
lit_41:			dw 41
ntc_rg329_e:
			IF ($ < 32768) && (ntc_rg330_e - ntc_rg330 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg330_e - ntc_rg330 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg330:
llit_256:			dw 256, 0
ntc_rg330_e:
			IF ($ < 32768) && (ntc_rg331_e - ntc_rg331 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg331_e - ntc_rg331 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg331:
lit_16:			dw 16
ntc_rg331_e:
			IF ($ < 32768) && (ntc_rg332_e - ntc_rg332 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg332_e - ntc_rg332 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg332:
lit_17:			dw 17
ntc_rg332_e:
			IF ($ < 32768) && (ntc_rg333_e - ntc_rg333 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg333_e - ntc_rg333 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg333:
lit_18:			dw 18
ntc_rg333_e:
			IF ($ < 32768) && (ntc_rg334_e - ntc_rg334 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg334_e - ntc_rg334 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg334:
lit_19:			dw 19
ntc_rg334_e:
			IF ($ < 32768) && (ntc_rg335_e - ntc_rg335 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg335_e - ntc_rg335 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg335:
lit_28:			dw 28
ntc_rg335_e:
			IF ($ < 32768) && (ntc_rg336_e - ntc_rg336 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg336_e - ntc_rg336 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg336:
lit_29:			dw 29
ntc_rg336_e:
			IF ($ < 32768) && (ntc_rg337_e - ntc_rg337 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg337_e - ntc_rg337 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg337:
lit_30:			dw 30
ntc_rg337_e:
			IF ($ < 32768) && (ntc_rg338_e - ntc_rg338 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg338_e - ntc_rg338 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg338:
lit_31:			dw 31
ntc_rg338_e:
			IF ($ < 32768) && (ntc_rg339_e - ntc_rg339 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg339_e - ntc_rg339 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg339:
lit_33:			dw 33
ntc_rg339_e:
			IF ($ < 32768) && (ntc_rg340_e - ntc_rg340 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg340_e - ntc_rg340 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg340:
vp_arr_cybsys_pm:			dw arr_cybsys_pm

ntc_rg340_e:
			IF ($ < 32768) && (ntc_rg341_e - ntc_rg341 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg341_e - ntc_rg341 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg341:
; ============================================================
; ZOSCII glyphs - each points at its 8 byte bitmap in ntc_font
; ============================================================


ntc_rg341_e:
			IF ($ < 32768) && (ntc_rg342_e - ntc_rg342 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg342_e - ntc_rg342 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg342:
; ============================================================
; Strings
; ============================================================

ntc_rg342_e:
			IF ($ < 32768) && (ntc_rg343_e - ntc_rg343 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg343_e - ntc_rg343 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg343:
str0:			db 0
ntc_rg343_e:
			IF ($ < 32768) && (ntc_rg344_e - ntc_rg344 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg344_e - ntc_rg344 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg344:
str1:			db " KEYREP ", 0
ntc_rg344_e:
			IF ($ < 32768) && (ntc_rg345_e - ntc_rg345 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg345_e - ntc_rg345 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg345:
str2:			db "KERNEL.CYB", 0
ntc_rg345_e:
			IF ($ < 32768) && (ntc_rg346_e - ntc_rg346 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg346_e - ntc_rg346 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg346:
str3:			db "esxDOS", 0
ntc_rg346_e:
			IF ($ < 32768) && (ntc_rg347_e - ntc_rg347 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg347_e - ntc_rg347 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg347:
str4:			db "UniDOS", 0

ntc_rg347_e:
			IF ($ < 32768) && (ntc_rg348_e - ntc_rg348 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg348_e - ntc_rg348 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg348:
; ============================================================
; Keyword library (used)
; ============================================================

ntc_rg348_e:
			IF ($ < 32768) && (ntc_rg349_e - ntc_rg349 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg349_e - ntc_rg349 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg349:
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

ntc_rg349_e:
			IF ($ < 32768) && (ntc_rg350_e - ntc_rg350 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg350_e - ntc_rg350 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg350:
;## ntc_d_ticks @data
ntc_ticks:		dw 0			; interrupt count (normal mode, platform handler)

ntc_rg350_e:
			IF ($ < 32768) && (ntc_rg351_e - ntc_rg351 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg351_e - ntc_rg351 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg351:
;## ntc_d_gnlo @data
ntc_gnlo:		db 0			; ntc_getn: low byte

ntc_rg351_e:
			IF ($ < 32768) && (ntc_rg352_e - ntc_rg352 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg352_e - ntc_rg352 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg352:
;## ntc_d_nmode @data
ntc_nmode:		db 0			; 1 = running in normal mode (waits let interrupts in)

ntc_rg352_e:
			IF ($ < 32768) && (ntc_rg353_e - ntc_rg353 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg353_e - ntc_rg353 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg353:
;## ntc_d_div @data
ntc_mode:		db 0			; div mode 0=quotient 1=remainder
ntc_sgnq:		db 0			; quotient sign (bit 7)
ntc_sgnr:		db 0			; remainder sign (bit 7)

ntc_rg353_e:
			IF ($ < 32768) && (ntc_rg354_e - ntc_rg354 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg354_e - ntc_rg354 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg354:
;## ntc_d_lead @data
ntc_lead:		db 0			; printint: digit seen

ntc_rg354_e:
			IF ($ < 32768) && (ntc_rg355_e - ntc_rg355 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg355_e - ntc_rg355 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg355:
;## ntc_d_sptr @data
ntc_sptr:		dw 0			; printbuf: text pointer

ntc_rg355_e:
			IF ($ < 32768) && (ntc_rg356_e - ntc_rg356 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg356_e - ntc_rg356 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg356:
;## ntc_d_iptr @data
ntc_iptr:		dw 0			; gets: buffer pointer
ntc_ilink:		dw 0			; gets: where to go when done

ntc_rg356_e:
			IF ($ < 32768) && (ntc_rg357_e - ntc_rg357 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg357_e - ntc_rg357 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg357:
;## ntc_d_ivar @data
ntc_ivar:		dw 0			; inputint / inkey: dest var

ntc_rg357_e:
			IF ($ < 32768) && (ntc_rg358_e - ntc_rg358 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg358_e - ntc_rg358 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg358:
;## ntc_d_aptr @data
ntc_aptr:		dw 0			; atoi: text pointer

ntc_rg358_e:
			IF ($ < 32768) && (ntc_rg359_e - ntc_rg359 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg359_e - ntc_rg359 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg359:
;## ntc_d_hook @data
ntc_hookon:		db 0			; 1 = the Interrupt hook may run (set, and not running now)
ntc_hookset:	db 0			; 1 = an Interrupt hook is set
ntc_hookpend:	db 0			; 1 = an interrupt came, the hook runs at the next safe point
ntc_hook:		dw 0			; the hook Sub's call stub

ntc_rg359_e:
			IF ($ < 32768) && (ntc_rg360_e - ntc_rg360 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg360_e - ntc_rg360 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg360:
;## ntc_d_rampt @data
ntc_rampt:		dw #7FC0		; the gate array's RAM setting now (B = port, C = value): the
								; Memory class keeps it, Graphics puts it back after drawing

ntc_rg360_e:
			IF ($ < 32768) && (ntc_rg361_e - ntc_rg361 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg361_e - ntc_rg361 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg361:
;## ntc_d_numbuf @data
ntc_numbuf:		ds 14			; printint / long print: digits (+ spaces for Option VBPrint)

ntc_rg361_e:
			IF ($ < 32768) && (ntc_rg362_e - ntc_rg362 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg362_e - ntc_rg362 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg362:
;## ntc_d_inbuf @data
				db 40			; ntc_inbuf's capacity (as every string variable has)
ntc_inbuf:		ds 41			; inputint: typed text

ntc_rg362_e:
			IF ($ < 32768) && (ntc_rg363_e - ntc_rg363 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg363_e - ntc_rg363 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg363:
;## kw_stop ntc_data ntc_plat_exit @shared
kw_stop:
			ld ix, ntc_stop_back
			jp ntc_plat_exit
ntc_stop_back:
			ld sp, (ntc_csp)
			ei
			ret

ntc_rg363_e:
			IF ($ < 32768) && (ntc_rg364_e - ntc_rg364 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg364_e - ntc_rg364 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg364:
;## kw_waitkey ntc_data ntc_plat_key
; kw_waitkey - wait for a key (Option PressAnyKeyOnEnd, before kw_stop)
kw_waitkey:
			ld ix, ntc_next
			jp ntc_plat_getkey

ntc_rg364_e:
			IF ($ < 32768) && (ntc_rg365_e - ntc_rg365 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg365_e - ntc_rg365 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg365:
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

ntc_rg365_e:
			IF ($ < 32768) && (ntc_rg366_e - ntc_rg366 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg366_e - ntc_rg366 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg366:
;## kw_goto_iffalse (normal mode copy)
;kw_goto_iffalse, <label>  - branch if NZ (false)
kw_goto_iffalse_n:
			pop hl
			jp z, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg366_e:
			IF ($ < 32768) && (ntc_rg367_e - ntc_rg367 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg367_e - ntc_rg367 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg367:
;## kw_goto_iftrue (normal mode copy)
;kw_goto_iftrue, <label>  - branch if Z (true)
kw_goto_iftrue_n:
			pop hl
			jp nz, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg367_e:
			IF ($ < 32768) && (ntc_rg368_e - ntc_rg368 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg368_e - ntc_rg368 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg368:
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

ntc_rg368_e:
			IF ($ < 32768) && (ntc_rg369_e - ntc_rg369 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg369_e - ntc_rg369 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg369:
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

ntc_rg369_e:
			IF ($ < 32768) && (ntc_rg370_e - ntc_rg370 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg370_e - ntc_rg370 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg370:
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

ntc_rg370_e:
			IF ($ < 32768) && (ntc_rg371_e - ntc_rg371 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg371_e - ntc_rg371 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg371:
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

ntc_rg371_e:
			IF ($ < 32768) && (ntc_rg372_e - ntc_rg372 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg372_e - ntc_rg372 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg372:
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

ntc_rg372_e:
			IF ($ < 32768) && (ntc_rg373_e - ntc_rg373 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg373_e - ntc_rg373 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg373:
;## kw_ltov
;kw_ltov, <literal>, <destvar>
kw_ltov:
			pop de
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

ntc_rg373_e:
			IF ($ < 32768) && (ntc_rg374_e - ntc_rg374 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg374_e - ntc_rg374 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg374:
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

ntc_rg374_e:
			IF ($ < 32768) && (ntc_rg375_e - ntc_rg375 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg375_e - ntc_rg375 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg375:
;## kw_ztov
;kw_ztov, <destvar>
kw_ztov:
			xor a
			pop hl
			ld (hl), a
			inc hl
			ld (hl), a
			ret

ntc_rg375_e:
			IF ($ < 32768) && (ntc_rg376_e - ntc_rg376 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg376_e - ntc_rg376 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg376:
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

ntc_rg376_e:
			IF ($ < 32768) && (ntc_rg377_e - ntc_rg377 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg377_e - ntc_rg377 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg377:
;## kw_inc
;kw_inc, <var>
kw_inc:
			pop hl
			inc (hl)
			ret nz
			inc hl
			inc (hl)
			ret

ntc_rg377_e:
			IF ($ < 32768) && (ntc_rg378_e - ntc_rg378 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg378_e - ntc_rg378 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg378:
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

ntc_rg378_e:
			IF ($ < 32768) && (ntc_rg379_e - ntc_rg379 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg379_e - ntc_rg379 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg379:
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

ntc_rg379_e:
			IF ($ < 32768) && (ntc_rg380_e - ntc_rg380 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg380_e - ntc_rg380 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg380:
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

ntc_rg380_e:
			IF ($ < 32768) && (ntc_rg381_e - ntc_rg381 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg381_e - ntc_rg381 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg381:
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

ntc_rg381_e:
			IF ($ < 32768) && (ntc_rg382_e - ntc_rg382 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg382_e - ntc_rg382 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg382:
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

ntc_rg382_e:
			IF ($ < 32768) && (ntc_rg383_e - ntc_rg383 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg383_e - ntc_rg383 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg383:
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

ntc_rg383_e:
			IF ($ < 32768) && (ntc_rg384_e - ntc_rg384 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg384_e - ntc_rg384 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg384:
;## kw_mulvl ntc_mul
;kw_mulvl, <var>, <literal>, <destvar>
kw_mulvl:
			pop hl
			ld c, (hl)
			inc hl
			ld b, (hl)
			pop de
			jp ntc_mul

ntc_rg384_e:
			IF ($ < 32768) && (ntc_rg385_e - ntc_rg385 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg385_e - ntc_rg385 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg385:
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

ntc_rg385_e:
			IF ($ < 32768) && (ntc_rg386_e - ntc_rg386 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg386_e - ntc_rg386 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg386:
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

ntc_rg386_e:
			IF ($ < 32768) && (ntc_rg387_e - ntc_rg387 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg387_e - ntc_rg387 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg387:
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

ntc_rg387_e:
			IF ($ < 32768) && (ntc_rg388_e - ntc_rg388 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg388_e - ntc_rg388 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg388:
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

ntc_rg388_e:
			IF ($ < 32768) && (ntc_rg389_e - ntc_rg389 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg389_e - ntc_rg389 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg389:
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

ntc_rg389_e:
			IF ($ < 32768) && (ntc_rg390_e - ntc_rg390 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg390_e - ntc_rg390 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg390:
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

ntc_rg390_e:
			IF ($ < 32768) && (ntc_rg391_e - ntc_rg391 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg391_e - ntc_rg391 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg391:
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

ntc_rg391_e:
			IF ($ < 32768) && (ntc_rg392_e - ntc_rg392 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg392_e - ntc_rg392 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg392:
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

ntc_rg392_e:
			IF ($ < 32768) && (ntc_rg393_e - ntc_rg393 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg393_e - ntc_rg393 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg393:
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

ntc_rg393_e:
			IF ($ < 32768) && (ntc_rg394_e - ntc_rg394 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg394_e - ntc_rg394 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg394:
;## kw_scpltvl ntc_cmp
;kw_scpltvl, <var>, <literal>
kw_scpltvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_slt

ntc_rg394_e:
			IF ($ < 32768) && (ntc_rg395_e - ntc_rg395 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg395_e - ntc_rg395 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg395:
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

ntc_rg395_e:
			IF ($ < 32768) && (ntc_rg396_e - ntc_rg396 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg396_e - ntc_rg396 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg396:
;## kw_scplevl ntc_cmp
kw_scplevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sle

ntc_rg396_e:
			IF ($ < 32768) && (ntc_rg397_e - ntc_rg397 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg397_e - ntc_rg397 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg397:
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

ntc_rg397_e:
			IF ($ < 32768) && (ntc_rg398_e - ntc_rg398 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg398_e - ntc_rg398 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg398:
;## kw_scpgtvl ntc_cmp
kw_scpgtvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sgt

ntc_rg398_e:
			IF ($ < 32768) && (ntc_rg399_e - ntc_rg399 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg399_e - ntc_rg399 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg399:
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

ntc_rg399_e:
			IF ($ < 32768) && (ntc_rg400_e - ntc_rg400 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg400_e - ntc_rg400 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg400:
;## kw_scpgevl ntc_cmp
kw_scpgevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sge

ntc_rg400_e:
			IF ($ < 32768) && (ntc_rg401_e - ntc_rg401 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg401_e - ntc_rg401 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg401:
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

ntc_rg401_e:
			IF ($ < 32768) && (ntc_rg402_e - ntc_rg402 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg402_e - ntc_rg402 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg402:
;## kw_cpeqvl ntc_cmp
kw_cpeqvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_eq

ntc_rg402_e:
			IF ($ < 32768) && (ntc_rg403_e - ntc_rg403 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg403_e - ntc_rg403 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg403:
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

ntc_rg403_e:
			IF ($ < 32768) && (ntc_rg404_e - ntc_rg404 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg404_e - ntc_rg404 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg404:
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

ntc_rg404_e:
			IF ($ < 32768) && (ntc_rg405_e - ntc_rg405 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg405_e - ntc_rg405 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg405:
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

ntc_rg405_e:
			IF ($ < 32768) && (ntc_rg406_e - ntc_rg406 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg406_e - ntc_rg406 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg406:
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

ntc_rg406_e:
			IF ($ < 32768) && (ntc_rg407_e - ntc_rg407 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg407_e - ntc_rg407 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg407:
;## kw_ltolptr8
;kw_ltolptr8, <literal>, <literaladdr>  - POKE literal, literal
kw_ltolptr8:
			pop bc
			pop hl
			ld (hl), c
			ret

ntc_rg407_e:
			IF ($ < 32768) && (ntc_rg408_e - ntc_rg408 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg408_e - ntc_rg408 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg408:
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

ntc_rg408_e:
			IF ($ < 32768) && (ntc_rg409_e - ntc_rg409 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg409_e - ntc_rg409 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg409:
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

ntc_rg409_e:
			IF ($ < 32768) && (ntc_rg410_e - ntc_rg410 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg410_e - ntc_rg410 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg410:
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

ntc_rg410_e:
			IF ($ < 32768) && (ntc_rg411_e - ntc_rg411 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg411_e - ntc_rg411 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg411:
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

ntc_rg411_e:
			IF ($ < 32768) && (ntc_rg412_e - ntc_rg412 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg412_e - ntc_rg412 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg412:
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

ntc_rg412_e:
			IF ($ < 32768) && (ntc_rg413_e - ntc_rg413 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg413_e - ntc_rg413 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg413:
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

ntc_rg413_e:
			IF ($ < 32768) && (ntc_rg414_e - ntc_rg414 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg414_e - ntc_rg414 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg414:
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

ntc_rg414_e:
			IF ($ < 32768) && (ntc_rg415_e - ntc_rg415 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg415_e - ntc_rg415 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg415:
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

ntc_rg415_e:
			IF ($ < 32768) && (ntc_rg416_e - ntc_rg416 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg416_e - ntc_rg416 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg416:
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

ntc_rg416_e:
			IF ($ < 32768) && (ntc_rg417_e - ntc_rg417 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg417_e - ntc_rg417 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg417:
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

ntc_rg417_e:
			IF ($ < 32768) && (ntc_rg418_e - ntc_rg418 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg418_e - ntc_rg418 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg418:
;## kw_printzoscii ntc_data ntc_font ntc_plat_screen
;kw_printzoscii / dw glyph, glyph, ..., 0  - ZOSCII text inline in the thread
;  each word points at an 8 byte glyph bitmap. 1 = newline, 0 = end (only those two:
;  a program at #0040 can have glyphs below #0100)
kw_printzoscii:
			pop de
			ld a, d
			or a
			jr nz, ntc_pz_glyph
			ld a, e
			cp 2
			jr c, ntc_pz_ctl
ntc_pz_glyph:
			ld ix, kw_printzoscii
			jp ntc_plat_putglyph
ntc_pz_ctl:
			or a
			ret z
			ld ix, kw_printzoscii
			jp ntc_plat_newline

ntc_rg418_e:
			IF ($ < 32768) && (ntc_rg419_e - ntc_rg419 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg419_e - ntc_rg419 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg419:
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

ntc_rg419_e:
			IF ($ < 32768) && (ntc_rg420_e - ntc_rg420 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg420_e - ntc_rg420 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg420:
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

ntc_rg420_e:
			IF ($ < 32768) && (ntc_rg421_e - ntc_rg421 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg421_e - ntc_rg421 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg421:
;## kw_printnl0 ntc_data ntc_plat_screen
;kw_printnl0  - new line unless the cursor is at the start of a line
kw_printnl0:
			ld a, (ntc_curx)
			or a
			ret z
			ld ix, ntc_next
			jp ntc_plat_newline

ntc_rg421_e:
			IF ($ < 32768) && (ntc_rg422_e - ntc_rg422 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg422_e - ntc_rg422 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg422:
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

ntc_rg422_e:
			IF ($ < 32768) && (ntc_rg423_e - ntc_rg423 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg423_e - ntc_rg423 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg423:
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

ntc_rg423_e:
			IF ($ < 32768) && (ntc_rg424_e - ntc_rg424 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg424_e - ntc_rg424 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg424:
;## kw_scrinit ntc_data ntc_plat_screen
;kw_scrinit  - first word of any program that prints or reads keys:
;  mode 1, ROMs off, clear screen
kw_scrinit:
			ld a, 1
			ld ix, ntc_next
			jp ntc_plat_mode

ntc_rg424_e:
			IF ($ < 32768) && (ntc_rg425_e - ntc_rg425 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg425_e - ntc_rg425 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg425:
;## kw_model ntc_data ntc_plat_screen
;kw_model, <literal>  - 0, 1 or 2, clears the screen
kw_model:
			pop hl
			ld a, l
			ld ix, ntc_next
			jp ntc_plat_mode

ntc_rg425_e:
			IF ($ < 32768) && (ntc_rg426_e - ntc_rg426 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg426_e - ntc_rg426 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg426:
;## kw_frame ntc_data ntc_plat_frame
;kw_frame  - wait for the start of the next frame flyback
kw_frame:
			ld ix, ntc_next
			jp ntc_plat_frame

ntc_rg426_e:
			IF ($ < 32768) && (ntc_rg427_e - ntc_rg427 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg427_e - ntc_rg427 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg427:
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

ntc_rg427_e:
			IF ($ < 32768) && (ntc_rg428_e - ntc_rg428 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg428_e - ntc_rg428 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg428:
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

ntc_rg428_e:
			IF ($ < 32768) && (ntc_rg429_e - ntc_rg429 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg429_e - ntc_rg429 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg429:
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

ntc_rg429_e:
			IF ($ < 32768) && (ntc_rg430_e - ntc_rg430 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg430_e - ntc_rg430 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg430:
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

ntc_rg430_e:
			IF ($ < 32768) && (ntc_rg431_e - ntc_rg431 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg431_e - ntc_rg431 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg431:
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

ntc_rg431_e:
			IF ($ < 32768) && (ntc_rg432_e - ntc_rg432 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg432_e - ntc_rg432 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg432:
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

ntc_rg432_e:
			IF ($ < 32768) && (ntc_rg433_e - ntc_rg433 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg433_e - ntc_rg433 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg433:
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

ntc_rg433_e:
			IF ($ < 32768) && (ntc_rg434_e - ntc_rg434 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg434_e - ntc_rg434 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg434:
;## kw_strval ntc_atoi
;kw_strval, <src>, <destvar>  - Val(src): decimal or &H hex
kw_strval:
			pop hl
			pop de
			ld (ntc_ivar), de
			jp ntc_atoi_hl

ntc_rg434_e:
			IF ($ < 32768) && (ntc_rg435_e - ntc_rg435 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg435_e - ntc_rg435 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg435:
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

ntc_rg435_e:
			IF ($ < 32768) && (ntc_rg436_e - ntc_rg436 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg436_e - ntc_rg436 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg436:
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

ntc_rg436_e:
			IF ($ < 32768) && (ntc_rg437_e - ntc_rg437 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg437_e - ntc_rg437 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg437:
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

ntc_rg437_e:
			IF ($ < 32768) && (ntc_rg438_e - ntc_rg438 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg438_e - ntc_rg438 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg438:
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

ntc_rg438_e:
			IF ($ < 32768) && (ntc_rg439_e - ntc_rg439 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg439_e - ntc_rg439 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg439:
;## ntc_font
; 8x8 font buffer, chars 32-126, 8 bytes each, bit 7 = leftmost pixel.
; The platform fills it at start: the CPC copies its own font from the
; lower ROM (#3900), so text looks like the CPC's.
; glyph for char c = ntc_font + (c - 32) * 8
ntc_font:		ds 95 * 8

; ============================================================
; Platform class capabilities
; ============================================================

ntc_rg439_e:
			IF ($ < 32768) && (ntc_rg440_e - ntc_rg440 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg440_e - ntc_rg440 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg440:
;## ntc_buf2k
; ntc_buf - a buffer shared by the classes that need one: FileSystem's
; CAS IN / OUT OPEN buffer (CPC firmware: 2K) and Memory.Copy's page to page
; copy (that much at a time). NTC_BUFSIZE (Option Buffer): 2048 unless set
ntc_buf:		ds NTC_BUFSIZE

ntc_rg440_e:
			IF ($ < 32768) && (ntc_rg441_e - ntc_rg441 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg441_e - ntc_rg441 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg441:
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
; each with a 2 byte header: length including the header (bits 0-14),
; bit 15 = in use. Free blocks are at most #4000 (joins stop there).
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

ntc_rg441_e:
			IF ($ < 32768) && (ntc_rg442_e - ntc_rg442 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg442_e - ntc_rg442 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg442:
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
; mem_cap - HL = two joined blocks' length: NC = too long (over #4000), C = fine
mem_cap:
			ld a, h
			cp #40
			ret c
			scf
			ccf
			ret nz
			ld a, l
			cp 1					; #4000 exactly: C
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
			bit 7, d
			jr z, mem_f_free
			res 7, d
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
			bit 7, b
			jr nz, mem_f_last
			ld h, d					; free too: join them, up to #4000
			ld l, e
			add hl, bc
			call mem_cap
			jr nc, mem_f_last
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
			ld (hl), c
			inc hl
			ld a, b
			or #80
			ld (hl), a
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
			bit 7, d
			jr z, mem_b_free
			res 7, d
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
			bit 7, b
			jr nz, mem_b_end
			ld h, d
			ld l, e
			add hl, bc
			call mem_cap
			jr nc, mem_b_end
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

ntc_rg442_e:
			IF ($ < 32768) && (ntc_rg443_e - ntc_rg443 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg443_e - ntc_rg443 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg443:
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
			bit 7, (hl)
			jr z, mem_err_page
			res 7, (hl)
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

ntc_rg443_e:
			IF ($ < 32768) && (ntc_rg444_e - ntc_rg444 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg444_e - ntc_rg444 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg444:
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

ntc_rg444_e:
			IF ($ < 32768) && (ntc_rg445_e - ntc_rg445 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg445_e - ntc_rg445 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg445:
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

ntc_rg445_e:
			IF ($ < 32768) && (ntc_rg446_e - ntc_rg446 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg446_e - ntc_rg446 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg446:
;## ntc_gfx ntc_data ntc_plat_data @shared
; ------------------------------------------------------------
; ntc_gfx - the Graphics class on the Next (in place of the library's CPC one,
; with its labels): Layer 2 at 320 x 256, 256 colours, two buffers - banks
; 12-16 and 17-21 (5 x 16K each; column by column: a byte for each pixel at
; x * 256 + y). Lines XOR the pen (as on the CPC: drawing one again takes it
; off), in 320 x 200 (the CPC's mode 1), shown 28 rows down (centred in the
; 256). The page being drawn on goes in slot 6 (#C000-#DFFF). The text stays
; on the tilemap, over Layer 2, its paper see-through while Layer 2 is on.
; Called on the real stack (call / ret); uses IX, IY.
; ------------------------------------------------------------
ZXN_L2A			equ 12			; Layer 2's two buffers: their first 16K banks
ZXN_L2B			equ 17
ZXN_L2Y			equ 28			; the CPC's 200 rows, 28 rows down in Layer 2's 256
gfx_x0:			dw 0
gfx_y0:			dw 0
gfx_x1:			dw 0
gfx_y1:			dw 0
gfx_pen:		db 1
gfx_clip:		db 1			; 1: a line with an end off the screen isn't drawn; 0: no checks
gfx_base:		db ZXN_L2A		; the buffer drawn on (its first bank)
gfx_dbl:		db 0			; 1 = double buffering
gfx_shown:		db ZXN_L2A		; the buffer shown (NextReg #12)
gfx_sp:			dw 0			; the thread position while a Graphics method works
gfx_cpg:		db 0			; the page in slot 6
gfx_dx:			dw 0
gfx_dy:			dw 0

; gfx_begin / gfx_end - around drawing (the CPC: main RAM in the window): nothing here
gfx_begin:
gfx_end:
			ret

; gfx_width - HL = the width in pixels
gfx_width:
			ld hl, 320
			ret

; gfx_nr - NextReg A = E (through ntc_zxsel: interrupts may be in). Uses BC
gfx_nr:
			ld (ntc_zxsel), a
			ld bc, #243B
			out (c), a
			inc b
			out (c), e
			ret

; gfx_map - A = a page: into slot 6 (#C000-#DFFF). Keeps DE, HL, IX, IY
gfx_map:
			ld (gfx_cpg), a
			push de
			ld e, a
			ld a, #56
			call gfx_nr
			pop de
			ret

; gfx_on - Layer 2 on (once, after Mode): 320 x 256, buffer A shown and drawn on (cleared),
; its clip window the whole of it, the order sprites - ULA and tilemap - Layer 2, the ULA
; off, the tilemap's paper see-through
gfx_on:
			push hl
			push de
			ld hl, gfx_onregs
			ld d, 11
gfx_on1:
			ld a, (hl)
			inc hl
			ld e, (hl)
			inc hl
			call gfx_nr
			dec d
			jr nz, gfx_on1
			ld a, #18				; Layer 2's clip window: x 0-255 (in 320 x 256: doubled, 0-511),
			ld (ntc_zxsel), a		; y 0-255
			ld bc, #243B
			out (c), a
			inc b
			xor a
			out (c), a
			dec a
			out (c), a
			inc a
			out (c), a
			dec a
			out (c), a
			ld a, ZXN_L2A
			ld (gfx_base), a
			ld (gfx_shown), a
			call gfx_clear
			ld a, 1
			ld (ntc_zxl2), a
			pop de
			pop hl
			ret
gfx_onregs:		db #70, #10, #12, ZXN_L2A, #1C, 1, #15, 8, #68, #80, #4C, 0, #69, #80
			db #14, #E3, #43, #30, #40, 0, #41, #E3	; the tilemap's paper (index 0) the global transparent
								; colour: in text mode that is what makes it see-through, not #4C

; gfx_chk - HL >= DE (unsigned): carry (off the screen)
gfx_chk:
			or a
			sbc hl, de
			ccf
			ret

; gfx_line - (gfx_x0, gfx_y0) to (gfx_x1, gfx_y1), 320 x 200, XOR the pen
gfx_line:
			ld a, (ntc_zxl2)
			or a
			call z, gfx_on
			ld a, (gfx_clip)
			or a
			jr z, gfx_l_go
			ld de, 320
			ld hl, (gfx_x0)
			call gfx_chk
			ret c
			ld hl, (gfx_x1)
			call gfx_chk
			ret c
			ld de, 200
			ld hl, (gfx_y0)
			call gfx_chk
			ret c
			ld hl, (gfx_y1)
			call gfx_chk
			ret c
gfx_l_go:
			ld hl, (gfx_x1)			; left to right
			ld de, (gfx_x0)
			or a
			sbc hl, de
			jr nc, gfx_l_lr
			ld hl, (gfx_x0)
			ld de, (gfx_x1)
			ld (gfx_x0), de
			ld (gfx_x1), hl
			ld hl, (gfx_y0)
			ld de, (gfx_y1)
			ld (gfx_y0), de
			ld (gfx_y1), hl
			ld hl, (gfx_x1)
			ld de, (gfx_x0)
			or a
			sbc hl, de
gfx_l_lr:
			ld (gfx_dx), hl			; dx = x1 - x0 (0 - 319)
			ld a, #2C				; inc l: down
			ld hl, (gfx_y1)
			ld de, (gfx_y0)
			or a
			sbc hl, de
			jr nc, gfx_l_dy
			ex de, hl				; dy < 0: negated, up
			ld hl, 0
			or a
			sbc hl, de
			ld a, #2D				; dec l
gfx_l_dy:
			ld (gfx_dy), hl
			ld (gfx_xys), a			; the y step in both loops
			ld (gfx_yys), a
			ld a, (gfx_pen)
			ld (gfx_xpn + 1), a
			ld (gfx_ypn + 1), a
			ld hl, (gfx_x0)			; the first pixel's page: the buffer's + x / 32
			ld a, l
			and 31
			add a, #C0
			ld d, a					; D = #C0 + x mod 32 (the column in the page)
			srl h
			rr l
			srl h
			rr l
			srl h
			rr l
			srl h
			rr l
			srl h
			rr l
			ld a, (gfx_base)
			add a, a
			add a, l
			call gfx_map
			ld a, (gfx_y0)
			add a, ZXN_L2Y
			ld e, a
			ex de, hl				; HL = the pixel
			ld de, (gfx_dx)
			ld bc, (gfx_dy)
			ex de, hl
			or a
			sbc hl, bc				; dx - dy
			ex de, hl
			jr c, gfx_ymaj
			; x major: dx + 1 pixels; err = dx / 2, - dy each, + dx (and a y step) below 0
			ld a, (gfx_dy)
			ld (gfx_xdy + 1), a
			ld a, (gfx_dy + 1)
			ld (gfx_xdy2 + 1), a
			ld a, (gfx_dx)
			ld (gfx_xdx + 1), a
			ld a, (gfx_dx + 1)
			ld (gfx_xdx2 + 1), a
			ld bc, (gfx_dx)
			inc bc					; BC = the pixels
			ld de, (gfx_dx)
			srl d
			rr e					; DE = err
gfx_xl:
			ld a, (hl)
gfx_xpn:	xor 1
			ld (hl), a
			dec bc
			ld a, b
			or c
			ret z
			inc h					; x + 1
			ld a, h
			cp #E0
			call z, gfx_nxp
			ld a, e
gfx_xdy:	sub 0
			ld e, a
			ld a, d
gfx_xdy2:	sbc a, 0
			ld d, a
			jp p, gfx_xl
			ld a, e
gfx_xdx:	add a, 0
			ld e, a
			ld a, d
gfx_xdx2:	adc a, 0
			ld d, a
gfx_xys:	inc l					; (inc l / dec l)
			jr gfx_xl
gfx_ymaj:
			; y major: dy + 1 pixels; err = dy / 2, - dx each, + dy (and an x step) below 0
			ld a, (gfx_dx)
			ld (gfx_ydx + 1), a
			ld a, (gfx_dx + 1)
			ld (gfx_ydx2 + 1), a
			ld a, (gfx_dy)
			ld (gfx_ydy + 1), a
			ld a, (gfx_dy + 1)
			ld (gfx_ydy2 + 1), a
			ld bc, (gfx_dy)
			inc bc
			ld de, (gfx_dy)
			srl d
			rr e
gfx_yl:
			ld a, (hl)
gfx_ypn:	xor 1
			ld (hl), a
			dec bc
			ld a, b
			or c
			ret z
gfx_yys:	inc l					; (inc l / dec l)
			ld a, e
gfx_ydx:	sub 0
			ld e, a
			ld a, d
gfx_ydx2:	sbc a, 0
			ld d, a
			jp p, gfx_yl
			ld a, e
gfx_ydy:	add a, 0
			ld e, a
			ld a, d
gfx_ydy2:	adc a, 0
			ld d, a
			inc h					; x + 1
			ld a, h
			cp #E0
			call z, gfx_nxp
			jr gfx_yl
; past this page's 32 columns: the next page, column 0
gfx_nxp:
			ld h, #C0
			push bc
			ld a, (gfx_cpg)
			inc a
			call gfx_map
			pop bc
			ret

; gfx_clear (zxn_gclr: the name a program's #asm uses - IFDEF NTC_ZXN - so a CPC Library: ROM
; build, which sees every name, doesn't look for it) - the buffer drawn on cleared (its 10 pages,
; through slot 6). Interrupts kept out while SP runs through it (back on after when they were on)
zxn_gclr:
gfx_clear:
			ld a, i					; P/V = interrupts on
			push af
			di
			ld a, (gfx_base)
			add a, a
			ld d, 10
gfx_cl1:
			push af
			call gfx_map
			ld (gfx_dx), sp
			ld sp, #E000
			ld hl, 0
			ld b, 0					; 256 x 32 bytes = 8K
gfx_cl2:
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			push hl
			djnz gfx_cl2
			ld sp, (gfx_dx)
			pop af
			inc a
			dec d
			jr nz, gfx_cl1
			pop af
			ret po
			ei
			ret

; gfx_rline - HL = the raster line (#1E bit 8, #1F bits 0-7: read again until bit 8 holds)
gfx_rline:
			ld bc, #243B
			ld a, #1E
			ld (ntc_zxsel), a
			out (c), a
			inc b
			in h, (c)
			dec b
			ld a, #1F
			ld (ntc_zxsel), a
			out (c), a
			inc b
			in l, (c)
			dec b
			ld a, #1E
			ld (ntc_zxsel), a
			out (c), a
			inc b
			in a, (c)
			cp h
			jr nz, gfx_rline
			ld a, h
			and 1
			ld h, a
			ret

; gfx_flip - double buffering: wait for Layer 2's flyback (raster lines 224-279: below its
; 256 rows), show the buffer just drawn (NextReg #12), draw on the other one
gfx_flip:
			ld a, (gfx_dbl)
			or a
			ret z
gfx_fw:
			call gfx_rline
			ld de, 224
			or a
			sbc hl, de
			jr c, gfx_fw
			ld de, 280 - 224
			or a
			sbc hl, de
			jr nc, gfx_fw
			ld a, (gfx_base)
			ld (gfx_shown), a
			ld e, a
			ld a, #12
			call gfx_nr
			ld a, (gfx_shown)
			cp ZXN_L2A
			ld a, ZXN_L2B
			jr z, gfx_fl1
			ld a, ZXN_L2A
gfx_fl1:
			ld (gfx_base), a
			ret

; gfx_double - A = 1: double buffering on (the other buffer cleared, drawn on); 0: off -
; drawing on the buffer shown
gfx_double:
			ld (gfx_dbl), a
			ld a, (ntc_zxl2)
			or a
			call z, gfx_on
			ld a, (gfx_dbl)
			or a
			jr z, gfx_dboff
			ld a, (gfx_shown)
			cp ZXN_L2A
			ld a, ZXN_L2B
			jr z, gfx_db1
			ld a, ZXN_L2A
gfx_db1:
			ld (gfx_base), a
			jp gfx_clear
gfx_dboff:
			ld a, (gfx_shown)
			ld (gfx_base), a
			ret

; gfx_copyrows - the CPC copies its text rows to the other screen: here the text is on the
; tilemap, over both buffers - nothing to copy
gfx_copyrows:
			ret

ntc_rg446_e:
			IF ($ < 32768) && (ntc_rg447_e - ntc_rg447 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg447_e - ntc_rg447 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg447:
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

ntc_rg447_e:
			IF ($ < 32768) && (ntc_rg448_e - ntc_rg448 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg448_e - ntc_rg448 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg448:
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

ntc_rg448_e:
			IF ($ < 32768) && (ntc_rg449_e - ntc_rg449 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg449_e - ntc_rg449 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg449:
;## ntc_nxt_bank ntc_mem @far
	IFDEF NTC_ZXN
; nxt_mem_probe - 16K banks from ZXN_FIRSTBANK up are free RAM. Map each into the
; window, mark it, re-read; the contiguous run that still holds its marker is
; usable. Sets mem_banks (64K banks = usable 16K banks / 4). Called from mem_probe;
; leaves interrupts off (the boot re-enables, as the CPC path does).
nxt_mem_probe:
			di
			ld c, ZXN_FIRSTBANK
zxn_pr_w:
			call zxn_pr_map			; 16K bank C into #4000-#7FFF
			ld a, c
			ld (MEM_WIN), a			; marker = the bank number
			inc c
			ld a, c
			cp ZXN_FIRSTBANK + ZXN_MAXBANK
			jr nz, zxn_pr_w
			ld b, 0					; usable 16K banks
			ld c, ZXN_FIRSTBANK
zxn_pr_r:
			call zxn_pr_map
			ld a, (MEM_WIN)
			cp c					; still its own marker (real, not absent / aliased)?
			jr nz, zxn_pr_done
			inc b
			inc c
			ld a, c
			cp ZXN_FIRSTBANK + ZXN_MAXBANK
			jr nz, zxn_pr_r
zxn_pr_done:
			ld c, 9					; the program's own window bank back
			call zxn_pr_map
			ld a, b					; 64K banks = usable 16K banks / 4
			srl a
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
; #7FC0) = bank 9 (the program's own pages 18, 19); else C = ordinal * 8 + 4 + page
; -> ZXN_FIRSTBANK + ordinal * 4 + page (the whole bank's "2" and the pages 0-3
; (#C0-#C3 on the CPC: main RAM's blocks) all give its page 0). Keeps BC, DE, HL.
nxt_mem_bank:
			ld a, b
			cp #7F
			jr nz, nxt_mb_pg
			ld a, 9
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
; plain RAM) = the program's own window bank 9. Reached by jp from mem_se_out; exits
; through mem_se_end. Called on the real stack (mem_sel pushed there).
; ntc_zxsel is kept so an interrupt handler can re-assert the window.
nxt_mem_se_out:
			ld (ntc_rampt), bc
			call nxt_mem_bank			; A = the 16K Next bank (B = #7F: main RAM's own, bank 9)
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

ntc_rg449_e:
			IF ($ < 32768) && (ntc_rg450_e - ntc_rg450 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg450_e - ntc_rg450 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg450:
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

ntc_rg450_e:
			IF ($ < 32768) && (ntc_rg451_e - ntc_rg451 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg451_e - ntc_rg451 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg451:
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

ntc_rg451_e:
			IF ($ < 32768) && (ntc_rg452_e - ntc_rg452 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg452_e - ntc_rg452 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg452:
;## ntc_plat_data
ntc_curx:		db 0			; cursor column (0 based)
ntc_cury:		db 0			; cursor row (0 based)
ntc_smode:		db 1			; screen mode (0, 1: 40 columns, 2: 80)
ntc_sinit:		db 0			; 1 once the tilemap is set up
ntc_scols:		db 40			; columns
ntc_wrapped:	db 0			; 1 = the last character wrapped to the next line
ntc_klink:		dw 0			; return for ntc_plat_getkey
ntc_kidx:		db 0			; key index found by the scan
ntc_kcur:		ds 8			; the 8 half rows this scan (0 = pressed)
ntc_kprev:		db #FF, #FF, #FF, #FF, #FF, #FF, #FF, #FF
ntc_irqset:		db 0			; 1 = our interrupt handler is at #38
ntc_irqold:		ds 3			; the 3 bytes it replaced
ntc_irqhl:		dw 0			; handler scratch
ntc_irqv:		dw 0			; interrupt classes' counting (ntc_isl_tick), 0 = none
ntc_zxvs:		db 0			; 1: this interrupt is a frame's first (line 0 passed: to ntc_isl_tick in C)
ntc_zxline:		dw 0			; the raster line the line interrupt is set to
ntc_zxsel:		db 0			; the NextReg selected (#243B) by code interrupts can get into: the
								; handler selects it again after its own (store it, then select)
ntc_zxl2:		db 0			; 1 = Layer 2 is on (Graphics); Mode turns it off
ZXN_MAP			equ #E000		; the tilemap (bank 5 + #2000: NextReg #6E = #20)
ZXN_TILES		equ #EC00		; its characters (bank 5 + #2C00: NextReg #6F = #2C)
ZXN_ROWS		equ 32
ZXN_PAPER		equ #02			; RRRGGGBB: blue
ZXN_INK			equ #FC			; yellow

ntc_rg452_e:
			IF ($ < 32768) && (ntc_rg453_e - ntc_rg453 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg453_e - ntc_rg453 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg453:
;## ntc_plat_screen ntc_plat_data ntc_font ntc_data ntc_plat_scroll @shared
; ------------------------------------------------------------
; ntc_plat_putc - A = character 32-126 (others print as ?), draw it
; ------------------------------------------------------------
ntc_plat_putc:
			cp 32
			jr c, ntc_pc_bad
			cp 127
			jr c, ntc_zx_put
ntc_pc_bad:
			ld a, '?'
			jr ntc_zx_put

; ------------------------------------------------------------
; ntc_plat_putglyph - DE = an 8 byte glyph in ntc_font (ZOSCII text): that
; character at the cursor, the cursor on (a glyph not in ntc_font: ?)
; ------------------------------------------------------------
ntc_plat_putglyph:
			ld hl, -ntc_font
			add hl, de				; HL = the glyph's offset: 0 .. 95 * 8 - 1
			ld a, h
			cp (95 * 8) / 256
			jr c, ntc_pg_in
			jr nz, ntc_pc_bad
			ld a, l
			cp (95 * 8) & 255
			jr nc, ntc_pc_bad
ntc_pg_in:
			srl h
			rr l
			srl h
			rr l
			srl h
			rr l
			ld a, l
			add a, 32
			; fall into ntc_zx_put

; A = a character code: into the tilemap at the cursor (its tile), the cursor on
ntc_zx_put:
			ld c, a
			ld a, (ntc_cury)		; HL = ZXN_MAP + row * columns + column
			ld l, a
			ld h, 0
			add hl, hl
			add hl, hl
			add hl, hl
			ld d, h
			ld e, l
			add hl, hl
			add hl, hl
			add hl, de				; row * 40
			ld a, (ntc_scols)
			cp 80
			jr nz, $+3
			add hl, hl				; row * 80
			ld a, (ntc_curx)
			ld e, a
			ld d, ZXN_MAP / 256		; (ZXN_MAP's low byte is 0)
			add hl, de
			ld (hl), c
			ld a, (ntc_scols)
			ld b, a
			ld a, (ntc_curx)
			inc a
			ld (ntc_curx), a
			cp b
			jr z, ntc_pg_wrap
			xor a
			ld (ntc_wrapped), a
			jp (ix)
ntc_pg_wrap:
			ld a, 1				; wrapped: a new line straight after does nothing
			ld (ntc_wrapped), a
			jr ntc_nl_do

; ------------------------------------------------------------
; ntc_plat_newline - column 0, next row, scroll at the bottom. Straight
; after a wrap at the last column it does nothing (as the firmware does)
; ------------------------------------------------------------
ntc_plat_newline:
			ld a, (ntc_wrapped)
			or a
			jr z, ntc_nl_do
			xor a
			ld (ntc_wrapped), a
			jp (ix)
ntc_nl_do:
			xor a
			ld (ntc_curx), a
			ld a, (ntc_cury)
			inc a
			cp ZXN_ROWS
			jp nc, ntc_plat_scroll
			ld (ntc_cury), a
			jp (ix)

ntc_rg453_e:
			IF ($ < 32768) && (ntc_rg454_e - ntc_rg454 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg454_e - ntc_rg454 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg454:
;## ntc_plat_mode @unit ntc_plat_screen ntc_plat_data ntc_font ntc_data ntc_plat_scroll @shared
; ------------------------------------------------------------
; ntc_plat_mode - A = mode: 0, 1 = 40 x 32, 2 (3) = 80 x 32. The first time the
; tilemap is set up (font, palette, its registers); then its width, clear screen
; ------------------------------------------------------------
ntc_plat_mode:
			cp 3
			jr c, ntc_md_ok
			ld a, 2
ntc_md_ok:
			ld (ntc_smode), a
			ld a, (ntc_sinit)
			or a
			jp nz, ntc_md_set
			inc a
			ld (ntc_sinit), a
			ld hl, ntc_zxfont		; the font to ntc_font (ZOSCII's glyphs point there)
			ld de, ntc_font
			ld bc, 95 * 8
			ldir
			ld hl, ZXN_TILES		; the tiles: 0-31 and 127-255 blank, 32-126 the font
			ld de, ZXN_TILES + 1
			ld bc, 256 * 8 - 1
			ld (hl), 0
			ldir
			ld hl, ntc_zxfont
			ld de, ZXN_TILES + 32 * 8
			ld bc, 95 * 8
			ldir
			ld bc, #243B
			ld a, #43
			out (c), a
			inc b
			ld a, #30
			out (c), a
			dec b					; palette: the tilemap's first, index 0 paper, 1 ink
			ld bc, #243B
			ld a, #40
			out (c), a
			inc b
			ld a, 0
			out (c), a
			dec b
			ld a, #41
			out (c), a
			inc b
			ld a, ZXN_PAPER
			out (c), a
			ld a, ZXN_INK
			out (c), a				; (the index moves on by itself)
			ld bc, #243B
			ld a, #6C
			out (c), a
			inc b
			ld a, 0
			out (c), a
			dec b					; every tile's attribute: palette offset 0
			ld bc, #243B
			ld a, #6E
			out (c), a
			inc b
			ld a, #20
			out (c), a
			dec b					; the map at bank 5 + #2000
			ld bc, #243B
			ld a, #6F
			out (c), a
			inc b
			ld a, #2C
			out (c), a
			dec b					; the tiles at bank 5 + #2C00
			ld bc, #243B
			ld bc, #243B
			ld a, #2F
			out (c), a
			inc b
			ld a, 0
			out (c), a
			dec b					; no scroll
			ld bc, #243B
			ld a, #30
			out (c), a
			inc b
			ld a, 0
			out (c), a
			dec b
			ld bc, #243B
			ld a, #31
			out (c), a
			inc b
			ld a, 0
			out (c), a
			dec b
			ld bc, #243B
			ld a, #1C
			out (c), a
			inc b
			ld a, 8
			out (c), a
			dec b					; the tilemap's clip window: the whole of it
			ld a, #1B
			out (c), a
			inc b
			xor a
			out (c), a
			ld a, 159
			out (c), a
			xor a
			out (c), a
			dec a
			out (c), a
ntc_md_set:
			ld hl, ntc_md_regs		; the text screen alone: Layer 2 off (Graphics turns it on), the
			ld bc, #243B			; ULA on, the tilemap opaque, bank 5's first page at #C000
			ld e, 9
ntc_md_rg:
			ld a, (hl)
			inc hl
			out (c), a
			inc b
			ld a, (hl)
			inc hl
			out (c), a
			dec b
			dec e
			jr nz, ntc_md_rg
			xor a
			ld (ntc_zxl2), a
			ld a, (ntc_smode)
			cp 2
			ld a, 40
			ld e, #A9				; tilemap on, 40 x 32, no attributes, text mode, over the ULA
			jr nz, ntc_md_40
			ld a, 80
			ld e, #E9				; the same, 80 x 32
ntc_md_40:
			ld (ntc_scols), a
			ld bc, #243B
			ld a, #6B
			out (c), a
			inc b
			ld a, e
			out (c), a
			jp ntc_plat_cls

; NextReg, value: Layer 2 off, the ULA from bank 5, no Timex mode (#69); sprites off, the
; layers' order as at reset (#15); the ULA on, no ULA+ (#68); the tilemap's index 15
; transparent - its paper (0) not (#4C); page 10 at #C000 (#56: Graphics draws there); the
; tilemap's paper its colour again (Graphics makes it see-through)
ntc_md_regs:	db #69, 0, #15, 0, #68, 0, #4C, #0F, #56, 10, #57, 11, #43, #30, #40, 0, #41, ZXN_PAPER

; the font: font8x8_basic by Daniel Hepper (public domain) - chars 32-126, 8 bytes each,
; bit 7 the leftmost pixel
ntc_zxfont:
			db #00, #00, #00, #00, #00, #00, #00, #00	; 32
			db #18, #3C, #3C, #18, #18, #00, #18, #00	; 33 !
			db #6C, #6C, #00, #00, #00, #00, #00, #00	; 34 "
			db #6C, #6C, #FE, #6C, #FE, #6C, #6C, #00	; 35 #
			db #30, #7C, #C0, #78, #0C, #F8, #30, #00	; 36 $
			db #00, #C6, #CC, #18, #30, #66, #C6, #00	; 37 %
			db #38, #6C, #38, #76, #DC, #CC, #76, #00	; 38 &
			db #60, #60, #C0, #00, #00, #00, #00, #00	; 39 '
			db #18, #30, #60, #60, #60, #30, #18, #00	; 40 (
			db #60, #30, #18, #18, #18, #30, #60, #00	; 41 )
			db #00, #66, #3C, #FF, #3C, #66, #00, #00	; 42 *
			db #00, #30, #30, #FC, #30, #30, #00, #00	; 43 +
			db #00, #00, #00, #00, #00, #30, #30, #60	; 44 ,
			db #00, #00, #00, #FC, #00, #00, #00, #00	; 45 -
			db #00, #00, #00, #00, #00, #30, #30, #00	; 46 .
			db #06, #0C, #18, #30, #60, #C0, #80, #00	; 47 /
			db #7C, #C6, #CE, #DE, #F6, #E6, #7C, #00	; 48 0
			db #30, #70, #30, #30, #30, #30, #FC, #00	; 49 1
			db #78, #CC, #0C, #38, #60, #CC, #FC, #00	; 50 2
			db #78, #CC, #0C, #38, #0C, #CC, #78, #00	; 51 3
			db #1C, #3C, #6C, #CC, #FE, #0C, #1E, #00	; 52 4
			db #FC, #C0, #F8, #0C, #0C, #CC, #78, #00	; 53 5
			db #38, #60, #C0, #F8, #CC, #CC, #78, #00	; 54 6
			db #FC, #CC, #0C, #18, #30, #30, #30, #00	; 55 7
			db #78, #CC, #CC, #78, #CC, #CC, #78, #00	; 56 8
			db #78, #CC, #CC, #7C, #0C, #18, #70, #00	; 57 9
			db #00, #30, #30, #00, #00, #30, #30, #00	; 58 :
			db #00, #30, #30, #00, #00, #30, #30, #60	; 59 ;
			db #18, #30, #60, #C0, #60, #30, #18, #00	; 60 <
			db #00, #00, #FC, #00, #00, #FC, #00, #00	; 61 =
			db #60, #30, #18, #0C, #18, #30, #60, #00	; 62 >
			db #78, #CC, #0C, #18, #30, #00, #30, #00	; 63 ?
			db #7C, #C6, #DE, #DE, #DE, #C0, #78, #00	; 64 @
			db #30, #78, #CC, #CC, #FC, #CC, #CC, #00	; 65 A
			db #FC, #66, #66, #7C, #66, #66, #FC, #00	; 66 B
			db #3C, #66, #C0, #C0, #C0, #66, #3C, #00	; 67 C
			db #F8, #6C, #66, #66, #66, #6C, #F8, #00	; 68 D
			db #FE, #62, #68, #78, #68, #62, #FE, #00	; 69 E
			db #FE, #62, #68, #78, #68, #60, #F0, #00	; 70 F
			db #3C, #66, #C0, #C0, #CE, #66, #3E, #00	; 71 G
			db #CC, #CC, #CC, #FC, #CC, #CC, #CC, #00	; 72 H
			db #78, #30, #30, #30, #30, #30, #78, #00	; 73 I
			db #1E, #0C, #0C, #0C, #CC, #CC, #78, #00	; 74 J
			db #E6, #66, #6C, #78, #6C, #66, #E6, #00	; 75 K
			db #F0, #60, #60, #60, #62, #66, #FE, #00	; 76 L
			db #C6, #EE, #FE, #FE, #D6, #C6, #C6, #00	; 77 M
			db #C6, #E6, #F6, #DE, #CE, #C6, #C6, #00	; 78 N
			db #38, #6C, #C6, #C6, #C6, #6C, #38, #00	; 79 O
			db #FC, #66, #66, #7C, #60, #60, #F0, #00	; 80 P
			db #78, #CC, #CC, #CC, #DC, #78, #1C, #00	; 81 Q
			db #FC, #66, #66, #7C, #6C, #66, #E6, #00	; 82 R
			db #78, #CC, #E0, #70, #1C, #CC, #78, #00	; 83 S
			db #FC, #B4, #30, #30, #30, #30, #78, #00	; 84 T
			db #CC, #CC, #CC, #CC, #CC, #CC, #FC, #00	; 85 U
			db #CC, #CC, #CC, #CC, #CC, #78, #30, #00	; 86 V
			db #C6, #C6, #C6, #D6, #FE, #EE, #C6, #00	; 87 W
			db #C6, #C6, #6C, #38, #38, #6C, #C6, #00	; 88 X
			db #CC, #CC, #CC, #78, #30, #30, #78, #00	; 89 Y
			db #FE, #C6, #8C, #18, #32, #66, #FE, #00	; 90 Z
			db #78, #60, #60, #60, #60, #60, #78, #00	; 91 [
			db #C0, #60, #30, #18, #0C, #06, #02, #00	; 92 \
			db #78, #18, #18, #18, #18, #18, #78, #00	; 93 ]
			db #10, #38, #6C, #C6, #00, #00, #00, #00	; 94 ^
			db #00, #00, #00, #00, #00, #00, #00, #FF	; 95 _
			db #30, #30, #18, #00, #00, #00, #00, #00	; 96 `
			db #00, #00, #78, #0C, #7C, #CC, #76, #00	; 97 a
			db #E0, #60, #60, #7C, #66, #66, #DC, #00	; 98 b
			db #00, #00, #78, #CC, #C0, #CC, #78, #00	; 99 c
			db #1C, #0C, #0C, #7C, #CC, #CC, #76, #00	; 100 d
			db #00, #00, #78, #CC, #FC, #C0, #78, #00	; 101 e
			db #38, #6C, #60, #F0, #60, #60, #F0, #00	; 102 f
			db #00, #00, #76, #CC, #CC, #7C, #0C, #F8	; 103 g
			db #E0, #60, #6C, #76, #66, #66, #E6, #00	; 104 h
			db #30, #00, #70, #30, #30, #30, #78, #00	; 105 i
			db #0C, #00, #0C, #0C, #0C, #CC, #CC, #78	; 106 j
			db #E0, #60, #66, #6C, #78, #6C, #E6, #00	; 107 k
			db #70, #30, #30, #30, #30, #30, #78, #00	; 108 l
			db #00, #00, #CC, #FE, #FE, #D6, #C6, #00	; 109 m
			db #00, #00, #F8, #CC, #CC, #CC, #CC, #00	; 110 n
			db #00, #00, #78, #CC, #CC, #CC, #78, #00	; 111 o
			db #00, #00, #DC, #66, #66, #7C, #60, #F0	; 112 p
			db #00, #00, #76, #CC, #CC, #7C, #0C, #1E	; 113 q
			db #00, #00, #DC, #76, #66, #60, #F0, #00	; 114 r
			db #00, #00, #7C, #C0, #78, #0C, #F8, #00	; 115 s
			db #10, #30, #7C, #30, #30, #34, #18, #00	; 116 t
			db #00, #00, #CC, #CC, #CC, #CC, #76, #00	; 117 u
			db #00, #00, #CC, #CC, #CC, #78, #30, #00	; 118 v
			db #00, #00, #C6, #D6, #FE, #FE, #6C, #00	; 119 w
			db #00, #00, #C6, #6C, #38, #6C, #C6, #00	; 120 x
			db #00, #00, #CC, #CC, #CC, #7C, #0C, #F8	; 121 y
			db #00, #00, #FC, #98, #30, #64, #FC, #00	; 122 z
			db #1C, #30, #30, #E0, #30, #30, #1C, #00	; 123 {
			db #18, #18, #18, #00, #18, #18, #18, #00	; 124 |
			db #E0, #30, #30, #1C, #30, #30, #E0, #00	; 125 }
			db #76, #DC, #00, #00, #00, #00, #00, #00	; 126 ~

ntc_rg454_e:
			IF ($ < 32768) && (ntc_rg455_e - ntc_rg455 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg455_e - ntc_rg455 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg455:
;## ntc_plat_scroll ntc_plat_data ntc_data @shared
; ------------------------------------------------------------
; ntc_plat_scroll - move rows 1-31 up one, clear row 31
; ------------------------------------------------------------
ntc_plat_scroll:
			ld a, ZXN_ROWS - 1
			ld (ntc_cury), a
			ld a, (ntc_scols)
			ld c, a
			ld b, 0					; BC = a row
			ld hl, ZXN_MAP
			add hl, bc
			ld de, ZXN_MAP
			cp 80
			ld bc, (ZXN_ROWS - 1) * 40
			jr nz, ntc_sc_40
			ld bc, (ZXN_ROWS - 1) * 80
ntc_sc_40:
			ldir					; DE = the last row
			ld h, d
			ld l, e
			ld (hl), ' '
			inc de
			ld c, a
			dec c
			ld b, 0
			ldir
			jp (ix)

; ------------------------------------------------------------
; ntc_plat_cls - the whole tilemap spaces, cursor home
; ------------------------------------------------------------
ntc_plat_cls:
			ld hl, ZXN_MAP
			ld de, ZXN_MAP + 1
			ld bc, ZXN_ROWS * 80 - 1
			ld (hl), ' '
			ldir
			xor a
			ld (ntc_wrapped), a
			ld (ntc_curx), a
			ld (ntc_cury), a
			jp (ix)

ntc_rg455_e:
			IF ($ < 32768) && (ntc_rg456_e - ntc_rg456 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg456_e - ntc_rg456 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg456:
;## ntc_plat_key ntc_plat_data ntc_data @shared
; ------------------------------------------------------------
; ntc_plat_scankey - A = ASCII of a key pressed since the last scan,
; 0 if none
; ------------------------------------------------------------
ntc_plat_scankey:
			ld hl, ntc_kcur
			ld b, #FE				; half row 0 (address line A8 low) ... 7 (A15)
ntc_ks_line:
			ld c, #FE
			in a, (c)
			or #E0					; (bits 5-7: no keys)
			ld (hl), a
			inc hl
			rlc b
			jr c, ntc_ks_line		; (B's 0 bit moves up: done after A15)
			ld a, #FF
			ld (ntc_kidx), a
			ld hl, ntc_kcur
			ld de, ntc_kprev
			ld iy, ntc_kign
			ld bc, #0800			; B = 8 half rows, C = key index (half row * 8 + bit)
ntc_ks_find:
			ld a, (ntc_kidx)
			inc a
			jr nz, ntc_ks_next
			ld a, (hl)
			cpl
			ex de, hl
			and (hl)				; pressed now, released last scan
			ex de, hl
			and (iy+0)				; not Caps Shift / Symbol Shift
			jr z, ntc_ks_next
ntc_ks_bit:
			rrca
			jr c, ntc_ks_got
			inc c
			jr ntc_ks_bit
ntc_ks_got:
			ld a, c
			ld (ntc_kidx), a
ntc_ks_next:
			ld a, c
			and #F8
			add a, 8
			ld c, a
			inc hl
			inc de
			inc iy
			djnz ntc_ks_find
			ld hl, ntc_kcur
			ld de, ntc_kprev
			ld bc, 8
			ldir
			ld a, (ntc_kidx)
			cp #FF
			jr z, ntc_ks_none
			ld e, a
			ld d, 0
			ld hl, ntc_keymapy		; Symbol Shift (half row 7 bit 1) first
			ld a, (ntc_kcur + 7)
			bit 1, a
			jr z, ntc_ks_map
			ld hl, ntc_keymapc		; then Caps Shift (half row 0 bit 0)
			ld a, (ntc_kcur)
			bit 0, a
			jr z, ntc_ks_map
			ld hl, ntc_keymap
ntc_ks_map:
			add hl, de
			ld a, (hl)
			jp (ix)
ntc_ks_none:
			xor a
			jp (ix)

; ------------------------------------------------------------
; ntc_plat_getkey - wait for a key press, A = ASCII
; ------------------------------------------------------------
ntc_plat_getkey:
			ld (ntc_klink), ix
ntc_gk_scan:
			ld ix, ntc_gk_back
			jp ntc_plat_scankey
ntc_gk_back:
			or a
			jr nz, ntc_gk_done
			ld a, (ntc_nmode)		; normal mode: interrupts in while waiting
			or a
			jr z, ntc_gk_wait
			ld (ntc_ip), sp
			ld sp, (ntc_csp)
			ei
ntc_gk_wait:
			ld bc, 7000				; about 6ms between scans at 28MHz (debounce)
ntc_gk_delay:
			dec bc
			ld a, b
			or c
			jr nz, ntc_gk_delay
			di
			ld a, (ntc_nmode)
			or a
			jr z, ntc_gk_scan
			ld sp, (ntc_ip)
			jr ntc_gk_scan
ntc_gk_done:
			ld ix, (ntc_klink)
			jp (ix)

; keys that never count as a press on their own (Caps Shift, Symbol Shift)
ntc_kign:		db #FE, #FF, #FF, #FF, #FF, #FF, #FF, #FD

; half row 0-7, bit 0-4 -> ASCII (0 = nothing); 8 a half row, 5-7 unused
; 0 Caps Z X C V   1 A S D F G   2 Q W E R T   3 1 2 3 4 5
; 4 0 9 8 7 6      5 P O I U Y  6 Enter L K J H   7 Space Symbol M N B
ntc_keymap:
			db 0, "z", "x", "c", "v", 0, 0, 0
			db "a", "s", "d", "f", "g", 0, 0, 0
			db "q", "w", "e", "r", "t", 0, 0, 0
			db "1", "2", "3", "4", "5", 0, 0, 0
			db "0", "9", "8", "7", "6", 0, 0, 0
			db "p", "o", "i", "u", "y", 0, 0, 0
			db 13, "l", "k", "j", "h", 0, 0, 0
			db " ", 0, "m", "n", "b", 0, 0, 0
ntc_keymapc:								; Caps Shift: capitals; + 0 DEL, + Space Break; the cursor
			db 0, "Z", "X", "C", "V", 0, 0, 0		; keys (Caps + 5-8) the CPC firmware's codes: up 240,
			db "A", "S", "D", "F", "G", 0, 0, 0		; down 241, left 242, right 243
			db "Q", "W", "E", "R", "T", 0, 0, 0
			db 0, 0, 0, 0, 242, 0, 0, 0			; (Edit, Caps Lock, True / Inverse Video: nothing), cursor left
			db 127, 0, 243, 240, 241, 0, 0, 0		; (Graphics: nothing), cursor right / up / down
			db "P", "O", "I", "U", "Y", 0, 0, 0
			db 13, "L", "K", "J", "H", 0, 0, 0
			db 27, 0, "M", "N", "B", 0, 0, 0
ntc_keymapy:								; Symbol Shift: the symbols on the keys (+ the 128's ~ | \ { } [ ])
			db 0, ":", 0, "?", "/", 0, 0, 0		; (X: pound)
			db "~", "|", 92, "{", "}", 0, 0, 0
			db 0, 0, 0, "<", ">", 0, 0, 0		; (Q, W, E: <= <> >=)
			db "!", "@", "#", "$", "%", 0, 0, 0
			db "_", ")", "(", 39, "&", 0, 0, 0
			db 34, ";", 0, "]", "[", 0, 0, 0		; (I: copyright)
			db 13, "=", "+", "-", "^", 0, 0, 0
			db " ", 0, ".", ",", "*", 0, 0, 0

ntc_rg456_e:
			IF ($ < 32768) && (ntc_rg457_e - ntc_rg457 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg457_e - ntc_rg457 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg457:
;## ntc_plat_frame ntc_plat_data ntc_data @shared
; ------------------------------------------------------------
; ntc_plat_frame - wait for the end of the display (raster line 192: the
; bottom border starts). Normal mode: interrupts in while waiting
; ------------------------------------------------------------
ntc_plat_frame:
			ld (ntc_klink), ix		; (ntc_klink: the return - IX runs ntc_fr_line)
			ld a, (ntc_nmode)
			or a
			jr z, ntc_fr_go
			ld (ntc_ip), sp
			ld sp, (ntc_csp)
			ei
ntc_fr_go:
			ld bc, #243B
ntc_fr_out:						; first out of lines 192 and on (the border, the sync)
			ld ix, ntc_fr_out2
			jr ntc_fr_line
ntc_fr_out2:
			jr nz, ntc_fr_out
ntc_fr_in:						; then wait for line 192
			ld ix, ntc_fr_in2
			jr ntc_fr_line
ntc_fr_in2:
			jr z, ntc_fr_in
			jr ntc_fr_at
; the raster line (NextReg #1E: its bit 8, #1F: bits 0-7), its two halves read
; again until bit 8 is the same both times (line 255 to 256 between them reads
; as 0): NZ = line 192 or more. Back to IX; keeps BC (#243B)
ntc_fr_line:
			ld a, #1E
			ld (ntc_zxsel), a		; (interrupts are in: the handler selects it again)
			out (c), a
			inc b
			in d, (c)
			dec b
			ld a, #1F
			ld (ntc_zxsel), a
			out (c), a
			inc b
			in e, (c)
			dec b
			ld a, #1E
			ld (ntc_zxsel), a
			out (c), a
			inc b
			in a, (c)
			dec b
			cp d
			jr nz, ntc_fr_line
			ld d, a
		IF NTC_ZXIRQ					; (the interrupt handler is in the program: normal mode)
			ld a, (ntc_irqset)		; the line interrupt's chain: a pulse that came while interrupts
			or a					; were off was lost - the wait here is where a program with long
			jr z, ntc_fr_lok		; stretches of them lets interrupts in, so see that the raster has
			ld a, d					; not passed the line set without its interrupt (the same line in
			and 1					; the same stretch every frame: Frame paces a program to the
			ld h, a					; frame, so a lost one would stay lost): then the handler is
			ld l, e					; called, to count the ticks missed and set the line ahead
			push de
			ex de, hl
			ld hl, (ntc_zxline)
			or a
			sbc hl, de				; the line set - now (mod 312): 0-56 = ahead, its pulse comes (the
			jr nc, ntc_fr_l1		; chain sets the next line 52 on at most); more = passed, lost
			ld de, 312
			add hl, de
ntc_fr_l1:
			ld de, -57
			add hl, de
			jr nc, ntc_fr_l2
			di
			call ntc_irq			; (ends with ei: as its interrupt would)
ntc_fr_l2:
			pop de
			ld bc, #243B
ntc_fr_lok:
		ENDIF
			ld a, d
			rra
			jr c, ntc_fr_lnz		; 256 and on
			ld a, e
			cp 192
			ccf
			sbc a, a				; #FF: 192-255, 0: below
			jp (ix)
ntc_fr_lnz:
			or 1
			jp (ix)
ntc_fr_at:
			di
			ld a, (ntc_nmode)
			or a
			jr z, ntc_fr_done
			ld sp, (ntc_ip)
ntc_fr_done:
			ld ix, (ntc_klink)
			jp (ix)

ntc_rg457_e:
			IF ($ < 32768) && (ntc_rg458_e - ntc_rg458 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg458_e - ntc_rg458 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg458:
;## ntc_plat_ticks ntc_data
; ------------------------------------------------------------
; ntc_plat_ticks - HL = interrupt count (300 a second, normal mode)
; ------------------------------------------------------------
ntc_plat_ticks:
			ld hl, (ntc_ticks)
			jp (ix)

ntc_rg458_e:
			IF ($ < 32768) && (ntc_rg459_e - ntc_rg459 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg459_e - ntc_rg459 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg459:
;## ntc_plat_irq ntc_plat_data ntc_data ntc_plat_irqh @shared
; ------------------------------------------------------------
; ntc_plat_irqon - put the interrupt handler at #38 (IM 1: the stub set it) and
; start the line interrupt at raster line 0, the ULA's frame interrupt off
; (NextReg #22: bit 2 the ULA's off, bit 1 the line interrupt on, bit 0 the
; line's bit 8; #23 its bits 0-7). The handler moves it on 52 lines each time
; ------------------------------------------------------------
ntc_plat_irqon:
			ld hl, (#0038)
			ld (ntc_irqold), hl
			ld a, (#003A)
			ld (ntc_irqold + 2), a
			ld a, #C3			; jp ntc_irq
			ld (#0038), a
			ld hl, ntc_irq
			ld (#0039), hl
			ld hl, 0
			ld (ntc_zxline), hl
			ld bc, #243B
			ld a, #23
			out (c), a
			inc b
			xor a
			out (c), a
			dec b
			ld a, #22
			out (c), a
			inc b
			ld a, 6
			out (c), a
			ld a, 1
			ld (ntc_irqset), a
			jp (ix)

ntc_rg459_e:
			IF ($ < 32768) && (ntc_rg460_e - ntc_rg460 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg460_e - ntc_rg460 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg460:
;## ntc_plat_irqh ntc_plat_data ntc_data @shared
; the handler: runs on the real stack, between keywords. The line interrupt, every 52 raster
; lines - 6 a frame of 312 lines, 300 a second, as the CPC's: counts the ticks and sets the
; next one. The Next's INT is a pulse (32 T at 3.5MHz), not held: a program with interrupts
; off while the line passes (a long stretch between two Frame waits, say) misses that one.
; So the next line is not simply this one + 52: the raster is read (#1E, #1F) and every 52
; line step from the line this interrupt was set for up to the raster now counts as a tick
; (the ones missed included: the clock keeps 300 a second), and the next interrupt is set at
; the step after - never at a line the raster has passed, which would leave the chain dead
; until it came round, or for ever if the program is always off at that line. The step at
; line 0 is a frame's first (ntc_zxvs 1 for the interrupt classes' counting: it is counted
; even when it was missed). AF goes to AF', HL to RAM, the other registers are kept.
ntc_irq:
			ex af, af'
			ld (ntc_irqhl), hl
			push bc
			push de
			ld bc, #243B
ntc_irq_rd:						; DE = the raster line now (#1E bit 8, #1F: read again until bit 8 holds)
			ld a, #1E
			out (c), a
			inc b
			in d, (c)
			dec b
			ld a, #1F
			out (c), a
			inc b
			in e, (c)
			dec b
			ld a, #1E
			out (c), a
			inc b
			in a, (c)
			dec b
			cp d
			jr nz, ntc_irq_rd
			and 1
			ld d, a
			ld hl, (ntc_zxline)		; the line this interrupt was set for
			ld a, h
			or l
			ld a, 0
			jr nz, ntc_irq_nf
			inc a
ntc_irq_nf:
			ld (ntc_zxvs), a		; 1: line 0, a frame's first (so far: a wrap below sets it too)
			ex de, hl				; HL = now, DE = set for
			or a
			sbc hl, de				; HL = now - set for
			jr nc, ntc_irq_fw
			ld bc, 16				; a little before it (the pulse comes as the line before ends): 0
			add hl, bc
			jr c, ntc_irq_z
			ld bc, 312 - 16			; else the raster wrapped: + 312
			add hl, bc
			jr ntc_irq_fw
ntc_irq_z:
			ld hl, 0
ntc_irq_fw:
			ld c, 1					; C = the ticks: 1 + (now - set for) / 52
			ld b, 0					; (BC = 52 * the ticks past the first, the step to the next line)
ntc_irq_dv:
			ld a, l
			sub 52
			ld l, a
			ld a, h
			sbc a, 0
			ld h, a
			jr c, ntc_irq_dd
			inc c
			ld a, c
			cp 7					; (6 at most: a frame)
			jr c, ntc_irq_dv
			dec c
ntc_irq_dd:
			ld a, c
			ld (ntc_irqn), a
			ld hl, (ntc_ticks)
			ld b, 0
			add hl, bc
			ld (ntc_ticks), hl
			ld hl, 0				; the next line: set for + 52 * the ticks (mod 312)
			ld bc, 52
			ld a, (ntc_irqn)
ntc_irq_st:
			add hl, bc
			dec a
			jr nz, ntc_irq_st
			add hl, de
			ld bc, -312
			add hl, bc
			jr c, ntc_irq_wrp		; past the last line (312 and on): wrapped - line 0 was passed
			sbc hl, bc				; (carry clear: back to the line)
			jr ntc_irq_wr
ntc_irq_wrp:
			ld a, (ntc_irqn)		; the wrap: the step at line 0 was one of these ticks, unless it is
			dec a					; the next one (the only tick was the one set for: HL = 0 now)
			jr nz, ntc_irq_wv
			ld a, h
			or l
			jr z, ntc_irq_wr
ntc_irq_wv:
			ld a, 1
			ld (ntc_zxvs), a
ntc_irq_wr:
			ld (ntc_zxline), hl
			ld bc, #243B
			ld a, #23
			out (c), a
			inc b
			out (c), l
			dec b
			ld a, #22
			out (c), a
			inc b
			ld a, h
			or 6					; the ULA's interrupt off, the line interrupt on
			out (c), a
			dec b
			ld a, (ntc_zxsel)		; the NextReg the code it came in on had selected
			out (c), a
			pop de
			pop bc
			ld a, (ntc_hookon)	; an Interrupt hook: run it at the next safe point
			or a
			jr z, ntc_irq_nohook
			ld (ntc_hookpend), a
ntc_irq_nohook:
			ld hl, (ntc_irqv)		; interrupt classes (Option Class Interrupt): count them - once
			ld a, h					; a tick (the missed ones too: the frame's first among them last,
			or l					; so the classes see it in the same order as the ticks came)
			jr z, ntc_irq_nocl
			push bc
			ld a, (ntc_irqn)
			ld b, a
ntc_irq_cl:
			ld c, 0					; C = 1: a frame's first (ntc_isl_tick reads it on zxn)
			dec b
			jr nz, ntc_irq_cl1
			ld a, (ntc_zxvs)
			ld c, a
ntc_irq_cl1:
			inc b
			push bc
			push hl
			call ntc_irq_jp			; (the handler runs on the real stack)
			pop hl
			pop bc
			djnz ntc_irq_cl
			pop bc
ntc_irq_nocl:
			ld hl, (ntc_irqhl)
			ex af, af'
			ei
			reti					; (reti, not ret: with ntc_zxn_inthold the Next's interrupt controller
ntc_irq_jp:						; takes it as the end of the interrupt - in IM 1 the same as ret)
			jp (hl)
ntc_irqn:		db 1			; the ticks this interrupt counted (1-6)

ntc_rg460_e:
			IF ($ < 32768) && (ntc_rg461_e - ntc_rg461 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg461_e - ntc_rg461 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg461:
;## ntc_zxn_inthold ntc_plat_data
; ------------------------------------------------------------
; ntc_zxn_inthold - the line interrupt held until it is taken, not a 32 T pulse: a program with
; interrupts off for stretches longer than that (NTC normal mode lets them in for one
; instruction at a time between keywords) misses pulses; a held INT waits for the next window.
; The Next's interrupt controller (core 3.02 and later) does it: NextReg #C0 bit 0 "hw IM2
; mode" latches each enabled source until the Z80 acknowledges it - in IM 1 as well, the vector
; byte it supplies is ignored -, and the handler's reti tells it the interrupt is over. #C4
; enables the sources: the line interrupt only (bit 1; no ULA, no expansion bus). A core or
; emulator without the controller ignores both registers and the pulse is as it was.
; A plain subroutine (call / ret), for a program's own #asm after the interrupts are on
; (CyborgOS: its slots run with interrupts off between keywords and must not miss a tick)
; ------------------------------------------------------------
ntc_zxn_inthold:
			ld bc, #243B
			ld a, #C4
			out (c), a
			inc b
			ld a, 2
			out (c), a
			dec b
			ld a, #C0
			out (c), a
			inc b
			ld a, 1
			out (c), a
			dec b
			ld a, (ntc_zxsel)
			out (c), a
			ret

ntc_rg461_e:
			IF ($ < 32768) && (ntc_rg462_e - ntc_rg462 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg462_e - ntc_rg462 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg462:
;## ntc_zxn_tickpoll ntc_plat_data ntc_plat_irqh
; ------------------------------------------------------------
; ntc_zxn_tickpoll - a lost tick made up: if the raster has passed the line the interrupt is
; set for without its interrupt being taken (the pulse came while interrupts were off, or
; the machine holds no interrupt: an emulator without the controller), the handler is called
; now - it counts the ticks missed, sets the line ahead and marks the interrupt classes due,
; as Frame's wait does. For a program that runs for long with interrupts off (CyborgOS's
; main loop: its slots run between its keywords) to call from #asm each time round: a plain
; subroutine on the REAL stack (normal mode: ld (ntc_ip), sp / ld sp, (ntc_csp) first and
; ld sp, (ntc_ip) after), interrupts off on return (the handler's ei undone). Keeps IX, IY.
; ------------------------------------------------------------
ntc_zxn_tickpoll:
			di
			ld a, (ntc_irqset)
			or a
			ret z
			ld bc, #243B
ntc_tp_rd:						; DE = the raster line now (as ntc_irq_rd)
			ld a, #1E
			out (c), a
			inc b
			in d, (c)
			dec b
			ld a, #1F
			out (c), a
			inc b
			in e, (c)
			dec b
			ld a, #1E
			out (c), a
			inc b
			in a, (c)
			dec b
			cp d
			jr nz, ntc_tp_rd
			and 1
			ld d, a
			ld hl, (ntc_zxline)
			or a
			sbc hl, de				; the line set - now (mod 312): 0-56 ahead, its pulse comes
			jr nc, ntc_tp_1
			ld de, 312
			add hl, de
ntc_tp_1:
			ld de, -57
			add hl, de
			jr c, ntc_tp_2			; more: passed, its interrupt lost
			ld a, (ntc_zxsel)
			out (c), a
			ret
ntc_tp_2:
			ld a, (ntc_zxsel)
			out (c), a
			call ntc_irq			; (ends with ei, reti: as its interrupt would)
			di
			ret

ntc_rg462_e:
			IF ($ < 32768) && (ntc_rg463_e - ntc_rg463 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg463_e - ntc_rg463 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg463:
;## ntc_plat_exit ntc_plat_data
; ------------------------------------------------------------
; ntc_plat_exit - the end: interrupts off, a soft reset (NextReg 2 bit 0) -
; back to NextZXOS (a NEX file has no caller to return to)
; ------------------------------------------------------------
ntc_plat_exit:
			di
			ld bc, #243B
			ld a, #02
			out (c), a
			inc b
			ld a, 1
			out (c), a
ntc_ex_wait:
			jr ntc_ex_wait

ntc_rg463_e:
			IF ($ < 32768) && (ntc_rg464_e - ntc_rg464 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg464_e - ntc_rg464 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg464:
;## ntc_plat_memtop
; ntc_plat_memtop - HL = the first byte the Memory class's Small heap must not
; use: #BA00 (the FileSystem class's DOS area #BA00-#BDFF, then the stack to
; #C000). Called on the real stack (call / ret), only by the Memory class.
ntc_plat_memtop:
			ld hl, #BA00
			ret

ntc_rg464_e:
			IF ($ < 32768) && (ntc_rg465_e - ntc_rg465 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
			IF ($ < 65536) && (ntc_rg465_e - ntc_rg465 + $ > 47616)	; fwdref-ok
			ASSERT ntc_oom, "out of memory: the program does not fit below #BA00 (Option Memory Reserved #BA00-#FFFF is the top of memory)"
ntc_oom = 1		; (said once: the parts after this one reach it too)
			ENDIF
ntc_rg465:
;## ntc_plat_rmr ntc_plat_data
; ntc_plat_rmr - zxn has no CPC gate-array ROM/mode byte; CallBank needs no ROM
; switching here. Return the current screen mode byte, keep BC, DE, HL.
ntc_plat_rmr:
			ld a, (ntc_smode)
			ret


; Option NexData: the data's 16K blocks are in these banks (the NEX file loads them)
ntc_nexdata:	db 10, 1, 2, 3, 4, 6, 11, 22, 23, 24, 25
ntc_rg465_e:
ntc_end:				; the end of the program (and of its file)
var_kdin_n		equ var_kdin_p + 2
var_kdout_n		equ var_kdout_p + 2
var_ramdisc_p		equ var_ramdisc_t + 2
var_storesize_kb		equ var_storesize_t + 2
var_far_a		equ var_far_t + 2
var_hyp_tiles_off		equ var_hyp_tiles_src + 2
var_hyp_tiles_n		equ var_hyp_tiles_src + 4
var_hyp_con_src		equ var_hyp_con_pg + 2
var_hyp_con_n		equ var_hyp_con_pg + 4
var_hyp_con_front		equ var_hyp_con_pg + 6
var_hyp_say_n		equ var_hyp_say_p + 2
var_hyp_say_col		equ var_hyp_say_p + 4
var_hyp_say_row		equ var_hyp_say_p + 6
var_hyp_scr_k		equ var_hyp_scr_m + 2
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
glyph_20			equ ntc_font + 0		; " "
glyph_2C			equ ntc_font + 96		; ","
glyph_2E			equ ntc_font + 112		; "."
glyph_30			equ ntc_font + 128		; "0"
glyph_32			equ ntc_font + 144		; "2"
glyph_33			equ ntc_font + 152		; "3"
glyph_3A			equ ntc_font + 208		; ":"
glyph_42			equ ntc_font + 272		; "B"
glyph_43			equ ntc_font + 280		; "C"
glyph_45			equ ntc_font + 296		; "E"
glyph_4B			equ ntc_font + 344		; "K"
glyph_4C			equ ntc_font + 352		; "L"
glyph_4E			equ ntc_font + 368		; "N"
glyph_4F			equ ntc_font + 376		; "O"
glyph_50			equ ntc_font + 384		; "P"
glyph_52			equ ntc_font + 400		; "R"
glyph_53			equ ntc_font + 408		; "S"
glyph_59			equ ntc_font + 456		; "Y"
glyph_61			equ ntc_font + 520		; "a"
glyph_62			equ ntc_font + 528		; "b"
glyph_64			equ ntc_font + 544		; "d"
glyph_65			equ ntc_font + 552		; "e"
glyph_67			equ ntc_font + 568		; "g"
glyph_68			equ ntc_font + 576		; "h"
glyph_6B			equ ntc_font + 600		; "k"
glyph_6C			equ ntc_font + 608		; "l"
glyph_6D			equ ntc_font + 616		; "m"
glyph_6E			equ ntc_font + 624		; "n"
glyph_6F			equ ntc_font + 632		; "o"
glyph_70			equ ntc_font + 640		; "p"
glyph_72			equ ntc_font + 656		; "r"
glyph_73			equ ntc_font + 664		; "s"
glyph_74			equ ntc_font + 672		; "t"
glyph_79			equ ntc_font + 712		; "y"
			IF $ < #4000	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= #8000, "the window data (; @window) must fit in the window"
			ENDIF
ntc_fileend:			; the file ends here (the window data in it)
			DISPLAY "NTC memory: program ", /H, ntc_start, "-", /H, ntc_end - 1, " (the file: to ", /H, ntc_fileend - 1, ")", " arrays ", /H, ntc_bss, "-", /H, ntc_free - 1, " stack #C000 down (the platform's)"
			DISPLAY "NTC memory: Reserved #4000-#7FFF"
			DISPLAY "NTC memory: Reserved #BA00-#FFFF (platform zxn)"
			DISPLAY "NTC memory: Paged #4000-#7FFF from bank 1 - Reserved too: nothing under it"
; arrays: after the program, not in its file - kw_bssinit checks they fit and clears them
ntc_bssfrom	equ ntc_end
			IF (ntc_bssfrom < 32768) && (ntc_bssfrom + ntc_bss_size > 16384)	; fwdref-ok
ntc_bss		equ 32768		; after Option Memory Reserved #4000-#7FFF
			ELSEIF (ntc_bssfrom < 65536) && (ntc_bssfrom + ntc_bss_size > 47616)	; fwdref-ok
ntc_bss		equ 65536		; after Option Memory Reserved #BA00-#FFFF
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
arr_kw		equ ntc_bss + 589		; 32 bytes
arr_kd		equ ntc_bss + 621		; 224 bytes
arr_rb		equ ntc_bss + 845		; 128 bytes
arr_ent_en		equ ntc_bss + 973		; 12 bytes
arr_cybsys_rn		equ ntc_bss + 985		; 64 bytes
arr_cybsys_b		equ ntc_bss + 1049		; 64 bytes
arr_cybsys_pm		equ ntc_bss + 1113		; 128 bytes
ntc_bss_size	equ 1241
ntc_free	equ ntc_bss + ntc_bss_size	; the first free byte (heap, Memory tables)
			IF ntc_free <= 32768	; fwdref-ok
ntc_memtab	equ 32768		; the Memory class's tables: above the window
			ELSE
ntc_memtab	equ ntc_free
			ENDIF
; Option Reserve: the program and its arrays (ntc_start .. ntc_free) must stay out of these
			ASSERT (ntc_free <= 16384) || (ntc_bss >= 32768), "the program (or its arrays) reaches into Option Memory Reserved #4000-#7FFF (Main.bas line 27)"
			ASSERT (ntc_free <= 47616) || (ntc_bss >= 65536), "the program (or its arrays) reaches into the platform's reserved #BA00-#FFFF (platform zxn: Option Memory Available frees it)"
; Option Memory Paged: the arrays (data) must stay out of these
			ASSERT (ntc_free <= ntc_bss) || (ntc_free <= 16384) || (ntc_bss >= 32768), "the arrays reach into Option Memory Paged #4000-#7FFF (Main.bas line 26)"

; ============================================================
; ZX Spectrum Next: the start stub (bank 5, page 11 at #7E00) and the NEX file
; ============================================================
			IF NTC_PLATRSV == 0		; (with the platform's #BA00-#FFFF Reserved in the map, the build goes round it)
			ASSERT ntc_free <= #BA00, "the program and its arrays must end below #BA00 (the FileSystem class's DOS area is #BA00-#BDFF, the stack #BE00-#BFFF, the screen #C000-#FFFF)"
			ENDIF

; Option NexData: "CYBORGOS.ARC", 10 blocks of 16K, in their banks
			MMU 0 1, 2
			org #0000
			INCBIN "CYBORGOS.ARC", 0, 16384
			MMU 0 1, 4
			org #0000
			INCBIN "CYBORGOS.ARC", 16384, 16384
			MMU 0 1, 6
			org #0000
			INCBIN "CYBORGOS.ARC", 32768, 16384
			MMU 0 1, 8
			org #0000
			INCBIN "CYBORGOS.ARC", 49152, 16384
			MMU 0 1, 12
			org #0000
			INCBIN "CYBORGOS.ARC", 65536, 16384
			MMU 0 1, 22
			org #0000
			INCBIN "CYBORGOS.ARC", 81920, 16384
			MMU 0 1, 44
			org #0000
			INCBIN "CYBORGOS.ARC", 98304, 16384
			MMU 0 1, 46
			org #0000
			INCBIN "CYBORGOS.ARC", 114688, 16384
			MMU 0 1, 48
			org #0000
			INCBIN "CYBORGOS.ARC", 131072, 16384
			MMU 0 1, 50
			org #0000
			INCBIN "CYBORGOS.ARC", 147456, 16384
			MMU 3, 11			; page 11 (bank 5's second half) at #6000 to assemble the stub
			org #7E00
zxn_boot:
			di
			ld bc, #243B		; NextReg select (#253B: its value)
			ld a, 6			; Peripheral 2: the NMI buttons off (bit 3 Multiface M1, bit 4 DivMMC DRIVE)
			out (c), a
			inc b
			in a, (c)
			and %11100111
			out (c), a
			dec b
; DivMMC: its automatic paging and its entry points stay exactly as NextZXOS left them
; (NextRegs #B8-#BB untouched). Until 20261110-2 the stub cut them to "rst 8 with ROM 3"
; (#B8 = 2, #B9 = 0, #BB = 0): every emulator ran that; four games crashed on a real Next
; at their first esxDOS call, and #BB = 0 also cleared bit 6, the 0x1FF8-0x1FFF exit the DOS
; leaves its memory by - the emulators do not model those registers (ZEsarUX ignores them),
; so nothing here can prove it; the DOS's own setting is the one every working NEX runs
; with. NextZXOS's setting traps rst 8
; (and #0038, #3Dxx, the tape entries) only with ROM 3 paged, which a program never has
; except round an esxDOS call (the FileSystem class, CyborgOS's SD drive: ROM 3 in
; slots 0-1, rst 8, ROM 3 off), so nothing pages DivMMC in by accident
; (no out (#E3): DivMMC's memory is already out when a NEX starts - .nexload leaves it so -
; and writing the port selects its RAM bank 0 and drops MAPRAM, which loses NextZXOS's esxDOS
; state: its file handles are in DivMMC RAM. With it untouched, RST 8 calls work from the program
; (automap on, the ROM in slots 0-1 for the call: CyborgOS's SD drive does that)
			ld a, #8E		; the 128K paging: normal mode, ROM 0 (no change to slots 6-7: bit 3 = 0). NextZXOS's
			out (c), a		; DivMMC entry points (rst 8, #0038, #3Dxx, the tape addresses) trap only with ROM 3
			inc b			; selected: with ROM 0 none can, whatever a slot holds; an esxDOS call selects ROM 3
			xor a			; round its rst 8 and puts ROM 0 back (the FileSystem class, CyborgOS's SD drive)
			out (c), a
			dec b
			ld a, 7			; CPU speed: 28MHz
			out (c), a
			inc b
			ld a, 3
			out (c), a
			dec b
			ld hl, zxn_mmu		; the slots but 3
			ld e, 7
zxn_bmmu:
			ld a, (hl)
			inc hl
			out (c), a
			inc b
			ld a, (hl)
			inc hl
			out (c), a
			dec b
			dec e
			jr nz, zxn_bmmu
			jp zxn_boot2 + #8000	; on in the copy at #E000-#FFFF (page 11 in slot 7)
zxn_boot2:
			ld a, #53			; slot 3: page 19
			out (c), a
			inc b
			ld a, 19
			out (c), a
			ld hl, #C9FB		; #0038: ei, ret until ntc_plat_irqon puts its jump there
			ld (#0038), hl
			im 1
			jp ntc_start
zxn_mmu:	db #50, 16, #51, 17, #52, 18, #54, 20, #55, 21, #56, 10, #57, 11
			SAVENEX OPEN "NTC.NEX", zxn_boot, #7E00
			SAVENEX CORE 3, 0, 0
			SAVENEX CFG 0
			SAVENEX BANK 5, 2, 1, 3, 4, 6, 8, 9, 10, 11, 22, 23, 24, 25
			SAVENEX CLOSE