; the window data (; @window ... ; @endwindow in #asm): put in the window hole by its guard
			MACRO ntc_windata
; (the hypervisor's page from #5300 - #4000 the disc buffers, #5000 the font: Install copies
; these into each bank from there, FileCall 99 put them there at the start. zxn: the SD card's
; code from #4000 - no disc buffers, no font there)
    IFDEF NTC_MSXDOS		; Hyp.cls 2313
; ---- MSX: the files through MSX-DOS 2's (Nextor's) handle calls (BDOS #43 open, #44 create, #45
; close, #48 read, #49 write, #4A seek, #4D delete, #4E rename, #40 / #41 the search, #1B the free
; space, #19 the current drive). Here in the hypervisor's page (window data from #4000) - called
; with the page in the window, by the hooks in FileCall's code (the names it needs come as g_*
; from that block; this is Info's block, so no {name} here). Every drive letter A-H is a path
; ("A:" ...: the DOS's drives; CD, CV set a folder - "A:GAMES/"), so the hooks take every call
; (the boot archive's code, the Next's, finds nothing). MSX-DOS 2 takes its parameters in any
; page (the window's segment is PUT_P1's: it knows); its calls may turn interrupts on - di after.
; Paths: "/" goes to the DOS as "\".
fn_hyp_info_sd_fi:      db 0                    ; the file being read: its handle + 1 (0: none) [2323]
fn_hyp_info_sd_fo:      db 0                    ; the file being written: its handle + 1 [2324]
fn_hyp_info_sd_hn:      db 0                    ; (spare) [2325]
fn_hyp_info_sd_par:     dw 0                    ; FileCall's parameters: f, fcb, slot, setting, dma, drive, buf (sd_h_init) [2326]
fn_hyp_info_sd_pfin:    dw 0                    ; fin's address, fout's (the slot reading / writing a file) [2327]
fn_hyp_info_sd_pfout:   dw 0		; Hyp.cls 2328
; sd_bufix - IX = buf (FileCall's); sd_fcbhl - HL = fcb
fn_hyp_info_sd_bufix:		; Hyp.cls 2330
            ld hl, (g_fl_bufa)      ; (not sd_par + 12: an open can come before sd_h_init) [2331]
            ld e, (hl)		; Hyp.cls 2332
            inc hl		; Hyp.cls 2333
            ld d, (hl)		; Hyp.cls 2334
            push de		; Hyp.cls 2335
            pop ix		; Hyp.cls 2336
            ret		; Hyp.cls 2337
fn_hyp_info_sd_fcbhl:		; Hyp.cls 2338
            ld hl, (fn_hyp_info_sd_par)		; Hyp.cls 2339
            inc hl		; Hyp.cls 2340
            inc hl		; Hyp.cls 2341
            ld a, (hl)		; Hyp.cls 2342
            inc hl		; Hyp.cls 2343
            ld h, (hl)		; Hyp.cls 2344
            ld l, a		; Hyp.cls 2345
            ret		; Hyp.cls 2346
fn_hyp_info_sd_dirs:    db 0                    ; sd_cache: 1 folders too [2347]
fn_hyp_info_sd_nm:      ds 64                   ; a name: the path and NAME.EXT, ASCIIZ [2348]
fn_hyp_info_sd_nm2:     ds 64                   ; (rename: the new one) [2349]
fn_hyp_info_sd_fib:     ds 64                   ; a file info block (the search's) [2350]
; sd_dos - the DOS's call C (its registers as it wants): A = 0 done (no carry), else its error
; (carry). B, DE, HL back as it gives them; interrupts off again
fn_hyp_info_sd_dos:		; Hyp.cls 2353
            push ix		; Hyp.cls 2354
            push iy		; Hyp.cls 2355
            call 5		; Hyp.cls 2356
            pop iy		; Hyp.cls 2357
            pop ix		; Hyp.cls 2358
            di		; Hyp.cls 2359
            or a		; Hyp.cls 2360
            ret z		; Hyp.cls 2361
            scf		; Hyp.cls 2362
            ret		; Hyp.cls 2363
; sd_hclose - the handle A + 1 (0: none) closed
fn_hyp_info_sd_hclose:		; Hyp.cls 2365
            or a		; Hyp.cls 2366
            ret z		; Hyp.cls 2367
            dec a		; Hyp.cls 2368
            ld b, a		; Hyp.cls 2369
            ld c, #45               ; _CLOSE [2370]
            jr fn_hyp_info_sd_dos		; Hyp.cls 2371
; sd_name - fl_name_s (the length, the characters) to sd_nm, ASCIIZ (the page in the window).
; sd_namehl: HL = such a name, DE = where; sd_nmz: the end
fn_hyp_info_sd_name:		; Hyp.cls 2374
            ld hl, g_fl_name_s		; Hyp.cls 2375
fn_hyp_info_sd_name1:		; Hyp.cls 2376
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2377
fn_hyp_info_sd_namehl:		; Hyp.cls 2378
            ld b, (hl)		; Hyp.cls 2379
            inc hl		; Hyp.cls 2380
            inc b		; Hyp.cls 2381
            dec b		; Hyp.cls 2382
            jr z, fn_hyp_info_sd_nmz		; Hyp.cls 2383
fn_hyp_info_sd_nmcp:		; Hyp.cls 2384
            ld a, (hl)		; Hyp.cls 2385
            cp '/'		; Hyp.cls 2386
            jr nz, fn_hyp_info_sd_nmcp1		; Hyp.cls 2387
            ld a, #5C               ; ("/" to the DOS as "\") [2388]
fn_hyp_info_sd_nmcp1:		; Hyp.cls 2389
            ld (de), a		; Hyp.cls 2390
            inc hl		; Hyp.cls 2391
            inc de		; Hyp.cls 2392
            djnz fn_hyp_info_sd_nmcp		; Hyp.cls 2393
fn_hyp_info_sd_nmz:		; Hyp.cls 2394
            xor a		; Hyp.cls 2395
            ld (de), a		; Hyp.cls 2396
            ret		; Hyp.cls 2397
; sd_folder - a path (length, characters at HL) to sd_nm as the DOS wants a folder: no "\" at
; the end ("A:GAMES/" -> "A:GAMES"; "A:" as it is: the drive's current folder). DE at its 0
fn_hyp_info_sd_folder:		; Hyp.cls 2400
            call fn_hyp_info_sd_name1		; Hyp.cls 2401
            dec de		; Hyp.cls 2402
            ld a, (de)		; Hyp.cls 2403
            cp #5C		; Hyp.cls 2404
            jr nz, fn_hyp_info_sd_fo_e		; Hyp.cls 2405
            dec de		; Hyp.cls 2406
            ld a, (de)		; Hyp.cls 2407
            inc de		; Hyp.cls 2408
            cp ':'		; Hyp.cls 2409
            jr z, fn_hyp_info_sd_fo_e           ; ("A:\": the top, kept) [2410]
            xor a		; Hyp.cls 2411
            ld (de), a		; Hyp.cls 2412
            ret		; Hyp.cls 2413
fn_hyp_info_sd_fo_e:		; Hyp.cls 2414
            inc de		; Hyp.cls 2415
            ret		; Hyp.cls 2416
; ---- fl_inopen: a path's file opened (carry: done), else the archive's open (none on the MSX)
@sd_h_inopen:		; Hyp.cls 2418
            ld a, (g_fl_sdf)		; Hyp.cls 2419
            or a		; Hyp.cls 2420
            jp z, g_fl_inopen_a		; Hyp.cls 2421
            call fn_hyp_info_sd_name		; Hyp.cls 2422
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2423
            ld a, 1                 ; no writing [2424]
            ld c, #43               ; _OPEN: B = the handle [2425]
            call fn_hyp_info_sd_dos		; Hyp.cls 2426
            jr c, fn_hyp_info_sd_io_no		; Hyp.cls 2427
            ld a, b		; Hyp.cls 2428
            inc a		; Hyp.cls 2429
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 2430
            call fn_hyp_info_sd_hdr             ; its AMSDOS header, if it has one, read past [2431]
            jr nz, fn_hyp_info_sd_io_rw		; Hyp.cls 2432
            scf		; Hyp.cls 2433
            ret		; Hyp.cls 2434
fn_hyp_info_sd_io_rw:                           ; (none: the start again - _SEEK to 0) [2435]
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2436
            dec a		; Hyp.cls 2437
            ld b, a		; Hyp.cls 2438
            xor a		; Hyp.cls 2439
            ld de, 0		; Hyp.cls 2440
            ld hl, 0		; Hyp.cls 2441
            ld c, #4A		; Hyp.cls 2442
            call fn_hyp_info_sd_dos		; Hyp.cls 2443
            scf		; Hyp.cls 2444
            ret		; Hyp.cls 2445
fn_hyp_info_sd_io_no:		; Hyp.cls 2446
            or a		; Hyp.cls 2447
            ret		; Hyp.cls 2448
; sd_hdr - the first record of the file just opened read into buf: Z when it is an AMSDOS header
; (the CPC's .CYB, a .BIN), which is then not part of the file - as AMSDOS's CAS IN OPEN leaves it
; out on the CPC, so a program reads "what CP/M sees" and Z: gets the program alone; NZ: a file
; without one - the caller reads from its start again
fn_hyp_info_sd_hdr:		; Hyp.cls 2453
            ld a, 128		; Hyp.cls 2454
            ld (g_fl_n), a		; Hyp.cls 2455
            ld hl, 0		; Hyp.cls 2456
            ld (g_fl_cnt), hl		; Hyp.cls 2457
            ld ix, (g_fl_bufa)      ; the record into sd_hb: the open has no buffer of the [2458]
            ld l, (ix + 0)          ; caller's (the hypervisor's own opens give none) [2459]
            ld h, (ix + 1)		; Hyp.cls 2460
            push hl		; Hyp.cls 2461
            ld hl, fn_hyp_info_sd_hb		; Hyp.cls 2462
            ld (ix + 0), l		; Hyp.cls 2463
            ld (ix + 1), h		; Hyp.cls 2464
            call g_fl_rdrec         ; (either driver: the one just opened) [2465]
            ld ix, (g_fl_bufa)		; Hyp.cls 2466
            pop hl		; Hyp.cls 2467
            ld (ix + 0), l		; Hyp.cls 2468
            ld (ix + 1), h		; Hyp.cls 2469
            jr z, fn_hyp_info_sd_hdr_no		; Hyp.cls 2470
            ld hl, fn_hyp_info_sd_hb + 128		; Hyp.cls 2471
            jp sd_amsh		; Hyp.cls 2472
fn_hyp_info_sd_hdr_no:		; Hyp.cls 2473
            inc a                   ; NZ [2474]
            ret		; Hyp.cls 2475
fn_hyp_info_sd_hb:      ds 128		; Hyp.cls 2476
; sd_h_ahdr - the archive's open: the header read past (the open's state back if there is none)
@sd_h_ahdr:		; Hyp.cls 2478
            ld hl, (g_fl_arec)		; Hyp.cls 2479
            push hl		; Hyp.cls 2480
            ld hl, (g_fl_aleft)		; Hyp.cls 2481
            push hl		; Hyp.cls 2482
            call fn_hyp_info_sd_hdr		; Hyp.cls 2483
            pop hl		; Hyp.cls 2484
            jr z, fn_hyp_info_sd_ah_yes		; Hyp.cls 2485
            ld (g_fl_aleft), hl		; Hyp.cls 2486
            pop hl		; Hyp.cls 2487
            ld (g_fl_arec), hl		; Hyp.cls 2488
            xor a		; Hyp.cls 2489
            ld (g_fl_aoff), a		; Hyp.cls 2490
            ret		; Hyp.cls 2491
fn_hyp_info_sd_ah_yes:		; Hyp.cls 2492
            pop hl		; Hyp.cls 2493
            ret		; Hyp.cls 2494
; ---- fl_rdrec: fl_n bytes (128 at most) into buf: A = how many (Z none), HL past them
@sd_h_rdrec:		; Hyp.cls 2496
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2497
            or a		; Hyp.cls 2498
            jp z, g_fl_rdrec_a		; Hyp.cls 2499
            dec a		; Hyp.cls 2500
            ld b, a		; Hyp.cls 2501
            call fn_hyp_info_sd_bufix		; Hyp.cls 2502
            push ix		; Hyp.cls 2503
            pop de		; Hyp.cls 2504
            push de		; Hyp.cls 2505
            ld a, (g_fl_n)		; Hyp.cls 2506
            ld l, a		; Hyp.cls 2507
            ld h, 0		; Hyp.cls 2508
            ld c, #48               ; _READ: HL = bytes read (the end of the file: an error, none) [2509]
            call fn_hyp_info_sd_dos		; Hyp.cls 2510
            jr nc, fn_hyp_info_sd_rr_ok		; Hyp.cls 2511
            ld hl, 0		; Hyp.cls 2512
fn_hyp_info_sd_rr_ok:		; Hyp.cls 2513
            ex de, hl		; Hyp.cls 2514
            pop hl		; Hyp.cls 2515
            add hl, de		; Hyp.cls 2516
            ld a, e		; Hyp.cls 2517
            or a		; Hyp.cls 2518
            ret		; Hyp.cls 2519
; ---- fl_inclose
@sd_h_inclose:		; Hyp.cls 2521
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2522
            or a		; Hyp.cls 2523
            jp z, g_fl_inclose_a		; Hyp.cls 2524
            call fn_hyp_info_sd_hclose		; Hyp.cls 2525
            xor a		; Hyp.cls 2526
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 2527
            ld hl, (fn_hyp_info_sd_pfin)		; Hyp.cls 2528
            ld (hl), a		; Hyp.cls 2529
            ret		; Hyp.cls 2530
; ---- 22: make - a new file to write (fout), where the name has a path (else 255: the archive)
@sd_h_make:		; Hyp.cls 2532
            ld hl, (fn_hyp_info_sd_pfout)		; Hyp.cls 2533
            ld a, (hl)		; Hyp.cls 2534
            or a		; Hyp.cls 2535
            jp nz, g_fp_done		; Hyp.cls 2536
            call g_fl_name		; Hyp.cls 2537
            ld a, (g_fl_sdf)		; Hyp.cls 2538
            or a		; Hyp.cls 2539
            jp z, g_fp_done		; Hyp.cls 2540
            call fn_hyp_info_sd_name		; Hyp.cls 2541
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2542
            xor a                   ; (reading and writing) [2543]
            ld b, a                 ; (no attributes; one there already: made anew) [2544]
            ld c, #44               ; _CREATE: B = the handle [2545]
            call fn_hyp_info_sd_dos		; Hyp.cls 2546
            jp c, g_fp_done		; Hyp.cls 2547
            ld a, b		; Hyp.cls 2548
            inc a		; Hyp.cls 2549
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 2550
            ld a, (g_fl_slot)		; Hyp.cls 2551
            ld hl, (fn_hyp_info_sd_pfout)		; Hyp.cls 2552
            ld (hl), a		; Hyp.cls 2553
            call fn_hyp_info_sd_fcbhl		; Hyp.cls 2554
            ld (g_fl_outfcb), hl		; Hyp.cls 2555
            ld a, 1		; Hyp.cls 2556
            ld (g_fl_outfcb + 2), a		; Hyp.cls 2557
            ld hl, 0		; Hyp.cls 2558
            ld (g_fl_outrec), hl		; Hyp.cls 2559
            jp g_fl_ok		; Hyp.cls 2560
; ---- 21 / 34: the record in buf written
@sd_h_write:		; Hyp.cls 2562
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 2563
            or a		; Hyp.cls 2564
            jp z, g_fp_done		; Hyp.cls 2565
            dec a		; Hyp.cls 2566
            ld b, a		; Hyp.cls 2567
            call fn_hyp_info_sd_bufix		; Hyp.cls 2568
            push ix		; Hyp.cls 2569
            pop de		; Hyp.cls 2570
            ld hl, 128		; Hyp.cls 2571
            ld c, #49               ; _WRITE: HL = bytes written [2572]
            call fn_hyp_info_sd_dos		; Hyp.cls 2573
            jp c, g_fp_done		; Hyp.cls 2574
            ld a, l		; Hyp.cls 2575
            cp 128		; Hyp.cls 2576
            jp nz, g_fp_done        ; (fewer: the disc is full) [2577]
            ld hl, (g_fl_outrec)		; Hyp.cls 2578
            inc hl		; Hyp.cls 2579
            ld (g_fl_outrec), hl		; Hyp.cls 2580
            jp g_fl_ok		; Hyp.cls 2581
; ---- 16: close - the file being written
@sd_h_clout:		; Hyp.cls 2583
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 2584
            call fn_hyp_info_sd_hclose		; Hyp.cls 2585
            xor a		; Hyp.cls 2586
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 2587
            jp g_fl_ok		; Hyp.cls 2588
; ---- 19: delete (a folder too: _DELETE takes an empty one)
@sd_h_del:		; Hyp.cls 2590
            ld a, (g_fl_sdf)		; Hyp.cls 2591
            or a		; Hyp.cls 2592
            jp z, g_fp_done		; Hyp.cls 2593
            call fn_hyp_info_sd_name		; Hyp.cls 2594
            call fn_hyp_info_sd_unread          ; (open to read still, as CP/M leaves it: closed first) [2595]
            xor a		; Hyp.cls 2596
            ld (g_fl_yes), a		; Hyp.cls 2597
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2598
            ld c, #4D               ; _DELETE [2599]
            call fn_hyp_info_sd_dos		; Hyp.cls 2600
            jp c, g_fp_done		; Hyp.cls 2601
            jp g_fl_ok		; Hyp.cls 2602
; ---- 23: rename - fl_name_s the old name, fl_new_s the new (the DOS wants the new name alone:
; past its last ":" or "\")
@sd_h_ren:		; Hyp.cls 2605
            ld a, (g_fl_sdf)		; Hyp.cls 2606
            or a		; Hyp.cls 2607
            jp z, g_fp_done		; Hyp.cls 2608
            call fn_hyp_info_sd_name		; Hyp.cls 2609
            call fn_hyp_info_sd_unread		; Hyp.cls 2610
            ld hl, g_fl_new_s		; Hyp.cls 2611
            ld de, fn_hyp_info_sd_nm2		; Hyp.cls 2612
            call fn_hyp_info_sd_namehl		; Hyp.cls 2613
            ld hl, fn_hyp_info_sd_nm2		; Hyp.cls 2614
            ld de, fn_hyp_info_sd_nm2		; Hyp.cls 2615
fn_hyp_info_sd_rn_lp:		; Hyp.cls 2616
            ld a, (hl)		; Hyp.cls 2617
            or a		; Hyp.cls 2618
            jr z, fn_hyp_info_sd_rn_go		; Hyp.cls 2619
            inc hl		; Hyp.cls 2620
            cp ':'		; Hyp.cls 2621
            jr z, fn_hyp_info_sd_rn_cut		; Hyp.cls 2622
            cp #5C		; Hyp.cls 2623
            jr nz, fn_hyp_info_sd_rn_lp		; Hyp.cls 2624
fn_hyp_info_sd_rn_cut:		; Hyp.cls 2625
            ld e, l		; Hyp.cls 2626
            ld d, h		; Hyp.cls 2627
            jr fn_hyp_info_sd_rn_lp		; Hyp.cls 2628
fn_hyp_info_sd_rn_go:		; Hyp.cls 2629
            ex de, hl               ; HL = the new name alone [2630]
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2631
            ld c, #4E               ; _RENAME [2632]
            call fn_hyp_info_sd_dos		; Hyp.cls 2633
            jp c, g_fp_done		; Hyp.cls 2634
            jp g_fl_ok		; Hyp.cls 2635
; ---- 17: the folder's files into the search's cache (#6000): the path's (the SD card), else
; the archive's. DE: past the path at fl_name_s + 1
@sd_h_srch1:		; Hyp.cls 2638
            ld a, (g_fl_sdf)		; Hyp.cls 2639
            or a		; Hyp.cls 2640
            jr nz, fn_hyp_info_sd_s1_sd		; Hyp.cls 2641
            call g_fl_arc_dir		; Hyp.cls 2642
            jp g_fl_srch		; Hyp.cls 2643
fn_hyp_info_sd_s1_sd:		; Hyp.cls 2644
            ld hl, -(g_fl_name_s + 1)		; Hyp.cls 2645
            add hl, de		; Hyp.cls 2646
            ld a, l		; Hyp.cls 2647
            ld (g_fl_name_s), a		; Hyp.cls 2648
            ld hl, g_fl_name_s		; Hyp.cls 2649
            xor a		; Hyp.cls 2650
            call fn_hyp_info_sd_cache		; Hyp.cls 2651
            jp g_fl_srch		; Hyp.cls 2652
; sd_cache - the folder whose path is at HL (length, characters) into the cache: A = 1 folders
; too (DIR), 0 files only (CP/M's search). An entry (64 bytes): 1, the name (8 + 3), kind (1 a
; folder), the attributes, the length as a word (#FFFF: 64K or more), the size (4), time, date
; (MS-DOS's words). fl_cn how many (FL_CMAX at most). A = 0 done, else the DOS's error
fn_hyp_info_sd_cache:		; Hyp.cls 2657
            ld (fn_hyp_info_sd_dirs), a		; Hyp.cls 2658
            call fn_hyp_info_sd_folder          ; (DE at its 0) [2659]
            dec de		; Hyp.cls 2660
            ld a, (de)		; Hyp.cls 2661
            inc de		; Hyp.cls 2662
            cp ':'		; Hyp.cls 2663
            jr z, fn_hyp_info_sd_ca_pat		; Hyp.cls 2664
            cp #5C		; Hyp.cls 2665
            jr z, fn_hyp_info_sd_ca_pat		; Hyp.cls 2666
            ld a, #5C		; Hyp.cls 2667
            ld (de), a		; Hyp.cls 2668
            inc de		; Hyp.cls 2669
fn_hyp_info_sd_ca_pat:		; Hyp.cls 2670
            ld hl, fn_hyp_info_sd_all		; Hyp.cls 2671
            ld bc, 4		; Hyp.cls 2672
            ldir                    ; "*.*", 0 [2673]
            xor a		; Hyp.cls 2674
            ld (g_fl_cn), a		; Hyp.cls 2675
            ld hl, #6000		; Hyp.cls 2676
            ld (g_fl_at), hl		; Hyp.cls 2677
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2678
            ld a, (fn_hyp_info_sd_dirs)		; Hyp.cls 2679
            or a		; Hyp.cls 2680
            ld b, 0		; Hyp.cls 2681
            jr z, fn_hyp_info_sd_ca_b		; Hyp.cls 2682
            ld b, #10               ; (folders too) [2683]
fn_hyp_info_sd_ca_b:		; Hyp.cls 2684
            ld ix, fn_hyp_info_sd_fib		; Hyp.cls 2685
            ld c, #40               ; _FFIRST [2686]
            call fn_hyp_info_sd_dos		; Hyp.cls 2687
            jr nc, fn_hyp_info_sd_ca_one		; Hyp.cls 2688
            cp #D7                  ; .NOFIL: an empty folder [2689]
            ret nz		; Hyp.cls 2690
            xor a		; Hyp.cls 2691
            ret		; Hyp.cls 2692
fn_hyp_info_sd_ca_lp:		; Hyp.cls 2693
            ld ix, fn_hyp_info_sd_fib		; Hyp.cls 2694
            ld c, #41               ; _FNEXT [2695]
            call fn_hyp_info_sd_dos		; Hyp.cls 2696
            jr c, fn_hyp_info_sd_ca_end		; Hyp.cls 2697
fn_hyp_info_sd_ca_one:		; Hyp.cls 2698
            ld a, (fn_hyp_info_sd_fib + 1)		; Hyp.cls 2699
            cp '.'		; Hyp.cls 2700
            jr z, fn_hyp_info_sd_ca_lp          ; (".", "..": not entries) [2701]
            ld a, (g_fl_cn)		; Hyp.cls 2702
            cp g_FL_CMAX		; Hyp.cls 2703
            jr nc, fn_hyp_info_sd_ca_end		; Hyp.cls 2704
            ld hl, (g_fl_at)		; Hyp.cls 2705
            ld (hl), 1		; Hyp.cls 2706
            inc hl		; Hyp.cls 2707
            ex de, hl		; Hyp.cls 2708
            ld hl, fn_hyp_info_sd_fib + 1		; Hyp.cls 2709
            call fn_hyp_info_sd_n11             ; the name, DE on past it [2710]
            ld a, (fn_hyp_info_sd_fib + 14)		; Hyp.cls 2711
            bit 4, a		; Hyp.cls 2712
            ld a, 0		; Hyp.cls 2713
            jr z, fn_hyp_info_sd_ca_k		; Hyp.cls 2714
            inc a		; Hyp.cls 2715
fn_hyp_info_sd_ca_k:		; Hyp.cls 2716
            ld (de), a              ; kind [2717]
            inc de		; Hyp.cls 2718
            ld a, (fn_hyp_info_sd_fib + 14)		; Hyp.cls 2719
            ld (de), a              ; the attributes [2720]
            inc de		; Hyp.cls 2721
            ld hl, (fn_hyp_info_sd_fib + 21)    ; the size's low word (#FFFF when more) [2722]
            ld a, (fn_hyp_info_sd_fib + 23)		; Hyp.cls 2723
            ld c, a		; Hyp.cls 2724
            ld a, (fn_hyp_info_sd_fib + 24)		; Hyp.cls 2725
            or c		; Hyp.cls 2726
            jr z, fn_hyp_info_sd_ca_sz		; Hyp.cls 2727
            ld hl, #FFFF		; Hyp.cls 2728
fn_hyp_info_sd_ca_sz:		; Hyp.cls 2729
            ex de, hl		; Hyp.cls 2730
            ld (hl), e		; Hyp.cls 2731
            inc hl		; Hyp.cls 2732
            ld (hl), d		; Hyp.cls 2733
            inc hl		; Hyp.cls 2734
            ex de, hl		; Hyp.cls 2735
            ld hl, fn_hyp_info_sd_fib + 21		; Hyp.cls 2736
            ld bc, 4		; Hyp.cls 2737
            ldir                    ; the size [2738]
            ld hl, fn_hyp_info_sd_fib + 15		; Hyp.cls 2739
            ld bc, 4		; Hyp.cls 2740
            ldir                    ; time, date [2741]
            ld hl, (g_fl_at)		; Hyp.cls 2742
            ld bc, 64		; Hyp.cls 2743
            add hl, bc		; Hyp.cls 2744
            ld (g_fl_at), hl		; Hyp.cls 2745
            ld hl, g_fl_cn		; Hyp.cls 2746
            inc (hl)		; Hyp.cls 2747
            jp fn_hyp_info_sd_ca_lp		; Hyp.cls 2748
fn_hyp_info_sd_ca_end:		; Hyp.cls 2749
            xor a		; Hyp.cls 2750
            ret		; Hyp.cls 2751
fn_hyp_info_sd_all:     db "*.*", 0		; Hyp.cls 2752
; sd_unread - the file fl_name_s names closed if it is the one being read (fl_inname): CP/M
; needs no close after reading, so a program deletes or renames it still open - esxDOS says
; access denied to that
fn_hyp_info_sd_unread:		; Hyp.cls 2756
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2757
            or a		; Hyp.cls 2758
            ret z		; Hyp.cls 2759
            ld hl, g_fl_name_s		; Hyp.cls 2760
            ld de, g_fl_inname		; Hyp.cls 2761
            ld a, (de)		; Hyp.cls 2762
            cp (hl)		; Hyp.cls 2763
            ret nz		; Hyp.cls 2764
            ld b, a		; Hyp.cls 2765
            inc b		; Hyp.cls 2766
fn_hyp_info_sd_ur_cmp:		; Hyp.cls 2767
            ld a, (de)		; Hyp.cls 2768
            cp (hl)		; Hyp.cls 2769
            ret nz		; Hyp.cls 2770
            inc hl		; Hyp.cls 2771
            inc de		; Hyp.cls 2772
            djnz fn_hyp_info_sd_ur_cmp		; Hyp.cls 2773
            jp sd_h_inclose		; Hyp.cls 2774
; sd_amsh - A = the bytes fl_rdrec read (not 0), HL past them: Z when that record is an AMSDOS
; header (a file's first: fl_cnt = 0, 128 read, the checksum at 67 the sum of bytes 0-66, not 0); else NZ
; with A as it was. BC, DE, HL used
@sd_amsh:		; Hyp.cls 2778
            cp 128		; Hyp.cls 2779
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2780
            push hl		; Hyp.cls 2781
            ld hl, g_fl_cnt		; Hyp.cls 2782
            ld a, (hl)		; Hyp.cls 2783
            inc hl		; Hyp.cls 2784
            or (hl)		; Hyp.cls 2785
            pop hl		; Hyp.cls 2786
            jr nz, fn_hyp_info_sd_am_no         ; (not the first record) [2787]
            ld de, -128		; Hyp.cls 2788
            add hl, de              ; the record [2789]
            ld bc, 67		; Hyp.cls 2790
            ld de, 0		; Hyp.cls 2791
fn_hyp_info_sd_am_lp:		; Hyp.cls 2792
            ld a, (hl)		; Hyp.cls 2793
            add a, e		; Hyp.cls 2794
            ld e, a		; Hyp.cls 2795
            jr nc, fn_hyp_info_sd_am_c		; Hyp.cls 2796
            inc d		; Hyp.cls 2797
fn_hyp_info_sd_am_c:		; Hyp.cls 2798
            inc hl		; Hyp.cls 2799
            dec c		; Hyp.cls 2800
            jr nz, fn_hyp_info_sd_am_lp		; Hyp.cls 2801
            ld a, d		; Hyp.cls 2802
            or e		; Hyp.cls 2803
            jr z, fn_hyp_info_sd_am_no          ; (0: no header) [2804]
            ld a, (hl)		; Hyp.cls 2805
            cp e		; Hyp.cls 2806
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2807
            inc hl		; Hyp.cls 2808
            ld a, (hl)		; Hyp.cls 2809
            cp d		; Hyp.cls 2810
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2811
            xor a                   ; Z: a header [2812]
            ret		; Hyp.cls 2813
fn_hyp_info_sd_am_no:		; Hyp.cls 2814
            ld a, 1		; Hyp.cls 2815
            or a                    ; NZ [2816]
            ret		; Hyp.cls 2817
; sd_zcopy - the string at HL (to its 0) to DE
fn_hyp_info_sd_zcopy:		; Hyp.cls 2819
            ld a, (hl)		; Hyp.cls 2820
            ld (de), a		; Hyp.cls 2821
            inc hl		; Hyp.cls 2822
            inc de		; Hyp.cls 2823
            or a		; Hyp.cls 2824
            jr nz, fn_hyp_info_sd_zcopy		; Hyp.cls 2825
            ret		; Hyp.cls 2826
; sd_zend - HL past the 0 ending the string at HL
fn_hyp_info_sd_zend:		; Hyp.cls 2828
            ld a, (hl)		; Hyp.cls 2829
            inc hl		; Hyp.cls 2830
            or a		; Hyp.cls 2831
            jr nz, fn_hyp_info_sd_zend		; Hyp.cls 2832
            ret		; Hyp.cls 2833
; sd_n11 - the name at HL (NAME.EXT, ASCIIZ) as 8 + 3 at DE (spaces), DE on past it
fn_hyp_info_sd_n11:		; Hyp.cls 2835
            push de		; Hyp.cls 2836
            ld b, 11		; Hyp.cls 2837
            ld a, ' '		; Hyp.cls 2838
fn_hyp_info_sd_n1_sp:		; Hyp.cls 2839
            ld (de), a		; Hyp.cls 2840
            inc de		; Hyp.cls 2841
            djnz fn_hyp_info_sd_n1_sp		; Hyp.cls 2842
            pop de		; Hyp.cls 2843
            push de		; Hyp.cls 2844
            ld b, 8		; Hyp.cls 2845
fn_hyp_info_sd_n1_nm:		; Hyp.cls 2846
            ld a, (hl)		; Hyp.cls 2847
            or a		; Hyp.cls 2848
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2849
            cp '.'		; Hyp.cls 2850
            jr z, fn_hyp_info_sd_n1_dot		; Hyp.cls 2851
            ld (de), a		; Hyp.cls 2852
            inc hl		; Hyp.cls 2853
            inc de		; Hyp.cls 2854
            djnz fn_hyp_info_sd_n1_nm		; Hyp.cls 2855
fn_hyp_info_sd_n1_sk:                           ; (past 8: on to the dot) [2856]
            ld a, (hl)		; Hyp.cls 2857
            or a		; Hyp.cls 2858
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2859
            inc hl		; Hyp.cls 2860
            cp '.'		; Hyp.cls 2861
            jr nz, fn_hyp_info_sd_n1_sk		; Hyp.cls 2862
            dec hl		; Hyp.cls 2863
fn_hyp_info_sd_n1_dot:		; Hyp.cls 2864
            inc hl                  ; past the dot [2865]
            pop de		; Hyp.cls 2866
            push de		; Hyp.cls 2867
            ex de, hl		; Hyp.cls 2868
            ld bc, 8		; Hyp.cls 2869
            add hl, bc		; Hyp.cls 2870
            ex de, hl		; Hyp.cls 2871
            ld b, 3		; Hyp.cls 2872
fn_hyp_info_sd_n1_ex:		; Hyp.cls 2873
            ld a, (hl)		; Hyp.cls 2874
            or a		; Hyp.cls 2875
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2876
            ld (de), a		; Hyp.cls 2877
            inc hl		; Hyp.cls 2878
            inc de		; Hyp.cls 2879
            djnz fn_hyp_info_sd_n1_ex		; Hyp.cls 2880
fn_hyp_info_sd_n1_end:		; Hyp.cls 2881
            pop de		; Hyp.cls 2882
            ld hl, 11		; Hyp.cls 2883
            add hl, de		; Hyp.cls 2884
            ex de, hl		; Hyp.cls 2885
            ret		; Hyp.cls 2886
; ---- BDOS 30 (fl_unicall): the block in FL_UB, its op 0-8 at FL_UB
;   0 here: 0;  1 the letter's path (fl_uc_get);  2 the letter's path set (a folder of the SD card:
;   F_OPENDIR tries it);  3 the devices: the SD card's drive letter;  4 a device: folders, its free K
;   (F_GETFREE);  5 the folder's entry Word(2) (the cache, filled at entry 0);  6 a folder made
;   (F_MKDIR);  7 no header (255);  8 the next delete may take a folder
@sd_h_uc:		; Hyp.cls 2892
            ld a, (g_FL_UB)		; Hyp.cls 2893
            or a		; Hyp.cls 2894
            jp z, g_fl_ok		; Hyp.cls 2895
            dec a		; Hyp.cls 2896
            jp z, g_fl_uc_get		; Hyp.cls 2897
            dec a		; Hyp.cls 2898
            jp z, fn_hyp_info_sd_uc_set		; Hyp.cls 2899
            dec a		; Hyp.cls 2900
            jr z, fn_hyp_info_sd_uc_dev		; Hyp.cls 2901
            dec a		; Hyp.cls 2902
            jr z, fn_hyp_info_sd_uc_inf		; Hyp.cls 2903
            dec a		; Hyp.cls 2904
            jp z, fn_hyp_info_sd_uc_dir		; Hyp.cls 2905
            dec a		; Hyp.cls 2906
            jr z, fn_hyp_info_sd_uc_md		; Hyp.cls 2907
            dec a		; Hyp.cls 2908
            jp z, g_fp_done		; Hyp.cls 2909
            ld a, 1		; Hyp.cls 2910
            ld (g_fl_yes), a		; Hyp.cls 2911
            jp g_fl_ok		; Hyp.cls 2912
fn_hyp_info_sd_uc_dev:		; Hyp.cls 2913
            ld a, (fn_hyp_info_sd_drv)		; Hyp.cls 2914
            or #80		; Hyp.cls 2915
            ld (g_FL_UB + 2), a		; Hyp.cls 2916
            ld a, 255		; Hyp.cls 2917
            ld (g_FL_UB + 3), a		; Hyp.cls 2918
            xor a		; Hyp.cls 2919
            ld b, 66		; Hyp.cls 2920
            jp g_fl_uc_back		; Hyp.cls 2921
fn_hyp_info_sd_uc_inf:		; Hyp.cls 2922
            ld a, 3                 ; there (bit 0), folders (bit 1) [2923]
            ld (g_FL_UB + 8), a		; Hyp.cls 2924
            ld e, 0                 ; _ALLOC (the current drive): HL free clusters, A sectors a [2925]
            ld c, #1B               ; cluster: BCDE = HL * A 512 byte sectors [2926]
            call 5		; Hyp.cls 2927
            di		; Hyp.cls 2928
            ld c, a		; Hyp.cls 2929
            ex de, hl		; Hyp.cls 2930
            ld hl, 0		; Hyp.cls 2931
            ld b, 0		; Hyp.cls 2932
fn_hyp_info_sd_ui_mul:		; Hyp.cls 2933
            ld a, c		; Hyp.cls 2934
            or a		; Hyp.cls 2935
            jr z, fn_hyp_info_sd_ui_md		; Hyp.cls 2936
            add hl, de		; Hyp.cls 2937
            jr nc, fn_hyp_info_sd_ui_nc		; Hyp.cls 2938
            inc b		; Hyp.cls 2939
fn_hyp_info_sd_ui_nc:		; Hyp.cls 2940
            dec c		; Hyp.cls 2941
            jr fn_hyp_info_sd_ui_mul		; Hyp.cls 2942
fn_hyp_info_sd_ui_md:		; Hyp.cls 2943
            ld c, b		; Hyp.cls 2944
            ld b, 0		; Hyp.cls 2945
            ex de, hl               ; BCDE [2946]
            srl b                   ; K: halved [2947]
            rr c		; Hyp.cls 2948
            rr d		; Hyp.cls 2949
            rr e		; Hyp.cls 2950
            ld hl, g_FL_UB + 10		; Hyp.cls 2951
            ld (hl), e		; Hyp.cls 2952
            inc hl		; Hyp.cls 2953
            ld (hl), d		; Hyp.cls 2954
            inc hl		; Hyp.cls 2955
            ld (hl), c		; Hyp.cls 2956
            inc hl		; Hyp.cls 2957
            ld (hl), b		; Hyp.cls 2958
            inc hl		; Hyp.cls 2959
            ld b, 4		; Hyp.cls 2960
fn_hyp_info_sd_ui_z:		; Hyp.cls 2961
            ld (hl), 0              ; (all K: not known) [2962]
            inc hl		; Hyp.cls 2963
            djnz fn_hyp_info_sd_ui_z		; Hyp.cls 2964
            ex de, hl		; Hyp.cls 2965
            ld hl, fn_hyp_info_sd_desc		; Hyp.cls 2966
            ld bc, 8		; Hyp.cls 2967
            ldir		; Hyp.cls 2968
            xor a		; Hyp.cls 2969
            ld b, 72		; Hyp.cls 2970
            jp g_fl_uc_back		; Hyp.cls 2971
fn_hyp_info_sd_desc:    db "MSX-DO", "S" + #80, 255		; Hyp.cls 2972
fn_hyp_info_sd_uc_md:		; Hyp.cls 2973
            ld hl, g_FL_UB + 2		; Hyp.cls 2974
            call fn_hyp_info_sd_folder		; Hyp.cls 2975
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2976
            xor a		; Hyp.cls 2977
            ld b, #10               ; _CREATE with the folder's attribute: a folder made [2978]
            ld c, #44		; Hyp.cls 2979
            call fn_hyp_info_sd_dos		; Hyp.cls 2980
            jp nc, g_fl_ok		; Hyp.cls 2981
            ld (g_fl_res), a		; Hyp.cls 2982
            jp g_fp_done		; Hyp.cls 2983
; 2: the letter's path from Byte(2) (length, 31 at most, "/" put at its end when it has no "/" or
; ":"): 0 the letter itself again; a folder of a drive, else the DOS's error
fn_hyp_info_sd_uc_set:		; Hyp.cls 2986
            ld a, (g_FL_UB + 1)		; Hyp.cls 2987
            call g_fl_mapa		; Hyp.cls 2988
            jp c, g_fp_done		; Hyp.cls 2989
            push hl		; Hyp.cls 2990
            ld a, (g_FL_UB + 2)		; Hyp.cls 2991
            or a		; Hyp.cls 2992
            jr z, fn_hyp_info_sd_us_put		; Hyp.cls 2993
            cp 32		; Hyp.cls 2994
            jr nc, fn_hyp_info_sd_us_no		; Hyp.cls 2995
            ld b, a		; Hyp.cls 2996
            ld hl, g_FL_UB + 3		; Hyp.cls 2997
fn_hyp_info_sd_us_up:                           ; capitals [2998]
            ld a, (hl)		; Hyp.cls 2999
            cp 'a'		; Hyp.cls 3000
            jr c, fn_hyp_info_sd_us_c		; Hyp.cls 3001
            cp 'z' + 1		; Hyp.cls 3002
            jr nc, fn_hyp_info_sd_us_c		; Hyp.cls 3003
            sub 32		; Hyp.cls 3004
            ld (hl), a		; Hyp.cls 3005
fn_hyp_info_sd_us_c:		; Hyp.cls 3006
            inc hl		; Hyp.cls 3007
            djnz fn_hyp_info_sd_us_up		; Hyp.cls 3008
            dec hl		; Hyp.cls 3009
            ld a, (hl)		; Hyp.cls 3010
            cp ':'		; Hyp.cls 3011
            jr z, fn_hyp_info_sd_us_try		; Hyp.cls 3012
            cp '/'		; Hyp.cls 3013
            jr z, fn_hyp_info_sd_us_try		; Hyp.cls 3014
            ld a, (g_FL_UB + 2)		; Hyp.cls 3015
            cp 31		; Hyp.cls 3016
            jr nc, fn_hyp_info_sd_us_no		; Hyp.cls 3017
            inc a		; Hyp.cls 3018
            ld (g_FL_UB + 2), a		; Hyp.cls 3019
            inc hl		; Hyp.cls 3020
            ld (hl), '/'		; Hyp.cls 3021
fn_hyp_info_sd_us_try:		; Hyp.cls 3022
            ld hl, g_FL_UB + 2		; Hyp.cls 3023
            call fn_hyp_info_sd_folder          ; (DE at its 0) [3024]
            dec de		; Hyp.cls 3025
            ld a, (de)		; Hyp.cls 3026
            cp ':'		; Hyp.cls 3027
            jr z, fn_hyp_info_sd_us_put         ; (a drive alone: its current folder; its top) [3028]
            cp #5C		; Hyp.cls 3029
            jr z, fn_hyp_info_sd_us_put		; Hyp.cls 3030
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 3031
            ld b, #10               ; _FFIRST: there, and a folder? [3032]
            ld ix, fn_hyp_info_sd_fib		; Hyp.cls 3033
            ld c, #40		; Hyp.cls 3034
            call fn_hyp_info_sd_dos		; Hyp.cls 3035
            jr c, fn_hyp_info_sd_us_err		; Hyp.cls 3036
            ld a, (fn_hyp_info_sd_fib + 14)		; Hyp.cls 3037
            and #10		; Hyp.cls 3038
            ld a, #D6               ; (.NODIR when a file) [3039]
            scf		; Hyp.cls 3040
            jr z, fn_hyp_info_sd_us_err		; Hyp.cls 3041
fn_hyp_info_sd_us_put:		; Hyp.cls 3042
            pop de		; Hyp.cls 3043
            ld hl, g_FL_UB + 2		; Hyp.cls 3044
            ld bc, 32		; Hyp.cls 3045
            ldir		; Hyp.cls 3046
            jp g_fl_ok		; Hyp.cls 3047
fn_hyp_info_sd_us_no:		; Hyp.cls 3048
            pop hl		; Hyp.cls 3049
            jp g_fp_done		; Hyp.cls 3050
fn_hyp_info_sd_us_err:		; Hyp.cls 3051
            pop hl		; Hyp.cls 3052
            or a		; Hyp.cls 3053
            jr nz, fn_hyp_info_sd_us_e1		; Hyp.cls 3054
            inc a		; Hyp.cls 3055
fn_hyp_info_sd_us_e1:		; Hyp.cls 3056
            ld (g_fl_res), a		; Hyp.cls 3057
            jp g_fp_done		; Hyp.cls 3058
; 5: the folder's entry Word(2): Byte(1) the letter (its path; none: 254 - the archive, listed
; by the search), 0 the path at Byte(28). Entry 0 fills the cache (folders too). Back: Byte(4)
; its bits (bit 4 a folder, 0 read only, 1 hidden, 2 system), Byte(5-8) its size, Byte(9-15)
; its date (the year as a word, month, day, hours, minutes, seconds), Byte(16-26) its name: 0;
; 1 no more
fn_hyp_info_sd_uc_dir:		; Hyp.cls 3064
            ld a, (g_FL_UB + 1)		; Hyp.cls 3065
            or a		; Hyp.cls 3066
            jr z, fn_hyp_info_sd_ud_p		; Hyp.cls 3067
            call g_fl_mapa		; Hyp.cls 3068
            jp c, fn_hyp_info_sd_ud_254		; Hyp.cls 3069
            jp z, fn_hyp_info_sd_ud_254		; Hyp.cls 3070
            jr fn_hyp_info_sd_ud_k		; Hyp.cls 3071
fn_hyp_info_sd_ud_p:		; Hyp.cls 3072
            ld hl, g_FL_UB + 28		; Hyp.cls 3073
            ld a, (hl)		; Hyp.cls 3074
            cp 32		; Hyp.cls 3075
            jp nc, g_fp_done		; Hyp.cls 3076
fn_hyp_info_sd_ud_k:		; Hyp.cls 3077
            ld de, (g_FL_UB + 2)		; Hyp.cls 3078
            ld a, d		; Hyp.cls 3079
            or e		; Hyp.cls 3080
            jr nz, fn_hyp_info_sd_ud_n		; Hyp.cls 3081
            ld a, 1		; Hyp.cls 3082
            call fn_hyp_info_sd_cache           ; (HL = the path) [3083]
            or a		; Hyp.cls 3084
            jr z, fn_hyp_info_sd_ud_n		; Hyp.cls 3085
            ld (g_fl_res), a		; Hyp.cls 3086
            jp g_fp_done		; Hyp.cls 3087
fn_hyp_info_sd_ud_n:		; Hyp.cls 3088
            ld a, (g_fl_cn)		; Hyp.cls 3089
            ld hl, (g_FL_UB + 2)		; Hyp.cls 3090
            ld c, a		; Hyp.cls 3091
            ld b, 0		; Hyp.cls 3092
            or a		; Hyp.cls 3093
            sbc hl, bc		; Hyp.cls 3094
            jp nc, fn_hyp_info_sd_ud_end        ; no more (1) [3095]
            ld hl, (g_FL_UB + 2)		; Hyp.cls 3096
            add hl, hl		; Hyp.cls 3097
            add hl, hl		; Hyp.cls 3098
            add hl, hl		; Hyp.cls 3099
            add hl, hl		; Hyp.cls 3100
            add hl, hl		; Hyp.cls 3101
            add hl, hl		; Hyp.cls 3102
            ld de, #6000		; Hyp.cls 3103
            add hl, de              ; the entry [3104]
            push hl		; Hyp.cls 3105
            ld bc, 13		; Hyp.cls 3106
            add hl, bc		; Hyp.cls 3107
            ld a, (hl)		; Hyp.cls 3108
            and #17		; Hyp.cls 3109
            ld (g_FL_UB + 4), a		; Hyp.cls 3110
            inc hl		; Hyp.cls 3111
            inc hl		; Hyp.cls 3112
            inc hl		; Hyp.cls 3113
            ld de, g_FL_UB + 5		; Hyp.cls 3114
            ld bc, 4		; Hyp.cls 3115
            ldir                    ; the size [3116]
            ld e, (hl)              ; time [3117]
            inc hl		; Hyp.cls 3118
            ld d, (hl)		; Hyp.cls 3119
            inc hl		; Hyp.cls 3120
            ld c, (hl)              ; date [3121]
            inc hl		; Hyp.cls 3122
            ld b, (hl)		; Hyp.cls 3123
            push de		; Hyp.cls 3124
            ld a, b		; Hyp.cls 3125
            srl a		; Hyp.cls 3126
            ld l, a		; Hyp.cls 3127
            ld h, 0		; Hyp.cls 3128
            ld de, 1980		; Hyp.cls 3129
            add hl, de		; Hyp.cls 3130
            ld (g_FL_UB + 9), hl    ; the year [3131]
            ld a, b		; Hyp.cls 3132
            and 1		; Hyp.cls 3133
            rlca		; Hyp.cls 3134
            rlca		; Hyp.cls 3135
            rlca		; Hyp.cls 3136
            ld h, a		; Hyp.cls 3137
            ld a, c		; Hyp.cls 3138
            rlca		; Hyp.cls 3139
            rlca		; Hyp.cls 3140
            rlca		; Hyp.cls 3141
            and 7		; Hyp.cls 3142
            or h		; Hyp.cls 3143
            ld (g_FL_UB + 11), a    ; the month [3144]
            ld a, c		; Hyp.cls 3145
            and 31		; Hyp.cls 3146
            ld (g_FL_UB + 12), a    ; the day [3147]
            pop de		; Hyp.cls 3148
            ld a, d		; Hyp.cls 3149
            srl a		; Hyp.cls 3150
            srl a		; Hyp.cls 3151
            srl a		; Hyp.cls 3152
            ld (g_FL_UB + 13), a    ; hours [3153]
            ld a, d		; Hyp.cls 3154
            and 7		; Hyp.cls 3155
            rlca		; Hyp.cls 3156
            rlca		; Hyp.cls 3157
            rlca		; Hyp.cls 3158
            ld h, a		; Hyp.cls 3159
            ld a, e		; Hyp.cls 3160
            rlca		; Hyp.cls 3161
            rlca		; Hyp.cls 3162
            rlca		; Hyp.cls 3163
            and 7		; Hyp.cls 3164
            or h		; Hyp.cls 3165
            ld (g_FL_UB + 14), a    ; minutes [3166]
            ld a, e		; Hyp.cls 3167
            and 31		; Hyp.cls 3168
            add a, a		; Hyp.cls 3169
            ld (g_FL_UB + 15), a    ; seconds [3170]
            pop hl		; Hyp.cls 3171
            inc hl		; Hyp.cls 3172
            ld de, g_FL_UB + 16		; Hyp.cls 3173
            ld bc, 11		; Hyp.cls 3174
            ldir                    ; the name [3175]
            xor a		; Hyp.cls 3176
            ld b, 28		; Hyp.cls 3177
            jp g_fl_uc_back		; Hyp.cls 3178
fn_hyp_info_sd_ud_254:		; Hyp.cls 3179
            ld a, 254		; Hyp.cls 3180
            ld (g_fl_res), a		; Hyp.cls 3181
            jp g_fp_done		; Hyp.cls 3182
fn_hyp_info_sd_ud_end:		; Hyp.cls 3183
            ld a, 1		; Hyp.cls 3184
            ld (g_fl_res), a		; Hyp.cls 3185
            jp g_fp_done		; Hyp.cls 3186
; ---- at the start (FileCall 99, the page in the window): every drive letter A-H the DOS's own
; ("A:" ...: a path, so the hooks take it); FileCall 99's answer the current drive's letter
; (_CURDRV) - Main's boot drive; then fl_done
fn_hyp_info_sd_drv:     db 'A'                  ; the current drive's letter [3190]
@sd_h_init:		; Hyp.cls 3191
            ld (fn_hyp_info_sd_par), hl         ; (fl_inst: HL FileCall's parameters, DE fin, BC fout) [3192]
            ld (fn_hyp_info_sd_pfin), de		; Hyp.cls 3193
            ld (fn_hyp_info_sd_pfout), bc		; Hyp.cls 3194
            ld a, 1		; Hyp.cls 3195
            ld (g_fl_cjf), a		; Hyp.cls 3196
            ld hl, g_FL_MAP		; Hyp.cls 3197
            ld de, g_FL_MAP + 1		; Hyp.cls 3198
            ld bc, 511		; Hyp.cls 3199
            ld (hl), 0		; Hyp.cls 3200
            ldir		; Hyp.cls 3201
            ld c, #19               ; _CURDRV: L = the drive (0 A) [3202]
            call 5		; Hyp.cls 3203
            di		; Hyp.cls 3204
            ld a, l		; Hyp.cls 3205
            and 7		; Hyp.cls 3206
            add a, 'A'		; Hyp.cls 3207
            ld (fn_hyp_info_sd_drv), a		; Hyp.cls 3208
            ld hl, g_FL_MAP         ; A: - H: "A:" - "H:" [3209]
            ld b, 'A'		; Hyp.cls 3210
fn_hyp_info_sd_in_lp:		; Hyp.cls 3211
            ld (hl), 2		; Hyp.cls 3212
            inc hl		; Hyp.cls 3213
            ld (hl), b		; Hyp.cls 3214
            inc hl		; Hyp.cls 3215
            ld (hl), ':'		; Hyp.cls 3216
            ld de, 30		; Hyp.cls 3217
            add hl, de		; Hyp.cls 3218
            inc b		; Hyp.cls 3219
            ld a, b		; Hyp.cls 3220
            cp 'I'		; Hyp.cls 3221
            jr nz, fn_hyp_info_sd_in_lp		; Hyp.cls 3222
            ld a, (fn_hyp_info_sd_drv)		; Hyp.cls 3223
            ld (g_fl_res), a		; Hyp.cls 3224
            jp g_fl_done		; Hyp.cls 3225
; ---- FileShut: the slot's files closed with the rest
@sd_shut_in:		; Hyp.cls 3227
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 3228
            call fn_hyp_info_sd_hclose		; Hyp.cls 3229
            xor a		; Hyp.cls 3230
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 3231
            ret		; Hyp.cls 3232
@sd_shut_out:		; Hyp.cls 3233
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 3234
            call fn_hyp_info_sd_hclose		; Hyp.cls 3235
            xor a		; Hyp.cls 3236
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 3237
            ret		; Hyp.cls 3238
    ENDIF		; Hyp.cls 3239
            ds #5300 - $		; Hyp.cls 3240
; page zero (#0000-#0080)
fn_hyp_info_hi_p0:		; Hyp.cls 3242
            db #C3		; Hyp.cls 3243
            dw fn_hyp_info_sb_bwb                           ; #0000: warm boot - the BIOS's WBOOT (the task [3244]
            db 0, 0                             ; ends); (#0001) - 3: the BIOS jump table [3245]
            db #C3		; Hyp.cls 3246
            dw fn_hyp_info_sb_start                         ; #0005: BDOS (#0006: the top of the TPA) [3247]
            ds #38 - 8		; Hyp.cls 3248
            db #C3		; Hyp.cls 3249
            dw fn_hyp_info_sb_int                           ; #0038: the interrupt [3250]
            ds #44 - #3B		; Hyp.cls 3251
    IFDEF NTC_MSXDOS		; Hyp.cls 3252
            ds #51 - #44                        ; (MSX: no #0044 glue - the switch is in page 3: sb_hout / sb_hin at HISW) <--- CHANGED [3253]
            dw 13672                   ; #0051: CyborgOS's version - the build's date (VER: as below)             <--- NEW [3254]
            db 3                    ; #0053: ... and its number that day                                     <--- NEW [3255]
            ds #5C - #54                                                                                               ; <--- NEW [3256]
    ELSE		; Hyp.cls 3257
            db #ED, #49                         ; #0044: out (c), c [3258]
            db #C3		; Hyp.cls 3259
            dw fn_hyp_info_sb_land                          ; #0046: this bank switched in [3260]
            ds #51 - #49                                                                                               ; <--- NEW [3261]
            dw 13672                   ; #0051: CyborgOS's version - the build's date, (year - 2000) * 512 + <--- NEW [3262]
            db 3                    ; #0053: month * 32 + day, and its number that day (VER reads them: <--- NEW [3263]
            ds #5C - #54                        ; CybSys.VersionDate / VersionNum; src/bas/Version.cls, the builder's) <--- CHANGED [3264]
    ENDIF		; Hyp.cls 3265
            db 0, "           "                 ; #005C: the default FCB [3266]
            ds #80 - #68		; Hyp.cls 3267
            db 0                                ; #0080: no command tail [3268]
fn_hyp_info_hi_p0e:		; Hyp.cls 3269
; the stubs: assembled here, run at STUB in the bank (DISP: their labels are the bank's
; addresses). The BDOS: what needs nothing of the hypervisor is answered here, with no
; switch - the console out (2, 9: collected at OBUF; the hypervisor gets them, IX = how many, at
; the next far call or interrupt, or when 128 wait), the keys (1, 6, 10, 11: from KEY, where
; the hypervisor leaves the slot's next key), the IOBYTE (7, 8), the disc's parameters (27, 31)
; and the calls with nothing to do (3, 4, 5, 28, 29, 30, 37 - 30 with #C0 on at DE is CyborgOS's
; UniDOS call), CP/M 3's 49 for the console's size (MODE); the rest is a far call. Then the
; BIOS (its jump table: (#0001) - 3) and the start-up (the default FCBs)
fn_hyp_info_sb_img:		; Hyp.cls 3278
            DISP 61184		; Hyp.cls 3279
fn_hyp_info_sb_start:		; Hyp.cls 3280
            ld a, c                             ; BDOS: C = function, DE = argument [3281]
            cp 6                                ; 6 and 11 with interrupts left as they are: a key poll [3282]
            jr z, fn_hyp_info_sb_f6                         ; loop is the time a slot has them in at all, and a [3283]
            cp 11                               ; tick missed there is the Next's pulse gone (sb_get [3284]
            jr z, fn_hyp_info_sb_stat                       ; closes them for the two instructions that take the key) [3285]
            di		; Hyp.cls 3286
            cp 2		; Hyp.cls 3287
            jp z, fn_hyp_info_sb_put		; Hyp.cls 3288
            cp 1		; Hyp.cls 3289
            jp z, fn_hyp_info_sb_f1		; Hyp.cls 3290
            cp 9		; Hyp.cls 3291
            jp z, fn_hyp_info_sb_str		; Hyp.cls 3292
            cp 10		; Hyp.cls 3293
            jp z, fn_hyp_info_sb_line		; Hyp.cls 3294
            cp 3		; Hyp.cls 3295
            jr z, fn_hyp_info_sb_rdr		; Hyp.cls 3296
            cp 7		; Hyp.cls 3297
            jr z, fn_hyp_info_sb_iob		; Hyp.cls 3298
            cp 8		; Hyp.cls 3299
            jr z, fn_hyp_info_sb_siob		; Hyp.cls 3300
            cp 27		; Hyp.cls 3301
            jr z, fn_hyp_info_sb_alv		; Hyp.cls 3302
            cp 31		; Hyp.cls 3303
            jr z, fn_hyp_info_sb_dpb		; Hyp.cls 3304
            cp 4		; Hyp.cls 3305
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3306
            cp 5		; Hyp.cls 3307
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3308
            cp 28		; Hyp.cls 3309
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3310
            cp 29		; Hyp.cls 3311
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3312
            cp 30		; Hyp.cls 3313
            jr z, fn_hyp_info_sb_f30		; Hyp.cls 3314
            cp 37		; Hyp.cls 3315
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3316
            cp 49		; Hyp.cls 3317
            jp z, fn_hyp_info_sb_scb		; Hyp.cls 3318
            jp fn_hyp_info_sb_call		; Hyp.cls 3319
fn_hyp_info_sb_f30:                                         ; 30: nothing - unless #C0 on at DE: CyborgOS's [3320]
            ld a, (de)                          ; UniDOS call (CD, DIR: the hypervisor's) [3321]
            cp #C0		; Hyp.cls 3322
            jp nc, fn_hyp_info_sb_call		; Hyp.cls 3323
fn_hyp_info_sb_zero:		; Hyp.cls 3324
            xor a                               ; 4, 5 (the printer: not yet), 28, 29, 30, 37 [3325]
fn_hyp_info_sb_ret:		; Hyp.cls 3326
            ld l, a		; Hyp.cls 3327
            ld h, 0		; Hyp.cls 3328
            ei		; Hyp.cls 3329
            ret		; Hyp.cls 3330
fn_hyp_info_sb_rdr:		; Hyp.cls 3331
            ld a, #1A                           ; 3: the reader - the end of a file [3332]
            jr fn_hyp_info_sb_ret		; Hyp.cls 3333
fn_hyp_info_sb_iob:		; Hyp.cls 3334
            ld a, (#0003)                       ; 7: the IOBYTE [3335]
            jr fn_hyp_info_sb_ret		; Hyp.cls 3336
fn_hyp_info_sb_siob:		; Hyp.cls 3337
            ld a, e                             ; 8 [3338]
            ld (#0003), a		; Hyp.cls 3339
            jr fn_hyp_info_sb_zero		; Hyp.cls 3340
fn_hyp_info_sb_alv:		; Hyp.cls 3341
            ld hl, fn_hyp_info_sb_alvec                     ; 27: the allocation vector (a CPC data disc's) [3342]
            ei		; Hyp.cls 3343
            ret		; Hyp.cls 3344
fn_hyp_info_sb_dpb:		; Hyp.cls 3345
            ld hl, fn_hyp_info_sb_dpbv                      ; 31: the disc parameter block [3346]
            ei		; Hyp.cls 3347
            ret		; Hyp.cls 3348
fn_hyp_info_sb_f6:		; Hyp.cls 3349
            ld a, e		; Hyp.cls 3350
            cp #FF		; Hyp.cls 3351
            jr z, fn_hyp_info_sb_get		; Hyp.cls 3352
            cp #FE		; Hyp.cls 3353
            jr c, fn_hyp_info_sb_put		; Hyp.cls 3354
fn_hyp_info_sb_stat:		; Hyp.cls 3355
            ld a, (63105)                       ; 6 / #FE, 11: is a key waiting (#FF / 0) [3356]
            or a		; Hyp.cls 3357
            jr z, fn_hyp_info_sb_poll		; Hyp.cls 3358
            ld a, #FF		; Hyp.cls 3359
            jr fn_hyp_info_sb_ret		; Hyp.cls 3360
fn_hyp_info_sb_get:		; Hyp.cls 3361
            ld hl, 63105                        ; 6 / #FF: the key or 0 (no wait) [3362]
            di		; Hyp.cls 3363
            ld a, (hl)		; Hyp.cls 3364
            ld (hl), 0		; Hyp.cls 3365
            or a		; Hyp.cls 3366
            jr nz, fn_hyp_info_sb_ret		; Hyp.cls 3367
fn_hyp_info_sb_poll:                                        ; no key: a program polling (Inkey, Input) gives the [3368]
            ld hl, fn_hyp_info_SB_POLLC                     ; hypervisor a turn every 256th empty poll - its keys [3369]
            inc (hl)                            ; reach KEY only when it runs, and a tight poll loop [3370]
            jr nz, fn_hyp_info_sb_zero                      ; with interrupts off (NTC: on for an instruction a [3371]
            ld c, 12                            ; call) can miss the Next's INT pulse for ever [3372]
            call fn_hyp_info_sb_call                        ; (a far call ends the slot's turn, as 12 does) [3373]
            jr fn_hyp_info_sb_zero		; Hyp.cls 3374
fn_hyp_info_sb_f1:		; Hyp.cls 3375
            call fn_hyp_info_sb_key                         ; 1: a key (waited for), echoed [3376]
            push af		; Hyp.cls 3377
            ld e, a		; Hyp.cls 3378
            call fn_hyp_info_sb_putc		; Hyp.cls 3379
            pop af		; Hyp.cls 3380
            jr fn_hyp_info_sb_ret		; Hyp.cls 3381
fn_hyp_info_sb_put:		; Hyp.cls 3382
            di		; Hyp.cls 3383
            call fn_hyp_info_sb_putc                        ; 2: E out (6 / E < #FE too) [3384]
            ei		; Hyp.cls 3385
            ret		; Hyp.cls 3386
fn_hyp_info_sb_str:		; Hyp.cls 3387
            ld h, d                             ; 9: the string at DE, to "$" [3388]
            ld l, e		; Hyp.cls 3389
fn_hyp_info_sb_st_lp:		; Hyp.cls 3390
            ld a, (hl)		; Hyp.cls 3391
            cp '$'		; Hyp.cls 3392
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3393
            push hl		; Hyp.cls 3394
            ld e, a		; Hyp.cls 3395
            call fn_hyp_info_sb_putc		; Hyp.cls 3396
            pop hl		; Hyp.cls 3397
            inc hl		; Hyp.cls 3398
            jr fn_hyp_info_sb_st_lp		; Hyp.cls 3399
; sb_putc - E collected at OBUF (the hypervisor shown them when 128 wait). Interrupts off
fn_hyp_info_sb_putc:		; Hyp.cls 3401
            ld hl, 62976 + 128                 ; the count [3402]
            ld a, (hl)		; Hyp.cls 3403
            inc (hl)		; Hyp.cls 3404
            ld l, a		; Hyp.cls 3405
            ld h, 62976 / 256		; Hyp.cls 3406
            ld (hl), e		; Hyp.cls 3407
            cp 127		; Hyp.cls 3408
            ret c		; Hyp.cls 3409
            push bc		; Hyp.cls 3410
            push de		; Hyp.cls 3411
            ld c, #80                           ; full: function #80, only the characters [3412]
            call fn_hyp_info_sb_call		; Hyp.cls 3413
            di		; Hyp.cls 3414
            pop de		; Hyp.cls 3415
            pop bc		; Hyp.cls 3416
            ret		; Hyp.cls 3417
; sb_key - A = the next key, waited for: none at KEY - a far call (#81) that has the hypervisor
; run the others until a key comes (or the clock moves on), then look again
fn_hyp_info_sb_key:		; Hyp.cls 3420
            ld hl, 63105		; Hyp.cls 3421
            ld a, (hl)		; Hyp.cls 3422
            or a		; Hyp.cls 3423
            jr z, fn_hyp_info_sb_k_wait		; Hyp.cls 3424
            ld (hl), 0		; Hyp.cls 3425
            ret		; Hyp.cls 3426
fn_hyp_info_sb_k_wait:		; Hyp.cls 3427
            ld c, #81                           ; (BC, DE: nothing after needs them) [3428]
            call fn_hyp_info_sb_call		; Hyp.cls 3429
            di		; Hyp.cls 3430
            jr fn_hyp_info_sb_key		; Hyp.cls 3431
; 10: a line typed into the buffer at DE (its size, then how many came, then them): BS / DEL
; rub out, Control + U / X the whole line, Control + C at its start ends the program, CR / LF
; end it (CR echoed)
fn_hyp_info_sb_line:		; Hyp.cls 3435
            ld (fn_hyp_info_sb_lbuf), de		; Hyp.cls 3436
            xor a		; Hyp.cls 3437
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3438
fn_hyp_info_sb_l_lp:		; Hyp.cls 3439
            call fn_hyp_info_sb_key		; Hyp.cls 3440
            cp 13		; Hyp.cls 3441
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 3442
            cp 10		; Hyp.cls 3443
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 3444
            cp 8		; Hyp.cls 3445
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 3446
            cp 127		; Hyp.cls 3447
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 3448
            cp 21		; Hyp.cls 3449
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 3450
            cp 24		; Hyp.cls 3451
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 3452
            cp 3		; Hyp.cls 3453
            jr nz, fn_hyp_info_sb_l_ch		; Hyp.cls 3454
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3455
            or a		; Hyp.cls 3456
            jr nz, fn_hyp_info_sb_l_lp		; Hyp.cls 3457
            ld c, 0                             ; Control + C: the program ends [3458]
            jp fn_hyp_info_sb_call		; Hyp.cls 3459
fn_hyp_info_sb_l_ch:		; Hyp.cls 3460
            cp 32		; Hyp.cls 3461
            jr c, fn_hyp_info_sb_l_lp		; Hyp.cls 3462
            ld b, a		; Hyp.cls 3463
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 3464
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3465
            cp (hl)		; Hyp.cls 3466
            jr nc, fn_hyp_info_sb_l_lp                      ; full [3467]
            inc a		; Hyp.cls 3468
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3469
            ld e, a		; Hyp.cls 3470
            ld d, 0		; Hyp.cls 3471
            inc hl		; Hyp.cls 3472
            add hl, de		; Hyp.cls 3473
            ld (hl), b		; Hyp.cls 3474
            ld e, b		; Hyp.cls 3475
            call fn_hyp_info_sb_putc		; Hyp.cls 3476
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 3477
fn_hyp_info_sb_l_kill:		; Hyp.cls 3478
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3479
            or a		; Hyp.cls 3480
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 3481
            call fn_hyp_info_sb_l_rub		; Hyp.cls 3482
            jr fn_hyp_info_sb_l_kill		; Hyp.cls 3483
fn_hyp_info_sb_l_bs:		; Hyp.cls 3484
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3485
            or a		; Hyp.cls 3486
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 3487
            call fn_hyp_info_sb_l_rub		; Hyp.cls 3488
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 3489
fn_hyp_info_sb_l_rub:		; Hyp.cls 3490
            dec a		; Hyp.cls 3491
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3492
            ld e, 8		; Hyp.cls 3493
            call fn_hyp_info_sb_putc		; Hyp.cls 3494
            ld e, ' '		; Hyp.cls 3495
            call fn_hyp_info_sb_putc		; Hyp.cls 3496
            ld e, 8		; Hyp.cls 3497
            jp fn_hyp_info_sb_putc		; Hyp.cls 3498
fn_hyp_info_sb_l_end:		; Hyp.cls 3499
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 3500
            inc hl		; Hyp.cls 3501
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3502
            ld (hl), a		; Hyp.cls 3503
            ld e, 13		; Hyp.cls 3504
            call fn_hyp_info_sb_putc		; Hyp.cls 3505
            jp fn_hyp_info_sb_zero		; Hyp.cls 3506
fn_hyp_info_sb_lbuf:    equ #F6E9                           ; (the bank's own bytes after the program's name, [3507]
fn_hyp_info_sb_lcnt:    equ #F6EB                           ; #F6D8-#F6E4, not the stub's: it is at its limit) [3508]
fn_hyp_info_SB_POLLC:   equ #F6E8		; Hyp.cls 3509
fn_hyp_info_sb_call:		; Hyp.cls 3510
            di                                  ; (a poll's turn given with them in) [3511]
            push ix                             ; a far call: IX, IY and the alternate [3512]
            push iy                             ; registers kept over it (ex af, af') [3513]
            db #08		; Hyp.cls 3514
            exx		; Hyp.cls 3515
            push af		; Hyp.cls 3516
            push bc		; Hyp.cls 3517
            push de		; Hyp.cls 3518
            push hl		; Hyp.cls 3519
            exx		; Hyp.cls 3520
            db #08		; Hyp.cls 3521
            ld a, (62976 + 128)		; Hyp.cls 3522
            ld ixl, a		; Hyp.cls 3523
            ld ixh, 0		; Hyp.cls 3524
            ld a, c		; Hyp.cls 3525
            ld hl, fn_hyp_info_sb_far		; Hyp.cls 3526
            push hl		; Hyp.cls 3527
            ld (#FFFE), sp		; Hyp.cls 3528
            ld bc, #7FC0		; Hyp.cls 3529
            scf                                 ; carry: a far call [3530]
    IFDEF NTC_MSXDOS		; Hyp.cls 3531
            jp fn_hyp_info_sb_hout		; Hyp.cls 3532
    ELSE		; Hyp.cls 3533
            jp #0044		; Hyp.cls 3534
    ENDIF		; Hyp.cls 3535
fn_hyp_info_sb_far:		; Hyp.cls 3536
            db #08                              ; the answer in A and HL; the program's [3537]
            exx                                 ; other registers back [3538]
            pop hl		; Hyp.cls 3539
            pop de		; Hyp.cls 3540
            pop bc		; Hyp.cls 3541
            pop af		; Hyp.cls 3542
            exx		; Hyp.cls 3543
            db #08		; Hyp.cls 3544
            pop iy		; Hyp.cls 3545
            pop ix		; Hyp.cls 3546
            ei		; Hyp.cls 3547
            ret		; Hyp.cls 3548
fn_hyp_info_sb_int:		; Hyp.cls 3549
            push af                             ; an interrupt: everything kept [3550]
            push bc		; Hyp.cls 3551
            push de		; Hyp.cls 3552
            push hl		; Hyp.cls 3553
            db #08                              ; ex af, af' [3554]
            exx		; Hyp.cls 3555
            push af		; Hyp.cls 3556
            push bc		; Hyp.cls 3557
            push de		; Hyp.cls 3558
            push hl		; Hyp.cls 3559
            push ix		; Hyp.cls 3560
            push iy		; Hyp.cls 3561
            ld a, (62976 + 128)		; Hyp.cls 3562
            ld ixl, a		; Hyp.cls 3563
            ld ixh, 0		; Hyp.cls 3564
            ld hl, fn_hyp_info_sb_rest		; Hyp.cls 3565
            push hl		; Hyp.cls 3566
            ld (#FFFE), sp		; Hyp.cls 3567
            ld bc, #7FC0		; Hyp.cls 3568
            or a                                ; no carry: an interrupt [3569]
    IFDEF NTC_MSXDOS		; Hyp.cls 3570
            jp fn_hyp_info_sb_hout		; Hyp.cls 3571
    ELSE		; Hyp.cls 3572
            jp #0044		; Hyp.cls 3573
    ENDIF		; Hyp.cls 3574
fn_hyp_info_sb_rest:		; Hyp.cls 3575
            pop iy		; Hyp.cls 3576
            pop ix		; Hyp.cls 3577
            pop hl		; Hyp.cls 3578
            pop de		; Hyp.cls 3579
            pop bc		; Hyp.cls 3580
            pop af		; Hyp.cls 3581
            exx		; Hyp.cls 3582
            db #08                              ; ex af, af' [3583]
            pop hl		; Hyp.cls 3584
            pop de		; Hyp.cls 3585
            pop bc		; Hyp.cls 3586
            pop af		; Hyp.cls 3587
            ei		; Hyp.cls 3588
            ret		; Hyp.cls 3589
fn_hyp_info_sb_land:		; Hyp.cls 3590
            ld sp, (#FFFE)                      ; this bank's SP [3591]
            push af		; Hyp.cls 3592
            ld a, e                             ; E = 1: the hypervisor has the characters [3593]
            or a		; Hyp.cls 3594
            jr z, fn_hyp_info_sb_lkeep		; Hyp.cls 3595
            xor a		; Hyp.cls 3596
            ld (62976 + 128), a		; Hyp.cls 3597
fn_hyp_info_sb_lkeep:		; Hyp.cls 3598
            pop af		; Hyp.cls 3599
            ret		; Hyp.cls 3600
fn_hyp_info_sb_scb:		; Hyp.cls 3601
            ld h, d                             ; 49 (CP/M 3's system control block): the [3602]
            ld l, e                             ; console's width - 1 (#1A), its page length [3603]
            inc hl                              ; (#1C) - MODE's; other bytes 0, sets kept [3604]
            ld a, (hl)                          ; nowhere [3605]
            or a		; Hyp.cls 3606
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 3607
            ld a, (de)		; Hyp.cls 3608
            cp #1C		; Hyp.cls 3609
            ld hl, 63112		; Hyp.cls 3610
            jr z, fn_hyp_info_sb_scb_a		; Hyp.cls 3611
            cp #1A		; Hyp.cls 3612
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 3613
            ld a, (63111)		; Hyp.cls 3614
            dec a		; Hyp.cls 3615
            jp fn_hyp_info_sb_ret		; Hyp.cls 3616
fn_hyp_info_sb_scb_a:		; Hyp.cls 3617
            ld a, (hl)		; Hyp.cls 3618
            jp fn_hyp_info_sb_ret		; Hyp.cls 3619
; the BIOS: CP/M 2.2's 17 entries. The console ones as the BDOS's; the printer and punch take
; nothing yet; the disc ones (sectors) can't be had here: SELDSK gives 0 (no such drive),
; READ / WRITE 1 (an error)
fn_hyp_info_sb_bios:		; Hyp.cls 3623
            jp fn_hyp_info_sb_bboot                         ; BOOT [3624]
fn_hyp_info_sb_bwb:		; Hyp.cls 3625
            jp fn_hyp_info_sb_bboot                         ; WBOOT: (#0001) [3626]
            jp fn_hyp_info_sb_bconst                        ; CONST [3627]
            jp fn_hyp_info_sb_bconin                        ; CONIN [3628]
            jp fn_hyp_info_sb_bconout                       ; CONOUT [3629]
            jp fn_hyp_info_sb_bnone                         ; LIST [3630]
            jp fn_hyp_info_sb_bnone                         ; PUNCH [3631]
            jp fn_hyp_info_sb_brdr                          ; READER [3632]
            jp fn_hyp_info_sb_bnone                         ; HOME [3633]
            jp fn_hyp_info_sb_bseld                         ; SELDSK [3634]
            jp fn_hyp_info_sb_bnone                         ; SETTRK [3635]
            jp fn_hyp_info_sb_bnone                         ; SETSEC [3636]
            jp fn_hyp_info_sb_bdma                          ; SETDMA [3637]
            jp fn_hyp_info_sb_bfail                         ; READ [3638]
            jp fn_hyp_info_sb_bfail                         ; WRITE [3639]
            jp fn_hyp_info_sb_blstst                        ; LISTST [3640]
            jp fn_hyp_info_sb_bsectr                        ; SECTRAN [3641]
fn_hyp_info_sb_bboot:		; Hyp.cls 3642
            ld c, 0                             ; the task ends [3643]
            jp fn_hyp_info_sb_start		; Hyp.cls 3644
fn_hyp_info_sb_bconst:		; Hyp.cls 3645
            di		; Hyp.cls 3646
            ld a, (63105)		; Hyp.cls 3647
            or a		; Hyp.cls 3648
            jr z, fn_hyp_info_sb_bc_n		; Hyp.cls 3649
            ld a, #FF		; Hyp.cls 3650
fn_hyp_info_sb_bc_n:		; Hyp.cls 3651
            ei		; Hyp.cls 3652
            ret		; Hyp.cls 3653
fn_hyp_info_sb_bconin:		; Hyp.cls 3654
            di		; Hyp.cls 3655
            call fn_hyp_info_sb_key		; Hyp.cls 3656
            ei		; Hyp.cls 3657
            ret		; Hyp.cls 3658
fn_hyp_info_sb_bconout:		; Hyp.cls 3659
            di		; Hyp.cls 3660
            ld e, c		; Hyp.cls 3661
            call fn_hyp_info_sb_putc		; Hyp.cls 3662
            ei		; Hyp.cls 3663
fn_hyp_info_sb_bnone:		; Hyp.cls 3664
            ret		; Hyp.cls 3665
fn_hyp_info_sb_brdr:		; Hyp.cls 3666
            ld a, #1A		; Hyp.cls 3667
            ret		; Hyp.cls 3668
fn_hyp_info_sb_bseld:		; Hyp.cls 3669
            ld hl, 0		; Hyp.cls 3670
            ret		; Hyp.cls 3671
fn_hyp_info_sb_bdma:		; Hyp.cls 3672
            ld d, b		; Hyp.cls 3673
            ld e, c		; Hyp.cls 3674
            ld c, 26		; Hyp.cls 3675
            jp fn_hyp_info_sb_start		; Hyp.cls 3676
fn_hyp_info_sb_bfail:		; Hyp.cls 3677
            ld a, 1		; Hyp.cls 3678
            ret		; Hyp.cls 3679
fn_hyp_info_sb_blstst:		; Hyp.cls 3680
            ld a, #FF		; Hyp.cls 3681
            ret		; Hyp.cls 3682
fn_hyp_info_sb_bsectr:		; Hyp.cls 3683
            ld h, b		; Hyp.cls 3684
            ld l, c		; Hyp.cls 3685
            ret		; Hyp.cls 3686
; a CPC data format disc's parameters (31) and allocation vector (27): 180 1K blocks, 64
; directory entries in the first two
fn_hyp_info_sb_dpbv:		; Hyp.cls 3689
            dw 36                               ; SPT: 128 byte records a track [3690]
            db 3, 7, 0                          ; BSH, BLM, EXM [3691]
            dw 179, 63                          ; DSM, DRM [3692]
            db #C0, 0                           ; AL0, AL1 [3693]
            dw 16, 0                            ; CKS, OFF [3694]
fn_hyp_info_sb_alvec:		; Hyp.cls 3695
            db #C0		; Hyp.cls 3696
            ds 22		; Hyp.cls 3697
; the start-up: the default FCBs (#005C, #006C) from the command tail (#0080), as the CCP
; makes them - "B:NAME.EXT", * as ?s - then the program at #0100
fn_hyp_info_sb_init:		; Hyp.cls 3700
            ld hl, #005C		; Hyp.cls 3701
            call fn_hyp_info_sb_iclr		; Hyp.cls 3702
            ld hl, #006C		; Hyp.cls 3703
            call fn_hyp_info_sb_iclr		; Hyp.cls 3704
            ld hl, #0081		; Hyp.cls 3705
            ld a, (#0080)		; Hyp.cls 3706
            ld b, a		; Hyp.cls 3707
            ld de, #005C		; Hyp.cls 3708
            call fn_hyp_info_sb_parse		; Hyp.cls 3709
            ld de, #006C		; Hyp.cls 3710
            call fn_hyp_info_sb_parse		; Hyp.cls 3711
            jp #0100		; Hyp.cls 3712
fn_hyp_info_sb_iclr:		; Hyp.cls 3713
            ld (hl), 0		; Hyp.cls 3714
            inc hl		; Hyp.cls 3715
            ld c, 11		; Hyp.cls 3716
fn_hyp_info_sb_ic_sp:		; Hyp.cls 3717
            ld (hl), ' '		; Hyp.cls 3718
            inc hl		; Hyp.cls 3719
            dec c		; Hyp.cls 3720
            jr nz, fn_hyp_info_sb_ic_sp		; Hyp.cls 3721
            ld c, 4		; Hyp.cls 3722
fn_hyp_info_sb_ic_z:		; Hyp.cls 3723
            ld (hl), 0		; Hyp.cls 3724
            inc hl		; Hyp.cls 3725
            dec c		; Hyp.cls 3726
            jr nz, fn_hyp_info_sb_ic_z		; Hyp.cls 3727
            ret		; Hyp.cls 3728
; sb_parse - HL = the tail, B = characters left; DE = an FCB: the next word into it
fn_hyp_info_sb_parse:		; Hyp.cls 3730
            ld a, b		; Hyp.cls 3731
            or a		; Hyp.cls 3732
            ret z		; Hyp.cls 3733
            ld a, (hl)		; Hyp.cls 3734
            cp ' '		; Hyp.cls 3735
            jr nz, fn_hyp_info_sb_p_word		; Hyp.cls 3736
            inc hl		; Hyp.cls 3737
            dec b		; Hyp.cls 3738
            jr fn_hyp_info_sb_parse		; Hyp.cls 3739
fn_hyp_info_sb_p_word:		; Hyp.cls 3740
            ld (fn_hyp_info_sb_pfcb), de		; Hyp.cls 3741
            ld a, b		; Hyp.cls 3742
            cp 2		; Hyp.cls 3743
            jr c, fn_hyp_info_sb_p_name		; Hyp.cls 3744
            inc hl		; Hyp.cls 3745
            ld a, (hl)		; Hyp.cls 3746
            dec hl		; Hyp.cls 3747
            cp ':'		; Hyp.cls 3748
            jr nz, fn_hyp_info_sb_p_name		; Hyp.cls 3749
            ld a, (hl)		; Hyp.cls 3750
            sub '@'		; Hyp.cls 3751
            ld (de), a                          ; its drive [3752]
            inc hl		; Hyp.cls 3753
            inc hl		; Hyp.cls 3754
            dec b		; Hyp.cls 3755
            dec b		; Hyp.cls 3756
fn_hyp_info_sb_p_name:		; Hyp.cls 3757
            inc de		; Hyp.cls 3758
            ld c, 8		; Hyp.cls 3759
            call fn_hyp_info_sb_pfield		; Hyp.cls 3760
            ld a, b		; Hyp.cls 3761
            or a		; Hyp.cls 3762
            ret z		; Hyp.cls 3763
            ld a, (hl)		; Hyp.cls 3764
            cp '.'		; Hyp.cls 3765
            jr nz, fn_hyp_info_sb_p_skip		; Hyp.cls 3766
            inc hl		; Hyp.cls 3767
            dec b		; Hyp.cls 3768
            ld de, (fn_hyp_info_sb_pfcb)		; Hyp.cls 3769
            ld a, e		; Hyp.cls 3770
            add a, 9		; Hyp.cls 3771
            ld e, a		; Hyp.cls 3772
            ld c, 3		; Hyp.cls 3773
            call fn_hyp_info_sb_pfield		; Hyp.cls 3774
fn_hyp_info_sb_p_skip:		; Hyp.cls 3775
            ld a, b                             ; the rest of the word [3776]
            or a		; Hyp.cls 3777
            ret z		; Hyp.cls 3778
            ld a, (hl)		; Hyp.cls 3779
            cp ' '		; Hyp.cls 3780
            ret z		; Hyp.cls 3781
            inc hl		; Hyp.cls 3782
            dec b		; Hyp.cls 3783
            jr fn_hyp_info_sb_p_skip		; Hyp.cls 3784
; sb_pfield - up to C characters into the field at DE, to a "." or a space; * fills it with ?
fn_hyp_info_sb_pfield:		; Hyp.cls 3786
            ld a, b		; Hyp.cls 3787
            or a		; Hyp.cls 3788
            ret z		; Hyp.cls 3789
            ld a, (hl)		; Hyp.cls 3790
            cp ' '		; Hyp.cls 3791
            ret z		; Hyp.cls 3792
            cp '.'		; Hyp.cls 3793
            ret z		; Hyp.cls 3794
            cp '*'		; Hyp.cls 3795
            jr z, fn_hyp_info_sb_pf_star		; Hyp.cls 3796
            inc c		; Hyp.cls 3797
            dec c		; Hyp.cls 3798
            jr z, fn_hyp_info_sb_pf_on                      ; (the field full: the extra left out) [3799]
            ld (de), a		; Hyp.cls 3800
            inc de		; Hyp.cls 3801
            dec c		; Hyp.cls 3802
fn_hyp_info_sb_pf_on:		; Hyp.cls 3803
            inc hl		; Hyp.cls 3804
            dec b		; Hyp.cls 3805
            jr fn_hyp_info_sb_pfield		; Hyp.cls 3806
fn_hyp_info_sb_pf_star:		; Hyp.cls 3807
            inc c		; Hyp.cls 3808
            dec c		; Hyp.cls 3809
            jr z, fn_hyp_info_sb_pf_on		; Hyp.cls 3810
            ld a, '?'		; Hyp.cls 3811
            ld (de), a		; Hyp.cls 3812
            inc de		; Hyp.cls 3813
            dec c		; Hyp.cls 3814
            jr fn_hyp_info_sb_pf_star		; Hyp.cls 3815
fn_hyp_info_sb_pfcb:    dw 0		; Hyp.cls 3816
fn_hyp_info_sb_end:		; Hyp.cls 3817
            ENT		; Hyp.cls 3818
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= 62208 - 61184, "the bank stubs must fit below FONT"		; Hyp.cls 3819
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= #340, "the stubs must leave a program's first stack (#F240-#F2FF) free"		; Hyp.cls 3820
    IFDEF NTC_MSXDOS		; Hyp.cls 3821
; The MSX's switch, both ways, in each bank's own page 3 below #FFFE (HISW): the mapper's pages
; change one port at a time, so the code doing it sits in the one page that changes last (hyp ->
; task) or not at all (task -> hyp). MSX-DOS 2 keeps #0038-#005B of the hypervisor's page 0 (its
; interrupt and slot code), so no #0044 glue there. Install copies this in and patches the
; immediates: the bank's own segments (pages 0-2) and the hypervisor's (msx_tpa).
; sb_hin: hyp -> task. Run maps the task's page 3 (out (#FF)), leaves ra / rclr / rhl in SWAP and
; jumps here: pages 0-2 to the task's, then sb_land.
; sb_hout: task -> hyp (the stubs' far call and interrupt): A and its carry into AF', pages 0-2
; to the hypervisor's, then its receiver msx_recv (Run's block) maps its page 3 and lands.
fn_hyp_info_hi_sw:		; Hyp.cls 3831
            DISP 65488		; Hyp.cls 3832
fn_hyp_info_sb_hin:		; Hyp.cls 3833
            ld a, 0                             ; (HISW + 1: the bank's page 0 segment) [3834]
            out (#FC), a		; Hyp.cls 3835
            ld a, 0                             ; (HISW + 5: page 1) [3836]
            out (#FD), a		; Hyp.cls 3837
            ld a, 0                             ; (HISW + 9: page 2) [3838]
            out (#FE), a		; Hyp.cls 3839
            ld a, (63185 + 2)		; Hyp.cls 3840
            ld e, a                             ; rclr -> E (for sb_land) [3841]
            ld hl, (63185 + 3)                 ; far-call result -> HL [3842]
            ld a, (63185 + 1)                  ; far-call result -> A [3843]
            jp fn_hyp_info_sb_land		; Hyp.cls 3844
fn_hyp_info_sb_hout:		; Hyp.cls 3845
            db #08                              ; ex af, af': A and the carry (far / interrupt) kept [3846]
            ld a, 0                             ; (HISW + 27: the hypervisor's page 0 segment) [3847]
            out (#FC), a		; Hyp.cls 3848
            ld a, 0                             ; (HISW + 31: page 1) [3849]
            out (#FD), a		; Hyp.cls 3850
            ld a, 0                             ; (HISW + 35: page 2) [3851]
            out (#FE), a		; Hyp.cls 3852
            jp msx_recv                         ; the hypervisor's pages 0-2: its receiver [3853]
fn_hyp_info_sb_hin_end:		; Hyp.cls 3854
            ENT		; Hyp.cls 3855
            ASSERT fn_hyp_info_sb_hout - fn_hyp_info_sb_hin == 25, "Install patches fn_hyp_info_sb_hin / fn_hyp_info_sb_hout at fixed offsets"		; Hyp.cls 3856
            ASSERT fn_hyp_info_sb_hin_end - fn_hyp_info_sb_hin <= #FFFE - 65488, "fn_hyp_info_sb_hin must fit below #FFFE"		; Hyp.cls 3857
fn_hyp_info_hi_swe:		; Hyp.cls 3858
    ENDIF		; Hyp.cls 3859
    IFDEF NTC_MSXDOS		; Hyp.cls 4477
; zxn: the SD card's code (sd_*: in FileShut's block, main RAM - this page code is full) reaches
; this block's names through these (a name with no colon is sjasmplus's, not the block's own)
@g_fl_peek: EQU asm_1_3930_n_fl_peek		; Hyp.cls 4480
@g_fl_poke: EQU asm_1_3930_n_fl_poke		; Hyp.cls 4481
@g_fl_toslot: EQU asm_1_3930_n_fl_toslot		; Hyp.cls 4482
@g_fl_fromslot: EQU asm_1_3930_n_fl_fromslot		; Hyp.cls 4483
@g_fl_ok: EQU asm_1_3930_n_fl_ok		; Hyp.cls 4484
@g_fp_done: EQU asm_1_3930_n_fp_done		; Hyp.cls 4485
@g_fp_sp: EQU asm_1_3930_n_fp_sp		; Hyp.cls 4486
@g_fl_done: EQU asm_1_3930_n_fl_done		; Hyp.cls 4487
@g_fl_srch: EQU asm_1_3930_n_fl_srch		; Hyp.cls 4488
@g_fl_uc_back: EQU asm_1_3930_n_fl_uc_back		; Hyp.cls 4489
@g_fl_uc_get: EQU asm_1_3930_n_fl_uc_get		; Hyp.cls 4490
@g_fl_inopen_a: EQU asm_1_3930_n_fl_inopen_a		; Hyp.cls 4491
@g_fl_rdrec_a: EQU asm_1_3930_n_fl_rdrec_a		; Hyp.cls 4492
@g_fl_rdrec: EQU asm_1_3930_n_fl_rdrec		; Hyp.cls 4493
@g_fl_bufa: dw var_hyp_filecall_buf                ; (where {buf} is: a dw, not an EQU - an EQU to a variable lags a pass) [4494]
@g_fl_arec: EQU asm_1_3930_n_fl_arec		; Hyp.cls 4495
@g_fl_aoff: EQU asm_1_3930_n_fl_aoff		; Hyp.cls 4496
@g_fl_aleft: EQU asm_1_3930_n_fl_aleft		; Hyp.cls 4497
@g_fl_inclose_a: EQU asm_1_3930_n_fl_inclose_a		; Hyp.cls 4498
@g_fl_arc_dir: EQU asm_1_3930_n_fl_arc_dir		; Hyp.cls 4499
@g_fl_mapa: EQU asm_1_3930_n_fl_mapa		; Hyp.cls 4500
@g_fl_name: EQU asm_1_3930_n_fl_name		; Hyp.cls 4501
@g_fl_n: EQU asm_1_3930_n_fl_n		; Hyp.cls 4502
@g_fl_cn: EQU asm_1_3930_n_fl_cn		; Hyp.cls 4503
@g_fl_cnt: EQU asm_1_3930_n_fl_cnt		; Hyp.cls 4504
@g_fl_at: EQU asm_1_3930_n_fl_at		; Hyp.cls 4505
@g_fl_res: EQU asm_1_3930_n_fl_res		; Hyp.cls 4506
@g_fl_slot: EQU asm_1_3930_n_fl_slot		; Hyp.cls 4507
@g_fl_outfcb: EQU asm_1_3930_n_fl_outfcb		; Hyp.cls 4508
@g_fl_outrec: EQU asm_1_3930_n_fl_outrec		; Hyp.cls 4509
@g_fl_yes: EQU asm_1_3930_n_fl_yes		; Hyp.cls 4510
@g_fl_sdf: EQU asm_1_3930_n_fl_sdf		; Hyp.cls 4511
@g_fl_exv: EQU asm_1_3930_n_fl_exv		; Hyp.cls 4512
@g_fl_cjf: EQU asm_1_3930_n_fl_cjf		; Hyp.cls 4513
@g_fl_name_s: EQU asm_1_3930_n_fl_name_s		; Hyp.cls 4514
@g_fl_new_s: EQU asm_1_3930_n_fl_new_s		; Hyp.cls 4515
@g_fl_inname: EQU asm_1_3930_n_fl_inname		; Hyp.cls 4516
@g_FL_UB: EQU asm_1_3930_n_FL_UB		; Hyp.cls 4517
@g_FL_MAP: EQU asm_1_3930_n_FL_MAP		; Hyp.cls 4518
@g_FL_EXK: EQU asm_1_3930_n_FL_EXK		; Hyp.cls 4519
@g_FL_CMAX: EQU asm_1_3930_n_FL_CMAX		; Hyp.cls 4520
    ENDIF		; Hyp.cls 4521
; ---- the page code: in the hypervisor's page (window data), called with it in the window
asm_1_3930_n_fp_start:		; Hyp.cls 4523
            ASSERT asm_1_3930_n_fp_start >= #5300, "FileCall's page code: after the disc buffers and the font"		; Hyp.cls 4524
asm_1_3930_n_fp_go:		; Hyp.cls 4525
            ld (asm_1_3930_n_fp_sp), sp		; Hyp.cls 4526
            ld a, (var_hyp_filecall_f)		; Hyp.cls 4527
            cp 15		; Hyp.cls 4528
            jp z, asm_1_3930_n_fl_open		; Hyp.cls 4529
            cp 16		; Hyp.cls 4530
            jp z, asm_1_3930_n_fl_close		; Hyp.cls 4531
            cp 19		; Hyp.cls 4532
            jp z, asm_1_3930_n_fl_del		; Hyp.cls 4533
            cp 23		; Hyp.cls 4534
            jp z, asm_1_3930_n_fl_ren		; Hyp.cls 4535
            cp 20		; Hyp.cls 4536
            jp z, asm_1_3930_n_fl_rdseq		; Hyp.cls 4537
            cp 33		; Hyp.cls 4538
            jp z, asm_1_3930_n_fl_rdran		; Hyp.cls 4539
            cp 21		; Hyp.cls 4540
            jp z, asm_1_3930_n_fl_write		; Hyp.cls 4541
            cp 34		; Hyp.cls 4542
            jp z, asm_1_3930_n_fl_write		; Hyp.cls 4543
            cp 22		; Hyp.cls 4544
            jp z, asm_1_3930_n_fl_make		; Hyp.cls 4545
            cp 17		; Hyp.cls 4546
            jp z, asm_1_3930_n_fl_srch1		; Hyp.cls 4547
            cp 18		; Hyp.cls 4548
            jp z, asm_1_3930_n_fl_srch		; Hyp.cls 4549
            cp 35		; Hyp.cls 4550
            jp z, asm_1_3930_n_fl_size		; Hyp.cls 4551
            cp 36		; Hyp.cls 4552
            jp z, asm_1_3930_n_fl_setran		; Hyp.cls 4553
            cp 100		; Hyp.cls 4554
            jp z, asm_1_3930_n_fl_hopen		; Hyp.cls 4555
            cp 101		; Hyp.cls 4556
            jp z, asm_1_3930_n_fl_hread		; Hyp.cls 4557
            cp 102		; Hyp.cls 4558
            jp z, asm_1_3930_n_fl_hclose		; Hyp.cls 4559
            cp 103		; Hyp.cls 4560
            jp z, asm_1_3930_n_fl_hload		; Hyp.cls 4561
            cp 30		; Hyp.cls 4562
            jp z, asm_1_3930_n_fl_unicall		; Hyp.cls 4563
            jp asm_1_3930_n_fp_done		; Hyp.cls 4564
; ---- the hypervisor's own reading (RUN, DIR, CD): 100 open the file named at fcb (dma
; characters, main RAM); 101 read dma bytes (128 at most) to buf: how many; 102 close; 103 the
; rest of it into the slot (setting) from address dma, fcb bytes at most: how many. Not while
; a slot reads a file (255)
asm_1_3930_n_fl_hopen:		; Hyp.cls 4569
            ld a, (var_hyp_fin)		; Hyp.cls 4570
            or a		; Hyp.cls 4571
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4572
            ld de, asm_1_3930_n_fl_name_s + 1		; Hyp.cls 4573
            ld hl, (var_hyp_filecall_fcb)          ; a name with no drive: the hypervisor's drive's path first [4574]
            ld bc, (var_hyp_filecall_dma)          ; when it has one (UniDOS: CD IDE: ...) [4575]
            ld a, ':'		; Hyp.cls 4576
            cpir		; Hyp.cls 4577
            jr z, asm_1_3930_n_fl_ho_nm		; Hyp.cls 4578
            ld a, (var_hyp_hdr)		; Hyp.cls 4579
            call asm_1_3930_n_fl_pfxm		; Hyp.cls 4580
asm_1_3930_n_fl_ho_nm:		; Hyp.cls 4581
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4582
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 4583
            ldir		; Hyp.cls 4584
            call asm_1_3930_n_fl_nlen		; Hyp.cls 4585
            call asm_1_3930_n_fl_inopen		; Hyp.cls 4586
            jr c, asm_1_3930_n_fl_ho_ok		; Hyp.cls 4587
            ld hl, asm_1_3930_n_fl_name_s        ; NAME.CYB not there: with UniDOS NAME.COM instead (RUN - a [4588]
            ld e, (hl)              ; .COM with no entry: UniDOS reads a file with no header to [4589]
            ld d, 0                 ; its real end) [4590]
            add hl, de		; Hyp.cls 4591
            ld a, (hl)		; Hyp.cls 4592
            cp 'B'		; Hyp.cls 4593
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4594
            ld (hl), 'M'		; Hyp.cls 4595
            dec hl		; Hyp.cls 4596
            ld a, (hl)		; Hyp.cls 4597
            cp 'Y'		; Hyp.cls 4598
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4599
            ld (hl), 'O'		; Hyp.cls 4600
    IFNDEF NTC_MSXDOS		; Hyp.cls 4601
            call asm_1_3930_n_fl_uni		; Hyp.cls 4602
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4603
    ENDIF		; Hyp.cls 4604
            call asm_1_3930_n_fl_inopen		; Hyp.cls 4605
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4606
            ld hl, (var_hyp_filecall_fcb)          ; (the caller's name too: NAME.COM) [4607]
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 4608
            add hl, bc		; Hyp.cls 4609
            dec hl		; Hyp.cls 4610
            ld (hl), 'M'		; Hyp.cls 4611
            dec hl		; Hyp.cls 4612
            ld (hl), 'O'		; Hyp.cls 4613
asm_1_3930_n_fl_ho_ok:		; Hyp.cls 4614
            ld a, 99                ; (99: the hypervisor's) [4615]
            ld (var_hyp_fin), a		; Hyp.cls 4616
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4617
asm_1_3930_n_fl_hread:		; Hyp.cls 4618
            ld a, (var_hyp_filecall_dma)		; Hyp.cls 4619
            ld (asm_1_3930_n_fl_n), a		; Hyp.cls 4620
            call asm_1_3930_n_fl_rdrec		; Hyp.cls 4621
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 4622
            jp asm_1_3930_n_fp_done		; Hyp.cls 4623
asm_1_3930_n_fl_hclose:		; Hyp.cls 4624
            ld a, (var_hyp_fin)		; Hyp.cls 4625
            cp 99		; Hyp.cls 4626
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4627
            call asm_1_3930_n_fl_inclose		; Hyp.cls 4628
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4629
asm_1_3930_n_fl_hload:		; Hyp.cls 4630
            ld hl, 0		; Hyp.cls 4631
            ld (asm_1_3930_n_fl_cnt), hl		; Hyp.cls 4632
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 4633
            ld (asm_1_3930_n_fl_at), hl		; Hyp.cls 4634
asm_1_3930_n_fl_hl_lp:		; Hyp.cls 4635
            ld hl, (var_hyp_filecall_fcb)          ; what is left to load (fcb bytes at most) [4636]
            ld de, (asm_1_3930_n_fl_cnt)		; Hyp.cls 4637
            or a		; Hyp.cls 4638
            sbc hl, de		; Hyp.cls 4639
            jr z, asm_1_3930_n_fl_hl_end		; Hyp.cls 4640
            ld a, h		; Hyp.cls 4641
            or a		; Hyp.cls 4642
            ld a, 128		; Hyp.cls 4643
            jr nz, asm_1_3930_n_fl_hl_n		; Hyp.cls 4644
            ld a, l		; Hyp.cls 4645
            cp 128		; Hyp.cls 4646
            jr c, asm_1_3930_n_fl_hl_n		; Hyp.cls 4647
            ld a, 128		; Hyp.cls 4648
asm_1_3930_n_fl_hl_n:		; Hyp.cls 4649
            ld (asm_1_3930_n_fl_n), a		; Hyp.cls 4650
            ld (asm_1_3930_n_fl_want), a		; Hyp.cls 4651
            call asm_1_3930_n_fl_rdrec           ; a record's worth into buf [4652]
            jr z, asm_1_3930_n_fl_hl_end		; Hyp.cls 4653
            ld b, a		; Hyp.cls 4654
            ld (asm_1_3930_n_fl_want + 1), a		; Hyp.cls 4655
            ld hl, (asm_1_3930_n_fl_cnt)		; Hyp.cls 4656
            ld e, a		; Hyp.cls 4657
            ld d, 0		; Hyp.cls 4658
            add hl, de		; Hyp.cls 4659
            ld (asm_1_3930_n_fl_cnt), hl		; Hyp.cls 4660
            ld hl, (asm_1_3930_n_fl_at)		; Hyp.cls 4661
            ld c, b		; Hyp.cls 4662
            ld b, 0		; Hyp.cls 4663
            call asm_1_3930_n_fl_fits		; Hyp.cls 4664
            jr c, asm_1_3930_n_fl_hl_slow		; Hyp.cls 4665
            push bc		; Hyp.cls 4666
            ld de, (var_hyp_filecall_buf)          ; in one page: one ldir [4667]
            call asm_1_3930_n_fl_toslot		; Hyp.cls 4668
            pop bc		; Hyp.cls 4669
            ld hl, (asm_1_3930_n_fl_at)		; Hyp.cls 4670
            add hl, bc		; Hyp.cls 4671
            jr asm_1_3930_n_fl_hl_put		; Hyp.cls 4672
asm_1_3930_n_fl_hl_slow:		; Hyp.cls 4673
            ld b, c		; Hyp.cls 4674
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4675
asm_1_3930_n_fl_hl_cp:		; Hyp.cls 4676
            ld a, (de)              ; into the slot [4677]
            call asm_1_3930_n_fl_poke		; Hyp.cls 4678
            inc hl		; Hyp.cls 4679
            inc de		; Hyp.cls 4680
            djnz asm_1_3930_n_fl_hl_cp		; Hyp.cls 4681
asm_1_3930_n_fl_hl_put:		; Hyp.cls 4682
            ld (asm_1_3930_n_fl_at), hl		; Hyp.cls 4683
            ld a, (asm_1_3930_n_fl_want)		; Hyp.cls 4684
            ld b, a		; Hyp.cls 4685
            ld a, (asm_1_3930_n_fl_want + 1)		; Hyp.cls 4686
            cp b		; Hyp.cls 4687
            jr z, asm_1_3930_n_fl_hl_lp          ; a whole one: on [4688]
asm_1_3930_n_fl_hl_end:		; Hyp.cls 4689
            ld hl, (asm_1_3930_n_fl_cnt)		; Hyp.cls 4690
            ld (asm_1_3930_n_fl_res16), hl		; Hyp.cls 4691
            ld a, 1		; Hyp.cls 4692
            ld (asm_1_3930_n_fl_r16), a		; Hyp.cls 4693
            jp asm_1_3930_n_fp_done		; Hyp.cls 4694
; ---- 15: open (to read)
asm_1_3930_n_fl_open:		; Hyp.cls 4696
            ld a, (var_hyp_fin)		; Hyp.cls 4697
            or a		; Hyp.cls 4698
            jr z, asm_1_3930_n_fl_op_new		; Hyp.cls 4699
            ld b, a		; Hyp.cls 4700
            ld a, (asm_1_3930_n_fl_slot)		; Hyp.cls 4701
            cp b		; Hyp.cls 4702
            jp nz, asm_1_3930_n_fp_done          ; another slot's being read [4703]
            call asm_1_3930_n_fl_inclose         ; this slot's: CP/M needs no close after reading - this open [4704]
asm_1_3930_n_fl_op_new:                          ; replaces it (Exists opens and leaves it) [4705]
            call asm_1_3930_n_fl_name		; Hyp.cls 4706
            call asm_1_3930_n_fl_inopen		; Hyp.cls 4707
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4708
            ld hl, asm_1_3930_n_fl_name_s        ; kept, to open it again (33 going back) [4709]
            ld de, asm_1_3930_n_fl_inname		; Hyp.cls 4710
            ld bc, asm_1_3930_n_FL_NL		; Hyp.cls 4711
            ldir		; Hyp.cls 4712
            ld a, (asm_1_3930_n_fl_slot)		; Hyp.cls 4713
            ld (var_hyp_fin), a		; Hyp.cls 4714
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4715
            ld (asm_1_3930_n_fl_infcb), hl		; Hyp.cls 4716
            ld a, 1		; Hyp.cls 4717
            ld (asm_1_3930_n_fl_infcb + 2), a		; Hyp.cls 4718
            ld hl, 0		; Hyp.cls 4719
            ld (asm_1_3930_n_fl_inrec), hl		; Hyp.cls 4720
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4721
; ---- 22: make (a new file, to write)
asm_1_3930_n_fl_make:		; Hyp.cls 4723
    IFDEF NTC_MSXDOS		; Hyp.cls 4724
            jp sd_h_make            ; zxn: the SD card's (the boot archive is read only: 255) [4725]
    ENDIF		; Hyp.cls 4726
            ld a, (var_hyp_fout)		; Hyp.cls 4727
            or a		; Hyp.cls 4728
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4729
            call asm_1_3930_n_fl_name		; Hyp.cls 4730
            call asm_1_3930_n_fl_plain		; Hyp.cls 4731
            ld hl, asm_1_3930_n_fl_name_s + 1		; Hyp.cls 4732
            ld a, (asm_1_3930_n_fl_name_s)		; Hyp.cls 4733
            ld b, a		; Hyp.cls 4734
            ld de, #4800		; Hyp.cls 4735
            call #BC8C              ; CAS OUT OPEN [4736]
            di		; Hyp.cls 4737
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4738
            ld a, (asm_1_3930_n_fl_slot)		; Hyp.cls 4739
            ld (var_hyp_fout), a		; Hyp.cls 4740
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4741
            ld (asm_1_3930_n_fl_outfcb), hl		; Hyp.cls 4742
            ld a, 1		; Hyp.cls 4743
            ld (asm_1_3930_n_fl_outfcb + 2), a		; Hyp.cls 4744
            ld hl, 0		; Hyp.cls 4745
            ld (asm_1_3930_n_fl_outrec), hl		; Hyp.cls 4746
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4747
; ---- 16: close
asm_1_3930_n_fl_close:		; Hyp.cls 4749
            call asm_1_3930_n_fl_isin		; Hyp.cls 4750
            jr nz, asm_1_3930_n_fl_cl_out		; Hyp.cls 4751
            call asm_1_3930_n_fl_inclose		; Hyp.cls 4752
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4753
asm_1_3930_n_fl_cl_out:		; Hyp.cls 4754
            call asm_1_3930_n_fl_isout		; Hyp.cls 4755
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4756
            xor a		; Hyp.cls 4757
            ld (var_hyp_fout), a		; Hyp.cls 4758
    IFDEF NTC_MSXDOS		; Hyp.cls 4759
            jp sd_h_clout		; Hyp.cls 4760
    ELSE		; Hyp.cls 4761
            call asm_1_3930_n_fl_plain		; Hyp.cls 4762
            call #BC8F              ; CAS OUT CLOSE [4763]
            di		; Hyp.cls 4764
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4765
    ENDIF		; Hyp.cls 4766
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4767
; ---- 19: delete (|ERA, "name")
asm_1_3930_n_fl_del:		; Hyp.cls 4769
            call asm_1_3930_n_fl_name		; Hyp.cls 4770
    IFDEF NTC_MSXDOS		; Hyp.cls 4771
            jp sd_h_del             ; zxn: the SD card's (the boot archive is read only: 255) [4772]
    ENDIF		; Hyp.cls 4773
            call asm_1_3930_n_fl_plain		; Hyp.cls 4774
            ld hl, asm_1_3930_n_fl_name_s + 1		; Hyp.cls 4775
            ld (asm_1_3930_n_fl_desc + 1), hl		; Hyp.cls 4776
            ld a, (asm_1_3930_n_fl_name_s)		; Hyp.cls 4777
            ld (asm_1_3930_n_fl_desc), a		; Hyp.cls 4778
            ld hl, asm_1_3930_n_fl_yes           ; (UniDOS asks before it deletes a folder - all it holds too -, [4779]
            ld a, (hl)              ; a read-only or a hidden file: KM WAIT CHAR, its text unseen, [4780]
            ld (hl), 0              ; the VDU off. KM CHAR RETURN: the answer waiting for it - N, [4781]
            or a                    ; so a CP/M program's delete never takes a folder; Y only after [4782]
            ld a, 'N'               ; BDOS 30 op 8, RMDIR's, for its empty folder) [4783]
            jr z, asm_1_3930_n_fl_del_n		; Hyp.cls 4784
            ld a, 'Y'		; Hyp.cls 4785
asm_1_3930_n_fl_del_n:		; Hyp.cls 4786
            call #BB0C		; Hyp.cls 4787
            ld hl, asm_1_3930_n_fl_era           ; KL FIND COMMAND; KM READ CHAR after [4788]
            call #BCD4              ; takes the answer back when nothing asked [4789]
            di		; Hyp.cls 4790
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4791
            ld ix, asm_1_3930_n_fl_par		; Hyp.cls 4792
            ld a, 1                 ; one parameter: the string [4793]
            call #001B              ; KL FAR PCALL [4794]
            call #BB09              ; KM READ CHAR (interrupts: off again in fl_done) [4795]
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4796
; ---- 23: rename (the disc ROM's |REN, "new", "old"): the old name at FCB 0-11, the new
; at 16-27 (its drive 0: the old one's)
asm_1_3930_n_fl_ren:		; Hyp.cls 4799
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4800
            call asm_1_3930_n_fl_peek		; Hyp.cls 4801
            ld (asm_1_3930_n_fl_dfl), a		; Hyp.cls 4802
            ld de, 16		; Hyp.cls 4803
            add hl, de		; Hyp.cls 4804
            call asm_1_3930_n_fl_namehl          ; the new name [4805]
            xor a		; Hyp.cls 4806
            ld (asm_1_3930_n_fl_dfl), a		; Hyp.cls 4807
            ld hl, asm_1_3930_n_fl_name_s		; Hyp.cls 4808
            ld de, asm_1_3930_n_fl_new_s		; Hyp.cls 4809
            ld bc, asm_1_3930_n_FL_NL		; Hyp.cls 4810
            ldir		; Hyp.cls 4811
            call asm_1_3930_n_fl_name            ; the old one [4812]
    IFDEF NTC_MSXDOS		; Hyp.cls 4813
            jp sd_h_ren             ; zxn: the SD card's (the boot archive is read only: 255) [4814]
    ENDIF		; Hyp.cls 4815
            call asm_1_3930_n_fl_plain		; Hyp.cls 4816
            ld hl, asm_1_3930_n_fl_name_s + 1		; Hyp.cls 4817
            ld (asm_1_3930_n_fl_desc + 1), hl		; Hyp.cls 4818
            ld a, (asm_1_3930_n_fl_name_s)		; Hyp.cls 4819
            ld (asm_1_3930_n_fl_desc), a		; Hyp.cls 4820
            ld hl, asm_1_3930_n_fl_new_s + 1		; Hyp.cls 4821
            ld (asm_1_3930_n_fl_desc2 + 1), hl		; Hyp.cls 4822
            ld a, (asm_1_3930_n_fl_new_s)		; Hyp.cls 4823
            ld (asm_1_3930_n_fl_desc2), a		; Hyp.cls 4824
            ld hl, asm_1_3930_n_fl_rencmd		; Hyp.cls 4825
            call #BCD4              ; KL FIND COMMAND [4826]
            di		; Hyp.cls 4827
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4828
            ld ix, asm_1_3930_n_fl_par2          ; IX+0: the last parameter (the old name), IX+2: the new [4829]
            ld a, 2		; Hyp.cls 4830
            call #001B              ; KL FAR PCALL [4831]
            jp asm_1_3930_n_fl_ok              ; (interrupts: off again in fl_done) [4832]
; ---- 33: read record r0-r1: on to it (from the start again if it is behind)
asm_1_3930_n_fl_rdran:		; Hyp.cls 4834
            call asm_1_3930_n_fl_isin		; Hyp.cls 4835
            jp nz, asm_1_3930_n_fl_rdout		; Hyp.cls 4836
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4837
            ld de, 33		; Hyp.cls 4838
            add hl, de		; Hyp.cls 4839
            call asm_1_3930_n_fl_peek		; Hyp.cls 4840
            ld e, a		; Hyp.cls 4841
            inc hl		; Hyp.cls 4842
            call asm_1_3930_n_fl_peek		; Hyp.cls 4843
            ld d, a		; Hyp.cls 4844
            ld (asm_1_3930_n_fl_want), de		; Hyp.cls 4845
            ld hl, (asm_1_3930_n_fl_inrec)		; Hyp.cls 4846
            or a		; Hyp.cls 4847
            sbc hl, de		; Hyp.cls 4848
            jr c, asm_1_3930_n_fl_rr_on		; Hyp.cls 4849
            jr z, asm_1_3930_n_fl_rr_on		; Hyp.cls 4850
            call asm_1_3930_n_fl_inclose         ; behind: open it again [4851]
            ld hl, asm_1_3930_n_fl_inname		; Hyp.cls 4852
            ld de, asm_1_3930_n_fl_name_s		; Hyp.cls 4853
            ld bc, asm_1_3930_n_FL_NL		; Hyp.cls 4854
            ldir		; Hyp.cls 4855
            call asm_1_3930_n_fl_inopen		; Hyp.cls 4856
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4857
            ld a, (asm_1_3930_n_fl_slot)		; Hyp.cls 4858
            ld (var_hyp_fin), a		; Hyp.cls 4859
            ld hl, 0		; Hyp.cls 4860
            ld (asm_1_3930_n_fl_inrec), hl		; Hyp.cls 4861
asm_1_3930_n_fl_rr_on:		; Hyp.cls 4862
            ld hl, (asm_1_3930_n_fl_inrec)		; Hyp.cls 4863
            ld de, (asm_1_3930_n_fl_want)		; Hyp.cls 4864
            or a		; Hyp.cls 4865
            sbc hl, de		; Hyp.cls 4866
            jr nc, asm_1_3930_n_fl_rdseq		; Hyp.cls 4867
            call asm_1_3930_n_fl_rdrec		; Hyp.cls 4868
            jp z, asm_1_3930_n_fl_eof		; Hyp.cls 4869
            ld hl, (asm_1_3930_n_fl_inrec)		; Hyp.cls 4870
            inc hl		; Hyp.cls 4871
            ld (asm_1_3930_n_fl_inrec), hl		; Hyp.cls 4872
            jr asm_1_3930_n_fl_rr_on		; Hyp.cls 4873
; ---- 20: read the next record
asm_1_3930_n_fl_rdseq:		; Hyp.cls 4875
            call asm_1_3930_n_fl_isin		; Hyp.cls 4876
            jr nz, asm_1_3930_n_fl_rdout		; Hyp.cls 4877
            call asm_1_3930_n_fl_rdrec		; Hyp.cls 4878
            jr z, asm_1_3930_n_fl_eof		; Hyp.cls 4879
            ex de, hl		; Hyp.cls 4880
            ld hl, (asm_1_3930_n_fl_inrec)		; Hyp.cls 4881
            inc hl		; Hyp.cls 4882
            ld (asm_1_3930_n_fl_inrec), hl		; Hyp.cls 4883
            ex de, hl		; Hyp.cls 4884
            ld b, a                 ; the record padded with #1A [4885]
            ld a, 128		; Hyp.cls 4886
            sub b		; Hyp.cls 4887
            jr z, asm_1_3930_n_fl_rd_put		; Hyp.cls 4888
            ld b, a		; Hyp.cls 4889
            ld a, #1A		; Hyp.cls 4890
asm_1_3930_n_fl_rd_pad:		; Hyp.cls 4891
            ld (hl), a		; Hyp.cls 4892
            inc hl		; Hyp.cls 4893
            djnz asm_1_3930_n_fl_rd_pad		; Hyp.cls 4894
asm_1_3930_n_fl_rd_put:		; Hyp.cls 4895
            ld hl, (var_hyp_filecall_dma)          ; into the slot's DMA: in one page, one ldir [4896]
            ld bc, 128		; Hyp.cls 4897
            call asm_1_3930_n_fl_fits		; Hyp.cls 4898
            jr c, asm_1_3930_n_fl_rd_slow		; Hyp.cls 4899
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4900
            call asm_1_3930_n_fl_toslot		; Hyp.cls 4901
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4902
asm_1_3930_n_fl_rd_slow:                         ; (across two pages: a byte at a time) [4903]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 4904
            ld de, (var_hyp_filecall_dma)		; Hyp.cls 4905
            ld b, 128		; Hyp.cls 4906
asm_1_3930_n_fl_rd_cp:		; Hyp.cls 4907
            ld a, (hl)		; Hyp.cls 4908
            ex de, hl		; Hyp.cls 4909
            call asm_1_3930_n_fl_poke		; Hyp.cls 4910
            ex de, hl		; Hyp.cls 4911
            inc hl		; Hyp.cls 4912
            inc de		; Hyp.cls 4913
            djnz asm_1_3930_n_fl_rd_cp		; Hyp.cls 4914
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4915
asm_1_3930_n_fl_rdout:		; Hyp.cls 4916
            call asm_1_3930_n_fl_isout           ; a file being written: nothing to read back [4917]
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4918
asm_1_3930_n_fl_eof:		; Hyp.cls 4919
            ld a, 1		; Hyp.cls 4920
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 4921
            jp asm_1_3930_n_fp_done		; Hyp.cls 4922
; ---- 21 / 34: write the next record
asm_1_3930_n_fl_write:		; Hyp.cls 4924
            call asm_1_3930_n_fl_isout		; Hyp.cls 4925
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4926
            ld hl, (var_hyp_filecall_dma)          ; the slot's DMA into buf [4927]
            ld bc, 128		; Hyp.cls 4928
            call asm_1_3930_n_fl_fits		; Hyp.cls 4929
            jr c, asm_1_3930_n_fl_wr_slow		; Hyp.cls 4930
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4931
            call asm_1_3930_n_fl_fromslot		; Hyp.cls 4932
            jr asm_1_3930_n_fl_wr_got		; Hyp.cls 4933
asm_1_3930_n_fl_wr_slow:		; Hyp.cls 4934
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4935
            ld b, 128		; Hyp.cls 4936
asm_1_3930_n_fl_wr_cp:		; Hyp.cls 4937
            call asm_1_3930_n_fl_peek		; Hyp.cls 4938
            ld (de), a		; Hyp.cls 4939
            inc hl		; Hyp.cls 4940
            inc de		; Hyp.cls 4941
            djnz asm_1_3930_n_fl_wr_cp		; Hyp.cls 4942
asm_1_3930_n_fl_wr_got:		; Hyp.cls 4943
    IFDEF NTC_MSXDOS		; Hyp.cls 4944
            jp sd_h_write           ; zxn: buf to the SD card's file [4945]
    ENDIF		; Hyp.cls 4946
            call asm_1_3930_n_fl_plain		; Hyp.cls 4947
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 4948
            ld b, 128		; Hyp.cls 4949
asm_1_3930_n_fl_wr_lp:		; Hyp.cls 4950
            ld a, (hl)		; Hyp.cls 4951
            push bc		; Hyp.cls 4952
            push hl		; Hyp.cls 4953
            call #BC95              ; CAS OUT CHAR [4954]
            di		; Hyp.cls 4955
            pop hl		; Hyp.cls 4956
            pop bc		; Hyp.cls 4957
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 4958
            inc hl		; Hyp.cls 4959
            djnz asm_1_3930_n_fl_wr_lp		; Hyp.cls 4960
            ld hl, (asm_1_3930_n_fl_outrec)		; Hyp.cls 4961
            inc hl		; Hyp.cls 4962
            ld (asm_1_3930_n_fl_outrec), hl		; Hyp.cls 4963
            jp asm_1_3930_n_fl_ok		; Hyp.cls 4964
; ---- 35: the file's size in records (r0-r2): counted, reading it through. The file this slot
; is reading is opened again after, at its record; another slot's being read: 255
asm_1_3930_n_fl_size:		; Hyp.cls 4967
            ld a, (var_hyp_fin)		; Hyp.cls 4968
            or a		; Hyp.cls 4969
            jr z, asm_1_3930_n_fl_sz_free		; Hyp.cls 4970
            ld b, a		; Hyp.cls 4971
            ld a, (asm_1_3930_n_fl_slot)		; Hyp.cls 4972
            cp b		; Hyp.cls 4973
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 4974
            call asm_1_3930_n_fl_inclose		; Hyp.cls 4975
            ld a, 1		; Hyp.cls 4976
asm_1_3930_n_fl_sz_free:		; Hyp.cls 4977
            ld (asm_1_3930_n_fl_had), a		; Hyp.cls 4978
            call asm_1_3930_n_fl_name		; Hyp.cls 4979
            call asm_1_3930_n_fl_inopen		; Hyp.cls 4980
            jr nc, asm_1_3930_n_fl_sz_back		; Hyp.cls 4981
            ld hl, 0		; Hyp.cls 4982
            ld (asm_1_3930_n_fl_cnt), hl		; Hyp.cls 4983
asm_1_3930_n_fl_sz_lp:		; Hyp.cls 4984
            call asm_1_3930_n_fl_rdrec		; Hyp.cls 4985
            jr z, asm_1_3930_n_fl_sz_end		; Hyp.cls 4986
            ld hl, (asm_1_3930_n_fl_cnt)		; Hyp.cls 4987
            inc hl		; Hyp.cls 4988
            ld (asm_1_3930_n_fl_cnt), hl		; Hyp.cls 4989
            cp 128		; Hyp.cls 4990
            jr z, asm_1_3930_n_fl_sz_lp		; Hyp.cls 4991
asm_1_3930_n_fl_sz_end:		; Hyp.cls 4992
            call asm_1_3930_n_fl_inclose		; Hyp.cls 4993
            ld hl, (asm_1_3930_n_fl_cnt)		; Hyp.cls 4994
            call asm_1_3930_n_fl_ranput		; Hyp.cls 4995
            xor a		; Hyp.cls 4996
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 4997
asm_1_3930_n_fl_sz_back:		; Hyp.cls 4998
            ld a, (asm_1_3930_n_fl_had)		; Hyp.cls 4999
            or a		; Hyp.cls 5000
            jp z, asm_1_3930_n_fp_done		; Hyp.cls 5001
            ld hl, asm_1_3930_n_fl_inname        ; the slot's read file again, on to its record [5002]
            ld de, asm_1_3930_n_fl_name_s		; Hyp.cls 5003
            ld bc, asm_1_3930_n_FL_NL		; Hyp.cls 5004
            ldir		; Hyp.cls 5005
            call asm_1_3930_n_fl_inopen		; Hyp.cls 5006
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 5007
            ld a, (asm_1_3930_n_fl_slot)		; Hyp.cls 5008
            ld (var_hyp_fin), a		; Hyp.cls 5009
            ld hl, (asm_1_3930_n_fl_inrec)		; Hyp.cls 5010
asm_1_3930_n_fl_sz_skip:		; Hyp.cls 5011
            ld a, h		; Hyp.cls 5012
            or l		; Hyp.cls 5013
            jp z, asm_1_3930_n_fp_done		; Hyp.cls 5014
            push hl		; Hyp.cls 5015
            call asm_1_3930_n_fl_rdrec		; Hyp.cls 5016
            pop hl		; Hyp.cls 5017
            dec hl		; Hyp.cls 5018
            jr asm_1_3930_n_fl_sz_skip		; Hyp.cls 5019
    IFDEF NTC_MSXDOS		; Hyp.cls 5020
; zxn: #5B00-#5CFF kept as scratch - the 48K ROM and the DOS keep their system variables there
; (BANKM #5B5C, BANK678 #5B67; the interrupt handler's KSTATE, LAST_K, FLAGS, FRAMES at #5C00-
; #5C7B), and this page is in the window during an esxDOS call (sd_x)
            ASSERT $ <= #5B00, "the page code up to asm_1_3930_n_fl_setran must end below #5B00 (asm_1_3930_n_fl_sysv)"		; Hyp.cls 5024
            ds #5B00 - $		; Hyp.cls 5025
asm_1_3930_n_fl_sysv:    ds #200		; Hyp.cls 5026
    ENDIF		; Hyp.cls 5027
; ---- 36: set the random record (r0-r2) from where the file is: the next record read or
; written; a file not open here: from the FCB's extent and record (ex * 128 + cr)
asm_1_3930_n_fl_setran:		; Hyp.cls 5030
            call asm_1_3930_n_fl_isin		; Hyp.cls 5031
            ld hl, (asm_1_3930_n_fl_inrec)		; Hyp.cls 5032
            jr z, asm_1_3930_n_fl_sr_put		; Hyp.cls 5033
            call asm_1_3930_n_fl_isout		; Hyp.cls 5034
            ld hl, (asm_1_3930_n_fl_outrec)		; Hyp.cls 5035
            jr z, asm_1_3930_n_fl_sr_put		; Hyp.cls 5036
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5037
            ld de, 32		; Hyp.cls 5038
            add hl, de		; Hyp.cls 5039
            call asm_1_3930_n_fl_peek            ; cr [5040]
            ld e, a		; Hyp.cls 5041
            ld bc, -20		; Hyp.cls 5042
            add hl, bc		; Hyp.cls 5043
            call asm_1_3930_n_fl_peek            ; ex [5044]
            ld h, a		; Hyp.cls 5045
            srl h		; Hyp.cls 5046
            ld a, e		; Hyp.cls 5047
            jr nc, asm_1_3930_n_fl_sr_lo		; Hyp.cls 5048
            or #80		; Hyp.cls 5049
asm_1_3930_n_fl_sr_lo:		; Hyp.cls 5050
            ld l, a		; Hyp.cls 5051
asm_1_3930_n_fl_sr_put:		; Hyp.cls 5052
            call asm_1_3930_n_fl_ranput		; Hyp.cls 5053
            jp asm_1_3930_n_fl_ok		; Hyp.cls 5054
; ---- 17 / 18: search the folder (UniDOS: the FCB's drive's, else the slot's) for BDOS 17's
; name ("?" any character; kept at SRCH in the bank, SRCH + 12 the entries passed - 18 goes on
; from there): the next one, as a CP/M directory entry at the DMA (its record count from its
; length, 128 at most). 17 examines the folder (Ctrl J) into the hypervisor's page (#6000-#7BFF:
; 112 entries at most), then 17 and 18 look there. No UniDOS (or an AMSDOS floppy): none (255)
asm_1_3930_n_fl_srch1:		; Hyp.cls 5060
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5061
            ld de, 63216		; Hyp.cls 5062
            ld b, 12		; Hyp.cls 5063
asm_1_3930_n_fl_s1_lp:		; Hyp.cls 5064
            call asm_1_3930_n_fl_peek		; Hyp.cls 5065
            ex de, hl		; Hyp.cls 5066
            call asm_1_3930_n_fl_poke		; Hyp.cls 5067
            ex de, hl		; Hyp.cls 5068
            inc hl		; Hyp.cls 5069
            inc de		; Hyp.cls 5070
            djnz asm_1_3930_n_fl_s1_lp		; Hyp.cls 5071
            ex de, hl		; Hyp.cls 5072
            xor a		; Hyp.cls 5073
            call asm_1_3930_n_fl_poke            ; none passed [5074]
            xor a		; Hyp.cls 5075
            ld (asm_1_3930_n_fl_cn), a		; Hyp.cls 5076
            ld hl, #6000		; Hyp.cls 5077
            ld (asm_1_3930_n_fl_at), hl		; Hyp.cls 5078
            ld de, asm_1_3930_n_fl_name_s + 1    ; "B:" (or B's path) [5079]
            ld hl, 63216		; Hyp.cls 5080
            call asm_1_3930_n_fl_peek		; Hyp.cls 5081
            or a		; Hyp.cls 5082
            jr z, asm_1_3930_n_fl_s_own		; Hyp.cls 5083
            add a, 64		; Hyp.cls 5084
            jr asm_1_3930_n_fl_s_drv		; Hyp.cls 5085
asm_1_3930_n_fl_s_own:		; Hyp.cls 5086
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 5087
            or a		; Hyp.cls 5088
            jr z, asm_1_3930_n_fl_s_nod		; Hyp.cls 5089
asm_1_3930_n_fl_s_drv:		; Hyp.cls 5090
            call asm_1_3930_n_fl_pfx		; Hyp.cls 5091
asm_1_3930_n_fl_s_nod:		; Hyp.cls 5092
    IFDEF NTC_MSXDOS		; Hyp.cls 5093
            jp sd_h_srch1           ; zxn: the folder (the SD card's, else the boot archive's) into the cache [5094]
    ENDIF		; Hyp.cls 5095
; UniDOS: the directory itself (Ctrl J examine), its files into the cache - no file opened (so
; not held up by another slot's reading)
    IFNDEF NTC_MSXDOS		; Hyp.cls 5098
            push de		; Hyp.cls 5099
            call asm_1_3930_n_fl_exdir		; Hyp.cls 5100
            pop de		; Hyp.cls 5101
            jp nz, asm_1_3930_n_fp_done          ; (none to list: no UniDOS, an AMSDOS floppy - 255) [5102]
asm_1_3930_n_fl_sx_lp:		; Hyp.cls 5103
            ld hl, (asm_1_3930_n_fl_at)		; Hyp.cls 5104
            inc hl                  ; (the name straight into the entry) [5105]
            ld ix, asm_1_3930_n_FL_DATE		; Hyp.cls 5106
            ld c, 13                ; examine next [5107]
            call asm_1_3930_n_fl_cjc		; Hyp.cls 5108
            jr nc, asm_1_3930_n_fl_sx_end		; Hyp.cls 5109
            jr nz, asm_1_3930_n_fl_sx_end		; Hyp.cls 5110
            bit 4, a		; Hyp.cls 5111
            jr nz, asm_1_3930_n_fl_sx_lp         ; (a folder: not for CP/M) [5112]
            ld hl, (asm_1_3930_n_fl_at)		; Hyp.cls 5113
            ld (hl), 1              ; in use [5114]
            ld a, b		; Hyp.cls 5115
            or c		; Hyp.cls 5116
            jr z, asm_1_3930_n_fl_sx_sz		; Hyp.cls 5117
            ld de, #FFFF            ; (64K or more) [5118]
asm_1_3930_n_fl_sx_sz:		; Hyp.cls 5119
            ld bc, 12		; Hyp.cls 5120
            add hl, bc		; Hyp.cls 5121
            ld (hl), b              ; kind, flags 0 [5122]
            inc hl		; Hyp.cls 5123
            ld (hl), b		; Hyp.cls 5124
            inc hl		; Hyp.cls 5125
            ld (hl), e              ; its length [5126]
            inc hl		; Hyp.cls 5127
            ld (hl), d		; Hyp.cls 5128
            ld hl, (asm_1_3930_n_fl_at)		; Hyp.cls 5129
            ld bc, 64		; Hyp.cls 5130
            add hl, bc		; Hyp.cls 5131
            ld (asm_1_3930_n_fl_at), hl		; Hyp.cls 5132
            ld hl, asm_1_3930_n_fl_cn		; Hyp.cls 5133
            inc (hl)		; Hyp.cls 5134
            ld a, (hl)		; Hyp.cls 5135
            cp asm_1_3930_n_FL_CMAX		; Hyp.cls 5136
            jr c, asm_1_3930_n_fl_sx_lp		; Hyp.cls 5137
asm_1_3930_n_fl_sx_end:		; Hyp.cls 5138
            jp asm_1_3930_n_fl_srch		; Hyp.cls 5139
    ENDIF		; Hyp.cls 5140
    IFDEF NTC_MSXDOS		; Hyp.cls 5141
; fl_arc_dir - the archive's entries into the search's cache (#6000: 64 bytes each - 1, the name
; 8 + 3, 0, 0, the length as a word; FL_CMAX at most): fl_cn how many, for fl_srch (17 / 18)
asm_1_3930_n_fl_arc_dir:		; Hyp.cls 5144
            xor a		; Hyp.cls 5145
            ld (asm_1_3930_n_fl_cn), a		; Hyp.cls 5146
            ld hl, #6000		; Hyp.cls 5147
            ld (asm_1_3930_n_fl_at), hl		; Hyp.cls 5148
            ld hl, 0		; Hyp.cls 5149
            call asm_1_3930_n_fl_arc_pg          ; the directory: HL = #C000 [5150]
            ld de, 4		; Hyp.cls 5151
            add hl, de		; Hyp.cls 5152
            ld e, (hl)		; Hyp.cls 5153
            inc hl		; Hyp.cls 5154
            ld d, (hl)              ; DE = the entries [5155]
            ld bc, 0                ; BC = this entry [5156]
asm_1_3930_n_fl_ad_lp:		; Hyp.cls 5157
            ld a, c		; Hyp.cls 5158
            cp e		; Hyp.cls 5159
            ld a, b		; Hyp.cls 5160
            sbc a, d		; Hyp.cls 5161
            jr nc, asm_1_3930_n_fl_ad_end		; Hyp.cls 5162
            ld a, (asm_1_3930_n_fl_cn)		; Hyp.cls 5163
            cp asm_1_3930_n_FL_CMAX		; Hyp.cls 5164
            jr nc, asm_1_3930_n_fl_ad_end		; Hyp.cls 5165
            push bc		; Hyp.cls 5166
            push de		; Hyp.cls 5167
            inc bc                  ; the entry's record: (n + 1) / 8, in it ((n + 1) and 7) * 16 [5168]
            ld h, b		; Hyp.cls 5169
            ld l, c		; Hyp.cls 5170
            srl h		; Hyp.cls 5171
            rr l		; Hyp.cls 5172
            srl h		; Hyp.cls 5173
            rr l		; Hyp.cls 5174
            srl h		; Hyp.cls 5175
            rr l		; Hyp.cls 5176
            call asm_1_3930_n_fl_arc_pg		; Hyp.cls 5177
            ld a, c		; Hyp.cls 5178
            and 7		; Hyp.cls 5179
            add a, a		; Hyp.cls 5180
            add a, a		; Hyp.cls 5181
            add a, a		; Hyp.cls 5182
            add a, a		; Hyp.cls 5183
            add a, l		; Hyp.cls 5184
            ld l, a		; Hyp.cls 5185
            ld de, (asm_1_3930_n_fl_at)		; Hyp.cls 5186
            ld a, 1		; Hyp.cls 5187
            ld (de), a              ; in use [5188]
            inc de		; Hyp.cls 5189
            ld bc, 11		; Hyp.cls 5190
            ldir                    ; the name [5191]
            ex de, hl		; Hyp.cls 5192
            ld (hl), 0              ; kind, flags [5193]
            inc hl		; Hyp.cls 5194
            ld (hl), 0		; Hyp.cls 5195
            inc hl		; Hyp.cls 5196
            ex de, hl		; Hyp.cls 5197
            ld a, (hl)              ; the length: a word (65535 from 64K) [5198]
            inc hl		; Hyp.cls 5199
            ld c, (hl)		; Hyp.cls 5200
            inc hl		; Hyp.cls 5201
            ld b, (hl)		; Hyp.cls 5202
            ld l, a		; Hyp.cls 5203
            ld h, c		; Hyp.cls 5204
            ld a, b		; Hyp.cls 5205
            or a		; Hyp.cls 5206
            jr z, asm_1_3930_n_fl_ad_ln		; Hyp.cls 5207
            ld hl, 65535		; Hyp.cls 5208
asm_1_3930_n_fl_ad_ln:		; Hyp.cls 5209
            ex de, hl		; Hyp.cls 5210
            ld (hl), e		; Hyp.cls 5211
            inc hl		; Hyp.cls 5212
            ld (hl), d		; Hyp.cls 5213
            ld hl, (asm_1_3930_n_fl_at)		; Hyp.cls 5214
            ld bc, 64		; Hyp.cls 5215
            add hl, bc		; Hyp.cls 5216
            ld (asm_1_3930_n_fl_at), hl		; Hyp.cls 5217
            ld hl, asm_1_3930_n_fl_cn		; Hyp.cls 5218
            inc (hl)		; Hyp.cls 5219
            pop de		; Hyp.cls 5220
            pop bc		; Hyp.cls 5221
            inc bc		; Hyp.cls 5222
            jr asm_1_3930_n_fl_ad_lp		; Hyp.cls 5223
asm_1_3930_n_fl_ad_end:		; Hyp.cls 5224
            jp asm_1_3930_n_fl_arc_off		; Hyp.cls 5225
    ENDIF		; Hyp.cls 5226
asm_1_3930_n_fl_srch:		; Hyp.cls 5227
            ld hl, 63216 + 12		; Hyp.cls 5228
            call asm_1_3930_n_fl_peek		; Hyp.cls 5229
            ld (asm_1_3930_n_fl_skip), a		; Hyp.cls 5230
            xor a		; Hyp.cls 5231
            ld (asm_1_3930_n_fl_k), a		; Hyp.cls 5232
asm_1_3930_n_fl_s_lp:		; Hyp.cls 5233
            ld a, (asm_1_3930_n_fl_cn)           ; the next entry, from the cache [5234]
            ld b, a		; Hyp.cls 5235
            ld a, (asm_1_3930_n_fl_k)		; Hyp.cls 5236
            cp b		; Hyp.cls 5237
            jp nc, asm_1_3930_n_fp_done          ; (none: 255) [5238]
            ld l, a		; Hyp.cls 5239
            ld h, 0		; Hyp.cls 5240
            add hl, hl		; Hyp.cls 5241
            add hl, hl		; Hyp.cls 5242
            add hl, hl		; Hyp.cls 5243
            add hl, hl		; Hyp.cls 5244
            add hl, hl		; Hyp.cls 5245
            add hl, hl		; Hyp.cls 5246
            ld de, #6000		; Hyp.cls 5247
            add hl, de		; Hyp.cls 5248
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5249
            ld bc, 64		; Hyp.cls 5250
            ldir		; Hyp.cls 5251
            ld hl, asm_1_3930_n_fl_k		; Hyp.cls 5252
            inc (hl)		; Hyp.cls 5253
            ld a, (asm_1_3930_n_fl_skip)		; Hyp.cls 5254
            cp (hl)		; Hyp.cls 5255
            jr nc, asm_1_3930_n_fl_s_lp          ; passed already [5256]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5257
            ld a, (hl)		; Hyp.cls 5258
            dec a		; Hyp.cls 5259
            jr nz, asm_1_3930_n_fl_s_lp          ; not in use (1) [5260]
            inc hl		; Hyp.cls 5261
            ld de, 63216 + 1		; Hyp.cls 5262
            ld b, 11		; Hyp.cls 5263
asm_1_3930_n_fl_s_cmp:		; Hyp.cls 5264
            ex de, hl		; Hyp.cls 5265
            call asm_1_3930_n_fl_peek		; Hyp.cls 5266
            ex de, hl		; Hyp.cls 5267
            and #7F		; Hyp.cls 5268
            cp '?'		; Hyp.cls 5269
            jr z, asm_1_3930_n_fl_s_any		; Hyp.cls 5270
            ld c, a		; Hyp.cls 5271
            ld a, (hl)		; Hyp.cls 5272
            and #7F		; Hyp.cls 5273
            cp c		; Hyp.cls 5274
            jr nz, asm_1_3930_n_fl_s_lp		; Hyp.cls 5275
asm_1_3930_n_fl_s_any:		; Hyp.cls 5276
            inc hl		; Hyp.cls 5277
            inc de		; Hyp.cls 5278
            djnz asm_1_3930_n_fl_s_cmp		; Hyp.cls 5279
            ld hl, (var_hyp_filecall_buf)          ; the entry: user 0, the name, extent 0, the records, no blocks [5280]
            ld (hl), 0		; Hyp.cls 5281
            ld de, 14		; Hyp.cls 5282
            add hl, de		; Hyp.cls 5283
            ld e, (hl)		; Hyp.cls 5284
            inc hl		; Hyp.cls 5285
            ld d, (hl)		; Hyp.cls 5286
            ex de, hl		; Hyp.cls 5287
            ld bc, 127		; Hyp.cls 5288
            add hl, bc		; Hyp.cls 5289
            jr c, asm_1_3930_n_fl_s_big		; Hyp.cls 5290
            ld a, h		; Hyp.cls 5291
            cp #40		; Hyp.cls 5292
            jr nc, asm_1_3930_n_fl_s_big		; Hyp.cls 5293
            sla l		; Hyp.cls 5294
            rla		; Hyp.cls 5295
            jr asm_1_3930_n_fl_s_rc		; Hyp.cls 5296
asm_1_3930_n_fl_s_big:		; Hyp.cls 5297
            ld a, 128		; Hyp.cls 5298
asm_1_3930_n_fl_s_rc:		; Hyp.cls 5299
            ex de, hl		; Hyp.cls 5300
            ld (hl), a		; Hyp.cls 5301
            ld b, 3		; Hyp.cls 5302
asm_1_3930_n_fl_s_z1:		; Hyp.cls 5303
            dec hl		; Hyp.cls 5304
            ld (hl), 0		; Hyp.cls 5305
            djnz asm_1_3930_n_fl_s_z1		; Hyp.cls 5306
            ld de, 4		; Hyp.cls 5307
            add hl, de		; Hyp.cls 5308
            ld b, 16		; Hyp.cls 5309
asm_1_3930_n_fl_s_z2:		; Hyp.cls 5310
            ld (hl), 0		; Hyp.cls 5311
            inc hl		; Hyp.cls 5312
            djnz asm_1_3930_n_fl_s_z2		; Hyp.cls 5313
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 5314
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5315
            ld b, 32		; Hyp.cls 5316
asm_1_3930_n_fl_s_put:		; Hyp.cls 5317
            ld a, (de)		; Hyp.cls 5318
            call asm_1_3930_n_fl_poke		; Hyp.cls 5319
            inc hl		; Hyp.cls 5320
            inc de		; Hyp.cls 5321
            djnz asm_1_3930_n_fl_s_put		; Hyp.cls 5322
            ld hl, 63216 + 12		; Hyp.cls 5323
            ld a, (asm_1_3930_n_fl_k)		; Hyp.cls 5324
            call asm_1_3930_n_fl_poke		; Hyp.cls 5325
            jp asm_1_3930_n_fl_ok		; Hyp.cls 5326
asm_1_3930_n_fl_skip:    db 0		; Hyp.cls 5327
asm_1_3930_n_fl_k:       db 0		; Hyp.cls 5328
asm_1_3930_n_fl_cn:      db 0                    ; the folder's entries in the cache (#6000) [5329]
asm_1_3930_n_fl_ranput:                          ; the FCB's r0-r2 = HL [5330]
            ex de, hl		; Hyp.cls 5331
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5332
            ld bc, 33		; Hyp.cls 5333
            add hl, bc		; Hyp.cls 5334
            ld a, e		; Hyp.cls 5335
            call asm_1_3930_n_fl_poke		; Hyp.cls 5336
            inc hl		; Hyp.cls 5337
            ld a, d		; Hyp.cls 5338
            call asm_1_3930_n_fl_poke		; Hyp.cls 5339
            inc hl		; Hyp.cls 5340
            xor a		; Hyp.cls 5341
            jp asm_1_3930_n_fl_poke		; Hyp.cls 5342
; ---- the parts
    IFNDEF NTC_MSXDOS		; Hyp.cls 5344
asm_1_3930_n_fl_inopen:                          ; open fl_name_s to read: carry = done [5345]
            call asm_1_3930_n_fl_plain		; Hyp.cls 5346
            ld hl, asm_1_3930_n_fl_name_s + 1		; Hyp.cls 5347
            ld a, (asm_1_3930_n_fl_name_s)		; Hyp.cls 5348
            ld b, a		; Hyp.cls 5349
            ld de, #4000		; Hyp.cls 5350
            call #BC77              ; CAS IN OPEN [5351]
            di		; Hyp.cls 5352
            ld (asm_1_3930_n_fl_hdr), hl         ; (its header: BDOS 30 #C7) [5353]
            ret		; Hyp.cls 5354
asm_1_3930_n_fl_inclose:		; Hyp.cls 5355
            xor a		; Hyp.cls 5356
            ld (var_hyp_fin), a		; Hyp.cls 5357
            call asm_1_3930_n_fl_plain		; Hyp.cls 5358
            call #BC7A              ; CAS IN CLOSE [5359]
            di		; Hyp.cls 5360
            ret		; Hyp.cls 5361
asm_1_3930_n_fl_rdrec:                           ; read up to fl_n bytes (128) into buf: A = how many (Z [5362]
            call asm_1_3930_n_fl_plain           ; none), HL past them. A #1A is a byte (the soft end of file) [5363]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5364
            ld a, (asm_1_3930_n_fl_n)		; Hyp.cls 5365
            ld b, a		; Hyp.cls 5366
asm_1_3930_n_fl_rr_lp:		; Hyp.cls 5367
            push bc		; Hyp.cls 5368
            push hl		; Hyp.cls 5369
            call #BC80              ; CAS IN CHAR [5370]
            di		; Hyp.cls 5371
            pop hl		; Hyp.cls 5372
            pop bc		; Hyp.cls 5373
            jr c, asm_1_3930_n_fl_rr_b		; Hyp.cls 5374
            cp #1A		; Hyp.cls 5375
            jr nz, asm_1_3930_n_fl_rr_end		; Hyp.cls 5376
asm_1_3930_n_fl_rr_b:		; Hyp.cls 5377
            ld (hl), a		; Hyp.cls 5378
            inc hl		; Hyp.cls 5379
            djnz asm_1_3930_n_fl_rr_lp		; Hyp.cls 5380
asm_1_3930_n_fl_rr_end:		; Hyp.cls 5381
            ld a, (asm_1_3930_n_fl_n)		; Hyp.cls 5382
            sub b		; Hyp.cls 5383
            ld c, a		; Hyp.cls 5384
            ld a, 128		; Hyp.cls 5385
            ld (asm_1_3930_n_fl_n), a            ; (128 again for the next) [5386]
            ld a, c		; Hyp.cls 5387
            or a		; Hyp.cls 5388
            ret		; Hyp.cls 5389
    ENDIF		; Hyp.cls 5390
asm_1_3930_n_fl_fits:                            ; HL = a slot address, BC = bytes: NC = all in its 16K page. [5391]
            push hl                 ; Keeps BC, DE, HL [5392]
            ld a, h		; Hyp.cls 5393
            and #3F		; Hyp.cls 5394
            ld h, a		; Hyp.cls 5395
            add hl, bc		; Hyp.cls 5396
            ld a, h		; Hyp.cls 5397
            cp #40		; Hyp.cls 5398
            jr c, asm_1_3930_n_fl_ft_ok		; Hyp.cls 5399
            jr nz, asm_1_3930_n_fl_ft_no		; Hyp.cls 5400
            ld a, l		; Hyp.cls 5401
            or a		; Hyp.cls 5402
            jr nz, asm_1_3930_n_fl_ft_no		; Hyp.cls 5403
asm_1_3930_n_fl_ft_ok:		; Hyp.cls 5404
            pop hl		; Hyp.cls 5405
            or a		; Hyp.cls 5406
            ret		; Hyp.cls 5407
asm_1_3930_n_fl_ft_no:		; Hyp.cls 5408
            pop hl		; Hyp.cls 5409
            scf		; Hyp.cls 5410
            ret		; Hyp.cls 5411
asm_1_3930_n_fl_plain:                           ; the hypervisor's page in the window (the buffers) [5412]
            ld bc, (var_hyp_hps)		; Hyp.cls 5413
    IFDEF NTC_MSXDOS		; Hyp.cls 5414
            call msx_win		; Hyp.cls 5415
    ELSE		; Hyp.cls 5416
            out (c), c		; Hyp.cls 5417
    ENDIF		; Hyp.cls 5418
            ret		; Hyp.cls 5419
asm_1_3930_n_fl_name:                            ; fl_name_s = the FCB's file: length, "B:NAME.EXT" [5420]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5421
asm_1_3930_n_fl_namehl:                          ; (HL = an FCB in the slot) [5422]
            ld de, asm_1_3930_n_fl_name_s + 1		; Hyp.cls 5423
            call asm_1_3930_n_fl_peek            ; its drive: 0 = the slot's (or fl_dfl's) [5424]
            or a		; Hyp.cls 5425
            jr nz, asm_1_3930_n_fl_nm_d		; Hyp.cls 5426
            ld a, (asm_1_3930_n_fl_dfl)		; Hyp.cls 5427
            or a		; Hyp.cls 5428
            jr nz, asm_1_3930_n_fl_nm_d		; Hyp.cls 5429
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 5430
            or a		; Hyp.cls 5431
            jr z, asm_1_3930_n_fl_nm_nod		; Hyp.cls 5432
            sub 64		; Hyp.cls 5433
asm_1_3930_n_fl_nm_d:		; Hyp.cls 5434
            add a, 64		; Hyp.cls 5435
            call asm_1_3930_n_fl_pfx             ; "B:", or B's path (UniDOS: "IDE:GAMES/") [5436]
asm_1_3930_n_fl_nm_nod:		; Hyp.cls 5437
            ld b, 11		; Hyp.cls 5438
asm_1_3930_n_fl_nm_lp:		; Hyp.cls 5439
            inc hl		; Hyp.cls 5440
            ld a, b		; Hyp.cls 5441
            cp 3		; Hyp.cls 5442
            jr nz, asm_1_3930_n_fl_nm_c		; Hyp.cls 5443
            ld a, '.'		; Hyp.cls 5444
            ld (de), a		; Hyp.cls 5445
            inc de		; Hyp.cls 5446
asm_1_3930_n_fl_nm_c:		; Hyp.cls 5447
            call asm_1_3930_n_fl_peek		; Hyp.cls 5448
            and #7F		; Hyp.cls 5449
            cp ' ' + 1		; Hyp.cls 5450
            jr c, asm_1_3930_n_fl_nm_sk		; Hyp.cls 5451
            ld (de), a		; Hyp.cls 5452
            inc de		; Hyp.cls 5453
asm_1_3930_n_fl_nm_sk:		; Hyp.cls 5454
            djnz asm_1_3930_n_fl_nm_lp		; Hyp.cls 5455
            ex de, hl		; Hyp.cls 5456
            ld de, asm_1_3930_n_fl_name_s + 1		; Hyp.cls 5457
            or a		; Hyp.cls 5458
            sbc hl, de		; Hyp.cls 5459
            ld a, l		; Hyp.cls 5460
            ld (asm_1_3930_n_fl_name_s), a		; Hyp.cls 5461
            ret		; Hyp.cls 5462
asm_1_3930_n_fl_ok:		; Hyp.cls 5463
            xor a		; Hyp.cls 5464
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 5465
asm_1_3930_n_fp_done:                            ; back to FileCall in main RAM (fp_done) [5466]
            ld sp, (asm_1_3930_n_fp_sp)		; Hyp.cls 5467
            ret		; Hyp.cls 5468
asm_1_3930_n_fl_era:     db "ER", "A" + #80		; Hyp.cls 5469
asm_1_3930_n_fl_rencmd:  db "RE", "N" + #80		; Hyp.cls 5470
asm_1_3930_n_fl_par2:    dw asm_1_3930_n_fl_desc, asm_1_3930_n_fl_desc2		; Hyp.cls 5471
asm_1_3930_n_fl_desc2:   db 0		; Hyp.cls 5472
            dw 0		; Hyp.cls 5473
asm_1_3930_n_fl_dfl:     db 0                    ; fl_name: the drive for an FCB whose own is 0 (rename) [5474]
asm_1_3930_n_fl_par:     dw asm_1_3930_n_fl_desc		; Hyp.cls 5475
asm_1_3930_n_fl_desc:    db 0		; Hyp.cls 5476
            dw 0		; Hyp.cls 5477
asm_1_3930_n_fl_n:       db 128                  ; bytes fl_rdrec reads [5478]
asm_1_3930_n_fl_cnt:     dw 0		; Hyp.cls 5479
asm_1_3930_n_fl_at:      dw 0		; Hyp.cls 5480
asm_1_3930_n_fl_infcb:   dw 0		; Hyp.cls 5481
            db 0                    ; (1: fl_infcb the open's - fl_is) [5482]
asm_1_3930_n_fl_inrec:   dw 0		; Hyp.cls 5483
asm_1_3930_n_fl_want:    dw 0		; Hyp.cls 5484
asm_1_3930_n_fl_outfcb:  dw 0		; Hyp.cls 5485
            db 0		; Hyp.cls 5486
asm_1_3930_n_fl_outrec:  dw 0                    ; the next record written (36) [5487]
asm_1_3930_n_fl_had:     db 0                    ; 35: this slot's read file closed for it [5488]
asm_1_3930_n_fp_sp:      dw 0		; Hyp.cls 5489
; ---- UniDOS: its Ctrl J BIOS command (found once, KL FIND COMMAND) - a drive letter can be a
; path (CD IDE:, CD SD:GAMES ...: any UniDOS device's folder), folders listed (examine). FL_MAP:
; letters A-P, 32 bytes each: the path's length (0 none: the letter itself, "B:"), the path
; ("IDE:GAMES/": a device or logical drive, its folders, the last "/" or ":"). Cleared when
; UniDOS is found, and only set with it: with AMSDOS no letter has a path. Up there with the
; names (48 characters: a path and NAME.EXT), BDOS 132's block, DIR's listing: the FILES.DIR
; cache is #6000-#7BFF (112 entries)
asm_1_3930_n_FL_CMAX:    equ 112                 ; the cache's entries [5497]
asm_1_3930_n_FL_NL:      equ 49                  ; a name: its length, then the characters [5498]
asm_1_3930_n_fl_name_s:  equ #7C00               ; length, then "B:NAME.EXT" (or "IDE:GAMES/NAME.EXT") [5499]
asm_1_3930_n_fl_inname:  equ asm_1_3930_n_fl_name_s + asm_1_3930_n_FL_NL   ; the one being read's (33 going back) [5500]
asm_1_3930_n_fl_new_s:   equ asm_1_3930_n_fl_inname + asm_1_3930_n_FL_NL   ; (23: the new name) [5501]
asm_1_3930_n_FL_UB:      equ #7D00               ; BDOS 132's block (72 bytes) [5502]
asm_1_3930_n_FL_EXK:     equ #7D48               ; the folder DIR lists (its path: length, 31 characters) [5503]
asm_1_3930_n_FL_DATE:    equ #7D68               ; a date examine gives (7), then a name (11) [5504]
asm_1_3930_n_FL_TN:      equ #7D70		; Hyp.cls 5505
asm_1_3930_n_FL_MAP:     equ #7E00		; Hyp.cls 5506
            ASSERT #6000 + asm_1_3930_n_FL_CMAX * 64 <= asm_1_3930_n_fl_name_s, "the search's cache, below the names"		; Hyp.cls 5507
            ASSERT asm_1_3930_n_fl_new_s + asm_1_3930_n_FL_NL <= asm_1_3930_n_FL_UB, "the names, below BDOS 132's block"		; Hyp.cls 5508
            ASSERT (asm_1_3930_n_FL_MAP & 255) = 0, "asm_1_3930_n_FL_MAP: a page's start (asm_1_3930_n_fl_mapa)"		; Hyp.cls 5509
asm_1_3930_n_fl_cjf:     db 0                    ; 0: not looked for yet, 1: UniDOS, 2: none [5510]
asm_1_3930_n_fl_cj:      dw 0                    ; Ctrl J's far address (address, ROM) [5511]
            db 0		; Hyp.cls 5512
asm_1_3930_n_fl_cjn:     db #8A                  ; (its name) [5513]
asm_1_3930_n_fl_exv:     db 0                    ; FL_EXK's listing is the one UniDOS examines now ... [5514]
asm_1_3930_n_fl_exi:     dw 0                    ; ... at this entry next [5515]
asm_1_3930_n_fl_ue:      dw 0		; Hyp.cls 5516
; carry: UniDOS here (the first time: looked for, the paths cleared)
asm_1_3930_n_fl_uni:		; Hyp.cls 5518
    IFDEF NTC_MSXDOS		; Hyp.cls 5519
            scf                     ; zxn: the SD card stands in for UniDOS (paths: FL_MAP) [5520]
            ret		; Hyp.cls 5521
    ELSE		; Hyp.cls 5522
            ld a, (asm_1_3930_n_fl_cjf)		; Hyp.cls 5523
            cp 1		; Hyp.cls 5524
            jr z, asm_1_3930_n_fl_un_y		; Hyp.cls 5525
            or a		; Hyp.cls 5526
            ret nz                  ; (2: none - NC) [5527]
            ld hl, asm_1_3930_n_fl_cjn		; Hyp.cls 5528
            call #BCD4              ; KL FIND COMMAND: C = its ROM, HL = its address [5529]
            di		; Hyp.cls 5530
            ld a, 2		; Hyp.cls 5531
            jr nc, asm_1_3930_n_fl_un_s		; Hyp.cls 5532
            ld (asm_1_3930_n_fl_cj), hl		; Hyp.cls 5533
            ld a, c		; Hyp.cls 5534
            ld (asm_1_3930_n_fl_cj + 2), a		; Hyp.cls 5535
            ld hl, asm_1_3930_n_FL_MAP		; Hyp.cls 5536
            ld de, asm_1_3930_n_FL_MAP + 1		; Hyp.cls 5537
            ld bc, 511		; Hyp.cls 5538
            ld (hl), 0		; Hyp.cls 5539
            ldir		; Hyp.cls 5540
            ld a, 1		; Hyp.cls 5541
asm_1_3930_n_fl_un_s:		; Hyp.cls 5542
            ld (asm_1_3930_n_fl_cjf), a		; Hyp.cls 5543
            jr asm_1_3930_n_fl_uni		; Hyp.cls 5544
asm_1_3930_n_fl_un_y:		; Hyp.cls 5545
            scf		; Hyp.cls 5546
            ret		; Hyp.cls 5547
; Ctrl J command C (the other registers its input; its output back)
asm_1_3930_n_fl_cjc:		; Hyp.cls 5549
            rst #18                 ; (RST 3: a far call) [5550]
            dw asm_1_3930_n_fl_cj		; Hyp.cls 5551
            di		; Hyp.cls 5552
            ret		; Hyp.cls 5553
    ENDIF		; Hyp.cls 5554
; A = a drive letter: HL = its FL_MAP entry, A = its path's length (Z: none). Carry: not A-P,
; or no UniDOS (no paths). A, HL only
asm_1_3930_n_fl_mapa:		; Hyp.cls 5557
            sub 'A'		; Hyp.cls 5558
            cp 16		; Hyp.cls 5559
            ccf		; Hyp.cls 5560
            ret c		; Hyp.cls 5561
            ld l, a		; Hyp.cls 5562
            ld a, (asm_1_3930_n_fl_cjf)		; Hyp.cls 5563
            cp 1		; Hyp.cls 5564
            scf		; Hyp.cls 5565
            ret nz		; Hyp.cls 5566
            ld h, 0		; Hyp.cls 5567
            add hl, hl		; Hyp.cls 5568
            add hl, hl		; Hyp.cls 5569
            add hl, hl		; Hyp.cls 5570
            add hl, hl		; Hyp.cls 5571
            add hl, hl		; Hyp.cls 5572
            ld a, h		; Hyp.cls 5573
            add a, asm_1_3930_n_FL_MAP / 256		; Hyp.cls 5574
            ld h, a		; Hyp.cls 5575
            ld a, (hl)		; Hyp.cls 5576
            or a		; Hyp.cls 5577
            ret		; Hyp.cls 5578
; A = a drive letter: "B:" at DE, or its path - DE past it (BC, HL kept)
asm_1_3930_n_fl_pfx:		; Hyp.cls 5580
            push af		; Hyp.cls 5581
            call asm_1_3930_n_fl_pfxm		; Hyp.cls 5582
            jr nz, asm_1_3930_n_fl_px_d		; Hyp.cls 5583
            pop af		; Hyp.cls 5584
            ld (de), a		; Hyp.cls 5585
            inc de		; Hyp.cls 5586
            ld a, ':'		; Hyp.cls 5587
            ld (de), a		; Hyp.cls 5588
            inc de		; Hyp.cls 5589
            ret		; Hyp.cls 5590
asm_1_3930_n_fl_px_d:		; Hyp.cls 5591
            pop af		; Hyp.cls 5592
            ret		; Hyp.cls 5593
; ... its path only, if it has one (NZ; Z: none, nothing put)
asm_1_3930_n_fl_pfxm:		; Hyp.cls 5595
            push hl		; Hyp.cls 5596
            call asm_1_3930_n_fl_mapa		; Hyp.cls 5597
            jr c, asm_1_3930_n_fl_pm_no		; Hyp.cls 5598
            jr z, asm_1_3930_n_fl_pm_no		; Hyp.cls 5599
            push bc		; Hyp.cls 5600
            ld c, a		; Hyp.cls 5601
            ld b, 0		; Hyp.cls 5602
            inc hl		; Hyp.cls 5603
            ldir		; Hyp.cls 5604
            pop bc		; Hyp.cls 5605
            or a		; Hyp.cls 5606
            jr asm_1_3930_n_fl_pm_r		; Hyp.cls 5607
asm_1_3930_n_fl_pm_no:		; Hyp.cls 5608
            xor a		; Hyp.cls 5609
asm_1_3930_n_fl_pm_r:		; Hyp.cls 5610
    IFDEF NTC_MSXDOS		; Hyp.cls 5611
            ld (asm_1_3930_n_fl_sdf), a          ; (zxn: a path put = the SD card's file) [5612]
    ENDIF		; Hyp.cls 5613
            pop hl		; Hyp.cls 5614
            ret		; Hyp.cls 5615
    IFDEF NTC_MSXDOS		; Hyp.cls 5616
asm_1_3930_n_fl_sdf:     db 0		; Hyp.cls 5617
    ENDIF		; Hyp.cls 5618
asm_1_3930_n_fl_nlen:                            ; fl_name_s's length: its characters end at DE [5619]
            ld hl, -(asm_1_3930_n_fl_name_s + 1)		; Hyp.cls 5620
            add hl, de		; Hyp.cls 5621
            ld a, l		; Hyp.cls 5622
            ld (asm_1_3930_n_fl_name_s), a		; Hyp.cls 5623
            ret		; Hyp.cls 5624
; the folder whose path is at fl_name_s + 1 to DE (fl_exdir2: fl_name_s, its length set)
; examined (Ctrl J 12): Z its listing ready (examine next: Ctrl J 13), NZ no UniDOS, a drive
; it can't examine (AMSDOS's floppies), not a folder
    IFNDEF NTC_MSXDOS		; Hyp.cls 5628
asm_1_3930_n_fl_exdir:		; Hyp.cls 5629
            call asm_1_3930_n_fl_nlen		; Hyp.cls 5630
asm_1_3930_n_fl_exdir2:		; Hyp.cls 5631
            call asm_1_3930_n_fl_uni		; Hyp.cls 5632
            jr nc, asm_1_3930_n_fl_ed_no		; Hyp.cls 5633
            xor a		; Hyp.cls 5634
            ld (asm_1_3930_n_fl_exv), a		; Hyp.cls 5635
            ld hl, asm_1_3930_n_fl_name_s		; Hyp.cls 5636
            ld b, (hl)		; Hyp.cls 5637
            inc hl		; Hyp.cls 5638
            ld ix, asm_1_3930_n_FL_DATE		; Hyp.cls 5639
            ld c, 12		; Hyp.cls 5640
            call asm_1_3930_n_fl_cjc		; Hyp.cls 5641
            ret c		; Hyp.cls 5642
asm_1_3930_n_fl_ed_no:		; Hyp.cls 5643
            ld a, 254               ; (254: no UniDOS, or a drive it can't examine) [5644]
            or a		; Hyp.cls 5645
            ret		; Hyp.cls 5646
    ENDIF		; Hyp.cls 5647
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
asm_1_3930_n_fl_unicall:		; Hyp.cls 5671
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5672
            ld de, asm_1_3930_n_FL_UB		; Hyp.cls 5673
            ld b, 72		; Hyp.cls 5674
asm_1_3930_n_fl_uc_in:		; Hyp.cls 5675
            call asm_1_3930_n_fl_peek		; Hyp.cls 5676
            ld (de), a		; Hyp.cls 5677
            inc hl		; Hyp.cls 5678
            inc de		; Hyp.cls 5679
            djnz asm_1_3930_n_fl_uc_in		; Hyp.cls 5680
            ld a, (asm_1_3930_n_FL_UB)		; Hyp.cls 5681
            sub #C0		; Hyp.cls 5682
            cp 9		; Hyp.cls 5683
            jp nc, asm_1_3930_n_fp_done          ; (CP/M's 30) [5684]
            ld (asm_1_3930_n_FL_UB), a		; Hyp.cls 5685
    IFDEF NTC_MSXDOS		; Hyp.cls 5686
            jp sd_h_uc              ; zxn: the SD card's folders [5687]
    ELSE		; Hyp.cls 5688
            call asm_1_3930_n_fl_uni		; Hyp.cls 5689
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 5690
            ld a, (asm_1_3930_n_FL_UB)		; Hyp.cls 5691
            or a		; Hyp.cls 5692
            jp z, asm_1_3930_n_fl_ok		; Hyp.cls 5693
            dec a		; Hyp.cls 5694
            jp z, asm_1_3930_n_fl_uc_get		; Hyp.cls 5695
            dec a		; Hyp.cls 5696
            jp z, asm_1_3930_n_fl_uc_set		; Hyp.cls 5697
            dec a		; Hyp.cls 5698
            jp z, asm_1_3930_n_fl_uc_dev		; Hyp.cls 5699
            dec a		; Hyp.cls 5700
            jp z, asm_1_3930_n_fl_uc_inf		; Hyp.cls 5701
            dec a		; Hyp.cls 5702
            jp z, asm_1_3930_n_fl_uc_dir		; Hyp.cls 5703
            dec a		; Hyp.cls 5704
            jr z, asm_1_3930_n_fl_uc_md		; Hyp.cls 5705
            cp 2		; Hyp.cls 5706
            jr z, asm_1_3930_n_fl_uc_yes		; Hyp.cls 5707
            ld a, (var_hyp_fin)           ; 7: the header of the file this slot reads (the disc ROM's, [5708]
            ld hl, asm_1_3930_n_fl_slot          ; from CAS IN OPEN: 69 bytes) to Byte(2) [5709]
            cp (hl)		; Hyp.cls 5710
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 5711
            ld hl, (asm_1_3930_n_fl_hdr)		; Hyp.cls 5712
            ld de, asm_1_3930_n_FL_UB + 2		; Hyp.cls 5713
            ld bc, 69		; Hyp.cls 5714
            ldir		; Hyp.cls 5715
            xor a		; Hyp.cls 5716
            ld b, 71		; Hyp.cls 5717
            jp asm_1_3930_n_fl_uc_back		; Hyp.cls 5718
    ENDIF		; Hyp.cls 5719
asm_1_3930_n_fl_hdr:     dw 0		; Hyp.cls 5720
    IFNDEF NTC_MSXDOS		; Hyp.cls 5721
asm_1_3930_n_fl_uc_yes:                          ; 8: the next delete (19) may take a folder (RMDIR's) [5722]
            ld a, 1		; Hyp.cls 5723
            ld (asm_1_3930_n_fl_yes), a		; Hyp.cls 5724
            jp asm_1_3930_n_fl_ok		; Hyp.cls 5725
    ENDIF		; Hyp.cls 5726
asm_1_3930_n_fl_yes:     db 0		; Hyp.cls 5727
    IFNDEF NTC_MSXDOS		; Hyp.cls 5728
asm_1_3930_n_fl_uc_md:                           ; 6: a folder made (CAS OUT OPEN, the path ending "/") [5729]
            ld a, (var_hyp_fout)		; Hyp.cls 5730
            or a		; Hyp.cls 5731
            jp nz, asm_1_3930_n_fp_done		; Hyp.cls 5732
            ld hl, asm_1_3930_n_FL_UB + 2		; Hyp.cls 5733
            ld a, (hl)		; Hyp.cls 5734
            or a		; Hyp.cls 5735
            jp z, asm_1_3930_n_fp_done		; Hyp.cls 5736
            ld b, a		; Hyp.cls 5737
            inc hl		; Hyp.cls 5738
            ld de, #4800		; Hyp.cls 5739
            call #BC8C              ; CAS OUT OPEN [5740]
            di		; Hyp.cls 5741
            jr nc, asm_1_3930_n_fl_md_nc		; Hyp.cls 5742
            call #BC92              ; (a file: CAS OUT ABANDON - not made) [5743]
            di		; Hyp.cls 5744
            ld a, 1		; Hyp.cls 5745
            jr asm_1_3930_n_fl_md_r		; Hyp.cls 5746
asm_1_3930_n_fl_md_nc:		; Hyp.cls 5747
            and #7F		; Hyp.cls 5748
            cp #17                  ; (DSK_ERR_DIRECTORY_FOUND: made) [5749]
            jp z, asm_1_3930_n_fl_ok		; Hyp.cls 5750
            or a		; Hyp.cls 5751
            jr nz, asm_1_3930_n_fl_md_r		; Hyp.cls 5752
            inc a		; Hyp.cls 5753
asm_1_3930_n_fl_md_r:		; Hyp.cls 5754
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 5755
            jp asm_1_3930_n_fp_done		; Hyp.cls 5756
    ENDIF		; Hyp.cls 5757
asm_1_3930_n_fl_uc_back:                         ; A the answer, the block's first B bytes back to the slot [5758]
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 5759
            ld a, (asm_1_3930_n_FL_UB)		; Hyp.cls 5760
            add a, #C0		; Hyp.cls 5761
            ld (asm_1_3930_n_FL_UB), a		; Hyp.cls 5762
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5763
            ld de, asm_1_3930_n_FL_UB		; Hyp.cls 5764
asm_1_3930_n_fl_uc_out:		; Hyp.cls 5765
            ld a, (de)		; Hyp.cls 5766
            call asm_1_3930_n_fl_poke		; Hyp.cls 5767
            inc hl		; Hyp.cls 5768
            inc de		; Hyp.cls 5769
            djnz asm_1_3930_n_fl_uc_out		; Hyp.cls 5770
            jp asm_1_3930_n_fp_done		; Hyp.cls 5771
asm_1_3930_n_fl_uc_get:		; Hyp.cls 5772
            ld a, (asm_1_3930_n_FL_UB + 1)		; Hyp.cls 5773
            call asm_1_3930_n_fl_mapa		; Hyp.cls 5774
            jp c, asm_1_3930_n_fp_done		; Hyp.cls 5775
            ld de, asm_1_3930_n_FL_UB + 2		; Hyp.cls 5776
            ld c, (hl)		; Hyp.cls 5777
            ld b, 0		; Hyp.cls 5778
            inc bc		; Hyp.cls 5779
            ldir		; Hyp.cls 5780
            xor a		; Hyp.cls 5781
            ld b, 34		; Hyp.cls 5782
            jr asm_1_3930_n_fl_uc_back		; Hyp.cls 5783
    IFNDEF NTC_MSXDOS		; Hyp.cls 5784
asm_1_3930_n_fl_uc_dev:		; Hyp.cls 5785
            ld de, asm_1_3930_n_FL_UB + 2		; Hyp.cls 5786
            ld c, 1		; Hyp.cls 5787
            call asm_1_3930_n_fl_cjc		; Hyp.cls 5788
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 5789
            xor a		; Hyp.cls 5790
            ld b, 66		; Hyp.cls 5791
            jr asm_1_3930_n_fl_uc_back		; Hyp.cls 5792
asm_1_3930_n_fl_uc_inf:		; Hyp.cls 5793
            ld hl, asm_1_3930_n_FL_UB + 2		; Hyp.cls 5794
            ld de, asm_1_3930_n_FL_UB + 8		; Hyp.cls 5795
            ld c, 2		; Hyp.cls 5796
            call asm_1_3930_n_fl_cjc		; Hyp.cls 5797
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 5798
            xor a		; Hyp.cls 5799
            ld b, 72		; Hyp.cls 5800
            jr asm_1_3930_n_fl_uc_back		; Hyp.cls 5801
asm_1_3930_n_fl_uc_set:		; Hyp.cls 5802
            ld a, (asm_1_3930_n_FL_UB + 1)		; Hyp.cls 5803
            call asm_1_3930_n_fl_mapa		; Hyp.cls 5804
            jp c, asm_1_3930_n_fp_done		; Hyp.cls 5805
            ld (asm_1_3930_n_fl_ue), hl		; Hyp.cls 5806
            xor a		; Hyp.cls 5807
            ld (asm_1_3930_n_fl_exv), a		; Hyp.cls 5808
            ld a, (asm_1_3930_n_FL_UB + 2)		; Hyp.cls 5809
            or a		; Hyp.cls 5810
            jr z, asm_1_3930_n_fl_us_put         ; none: the letter itself again [5811]
            cp 32		; Hyp.cls 5812
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 5813
            ld b, a		; Hyp.cls 5814
            ld hl, asm_1_3930_n_FL_UB + 3		; Hyp.cls 5815
asm_1_3930_n_fl_us_up:                           ; capitals [5816]
            ld a, (hl)		; Hyp.cls 5817
            cp 'a'		; Hyp.cls 5818
            jr c, asm_1_3930_n_fl_us_c		; Hyp.cls 5819
            cp 'z' + 1		; Hyp.cls 5820
            jr nc, asm_1_3930_n_fl_us_c		; Hyp.cls 5821
            sub 32		; Hyp.cls 5822
            ld (hl), a		; Hyp.cls 5823
asm_1_3930_n_fl_us_c:		; Hyp.cls 5824
            inc hl		; Hyp.cls 5825
            djnz asm_1_3930_n_fl_us_up		; Hyp.cls 5826
            dec hl		; Hyp.cls 5827
            ld a, (hl)		; Hyp.cls 5828
            cp ':'		; Hyp.cls 5829
            jr z, asm_1_3930_n_fl_us_ex		; Hyp.cls 5830
            cp '/'		; Hyp.cls 5831
            jr z, asm_1_3930_n_fl_us_ex		; Hyp.cls 5832
            ld a, (asm_1_3930_n_FL_UB + 2)		; Hyp.cls 5833
            cp 31		; Hyp.cls 5834
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 5835
            inc a		; Hyp.cls 5836
            ld (asm_1_3930_n_FL_UB + 2), a		; Hyp.cls 5837
            inc hl		; Hyp.cls 5838
            ld (hl), '/'		; Hyp.cls 5839
asm_1_3930_n_fl_us_ex:		; Hyp.cls 5840
            ld a, (hl)              ; (its last character, kept: ':' a device's top) [5841]
            push af		; Hyp.cls 5842
            ld hl, asm_1_3930_n_FL_UB + 2        ; a folder? [5843]
            ld de, asm_1_3930_n_fl_name_s		; Hyp.cls 5844
            ld bc, 32		; Hyp.cls 5845
            ldir		; Hyp.cls 5846
            call asm_1_3930_n_fl_exdir2		; Hyp.cls 5847
            pop bc                  ; (B: the last character - the flags kept) [5848]
            jr z, asm_1_3930_n_fl_us_put		; Hyp.cls 5849
            cp 254		; Hyp.cls 5850
            jr z, asm_1_3930_n_fl_us_put         ; (a floppy AMSDOS runs - DFA:, DFB: - can't be examined: taken) [5851]
            cp 18                   ; a device's top with nothing on it (UniDOS's examine: 18, no [5852]
            jr nz, asm_1_3930_n_fl_us_e18        ; entry - an empty SD: or UMS:): taken, as BASIC takes it [5853]
            ld a, b		; Hyp.cls 5854
            cp ':'		; Hyp.cls 5855
            jr z, asm_1_3930_n_fl_us_put		; Hyp.cls 5856
            ld a, 18		; Hyp.cls 5857
asm_1_3930_n_fl_us_e18:		; Hyp.cls 5858
            or a		; Hyp.cls 5859
            jr nz, asm_1_3930_n_fl_us_err		; Hyp.cls 5860
            inc a		; Hyp.cls 5861
asm_1_3930_n_fl_us_err:		; Hyp.cls 5862
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 5863
            jp asm_1_3930_n_fp_done		; Hyp.cls 5864
asm_1_3930_n_fl_us_put:		; Hyp.cls 5865
            ld hl, asm_1_3930_n_FL_UB + 2		; Hyp.cls 5866
            ld de, (asm_1_3930_n_fl_ue)		; Hyp.cls 5867
            ld bc, 32		; Hyp.cls 5868
            ldir		; Hyp.cls 5869
            jp asm_1_3930_n_fl_ok		; Hyp.cls 5870
asm_1_3930_n_fl_uc_dir:		; Hyp.cls 5871
            ld de, asm_1_3930_n_fl_name_s + 1    ; the folder's path [5872]
            ld a, (asm_1_3930_n_FL_UB + 1)		; Hyp.cls 5873
            or a		; Hyp.cls 5874
            jr z, asm_1_3930_n_fl_ud_p		; Hyp.cls 5875
            call asm_1_3930_n_fl_pfx		; Hyp.cls 5876
            jr asm_1_3930_n_fl_ud_k		; Hyp.cls 5877
asm_1_3930_n_fl_ud_p:		; Hyp.cls 5878
            ld hl, asm_1_3930_n_FL_UB + 28		; Hyp.cls 5879
            ld a, (hl)		; Hyp.cls 5880
            cp 32		; Hyp.cls 5881
            jp nc, asm_1_3930_n_fp_done		; Hyp.cls 5882
            ld c, a		; Hyp.cls 5883
            ld b, 0		; Hyp.cls 5884
            inc hl		; Hyp.cls 5885
            ldir		; Hyp.cls 5886
asm_1_3930_n_fl_ud_k:		; Hyp.cls 5887
            call asm_1_3930_n_fl_nlen		; Hyp.cls 5888
            ld hl, asm_1_3930_n_fl_name_s        ; the same folder, still the one examined, at this entry: [5889]
            ld de, asm_1_3930_n_FL_EXK           ; on from there [5890]
            ld a, (asm_1_3930_n_fl_exv)		; Hyp.cls 5891
            or a		; Hyp.cls 5892
            jr z, asm_1_3930_n_fl_ud_new		; Hyp.cls 5893
            ld a, (hl)		; Hyp.cls 5894
            inc a		; Hyp.cls 5895
            ld b, a		; Hyp.cls 5896
asm_1_3930_n_fl_ud_cmp:		; Hyp.cls 5897
            ld a, (de)		; Hyp.cls 5898
            cp (hl)		; Hyp.cls 5899
            jr nz, asm_1_3930_n_fl_ud_new		; Hyp.cls 5900
            inc hl		; Hyp.cls 5901
            inc de		; Hyp.cls 5902
            djnz asm_1_3930_n_fl_ud_cmp		; Hyp.cls 5903
            ld hl, (asm_1_3930_n_fl_exi)		; Hyp.cls 5904
            ld de, (asm_1_3930_n_FL_UB + 2)		; Hyp.cls 5905
            or a		; Hyp.cls 5906
            sbc hl, de		; Hyp.cls 5907
            jr z, asm_1_3930_n_fl_ud_next		; Hyp.cls 5908
asm_1_3930_n_fl_ud_new:		; Hyp.cls 5909
            ld hl, asm_1_3930_n_fl_name_s		; Hyp.cls 5910
            ld de, asm_1_3930_n_FL_EXK		; Hyp.cls 5911
            ld bc, 32		; Hyp.cls 5912
            ldir		; Hyp.cls 5913
            call asm_1_3930_n_fl_exdir2		; Hyp.cls 5914
            jr z, asm_1_3930_n_fl_ud_ok		; Hyp.cls 5915
            or a		; Hyp.cls 5916
            jr nz, asm_1_3930_n_fl_us_err		; Hyp.cls 5917
            inc a		; Hyp.cls 5918
            jr asm_1_3930_n_fl_us_err		; Hyp.cls 5919
asm_1_3930_n_fl_ud_ok:		; Hyp.cls 5920
            ld hl, 0		; Hyp.cls 5921
            ld (asm_1_3930_n_fl_exi), hl		; Hyp.cls 5922
            ld a, 1		; Hyp.cls 5923
            ld (asm_1_3930_n_fl_exv), a		; Hyp.cls 5924
asm_1_3930_n_fl_ud_skip:                         ; on to entry Word(2) [5925]
            ld hl, (asm_1_3930_n_fl_exi)		; Hyp.cls 5926
            ld de, (asm_1_3930_n_FL_UB + 2)		; Hyp.cls 5927
            or a		; Hyp.cls 5928
            sbc hl, de		; Hyp.cls 5929
            jr z, asm_1_3930_n_fl_ud_next		; Hyp.cls 5930
            ld hl, asm_1_3930_n_FL_TN		; Hyp.cls 5931
            ld ix, asm_1_3930_n_FL_DATE		; Hyp.cls 5932
            ld c, 13		; Hyp.cls 5933
            call asm_1_3930_n_fl_cjc		; Hyp.cls 5934
            jr nc, asm_1_3930_n_fl_ud_end		; Hyp.cls 5935
            jr nz, asm_1_3930_n_fl_ud_end		; Hyp.cls 5936
            ld hl, (asm_1_3930_n_fl_exi)		; Hyp.cls 5937
            inc hl		; Hyp.cls 5938
            ld (asm_1_3930_n_fl_exi), hl		; Hyp.cls 5939
            jr asm_1_3930_n_fl_ud_skip		; Hyp.cls 5940
asm_1_3930_n_fl_ud_next:		; Hyp.cls 5941
            ld hl, asm_1_3930_n_FL_UB + 16		; Hyp.cls 5942
            ld ix, asm_1_3930_n_FL_UB + 9		; Hyp.cls 5943
            ld c, 13		; Hyp.cls 5944
            call asm_1_3930_n_fl_cjc		; Hyp.cls 5945
            jr nc, asm_1_3930_n_fl_ud_end		; Hyp.cls 5946
            jr nz, asm_1_3930_n_fl_ud_end		; Hyp.cls 5947
            ld (asm_1_3930_n_FL_UB + 4), a		; Hyp.cls 5948
            ld (asm_1_3930_n_FL_UB + 5), de		; Hyp.cls 5949
            ld (asm_1_3930_n_FL_UB + 7), bc		; Hyp.cls 5950
            ld hl, (asm_1_3930_n_fl_exi)		; Hyp.cls 5951
            inc hl		; Hyp.cls 5952
            ld (asm_1_3930_n_fl_exi), hl		; Hyp.cls 5953
            xor a		; Hyp.cls 5954
            ld b, 28		; Hyp.cls 5955
            jp asm_1_3930_n_fl_uc_back		; Hyp.cls 5956
asm_1_3930_n_fl_ud_end:		; Hyp.cls 5957
            xor a		; Hyp.cls 5958
            ld (asm_1_3930_n_fl_exv), a		; Hyp.cls 5959
            inc a		; Hyp.cls 5960
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 5961
            jp asm_1_3930_n_fp_done		; Hyp.cls 5962
    ENDIF		; Hyp.cls 5963
asm_1_3930_n_fp_end:		; Hyp.cls 5964
            ASSERT asm_1_3930_n_fp_end <= #6000, "FileCall's page code: below the search's cache (#6000)"		; Hyp.cls 5965
; ---- the service page's code (window data from #6000, copied there by FileCall 99)
            ds #6000 - $		; Hyp.cls 6185
asm_1_6069_n_sv_go:		; Hyp.cls 6186
            ld (asm_1_6069_n_sv_sp), sp		; Hyp.cls 6187
            ld hl, (var_hyp_svc_p)            ; p 0: slot t's claims freed (Main's FilesShut) [6188]
            ld a, h		; Hyp.cls 6189
            or l		; Hyp.cls 6190
            jp z, asm_1_6069_n_sv_cfree		; Hyp.cls 6191
            ld hl, (var_hyp_svc_p)            ; the request (16 bytes) from the slot [6192]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 6193
            call asm_1_6069_n_sv_sw		; Hyp.cls 6194
            push bc		; Hyp.cls 6195
            pop ix		; Hyp.cls 6196
            ld iy, (var_hyp_svp)		; Hyp.cls 6197
            ld de, asm_1_6069_n_sv_blk		; Hyp.cls 6198
            ld a, 16		; Hyp.cls 6199
            call asm_1_6069_n_sv_dx		; Hyp.cls 6200
            ld hl, (asm_1_6069_n_sv_blk + 8)     ; how many: 2K at most [6201]
            bit 7, h		; Hyp.cls 6202
            jr nz, asm_1_6069_n_sv_n2		; Hyp.cls 6203
            ld de, 2049		; Hyp.cls 6204
            or a		; Hyp.cls 6205
            sbc hl, de		; Hyp.cls 6206
            add hl, de		; Hyp.cls 6207
            jr c, asm_1_6069_n_sv_n1		; Hyp.cls 6208
asm_1_6069_n_sv_n2:		; Hyp.cls 6209
            ld hl, 2048		; Hyp.cls 6210
asm_1_6069_n_sv_n1:		; Hyp.cls 6211
            ld (asm_1_6069_n_sv_n), hl		; Hyp.cls 6212
            xor a		; Hyp.cls 6213
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 6214
            ld a, 2                 ; (the copies to the slot: its bank) [6215]
            ld (asm_1_6069_n_sv_dk), a		; Hyp.cls 6216
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6217
            ld (asm_1_6069_n_sv_ds), hl		; Hyp.cls 6218
            ld hl, (asm_1_6069_n_sv_blk + 6)		; Hyp.cls 6219
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6220
            ld a, (asm_1_6069_n_sv_blk)		; Hyp.cls 6221
            cp 10		; Hyp.cls 6222
            jp z, asm_1_6069_n_sv_mem		; Hyp.cls 6223
            cp 11		; Hyp.cls 6224
            jp z, asm_1_6069_n_sv_ptr		; Hyp.cls 6225
            cp 13		; Hyp.cls 6226
            jp z, asm_1_6069_n_sv_store		; Hyp.cls 6227
            cp 14		; Hyp.cls 6228
            jp z, asm_1_6069_n_sv_store		; Hyp.cls 6229
            cp 15		; Hyp.cls 6230
            jp z, asm_1_6069_n_sv_tab		; Hyp.cls 6231
            cp 16		; Hyp.cls 6232
            jp c, asm_1_6069_n_sv_err		; Hyp.cls 6233
            cp 20		; Hyp.cls 6234
            jp c, asm_1_6069_n_sv_claim		; Hyp.cls 6235
            cp 28		; Hyp.cls 6236
            jp c, asm_1_6069_n_sv_net		; Hyp.cls 6237
            cp 34		; Hyp.cls 6238
            jp c, asm_1_6069_n_sv_port		; Hyp.cls 6239
            jp z, asm_1_6069_n_pt_list		; Hyp.cls 6240
asm_1_6069_n_sv_err:		; Hyp.cls 6241
            ld sp, (asm_1_6069_n_sv_sp)		; Hyp.cls 6242
            ld a, 255		; Hyp.cls 6243
            ret		; Hyp.cls 6244
asm_1_6069_n_sv_ok:		; Hyp.cls 6245
            ld sp, (asm_1_6069_n_sv_sp)		; Hyp.cls 6246
            xor a		; Hyp.cls 6247
            ret		; Hyp.cls 6248
; 10: memory
asm_1_6069_n_sv_mem:		; Hyp.cls 6250
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 6251
            cp 4		; Hyp.cls 6252
            jr z, asm_1_6069_n_sv_m4             ; 4: the caller's Word(6) into slot Word(2) at Word(4) [6253]
            ld hl, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 6254
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 6255
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 6256
            or a		; Hyp.cls 6257
            jr nz, asm_1_6069_n_sv_m1		; Hyp.cls 6258
            ld de, (mem_count)      ; 0: a page (below Pages) [6259]
            push hl		; Hyp.cls 6260
            or a		; Hyp.cls 6261
            sbc hl, de		; Hyp.cls 6262
            pop hl		; Hyp.cls 6263
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 6264
            call asm_1_6069_n_sv_pgset		; Hyp.cls 6265
            ld (asm_1_6069_n_sv_ss), bc		; Hyp.cls 6266
            ld a, 1		; Hyp.cls 6267
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 6268
            jr asm_1_6069_n_sv_mgo		; Hyp.cls 6269
asm_1_6069_n_sv_m1:		; Hyp.cls 6270
            dec a		; Hyp.cls 6271
            jr nz, asm_1_6069_n_sv_m2		; Hyp.cls 6272
            ld (asm_1_6069_n_sv_ss), hl          ; 1: a ROM [6273]
            ld a, 1		; Hyp.cls 6274
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 6275
            ld a, 3		; Hyp.cls 6276
            jr asm_1_6069_n_sv_mgo1		; Hyp.cls 6277
asm_1_6069_n_sv_m2:		; Hyp.cls 6278
            dec a		; Hyp.cls 6279
            jr nz, asm_1_6069_n_sv_m3		; Hyp.cls 6280
            ld a, 4                 ; 2: main RAM [6281]
            jr asm_1_6069_n_sv_mgo1		; Hyp.cls 6282
asm_1_6069_n_sv_m3:		; Hyp.cls 6283
            dec a		; Hyp.cls 6284
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 6285
            call asm_1_6069_n_sv_slot            ; 3: a slot's memory (one in use) [6286]
            jp z, asm_1_6069_n_sv_err		; Hyp.cls 6287
            ld (asm_1_6069_n_sv_ss), de		; Hyp.cls 6288
            ld a, 2		; Hyp.cls 6289
            jr asm_1_6069_n_sv_mgo1		; Hyp.cls 6290
asm_1_6069_n_sv_mgo:		; Hyp.cls 6291
            ld a, 1		; Hyp.cls 6292
asm_1_6069_n_sv_mgo1:		; Hyp.cls 6293
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 6294
            call asm_1_6069_n_sv_copy		; Hyp.cls 6295
            jr asm_1_6069_n_sv_ok		; Hyp.cls 6296
; 10 Byte(1) 4: the caller's own Word(6) written into slot Word(2) at Word(4), Word(8) bytes
asm_1_6069_n_sv_m4:		; Hyp.cls 6298
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 6299
            call asm_1_6069_n_sv_slot            ; the target slot (one in use): DE its RAM setting [6300]
            jp z, asm_1_6069_n_sv_err		; Hyp.cls 6301
            ld (asm_1_6069_n_sv_ds), de          ; dest: that slot's bank, at Word(4) [6302]
            ld a, 2		; Hyp.cls 6303
            ld (asm_1_6069_n_sv_dk), a		; Hyp.cls 6304
            ld hl, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 6305
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6306
            ld hl, (var_hyp_svc_setting)      ; source: the caller's bank, at Word(6) [6307]
            ld (asm_1_6069_n_sv_ss), hl		; Hyp.cls 6308
            ld a, 2		; Hyp.cls 6309
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 6310
            ld hl, (asm_1_6069_n_sv_blk + 6)		; Hyp.cls 6311
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 6312
            xor a		; Hyp.cls 6313
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 6314
            call asm_1_6069_n_sv_copy		; Hyp.cls 6315
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6316
; HL = a slot number: Z when it isn't one in use, else DE = its RAM setting
asm_1_6069_n_sv_slot:		; Hyp.cls 6318
            ld a, h		; Hyp.cls 6319
            or a		; Hyp.cls 6320
            jr nz, asm_1_6069_n_sv_sl0		; Hyp.cls 6321
            or l		; Hyp.cls 6322
            ret z		; Hyp.cls 6323
            ld de, (var_hyp_svns)		; Hyp.cls 6324
            ld a, (de)		; Hyp.cls 6325
            cp l		; Hyp.cls 6326
            jr c, asm_1_6069_n_sv_sl0		; Hyp.cls 6327
            add hl, hl		; Hyp.cls 6328
            push hl		; Hyp.cls 6329
            ld de, (var_hyp_svst)		; Hyp.cls 6330
            add hl, de		; Hyp.cls 6331
            ld a, (hl)		; Hyp.cls 6332
            pop hl		; Hyp.cls 6333
            or a		; Hyp.cls 6334
            ret z		; Hyp.cls 6335
            ld de, (var_hyp_svsg)		; Hyp.cls 6336
            add hl, de		; Hyp.cls 6337
            ld e, (hl)		; Hyp.cls 6338
            inc hl		; Hyp.cls 6339
            ld d, (hl)		; Hyp.cls 6340
            or 1                    ; (NZ) [6341]
            ret		; Hyp.cls 6342
asm_1_6069_n_sv_sl0:		; Hyp.cls 6343
            xor a		; Hyp.cls 6344
            ret		; Hyp.cls 6345
; 13 / 14: a 2K block of the store (13 from the slot, 14 to it) - Byte(1) 1: from Word(4) bytes into
; the block (any part of its 16K page, not past the page's end: Pluto's KEYMAN reads a key a byte at a time)
asm_1_6069_n_sv_store:		; Hyp.cls 6348
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 6349
            ld a, h		; Hyp.cls 6350
            or a		; Hyp.cls 6351
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 6352
            ld a, l		; Hyp.cls 6353
            and 7		; Hyp.cls 6354
            add a, a		; Hyp.cls 6355
            add a, a		; Hyp.cls 6356
            add a, a		; Hyp.cls 6357
            ld (asm_1_6069_n_sv_sa + 1), a       ; the block's place in its page [6358]
            xor a		; Hyp.cls 6359
            ld (asm_1_6069_n_sv_sa), a		; Hyp.cls 6360
            srl l		; Hyp.cls 6361
            srl l		; Hyp.cls 6362
            srl l		; Hyp.cls 6363
            ld a, (asm_1_6069_n_sv_blk + 1)      ; Byte(1) 1: Word(4) bytes on from the block's start (its page's end the limit) [6364]
            or a		; Hyp.cls 6365
            jr z, asm_1_6069_n_sv_sto0		; Hyp.cls 6366
            ld a, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 6367
            ld (asm_1_6069_n_sv_sa), a		; Hyp.cls 6368
            ld a, (asm_1_6069_n_sv_blk + 5)		; Hyp.cls 6369
            ld b, a		; Hyp.cls 6370
            ld a, (asm_1_6069_n_sv_sa + 1)		; Hyp.cls 6371
            add a, b		; Hyp.cls 6372
            and #3F		; Hyp.cls 6373
            ld (asm_1_6069_n_sv_sa + 1), a		; Hyp.cls 6374
asm_1_6069_n_sv_sto0:		; Hyp.cls 6375
            ld h, #FF               ; its page: the slot's byte at #FF00 + block / 8 [6376]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 6377
            call asm_1_6069_n_sv_sw		; Hyp.cls 6378
            push bc		; Hyp.cls 6379
            pop ix		; Hyp.cls 6380
            ld iy, (var_hyp_svp)		; Hyp.cls 6381
            ld de, asm_1_6069_n_sv_tmp		; Hyp.cls 6382
            ld a, 1		; Hyp.cls 6383
            call asm_1_6069_n_sv_dx		; Hyp.cls 6384
            ld a, (asm_1_6069_n_sv_tmp)		; Hyp.cls 6385
            or a		; Hyp.cls 6386
            jp z, asm_1_6069_n_sv_err		; Hyp.cls 6387
            ld l, a		; Hyp.cls 6388
            ld h, 0		; Hyp.cls 6389
            call asm_1_6069_n_sv_pgset		; Hyp.cls 6390
            ld (asm_1_6069_n_sv_ss), bc		; Hyp.cls 6391
            ld a, 1		; Hyp.cls 6392
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 6393
            ld a, (asm_1_6069_n_sv_blk)		; Hyp.cls 6394
            cp 14		; Hyp.cls 6395
            jr z, asm_1_6069_n_sv_st1		; Hyp.cls 6396
            ld hl, (asm_1_6069_n_sv_sa)          ; 13: the slot to the page [6397]
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6398
            ld hl, (asm_1_6069_n_sv_ss)		; Hyp.cls 6399
            ld (asm_1_6069_n_sv_ds), hl		; Hyp.cls 6400
            ld a, 1		; Hyp.cls 6401
            ld (asm_1_6069_n_sv_dk), a		; Hyp.cls 6402
            ld hl, (asm_1_6069_n_sv_blk + 6)		; Hyp.cls 6403
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 6404
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6405
            ld (asm_1_6069_n_sv_ss), hl		; Hyp.cls 6406
            ld a, 2		; Hyp.cls 6407
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 6408
asm_1_6069_n_sv_st1:		; Hyp.cls 6409
            call asm_1_6069_n_sv_copy		; Hyp.cls 6410
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6411
; 11: the pointer, while the slot is in front
asm_1_6069_n_sv_ptr:		; Hyp.cls 6413
            ld hl, (var_hyp_svfr)		; Hyp.cls 6414
            ld a, (hl)		; Hyp.cls 6415
            ld hl, var_hyp_svc_t		; Hyp.cls 6416
            cp (hl)		; Hyp.cls 6417
            jp nz, asm_1_6069_n_sv_ok		; Hyp.cls 6418
            ld a, (var_hyp_pon)		; Hyp.cls 6419
            or a		; Hyp.cls 6420
            call nz, asm_1_6069_n_pt_xor		; Hyp.cls 6421
            xor a		; Hyp.cls 6422
            ld (var_hyp_pon), a		; Hyp.cls 6423
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 6424
            or a		; Hyp.cls 6425
            jp z, asm_1_6069_n_sv_ok		; Hyp.cls 6426
            ld a, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 6427
            ld hl, var_hyp_scc		; Hyp.cls 6428
            cp (hl)		; Hyp.cls 6429
            jp nc, asm_1_6069_n_sv_ok            ; (off the screen: none) [6430]
            ld (var_hyp_pox), a		; Hyp.cls 6431
            ld a, (asm_1_6069_n_sv_blk + 3)		; Hyp.cls 6432
            ld (var_hyp_poy), a		; Hyp.cls 6433
            call asm_1_6069_n_pt_xor		; Hyp.cls 6434
            ld a, 1		; Hyp.cls 6435
            ld (var_hyp_pon), a		; Hyp.cls 6436
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6437
asm_1_6069_n_pt_xor:                             ; the checkerboard XORed at pox, poy (the screen is main RAM) [6438]
            ld a, (var_hyp_poy)		; Hyp.cls 6439
            ld e, a		; Hyp.cls 6440
            ld d, 0		; Hyp.cls 6441
            ld hl, 0		; Hyp.cls 6442
            ld a, (var_hyp_scc)		; Hyp.cls 6443
            ld b, 8		; Hyp.cls 6444
asm_1_6069_n_pt_mul:		; Hyp.cls 6445
            add hl, hl		; Hyp.cls 6446
            rlca		; Hyp.cls 6447
            jr nc, asm_1_6069_n_pt_mn		; Hyp.cls 6448
            add hl, de		; Hyp.cls 6449
asm_1_6069_n_pt_mn:		; Hyp.cls 6450
            djnz asm_1_6069_n_pt_mul		; Hyp.cls 6451
            ld a, (var_hyp_pox)		; Hyp.cls 6452
            ld e, a		; Hyp.cls 6453
            add hl, de		; Hyp.cls 6454
            ld de, (var_hyp_sco)		; Hyp.cls 6455
            add hl, de		; Hyp.cls 6456
            ld a, h		; Hyp.cls 6457
            and #07		; Hyp.cls 6458
            or #C0		; Hyp.cls 6459
            ld h, a		; Hyp.cls 6460
            ld b, 4		; Hyp.cls 6461
asm_1_6069_n_pt_ln:		; Hyp.cls 6462
            ld a, (hl)		; Hyp.cls 6463
            xor #AA		; Hyp.cls 6464
            ld (hl), a		; Hyp.cls 6465
            ld a, h		; Hyp.cls 6466
            add a, 8		; Hyp.cls 6467
            ld h, a		; Hyp.cls 6468
            ld a, (hl)		; Hyp.cls 6469
            xor #55		; Hyp.cls 6470
            ld (hl), a		; Hyp.cls 6471
            ld a, h		; Hyp.cls 6472
            add a, 8		; Hyp.cls 6473
            ld h, a		; Hyp.cls 6474
            djnz asm_1_6069_n_pt_ln		; Hyp.cls 6475
            ret		; Hyp.cls 6476
; 15: a table
asm_1_6069_n_sv_tab:		; Hyp.cls 6478
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 6479
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6480
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 6481
            or a		; Hyp.cls 6482
            jr z, asm_1_6069_n_sv_t0		; Hyp.cls 6483
            dec a		; Hyp.cls 6484
            jp z, asm_1_6069_n_sv_t1		; Hyp.cls 6485
            dec a		; Hyp.cls 6486
            jp z, asm_1_6069_n_sv_t2		; Hyp.cls 6487
            dec a		; Hyp.cls 6488
            jp z, asm_1_6069_n_sv_t3		; Hyp.cls 6489
            dec a		; Hyp.cls 6490
            jp z, asm_1_6069_n_sv_t4		; Hyp.cls 6491
            jp asm_1_6069_n_sv_err		; Hyp.cls 6492
; 4: the claims - CL_N records of 10 bytes: the slot holding it (0: a free record), the unit,
; the name (8 characters, spaces after it)
asm_1_6069_n_sv_t4:		; Hyp.cls 6495
            ld hl, asm_1_6069_n_sv_cl		; Hyp.cls 6496
            ld de, (asm_1_6069_n_sv_da)		; Hyp.cls 6497
            ld bc, asm_1_6069_n_CL_N * 10		; Hyp.cls 6498
            call asm_1_6069_n_sv_out		; Hyp.cls 6499
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6500
; 0: the slots - a word how many, then from 16 a record each: state, in front, MODE, the name's
; length, the name
asm_1_6069_n_sv_t0:		; Hyp.cls 6503
            call asm_1_6069_n_sv_clr		; Hyp.cls 6504
            ld hl, (var_hyp_svns)		; Hyp.cls 6505
            ld a, (hl)		; Hyp.cls 6506
            ld (asm_1_6069_n_sv_rec), a		; Hyp.cls 6507
            ld (asm_1_6069_n_sv_tn), a		; Hyp.cls 6508
            call asm_1_6069_n_sv_out16		; Hyp.cls 6509
            ld a, 1		; Hyp.cls 6510
            ld (asm_1_6069_n_sv_tj), a		; Hyp.cls 6511
asm_1_6069_n_sv_t0lp:		; Hyp.cls 6512
            ld a, (asm_1_6069_n_sv_tn)		; Hyp.cls 6513
            ld b, a		; Hyp.cls 6514
            ld a, (asm_1_6069_n_sv_tj)		; Hyp.cls 6515
            cp b		; Hyp.cls 6516
            jr z, asm_1_6069_n_sv_t0a		; Hyp.cls 6517
            jp nc, asm_1_6069_n_sv_ok		; Hyp.cls 6518
asm_1_6069_n_sv_t0a:		; Hyp.cls 6519
            ld hl, (asm_1_6069_n_sv_da)		; Hyp.cls 6520
            ld de, 16		; Hyp.cls 6521
            add hl, de		; Hyp.cls 6522
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6523
            call asm_1_6069_n_sv_clr		; Hyp.cls 6524
            ld a, (asm_1_6069_n_sv_tj)		; Hyp.cls 6525
            ld l, a		; Hyp.cls 6526
            ld h, 0		; Hyp.cls 6527
            add hl, hl		; Hyp.cls 6528
            ld de, (var_hyp_svst)		; Hyp.cls 6529
            add hl, de		; Hyp.cls 6530
            ld a, (hl)		; Hyp.cls 6531
            ld (asm_1_6069_n_sv_rec), a          ; its state [6532]
            ld hl, (var_hyp_svfr)		; Hyp.cls 6533
            ld a, (asm_1_6069_n_sv_tj)		; Hyp.cls 6534
            cp (hl)		; Hyp.cls 6535
            jr nz, asm_1_6069_n_sv_t0b		; Hyp.cls 6536
            ld a, 1		; Hyp.cls 6537
            ld (asm_1_6069_n_sv_rec + 1), a      ; in front [6538]
asm_1_6069_n_sv_t0b:		; Hyp.cls 6539
            ld a, (asm_1_6069_n_sv_rec)		; Hyp.cls 6540
            or a		; Hyp.cls 6541
            jr z, asm_1_6069_n_sv_t0d		; Hyp.cls 6542
            ld a, (asm_1_6069_n_sv_tj)           ; its RAM setting [6543]
            ld l, a		; Hyp.cls 6544
            ld h, 0		; Hyp.cls 6545
            add hl, hl		; Hyp.cls 6546
            ld de, (var_hyp_svsg)		; Hyp.cls 6547
            add hl, de		; Hyp.cls 6548
            ld e, (hl)		; Hyp.cls 6549
            inc hl		; Hyp.cls 6550
            ld d, (hl)		; Hyp.cls 6551
            ld (asm_1_6069_n_sv_tsg), de		; Hyp.cls 6552
            ld hl, 63113          ; MODE [6553]
            ld a, 1		; Hyp.cls 6554
            call asm_1_6069_n_sv_from		; Hyp.cls 6555
            ld a, (asm_1_6069_n_sv_tmp)		; Hyp.cls 6556
            ld (asm_1_6069_n_sv_rec + 2), a		; Hyp.cls 6557
            ld a, (asm_1_6069_n_sv_rec)		; Hyp.cls 6558
            cp 2		; Hyp.cls 6559
            jr nz, asm_1_6069_n_sv_t0d		; Hyp.cls 6560
            ld de, (asm_1_6069_n_sv_tsg)		; Hyp.cls 6561
            ld hl, #F6D8            ; the program's name: its length, then 12 [6562]
            ld a, 13		; Hyp.cls 6563
            call asm_1_6069_n_sv_from		; Hyp.cls 6564
            ld a, (asm_1_6069_n_sv_tmp)		; Hyp.cls 6565
            cp 13		; Hyp.cls 6566
            jr c, asm_1_6069_n_sv_t0c		; Hyp.cls 6567
            ld a, 12		; Hyp.cls 6568
asm_1_6069_n_sv_t0c:		; Hyp.cls 6569
            ld (asm_1_6069_n_sv_rec + 3), a		; Hyp.cls 6570
            ld hl, asm_1_6069_n_sv_tmp + 1		; Hyp.cls 6571
            ld de, asm_1_6069_n_sv_rec + 4		; Hyp.cls 6572
            ld bc, 12		; Hyp.cls 6573
            ldir		; Hyp.cls 6574
asm_1_6069_n_sv_t0d:		; Hyp.cls 6575
            ld hl, asm_1_6069_n_sv_tj		; Hyp.cls 6576
            push hl		; Hyp.cls 6577
            call asm_1_6069_n_sv_out16		; Hyp.cls 6578
            pop hl		; Hyp.cls 6579
            inc (hl)		; Hyp.cls 6580
            jp asm_1_6069_n_sv_t0lp		; Hyp.cls 6581
; 1: the memory - words: the tables' end, the top, the pages, total K, free pages; from 16 a byte a page
asm_1_6069_n_sv_t1:		; Hyp.cls 6583
            call asm_1_6069_n_sv_clr		; Hyp.cls 6584
            ld hl, (mem_tend)		; Hyp.cls 6585
            ld (asm_1_6069_n_sv_rec), hl		; Hyp.cls 6586
            call mem_top		; Hyp.cls 6587
            ld (asm_1_6069_n_sv_rec + 2), hl		; Hyp.cls 6588
            ld hl, (mem_count)		; Hyp.cls 6589
            ld (asm_1_6069_n_sv_rec + 4), hl		; Hyp.cls 6590
            call mem_ramsize		; Hyp.cls 6591
            ld (asm_1_6069_n_sv_rec + 6), hl		; Hyp.cls 6592
            call mem_freepages		; Hyp.cls 6593
            ld (asm_1_6069_n_sv_rec + 8), hl		; Hyp.cls 6594
            ld hl, asm_1_6069_n_sv_rec		; Hyp.cls 6595
            ld de, (asm_1_6069_n_sv_da)		; Hyp.cls 6596
            ld bc, 18               ; (and pages 0, 1: 0) [6597]
            call asm_1_6069_n_sv_out		; Hyp.cls 6598
            ld hl, (mem_count)      ; pages 2 on: the RAT (2030 at most) [6599]
            dec hl		; Hyp.cls 6600
            ld a, h		; Hyp.cls 6601
            or l		; Hyp.cls 6602
            jp z, asm_1_6069_n_sv_ok		; Hyp.cls 6603
            ld de, 2031		; Hyp.cls 6604
            or a		; Hyp.cls 6605
            sbc hl, de		; Hyp.cls 6606
            add hl, de		; Hyp.cls 6607
            jr c, asm_1_6069_n_sv_t1a		; Hyp.cls 6608
            ld hl, 2030		; Hyp.cls 6609
asm_1_6069_n_sv_t1a:		; Hyp.cls 6610
            ld (asm_1_6069_n_sv_n), hl		; Hyp.cls 6611
            ld hl, (mem_ttype)		; Hyp.cls 6612
            inc hl		; Hyp.cls 6613
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 6614
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 6615
            ld de, 18		; Hyp.cls 6616
            add hl, de		; Hyp.cls 6617
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6618
            xor a		; Hyp.cls 6619
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 6620
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 6621
            call asm_1_6069_n_sv_copy		; Hyp.cls 6622
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6623
; 2: the upper ROMs 0-31 - 64 bytes each: the first 16, then 48 of the name table (0s if none)
asm_1_6069_n_sv_t2:		; Hyp.cls 6625
    IFDEF NTC_MSXDOS		; Hyp.cls 6626
            jp asm_1_6069_n_sv_err               ; zxn: no upper ROMs [6627]
    ENDIF		; Hyp.cls 6628
            xor a		; Hyp.cls 6629
            ld (asm_1_6069_n_sv_tj), a		; Hyp.cls 6630
asm_1_6069_n_sv_t2lp:		; Hyp.cls 6631
            call asm_1_6069_n_sv_clr		; Hyp.cls 6632
            ld a, (asm_1_6069_n_sv_tj)		; Hyp.cls 6633
            ld c, a		; Hyp.cls 6634
            call #B90F              ; KL ROM SELECT (#C000 only: this code at #6000 stays) [6635]
            di		; Hyp.cls 6636
            push bc		; Hyp.cls 6637
            ld hl, #C000		; Hyp.cls 6638
            ld de, asm_1_6069_n_sv_rec		; Hyp.cls 6639
            ld bc, 16		; Hyp.cls 6640
            ldir		; Hyp.cls 6641
            ld hl, (asm_1_6069_n_sv_rec + 4)		; Hyp.cls 6642
            ld a, h		; Hyp.cls 6643
            and #C0		; Hyp.cls 6644
            cp #C0		; Hyp.cls 6645
            jr nz, asm_1_6069_n_sv_t2a		; Hyp.cls 6646
            ld de, #FF90		; Hyp.cls 6647
            or a		; Hyp.cls 6648
            sbc hl, de		; Hyp.cls 6649
            add hl, de		; Hyp.cls 6650
            jr nc, asm_1_6069_n_sv_t2a		; Hyp.cls 6651
            ld de, asm_1_6069_n_sv_rec + 16		; Hyp.cls 6652
            ld bc, 48		; Hyp.cls 6653
            ldir		; Hyp.cls 6654
asm_1_6069_n_sv_t2a:		; Hyp.cls 6655
            pop bc		; Hyp.cls 6656
            call #B918              ; KL ROM DESELECT [6657]
            di		; Hyp.cls 6658
            ld hl, asm_1_6069_n_sv_rec		; Hyp.cls 6659
            ld de, (asm_1_6069_n_sv_da)		; Hyp.cls 6660
            ld bc, 64		; Hyp.cls 6661
            call asm_1_6069_n_sv_out		; Hyp.cls 6662
            ld hl, (asm_1_6069_n_sv_da)		; Hyp.cls 6663
            ld de, 64		; Hyp.cls 6664
            add hl, de		; Hyp.cls 6665
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6666
            ld hl, asm_1_6069_n_sv_tj		; Hyp.cls 6667
            inc (hl)		; Hyp.cls 6668
            ld a, (hl)		; Hyp.cls 6669
            cp 32		; Hyp.cls 6670
            jr c, asm_1_6069_n_sv_t2lp		; Hyp.cls 6671
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6672
; 3: the RAM discs - the driver's table (its page, #6A00: 128 bytes), 0s if none
asm_1_6069_n_sv_t3:		; Hyp.cls 6674
            call asm_1_6069_n_sv_clr		; Hyp.cls 6675
            ld hl, (var_hyp_svdp)		; Hyp.cls 6676
            ld e, (hl)		; Hyp.cls 6677
            inc hl		; Hyp.cls 6678
            ld d, (hl)		; Hyp.cls 6679
            ld a, d		; Hyp.cls 6680
            or e		; Hyp.cls 6681
            jr z, asm_1_6069_n_sv_t3a		; Hyp.cls 6682
            ex de, hl		; Hyp.cls 6683
            call asm_1_6069_n_sv_pgset		; Hyp.cls 6684
            ld (asm_1_6069_n_sv_ss), bc		; Hyp.cls 6685
            ld hl, #6A00		; Hyp.cls 6686
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 6687
            ld hl, 128		; Hyp.cls 6688
            ld (asm_1_6069_n_sv_n), hl		; Hyp.cls 6689
            ld a, 1		; Hyp.cls 6690
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 6691
            xor a		; Hyp.cls 6692
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 6693
            call asm_1_6069_n_sv_copy		; Hyp.cls 6694
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6695
asm_1_6069_n_sv_t3a:		; Hyp.cls 6696
            ld hl, asm_1_6069_n_sv_rec		; Hyp.cls 6697
            ld de, (asm_1_6069_n_sv_da)		; Hyp.cls 6698
            ld bc, 128		; Hyp.cls 6699
            call asm_1_6069_n_sv_out		; Hyp.cls 6700
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6701
; sv_from - A bytes from slot (sv_tsg's) HL into sv_tmp
asm_1_6069_n_sv_from:		; Hyp.cls 6703
            ld de, (asm_1_6069_n_sv_tsg)		; Hyp.cls 6704
            push af		; Hyp.cls 6705
            call asm_1_6069_n_sv_sw		; Hyp.cls 6706
            push bc		; Hyp.cls 6707
            pop ix		; Hyp.cls 6708
            ld iy, (var_hyp_svp)		; Hyp.cls 6709
            ld de, asm_1_6069_n_sv_tmp		; Hyp.cls 6710
            pop af		; Hyp.cls 6711
            jp asm_1_6069_n_sv_dx		; Hyp.cls 6712
; sv_clr - sv_rec (128 bytes) 0
asm_1_6069_n_sv_clr:		; Hyp.cls 6714
            ld hl, asm_1_6069_n_sv_rec		; Hyp.cls 6715
            ld de, asm_1_6069_n_sv_rec + 1		; Hyp.cls 6716
            ld bc, 127		; Hyp.cls 6717
            ld (hl), 0		; Hyp.cls 6718
            ldir		; Hyp.cls 6719
            ret		; Hyp.cls 6720
; sv_out16 - sv_rec's first 16 to the slot at sv_da; sv_out - BC bytes from HL (here) to the slot's DE
asm_1_6069_n_sv_out16:		; Hyp.cls 6722
            ld hl, asm_1_6069_n_sv_rec		; Hyp.cls 6723
            ld de, (asm_1_6069_n_sv_da)		; Hyp.cls 6724
            ld bc, 16		; Hyp.cls 6725
asm_1_6069_n_sv_out:		; Hyp.cls 6726
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 6727
            ld (asm_1_6069_n_sv_da), de		; Hyp.cls 6728
            ld (asm_1_6069_n_sv_n), bc		; Hyp.cls 6729
            ld a, 1		; Hyp.cls 6730
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 6731
            ld hl, (var_hyp_svp)		; Hyp.cls 6732
            ld (asm_1_6069_n_sv_ss), hl		; Hyp.cls 6733
            xor a		; Hyp.cls 6734
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 6735
            ld hl, (asm_1_6069_n_sv_da)		; Hyp.cls 6736
            push hl		; Hyp.cls 6737
            call asm_1_6069_n_sv_copy		; Hyp.cls 6738
            pop hl		; Hyp.cls 6739
            ld (asm_1_6069_n_sv_da), hl          ; (where it went: kept) [6740]
            ret		; Hyp.cls 6741
; sv_copy - sv_n bytes from the source (sv_sk: 0 main RAM outside the window, 1 a page - RAM setting
; sv_ss, 2 a bank - C2 setting sv_ss, 3 ROM sv_ss, 4 main RAM anywhere) at sv_sa to the
; destination (sv_dk: 1 a page, 2 a bank; sv_ds) at sv_da, 128 at most a go, none across a 16K
; page's end; sv_stop: at the source's page end, stop
asm_1_6069_n_sv_copy:		; Hyp.cls 6746
            ld hl, (asm_1_6069_n_sv_n)		; Hyp.cls 6747
            ld a, h		; Hyp.cls 6748
            or l		; Hyp.cls 6749
            ret z		; Hyp.cls 6750
            ld bc, 128		; Hyp.cls 6751
            or a		; Hyp.cls 6752
            sbc hl, bc		; Hyp.cls 6753
            add hl, bc		; Hyp.cls 6754
            jr nc, asm_1_6069_n_sc_c1		; Hyp.cls 6755
            ld b, h		; Hyp.cls 6756
            ld c, l		; Hyp.cls 6757
asm_1_6069_n_sc_c1:		; Hyp.cls 6758
            ld (asm_1_6069_n_sv_c), bc		; Hyp.cls 6759
            ld a, (asm_1_6069_n_sv_sk)		; Hyp.cls 6760
            or a		; Hyp.cls 6761
            jr z, asm_1_6069_n_sc_dl		; Hyp.cls 6762
            ld hl, (asm_1_6069_n_sv_sa)		; Hyp.cls 6763
            call asm_1_6069_n_sc_room		; Hyp.cls 6764
asm_1_6069_n_sc_dl:		; Hyp.cls 6765
            ld hl, (asm_1_6069_n_sv_da)		; Hyp.cls 6766
            call asm_1_6069_n_sc_room		; Hyp.cls 6767
            ld a, (asm_1_6069_n_sv_sk)           ; the source: IX its RAM setting, HL where [6768]
            ld hl, (asm_1_6069_n_sv_sa)		; Hyp.cls 6769
            ld ix, 0		; Hyp.cls 6770
            or a		; Hyp.cls 6771
            jr z, asm_1_6069_n_sc_sok		; Hyp.cls 6772
            cp 1		; Hyp.cls 6773
            jr nz, asm_1_6069_n_sc_s2		; Hyp.cls 6774
            ld ix, (asm_1_6069_n_sv_ss)		; Hyp.cls 6775
            call asm_1_6069_n_sc_win		; Hyp.cls 6776
            jr asm_1_6069_n_sc_sok		; Hyp.cls 6777
asm_1_6069_n_sc_s2:		; Hyp.cls 6778
            cp 2		; Hyp.cls 6779
            jr nz, asm_1_6069_n_sc_s3		; Hyp.cls 6780
            ld de, (asm_1_6069_n_sv_ss)		; Hyp.cls 6781
            call asm_1_6069_n_sv_sw		; Hyp.cls 6782
            push bc		; Hyp.cls 6783
            pop ix		; Hyp.cls 6784
            jr asm_1_6069_n_sc_sok		; Hyp.cls 6785
asm_1_6069_n_sc_s3:		; Hyp.cls 6786
            cp 3		; Hyp.cls 6787
            jr nz, asm_1_6069_n_sc_s4		; Hyp.cls 6788
    IFDEF NTC_MSXDOS		; Hyp.cls 6789
            jp asm_1_6069_n_sv_err               ; zxn: no upper ROMs [6790]
    ENDIF		; Hyp.cls 6791
            ld a, (asm_1_6069_n_sv_ss)           ; a ROM: its bytes into buf first [6792]
            ld c, a		; Hyp.cls 6793
            call #B90F              ; KL ROM SELECT [6794]
            di		; Hyp.cls 6795
            push bc		; Hyp.cls 6796
            ld hl, (asm_1_6069_n_sv_sa)		; Hyp.cls 6797
            ld a, h		; Hyp.cls 6798
            or #C0		; Hyp.cls 6799
            ld h, a		; Hyp.cls 6800
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6801
            ld bc, (asm_1_6069_n_sv_c)		; Hyp.cls 6802
            ldir		; Hyp.cls 6803
            pop bc		; Hyp.cls 6804
            call #B918              ; KL ROM DESELECT [6805]
            di		; Hyp.cls 6806
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6807
            jr asm_1_6069_n_sc_sok		; Hyp.cls 6808
asm_1_6069_n_sc_s4:		; Hyp.cls 6809
            ld a, h                 ; main RAM: its #4000-#7FFF is page 1 [6810]
            and #C0		; Hyp.cls 6811
            cp #40		; Hyp.cls 6812
            jr nz, asm_1_6069_n_sc_sok		; Hyp.cls 6813
            push hl		; Hyp.cls 6814
            ld hl, 1		; Hyp.cls 6815
            call asm_1_6069_n_sv_pgset		; Hyp.cls 6816
            pop hl		; Hyp.cls 6817
            push bc		; Hyp.cls 6818
            pop ix		; Hyp.cls 6819
asm_1_6069_n_sc_sok:		; Hyp.cls 6820
            push hl		; Hyp.cls 6821
            ld a, (asm_1_6069_n_sv_dk)           ; the destination: IY, DE [6822]
            ld hl, (asm_1_6069_n_sv_da)		; Hyp.cls 6823
            cp 1		; Hyp.cls 6824
            jr nz, asm_1_6069_n_sc_d2		; Hyp.cls 6825
            ld iy, (asm_1_6069_n_sv_ds)		; Hyp.cls 6826
            call asm_1_6069_n_sc_win		; Hyp.cls 6827
            jr asm_1_6069_n_sc_dok		; Hyp.cls 6828
asm_1_6069_n_sc_d2:		; Hyp.cls 6829
            ld de, (asm_1_6069_n_sv_ds)		; Hyp.cls 6830
            call asm_1_6069_n_sv_sw		; Hyp.cls 6831
            push bc		; Hyp.cls 6832
            pop iy		; Hyp.cls 6833
asm_1_6069_n_sc_dok:		; Hyp.cls 6834
            ex de, hl		; Hyp.cls 6835
            pop hl		; Hyp.cls 6836
            ld a, (asm_1_6069_n_sv_c)		; Hyp.cls 6837
            call asm_1_6069_n_sv_dx		; Hyp.cls 6838
            ld bc, (asm_1_6069_n_sv_c)		; Hyp.cls 6839
            ld hl, (asm_1_6069_n_sv_sa)		; Hyp.cls 6840
            add hl, bc		; Hyp.cls 6841
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 6842
            ld hl, (asm_1_6069_n_sv_da)		; Hyp.cls 6843
            add hl, bc		; Hyp.cls 6844
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 6845
            ld hl, (asm_1_6069_n_sv_n)		; Hyp.cls 6846
            or a		; Hyp.cls 6847
            sbc hl, bc		; Hyp.cls 6848
            ld (asm_1_6069_n_sv_n), hl		; Hyp.cls 6849
            ld a, (asm_1_6069_n_sv_stop)		; Hyp.cls 6850
            or a		; Hyp.cls 6851
            jp z, asm_1_6069_n_sv_copy		; Hyp.cls 6852
            ld a, (asm_1_6069_n_sv_sa + 1)		; Hyp.cls 6853
            and #3F		; Hyp.cls 6854
            ld b, a		; Hyp.cls 6855
            ld a, (asm_1_6069_n_sv_sa)		; Hyp.cls 6856
            or b		; Hyp.cls 6857
            jp nz, asm_1_6069_n_sv_copy		; Hyp.cls 6858
            ret		; Hyp.cls 6859
asm_1_6069_n_sc_room:                            ; sv_c no more than to HL's 16K page's end [6860]
            ld a, h		; Hyp.cls 6861
            and #3F		; Hyp.cls 6862
            ld h, a		; Hyp.cls 6863
            ex de, hl		; Hyp.cls 6864
            ld hl, 16384		; Hyp.cls 6865
            or a		; Hyp.cls 6866
            sbc hl, de		; Hyp.cls 6867
            ld de, (asm_1_6069_n_sv_c)		; Hyp.cls 6868
            or a		; Hyp.cls 6869
            sbc hl, de		; Hyp.cls 6870
            ret nc		; Hyp.cls 6871
            add hl, de		; Hyp.cls 6872
            ld (asm_1_6069_n_sv_c), hl		; Hyp.cls 6873
            ret		; Hyp.cls 6874
asm_1_6069_n_sc_win:                             ; HL: its place in the window [6875]
            ld a, h		; Hyp.cls 6876
            and #3F		; Hyp.cls 6877
            or #40		; Hyp.cls 6878
            ld h, a		; Hyp.cls 6879
            ret		; Hyp.cls 6880
; sv_sw - DE = a bank's C2 setting, HL = an address in it: BC = the setting with its page in the
; window, HL = the address there
asm_1_6069_n_sv_sw:		; Hyp.cls 6883
            ld a, h		; Hyp.cls 6884
            rlca		; Hyp.cls 6885
            rlca		; Hyp.cls 6886
            and 3		; Hyp.cls 6887
            add a, 4		; Hyp.cls 6888
            ld b, a		; Hyp.cls 6889
            ld a, e		; Hyp.cls 6890
            and #F8		; Hyp.cls 6891
            or b		; Hyp.cls 6892
            ld c, a		; Hyp.cls 6893
            ld b, d		; Hyp.cls 6894
            jr asm_1_6069_n_sc_win		; Hyp.cls 6895
; sv_pgset - HL = a page: BC = its RAM setting (the Memory class's port table; 0 main RAM)
asm_1_6069_n_sv_pgset:		; Hyp.cls 6897
            ld a, h		; Hyp.cls 6898
            or l		; Hyp.cls 6899
            ld bc, #7FC0		; Hyp.cls 6900
            ret z		; Hyp.cls 6901
            add hl, hl		; Hyp.cls 6902
            ld de, (mem_tport)		; Hyp.cls 6903
            add hl, de		; Hyp.cls 6904
            dec hl		; Hyp.cls 6905
            ld b, (hl)		; Hyp.cls 6906
            dec hl		; Hyp.cls 6907
            ld c, (hl)		; Hyp.cls 6908
            ret		; Hyp.cls 6909
; ---- 16-19: the claims - hardware a program drives itself (FDC, SOUND, MF2, NVRAM, M4 ...): a
; name (Byte(2-9): 8 characters, spaces after) and a unit (Byte(1): which of them - a LUN), held
; by one slot at a time; all a slot's freed when its program ends, is killed or reset (p 0). The
; answer: 16 claim - 0 yours (now, or already), else the slot holding it (255: CL_N in use);
; 17 release - 0 done, 1 not yours; 18 take - yours now, whoever had it: the slot that had it
; (0 nobody); 19 held - 0 yours, else the slot holding it (254 nobody)
asm_1_6069_n_CL_N:       equ 16		; Hyp.cls 6916
asm_1_6069_n_sv_claim:		; Hyp.cls 6917
            ld b, a                 ; B = the op [6918]
            call asm_1_6069_n_cl_find            ; Z: HL = its record [6919]
            ld a, (var_hyp_svc_t)		; Hyp.cls 6920
            ld c, a                 ; C = this slot [6921]
            jr nz, asm_1_6069_n_cl_none		; Hyp.cls 6922
            ld a, b		; Hyp.cls 6923
            cp 17		; Hyp.cls 6924
            jr z, asm_1_6069_n_cl_rel		; Hyp.cls 6925
            ld a, (hl)              ; who has it [6926]
            ld (asm_1_6069_n_sv_tn), a		; Hyp.cls 6927
            ld a, b		; Hyp.cls 6928
            cp 18		; Hyp.cls 6929
            jr nz, asm_1_6069_n_cl_who		; Hyp.cls 6930
            ld (hl), c              ; 18: taken [6931]
            ld a, (asm_1_6069_n_sv_tn)		; Hyp.cls 6932
            jr asm_1_6069_n_cl_ret		; Hyp.cls 6933
asm_1_6069_n_cl_who:		; Hyp.cls 6934
            ld a, (asm_1_6069_n_sv_tn)           ; 16, 19: 0 when it is this slot's [6935]
            cp c		; Hyp.cls 6936
            jp z, asm_1_6069_n_sv_ok		; Hyp.cls 6937
            jr asm_1_6069_n_cl_ret		; Hyp.cls 6938
asm_1_6069_n_cl_rel:		; Hyp.cls 6939
            ld a, (hl)		; Hyp.cls 6940
            cp c		; Hyp.cls 6941
            jr nz, asm_1_6069_n_cl_one		; Hyp.cls 6942
            ld (hl), 0		; Hyp.cls 6943
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6944
asm_1_6069_n_cl_none:		; Hyp.cls 6945
            ld a, b		; Hyp.cls 6946
            cp 17		; Hyp.cls 6947
            jr z, asm_1_6069_n_cl_one		; Hyp.cls 6948
            cp 19		; Hyp.cls 6949
            ld a, 254		; Hyp.cls 6950
            jr z, asm_1_6069_n_cl_ret		; Hyp.cls 6951
            ld hl, asm_1_6069_n_sv_cl            ; 16, 18: into a free record [6952]
            ld de, 10		; Hyp.cls 6953
            ld b, asm_1_6069_n_CL_N		; Hyp.cls 6954
asm_1_6069_n_cl_fr:		; Hyp.cls 6955
            ld a, (hl)		; Hyp.cls 6956
            or a		; Hyp.cls 6957
            jr z, asm_1_6069_n_cl_put		; Hyp.cls 6958
            add hl, de		; Hyp.cls 6959
            djnz asm_1_6069_n_cl_fr		; Hyp.cls 6960
            jp asm_1_6069_n_sv_err		; Hyp.cls 6961
asm_1_6069_n_cl_put:		; Hyp.cls 6962
            ld (hl), c		; Hyp.cls 6963
            inc hl		; Hyp.cls 6964
            ex de, hl		; Hyp.cls 6965
            ld hl, asm_1_6069_n_sv_blk + 1		; Hyp.cls 6966
            ld bc, 9		; Hyp.cls 6967
            ldir		; Hyp.cls 6968
            jp asm_1_6069_n_sv_ok		; Hyp.cls 6969
asm_1_6069_n_cl_one:		; Hyp.cls 6970
            ld a, 1		; Hyp.cls 6971
asm_1_6069_n_cl_ret:		; Hyp.cls 6972
            ld sp, (asm_1_6069_n_sv_sp)		; Hyp.cls 6973
            ret		; Hyp.cls 6974
; cl_find - Z: HL = the record with sv_blk's unit and name, else NZ (B kept)
asm_1_6069_n_cl_find:		; Hyp.cls 6976
            ld hl, asm_1_6069_n_sv_cl		; Hyp.cls 6977
            ld c, asm_1_6069_n_CL_N		; Hyp.cls 6978
asm_1_6069_n_cl_f1:		; Hyp.cls 6979
            ld a, (hl)		; Hyp.cls 6980
            or a		; Hyp.cls 6981
            jr z, asm_1_6069_n_cl_f3             ; (a free record) [6982]
            push hl		; Hyp.cls 6983
            push bc		; Hyp.cls 6984
            inc hl		; Hyp.cls 6985
            ld de, asm_1_6069_n_sv_blk + 1		; Hyp.cls 6986
            ld b, 9		; Hyp.cls 6987
asm_1_6069_n_cl_f2:		; Hyp.cls 6988
            ld a, (de)		; Hyp.cls 6989
            cp (hl)		; Hyp.cls 6990
            jr nz, asm_1_6069_n_cl_f4		; Hyp.cls 6991
            inc hl		; Hyp.cls 6992
            inc de		; Hyp.cls 6993
            djnz asm_1_6069_n_cl_f2		; Hyp.cls 6994
asm_1_6069_n_cl_f4:		; Hyp.cls 6995
            pop bc		; Hyp.cls 6996
            pop hl		; Hyp.cls 6997
            ret z		; Hyp.cls 6998
asm_1_6069_n_cl_f3:		; Hyp.cls 6999
            ld de, 10		; Hyp.cls 7000
            add hl, de		; Hyp.cls 7001
            dec c		; Hyp.cls 7002
            jr nz, asm_1_6069_n_cl_f1		; Hyp.cls 7003
            or 1		; Hyp.cls 7004
            ret		; Hyp.cls 7005
; p 0: slot t's claims all freed
asm_1_6069_n_sv_cfree:		; Hyp.cls 7007
            ld a, (var_hyp_svc_t)		; Hyp.cls 7008
            ld c, a		; Hyp.cls 7009
            ld hl, asm_1_6069_n_sv_cl		; Hyp.cls 7010
            ld de, 10		; Hyp.cls 7011
            ld b, asm_1_6069_n_CL_N		; Hyp.cls 7012
asm_1_6069_n_cl_cf:		; Hyp.cls 7013
            ld a, (hl)		; Hyp.cls 7014
            cp c		; Hyp.cls 7015
            jr nz, asm_1_6069_n_cl_cf1		; Hyp.cls 7016
            ld (hl), 0		; Hyp.cls 7017
asm_1_6069_n_cl_cf1:		; Hyp.cls 7018
            add hl, de		; Hyp.cls 7019
            djnz asm_1_6069_n_cl_cf		; Hyp.cls 7020
            call asm_1_6069_n_pt_free            ; its ports closed, its calls forgotten (C = the slot) [7021]
            ld a, (asm_1_6069_n_nt_rom)          ; its sockets closed [7022]
            inc a		; Hyp.cls 7023
            jp z, asm_1_6069_n_sv_ok		; Hyp.cls 7024
            ld b, 0		; Hyp.cls 7025
asm_1_6069_n_cl_cs:		; Hyp.cls 7026
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 7027
            ld e, b		; Hyp.cls 7028
            ld d, 0		; Hyp.cls 7029
            add hl, de		; Hyp.cls 7030
            ld a, (hl)		; Hyp.cls 7031
            cp c		; Hyp.cls 7032
            jr nz, asm_1_6069_n_cl_cs1		; Hyp.cls 7033
            push bc		; Hyp.cls 7034
            ld a, b		; Hyp.cls 7035
            call asm_1_6069_n_nt_close		; Hyp.cls 7036
            pop bc		; Hyp.cls 7037
asm_1_6069_n_cl_cs1:		; Hyp.cls 7038
            inc b		; Hyp.cls 7039
            ld a, b		; Hyp.cls 7040
            cp 8		; Hyp.cls 7041
            jr c, asm_1_6069_n_cl_cs		; Hyp.cls 7042
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7043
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
asm_1_6069_n_NT_N:       equ 8                   ; sockets 0-7 [7065]
asm_1_6069_n_sv_net:		; Hyp.cls 7066
    IFDEF NTC_MSXDOS		; Hyp.cls 7067
            jp asm_1_6069_n_es_net               ; zxn: the ESP (below) [7068]
    ENDIF		; Hyp.cls 7069
            ld b, a		; Hyp.cls 7070
            cp 20		; Hyp.cls 7071
            jr z, asm_1_6069_n_nt_20		; Hyp.cls 7072
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 7073
            inc a		; Hyp.cls 7074
            jp z, asm_1_6069_n_sv_err            ; (no network) [7075]
            ld a, b		; Hyp.cls 7076
            cp 21		; Hyp.cls 7077
            jp z, asm_1_6069_n_nt_look		; Hyp.cls 7078
            cp 23		; Hyp.cls 7079
            jp z, asm_1_6069_n_nt_sock		; Hyp.cls 7080
            call asm_1_6069_n_nt_chk             ; (the rest: one of the slot's sockets) [7081]
            ld a, b		; Hyp.cls 7082
            cp 22		; Hyp.cls 7083
            jp z, asm_1_6069_n_nt_stat		; Hyp.cls 7084
            cp 24		; Hyp.cls 7085
            jp z, asm_1_6069_n_nt_conn		; Hyp.cls 7086
            cp 25		; Hyp.cls 7087
            jp z, asm_1_6069_n_nt_send		; Hyp.cls 7088
            cp 26		; Hyp.cls 7089
            jp z, asm_1_6069_n_nt_recv		; Hyp.cls 7090
            ld a, (asm_1_6069_n_sv_blk + 1)      ; 27 [7091]
            call asm_1_6069_n_nt_close		; Hyp.cls 7092
            jp asm_1_6069_n_nt_ans		; Hyp.cls 7093
asm_1_6069_n_nt_20:		; Hyp.cls 7094
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7095
            or a		; Hyp.cls 7096
            jr nz, asm_1_6069_n_nt_20a		; Hyp.cls 7097
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 7098
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7099
asm_1_6069_n_nt_20a:		; Hyp.cls 7100
            cp 7		; Hyp.cls 7101
            jp z, asm_1_6069_n_nt_shared		; Hyp.cls 7102
            cp 6		; Hyp.cls 7103
            jp z, asm_1_6069_n_nt_boot		; Hyp.cls 7104
            cp 5		; Hyp.cls 7105
            jp z, asm_1_6069_n_nt_host		; Hyp.cls 7106
            cp 4		; Hyp.cls 7107
            jr z, asm_1_6069_n_nt_uptime		; Hyp.cls 7108
            cp 3		; Hyp.cls 7109
            jr z, asm_1_6069_n_nt_time		; Hyp.cls 7110
            dec a		; Hyp.cls 7111
            jp nz, asm_1_6069_n_nt_off		; Hyp.cls 7112
    IFDEF NTC_MSXDOS		; Hyp.cls 7113
            jp asm_1_6069_n_sv_err               ; zxn: no M4 (the Next's own network is to come) [7114]
    ENDIF		; Hyp.cls 7115
            ld a, (asm_1_6069_n_sv_blk + 2)      ; on: the M4's ROM, where its answers and sockets are [7116]
            ld (asm_1_6069_n_nt_rom), a		; Hyp.cls 7117
            ld a, 1                 ; the network indicator: up [7118]
            ld (var_hyp_ntu), a		; Hyp.cls 7119
            ld hl, #FF02		; Hyp.cls 7120
            ld de, asm_1_6069_n_nt_rsp		; Hyp.cls 7121
            ld bc, 2		; Hyp.cls 7122
            call asm_1_6069_n_nt_rd		; Hyp.cls 7123
            ld hl, #FF06		; Hyp.cls 7124
            ld de, asm_1_6069_n_nt_skt		; Hyp.cls 7125
            ld bc, 2		; Hyp.cls 7126
            call asm_1_6069_n_nt_rd		; Hyp.cls 7127
            ld c, 255               ; M4 0: CyborgOS's [7128]
            call asm_1_6069_n_nt_m4c		; Hyp.cls 7129
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7130
asm_1_6069_n_nt_off:		; Hyp.cls 7131
    IFDEF NTC_MSXDOS		; Hyp.cls 7132
            jp asm_1_6069_n_sv_ok                ; zxn: nothing to close [7133]
    ENDIF		; Hyp.cls 7134
            ld b, 0                 ; off: every socket closed, M4 0 given back [7135]
asm_1_6069_n_nt_of1:		; Hyp.cls 7136
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 7137
            ld e, b		; Hyp.cls 7138
            ld d, 0		; Hyp.cls 7139
            add hl, de		; Hyp.cls 7140
            ld a, (hl)		; Hyp.cls 7141
            or a		; Hyp.cls 7142
            jr z, asm_1_6069_n_nt_of2		; Hyp.cls 7143
            push bc		; Hyp.cls 7144
            ld a, b		; Hyp.cls 7145
            call asm_1_6069_n_nt_close		; Hyp.cls 7146
            pop bc		; Hyp.cls 7147
asm_1_6069_n_nt_of2:		; Hyp.cls 7148
            inc b		; Hyp.cls 7149
            ld a, b		; Hyp.cls 7150
            cp asm_1_6069_n_NT_N		; Hyp.cls 7151
            jr c, asm_1_6069_n_nt_of1		; Hyp.cls 7152
            ld c, 0		; Hyp.cls 7153
            call asm_1_6069_n_nt_m4c		; Hyp.cls 7154
            ld a, 255		; Hyp.cls 7155
            ld (asm_1_6069_n_nt_rom), a		; Hyp.cls 7156
            xor a                   ; the network indicator: off [7157]
            ld (var_hyp_ntu), a		; Hyp.cls 7158
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7159
asm_1_6069_n_nt_time:		; Hyp.cls 7160
    IFDEF NTC_MSXDOS		; Hyp.cls 7161
            call msx_t300               ; zxn: the interrupt count (300 a second, as the CPC's) [7162]
    ELSE		; Hyp.cls 7163
            call #BD0D              ; 3: KL TIME PLEASE - its low word (300 a second) to Word(6) [7164]
            di		; Hyp.cls 7165
    ENDIF		; Hyp.cls 7166
            ld (asm_1_6069_n_sv_tmp + 4), hl		; Hyp.cls 7167
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7168
            ld de, 6		; Hyp.cls 7169
            add hl, de		; Hyp.cls 7170
            ex de, hl		; Hyp.cls 7171
            ld hl, asm_1_6069_n_sv_tmp + 4		; Hyp.cls 7172
            ld bc, 2		; Hyp.cls 7173
            call asm_1_6069_n_sv_out		; Hyp.cls 7174
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7175
asm_1_6069_n_nt_uptime:		; Hyp.cls 7176
    IFDEF NTC_MSXDOS		; Hyp.cls 7177
            call msx_t300               ; zxn: the interrupt count (16 bits: wraps at 65536 / 300 s) [7178]
            ld de, 0		; Hyp.cls 7179
    ELSE		; Hyp.cls 7180
            call #BD0D              ; 4: KL TIME PLEASE - all 32 bits (300 a second since the reset) to Word(6), Word(8) [7181]
            di		; Hyp.cls 7182
    ENDIF		; Hyp.cls 7183
            ld (asm_1_6069_n_sv_tmp + 4), hl		; Hyp.cls 7184
            ld (asm_1_6069_n_sv_tmp + 6), de		; Hyp.cls 7185
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7186
            ld de, 6		; Hyp.cls 7187
            add hl, de		; Hyp.cls 7188
            ex de, hl		; Hyp.cls 7189
            ld hl, asm_1_6069_n_sv_tmp + 4		; Hyp.cls 7190
            ld bc, 4		; Hyp.cls 7191
            call asm_1_6069_n_sv_out		; Hyp.cls 7192
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7193
asm_1_6069_n_nt_ans:		; Hyp.cls 7194
            ld a, (asm_1_6069_n_sv_tmp + 3)      ; the M4's answer [7195]
asm_1_6069_n_nt_ret:		; Hyp.cls 7196
            ld sp, (asm_1_6069_n_sv_sp)		; Hyp.cls 7197
            ret		; Hyp.cls 7198
asm_1_6069_n_nt_boot:                            ; 6: the boot drive's letter (CybSys.BootDrive: A, or the Next's D = [7199]
            ld a, (var_hyp_svbd)          ; C:CYBORGOS/): CD on it gives the slot a free letter, as on A and B [7200]
            jp asm_1_6069_n_nt_ret               ; (the letter is every slot's: its path changed would move them all) [7201]
asm_1_6069_n_nt_shared:                          ; 7: the other slots (open) on drive letter Byte(2) - their dv(), [7202]
            ld a, (var_hyp_svc_t)             ; 0 being the boot drive's (CybSys.Shared: CD moves a letter only [7203]
            ld c, a                 ; nobody else is on - a letter's path is every slot's) [7204]
            ld b, 0                 ; B = the count [7205]
            ld hl, (var_hyp_svns)		; Hyp.cls 7206
            ld a, (hl)		; Hyp.cls 7207
            or a		; Hyp.cls 7208
            jr z, asm_1_6069_n_ns_end		; Hyp.cls 7209
            ld e, a                 ; E = the slot [7210]
asm_1_6069_n_ns_lp:		; Hyp.cls 7211
            ld a, e		; Hyp.cls 7212
            cp c		; Hyp.cls 7213
            jr z, asm_1_6069_n_ns_nx		; Hyp.cls 7214
            ld l, e		; Hyp.cls 7215
            ld h, 0		; Hyp.cls 7216
            add hl, hl		; Hyp.cls 7217
            push hl		; Hyp.cls 7218
            push de		; Hyp.cls 7219
            ld de, (var_hyp_svst)		; Hyp.cls 7220
            add hl, de		; Hyp.cls 7221
            ld a, (hl)		; Hyp.cls 7222
            pop de		; Hyp.cls 7223
            pop hl		; Hyp.cls 7224
            or a		; Hyp.cls 7225
            jr z, asm_1_6069_n_ns_nx		; Hyp.cls 7226
            push de		; Hyp.cls 7227
            ld de, (var_hyp_svdv)		; Hyp.cls 7228
            add hl, de		; Hyp.cls 7229
            pop de		; Hyp.cls 7230
            ld a, (hl)		; Hyp.cls 7231
            or a		; Hyp.cls 7232
            jr nz, asm_1_6069_n_ns_d		; Hyp.cls 7233
            ld a, (var_hyp_svbd)		; Hyp.cls 7234
asm_1_6069_n_ns_d:		; Hyp.cls 7235
            ld d, a		; Hyp.cls 7236
            ld a, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7237
            cp d		; Hyp.cls 7238
            jr nz, asm_1_6069_n_ns_nx		; Hyp.cls 7239
            inc b		; Hyp.cls 7240
asm_1_6069_n_ns_nx:		; Hyp.cls 7241
            dec e		; Hyp.cls 7242
            jr nz, asm_1_6069_n_ns_lp		; Hyp.cls 7243
asm_1_6069_n_ns_end:		; Hyp.cls 7244
            ld a, b		; Hyp.cls 7245
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7246
asm_1_6069_n_nt_host:                            ; 5: the host machine (CybSys.Host): 0 an Amstrad CPC, 1 a ZX Spectrum Next [7247]
    IFDEF NTC_MSXDOS		; Hyp.cls 7248
            ld a, 1		; Hyp.cls 7249
    ELSE		; Hyp.cls 7250
            xor a		; Hyp.cls 7251
    ENDIF		; Hyp.cls 7252
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7253
; 21: a name looked up
asm_1_6069_n_nt_look:		; Hyp.cls 7255
            ld a, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7256
            cp 64		; Hyp.cls 7257
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 7258
            ld c, a		; Hyp.cls 7259
            ld b, 0		; Hyp.cls 7260
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7261
            ld de, asm_1_6069_n_nt_pk + 3		; Hyp.cls 7262
            push bc		; Hyp.cls 7263
            call asm_1_6069_n_sv_in		; Hyp.cls 7264
            pop bc		; Hyp.cls 7265
            ld hl, asm_1_6069_n_nt_pk + 3		; Hyp.cls 7266
            add hl, bc		; Hyp.cls 7267
            ld (hl), 0		; Hyp.cls 7268
            ld a, c		; Hyp.cls 7269
            add a, 3		; Hyp.cls 7270
            ld hl, #4336            ; C_NETHOSTIP [7271]
            call asm_1_6069_n_nt_hdr		; Hyp.cls 7272
            call asm_1_6069_n_nt_go		; Hyp.cls 7273
            jr asm_1_6069_n_nt_ans		; Hyp.cls 7274
; 22: a socket's 16 bytes to the slot
asm_1_6069_n_nt_stat:		; Hyp.cls 7276
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7277
            call asm_1_6069_n_nt_ent		; Hyp.cls 7278
            ld de, asm_1_6069_n_sv_tmp		; Hyp.cls 7279
            ld bc, 16		; Hyp.cls 7280
            call asm_1_6069_n_nt_rd		; Hyp.cls 7281
            ld hl, asm_1_6069_n_sv_tmp		; Hyp.cls 7282
            ld de, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7283
            ld bc, 16		; Hyp.cls 7284
            call asm_1_6069_n_sv_out		; Hyp.cls 7285
            ld a, (asm_1_6069_n_sv_tmp)		; Hyp.cls 7286
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7287
; 23: a TCP socket
asm_1_6069_n_nt_sock:		; Hyp.cls 7289
            ld hl, #0600            ; (domain 0, type 0, protocol 6: TCP) [7290]
            ld (asm_1_6069_n_nt_pk + 4), hl		; Hyp.cls 7291
            xor a		; Hyp.cls 7292
            ld (asm_1_6069_n_nt_pk + 3), a		; Hyp.cls 7293
            ld a, 5		; Hyp.cls 7294
            ld hl, #4331            ; C_NETSOCKET [7295]
            call asm_1_6069_n_nt_hdr		; Hyp.cls 7296
            call asm_1_6069_n_nt_go		; Hyp.cls 7297
            ld a, (asm_1_6069_n_sv_tmp + 3)		; Hyp.cls 7298
            cp asm_1_6069_n_NT_N		; Hyp.cls 7299
            jp nc, asm_1_6069_n_nt_sk1		; Hyp.cls 7300
            ld e, a		; Hyp.cls 7301
            ld d, 0		; Hyp.cls 7302
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 7303
            add hl, de		; Hyp.cls 7304
            ld a, (var_hyp_svc_t)		; Hyp.cls 7305
            ld (hl), a		; Hyp.cls 7306
            jp asm_1_6069_n_nt_ans		; Hyp.cls 7307
asm_1_6069_n_nt_sk1:		; Hyp.cls 7308
            cp 255		; Hyp.cls 7309
            jp z, asm_1_6069_n_nt_ret		; Hyp.cls 7310
            call asm_1_6069_n_nt_close           ; (one this can't keep: closed) [7311]
            ld a, 255		; Hyp.cls 7312
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7313
; 24: connected to an IP address and port
asm_1_6069_n_nt_conn:		; Hyp.cls 7315
            ld hl, asm_1_6069_n_sv_blk + 1		; Hyp.cls 7316
            ld de, asm_1_6069_n_nt_pk + 3		; Hyp.cls 7317
            ld bc, 7		; Hyp.cls 7318
            ldir		; Hyp.cls 7319
            ld a, 9		; Hyp.cls 7320
            ld hl, #4332            ; C_NETCONNECT [7321]
            call asm_1_6069_n_nt_hdr		; Hyp.cls 7322
            call asm_1_6069_n_nt_go		; Hyp.cls 7323
            jp asm_1_6069_n_nt_ans		; Hyp.cls 7324
; 25: bytes sent
asm_1_6069_n_nt_send:		; Hyp.cls 7326
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [7327]
            ld (var_hyp_nta), a		; Hyp.cls 7328
            ld hl, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7329
            ld a, h		; Hyp.cls 7330
            or a		; Hyp.cls 7331
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 7332
            ld a, l		; Hyp.cls 7333
            or a		; Hyp.cls 7334
            jp z, asm_1_6069_n_sv_err		; Hyp.cls 7335
            cp 241		; Hyp.cls 7336
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 7337
            ld (asm_1_6069_n_nt_pk + 4), hl		; Hyp.cls 7338
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7339
            ld (asm_1_6069_n_nt_pk + 3), a		; Hyp.cls 7340
            ld b, h		; Hyp.cls 7341
            ld c, l		; Hyp.cls 7342
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7343
            ld de, asm_1_6069_n_nt_pk + 6		; Hyp.cls 7344
            call asm_1_6069_n_sv_in		; Hyp.cls 7345
            ld a, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7346
            add a, 5		; Hyp.cls 7347
            ld hl, #4334            ; C_NETSEND [7348]
            call asm_1_6069_n_nt_hdr		; Hyp.cls 7349
            call asm_1_6069_n_nt_go		; Hyp.cls 7350
            jp asm_1_6069_n_nt_ans		; Hyp.cls 7351
; 26: bytes received
asm_1_6069_n_nt_recv:		; Hyp.cls 7353
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [7354]
            ld (var_hyp_nta), a		; Hyp.cls 7355
            ld hl, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7356
            ld de, 2049		; Hyp.cls 7357
            or a		; Hyp.cls 7358
            sbc hl, de		; Hyp.cls 7359
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 7360
            ld hl, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7361
            ld (asm_1_6069_n_nt_pk + 4), hl		; Hyp.cls 7362
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7363
            ld (asm_1_6069_n_nt_pk + 3), a		; Hyp.cls 7364
            ld a, 5		; Hyp.cls 7365
            ld hl, #4335            ; C_NETRECV [7366]
            call asm_1_6069_n_nt_hdr		; Hyp.cls 7367
            call asm_1_6069_n_nt_go		; Hyp.cls 7368
            ld hl, 0		; Hyp.cls 7369
            ld a, (asm_1_6069_n_sv_tmp + 3)		; Hyp.cls 7370
            or a		; Hyp.cls 7371
            jr nz, asm_1_6069_n_nt_rc1		; Hyp.cls 7372
            ld hl, (asm_1_6069_n_sv_tmp + 4)     ; how many (no more than asked for) [7373]
            ld de, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7374
            or a		; Hyp.cls 7375
            sbc hl, de		; Hyp.cls 7376
            add hl, de		; Hyp.cls 7377
            jr c, asm_1_6069_n_nt_rc0		; Hyp.cls 7378
            ex de, hl		; Hyp.cls 7379
asm_1_6069_n_nt_rc0:		; Hyp.cls 7380
            ld (asm_1_6069_n_sv_n), hl		; Hyp.cls 7381
            push hl		; Hyp.cls 7382
            ld hl, (asm_1_6069_n_nt_rsp)         ; from the M4's ROM to the slot [7383]
            ld de, 6		; Hyp.cls 7384
            add hl, de		; Hyp.cls 7385
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 7386
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 7387
            ld (asm_1_6069_n_sv_ss), a		; Hyp.cls 7388
            ld a, 3		; Hyp.cls 7389
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 7390
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7391
            ld (asm_1_6069_n_sv_da), hl		; Hyp.cls 7392
            xor a		; Hyp.cls 7393
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 7394
            call asm_1_6069_n_sv_copy		; Hyp.cls 7395
            pop hl		; Hyp.cls 7396
asm_1_6069_n_nt_rc1:		; Hyp.cls 7397
            ld (asm_1_6069_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [7398]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7399
            ld de, 6		; Hyp.cls 7400
            add hl, de		; Hyp.cls 7401
            ex de, hl		; Hyp.cls 7402
            ld hl, asm_1_6069_n_sv_tmp + 4		; Hyp.cls 7403
            ld bc, 2		; Hyp.cls 7404
            call asm_1_6069_n_sv_out		; Hyp.cls 7405
            jp asm_1_6069_n_nt_ans		; Hyp.cls 7406
; nt_chk - Byte(1): a socket of this slot's (else the request fails)
asm_1_6069_n_nt_chk:		; Hyp.cls 7408
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7409
            cp asm_1_6069_n_NT_N		; Hyp.cls 7410
            jp nc, asm_1_6069_n_nt_chk1		; Hyp.cls 7411
            ld e, a		; Hyp.cls 7412
            ld d, 0		; Hyp.cls 7413
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 7414
            add hl, de		; Hyp.cls 7415
            ld a, (var_hyp_svc_t)		; Hyp.cls 7416
            cp (hl)		; Hyp.cls 7417
            ret z		; Hyp.cls 7418
            jp asm_1_6069_n_sv_err		; Hyp.cls 7419
asm_1_6069_n_nt_chk1:		; Hyp.cls 7420
            cp 255                  ; (255: the lookup's - 22 only) [7421]
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 7422
            ld a, b		; Hyp.cls 7423
            cp 22		; Hyp.cls 7424
            ret z		; Hyp.cls 7425
            jp asm_1_6069_n_sv_err		; Hyp.cls 7426
; nt_close - socket A closed (no longer anyone's)
asm_1_6069_n_nt_close:		; Hyp.cls 7428
    IFDEF NTC_MSXDOS		; Hyp.cls 7429
            jp asm_1_6069_n_es_close             ; zxn: the ESP's link [7430]
    ENDIF		; Hyp.cls 7431
            ld (asm_1_6069_n_nt_pk + 3), a		; Hyp.cls 7432
            cp asm_1_6069_n_NT_N		; Hyp.cls 7433
            jr nc, asm_1_6069_n_nt_cl1		; Hyp.cls 7434
            ld e, a		; Hyp.cls 7435
            ld d, 0		; Hyp.cls 7436
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 7437
            add hl, de		; Hyp.cls 7438
            ld (hl), 0		; Hyp.cls 7439
asm_1_6069_n_nt_cl1:		; Hyp.cls 7440
            ld a, 3		; Hyp.cls 7441
            ld hl, #4333            ; C_NETCLOSE [7442]
            call asm_1_6069_n_nt_hdr		; Hyp.cls 7443
; nt_go - the packet at nt_pk to the M4 (its size first); the answer's first 8 bytes to sv_tmp
asm_1_6069_n_nt_go:		; Hyp.cls 7445
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 7446
            ld bc, #FE00		; Hyp.cls 7447
            ld d, (hl)		; Hyp.cls 7448
            inc d		; Hyp.cls 7449
asm_1_6069_n_nt_go1:		; Hyp.cls 7450
            inc b		; Hyp.cls 7451
            outi		; Hyp.cls 7452
            dec d		; Hyp.cls 7453
            jr nz, asm_1_6069_n_nt_go1		; Hyp.cls 7454
            ld bc, #FC00		; Hyp.cls 7455
            out (c), c		; Hyp.cls 7456
            ld hl, (asm_1_6069_n_nt_rsp)		; Hyp.cls 7457
            ld de, asm_1_6069_n_sv_tmp		; Hyp.cls 7458
            ld bc, 8		; Hyp.cls 7459
; nt_rd - BC bytes of the M4's ROM from HL to DE (here)
asm_1_6069_n_nt_rd:		; Hyp.cls 7461
            push hl		; Hyp.cls 7462
            push de		; Hyp.cls 7463
            push bc		; Hyp.cls 7464
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 7465
            ld c, a		; Hyp.cls 7466
            call #B90F              ; KL ROM SELECT [7467]
            di		; Hyp.cls 7468
            ld (asm_1_6069_n_nt_old), bc		; Hyp.cls 7469
            pop bc		; Hyp.cls 7470
            pop de		; Hyp.cls 7471
            pop hl		; Hyp.cls 7472
            ld a, h		; Hyp.cls 7473
            or #C0		; Hyp.cls 7474
            ld h, a		; Hyp.cls 7475
            ldir		; Hyp.cls 7476
            ld bc, (asm_1_6069_n_nt_old)		; Hyp.cls 7477
            call #B918              ; KL ROM DESELECT [7478]
            di		; Hyp.cls 7479
            ret		; Hyp.cls 7480
; nt_hdr - the packet's size A, its command HL
asm_1_6069_n_nt_hdr:		; Hyp.cls 7482
            ld (asm_1_6069_n_nt_pk), a		; Hyp.cls 7483
            ld (asm_1_6069_n_nt_pk + 1), hl		; Hyp.cls 7484
            ret		; Hyp.cls 7485
; nt_ent - socket A's 16 bytes in the M4's table: HL (255: the first - the lookup's)
asm_1_6069_n_nt_ent:		; Hyp.cls 7487
            cp 255		; Hyp.cls 7488
            jr nz, asm_1_6069_n_nt_e1		; Hyp.cls 7489
            xor a		; Hyp.cls 7490
asm_1_6069_n_nt_e1:		; Hyp.cls 7491
            ld l, a		; Hyp.cls 7492
            ld h, 0		; Hyp.cls 7493
            add hl, hl		; Hyp.cls 7494
            add hl, hl		; Hyp.cls 7495
            add hl, hl		; Hyp.cls 7496
            add hl, hl		; Hyp.cls 7497
            ld de, (asm_1_6069_n_nt_skt)		; Hyp.cls 7498
            add hl, de		; Hyp.cls 7499
            ret		; Hyp.cls 7500
; nt_m4c - the claim on M4 0 held by C (255 CyborgOS, 0 given back)
asm_1_6069_n_nt_m4c:		; Hyp.cls 7502
            push bc		; Hyp.cls 7503
            ld hl, asm_1_6069_n_sv_blk + 1		; Hyp.cls 7504
            ld (hl), 0		; Hyp.cls 7505
            inc hl		; Hyp.cls 7506
            ld (hl), 'M'		; Hyp.cls 7507
            inc hl		; Hyp.cls 7508
            ld (hl), '4'		; Hyp.cls 7509
            ld b, 6		; Hyp.cls 7510
asm_1_6069_n_nt_m4c1:		; Hyp.cls 7511
            inc hl		; Hyp.cls 7512
            ld (hl), ' '		; Hyp.cls 7513
            djnz asm_1_6069_n_nt_m4c1		; Hyp.cls 7514
            call asm_1_6069_n_cl_find		; Hyp.cls 7515
            pop bc		; Hyp.cls 7516
            jr nz, asm_1_6069_n_nt_m4c2		; Hyp.cls 7517
            ld (hl), c              ; (CyborgOS's now - or no one's) [7518]
            ret		; Hyp.cls 7519
asm_1_6069_n_nt_m4c2:		; Hyp.cls 7520
            ld a, c		; Hyp.cls 7521
            or a		; Hyp.cls 7522
            ret z		; Hyp.cls 7523
            ld hl, asm_1_6069_n_sv_cl            ; into a free record [7524]
            ld de, 10		; Hyp.cls 7525
            ld b, asm_1_6069_n_CL_N		; Hyp.cls 7526
asm_1_6069_n_nt_m4c3:		; Hyp.cls 7527
            ld a, (hl)		; Hyp.cls 7528
            or a		; Hyp.cls 7529
            jr z, asm_1_6069_n_nt_m4c4		; Hyp.cls 7530
            add hl, de		; Hyp.cls 7531
            djnz asm_1_6069_n_nt_m4c3		; Hyp.cls 7532
            ret		; Hyp.cls 7533
asm_1_6069_n_nt_m4c4:		; Hyp.cls 7534
            ld (hl), c		; Hyp.cls 7535
            inc hl		; Hyp.cls 7536
            ex de, hl		; Hyp.cls 7537
            ld hl, asm_1_6069_n_sv_blk + 1		; Hyp.cls 7538
            ld bc, 9		; Hyp.cls 7539
            ldir		; Hyp.cls 7540
            ret		; Hyp.cls 7541
; sv_in - BC bytes from the slot's HL to DE (here, in the service page)
asm_1_6069_n_sv_in:		; Hyp.cls 7543
            ld (asm_1_6069_n_sv_sa), hl		; Hyp.cls 7544
            ld (asm_1_6069_n_sv_da), de		; Hyp.cls 7545
            ld (asm_1_6069_n_sv_n), bc		; Hyp.cls 7546
            ld a, 2		; Hyp.cls 7547
            ld (asm_1_6069_n_sv_sk), a		; Hyp.cls 7548
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 7549
            ld (asm_1_6069_n_sv_ss), hl		; Hyp.cls 7550
            ld a, 1		; Hyp.cls 7551
            ld (asm_1_6069_n_sv_dk), a		; Hyp.cls 7552
            ld hl, (var_hyp_svp)		; Hyp.cls 7553
            ld (asm_1_6069_n_sv_ds), hl		; Hyp.cls 7554
            xor a		; Hyp.cls 7555
            ld (asm_1_6069_n_sv_stop), a		; Hyp.cls 7556
            call asm_1_6069_n_sv_copy		; Hyp.cls 7557
            ld a, 2                 ; (the copies to the slot again) [7558]
            ld (asm_1_6069_n_sv_dk), a		; Hyp.cls 7559
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 7560
            ld (asm_1_6069_n_sv_ds), hl		; Hyp.cls 7561
            ret		; Hyp.cls 7562
    IFDEF NTC_MSXDOS		; Hyp.cls 7563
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
asm_1_6069_n_ES_TX:      equ #133B		; Hyp.cls 7576
asm_1_6069_n_ES_RX:      equ #143B		; Hyp.cls 7577
asm_1_6069_n_ES_SEL:     equ #153B		; Hyp.cls 7578
asm_1_6069_n_ES_NL:      equ 5                   ; links (sockets) 0-4 [7579]
asm_1_6069_n_es_net:		; Hyp.cls 7580
            ld b, a                 ; MSX: no network yet (the GR8NET's TCP/IP UNAPI to come) - 20/0 [7581]
            cp 20                   ; says off, the rest of 20 / 21-27 an error. The ESP's code below [7582]
            jp nz, asm_1_6069_n_sv_err           ; isn't reached [7583]
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7584
            or a		; Hyp.cls 7585
            jr z, asm_1_6069_n_es_n0		; Hyp.cls 7586
            jp asm_1_6069_n_sv_err		; Hyp.cls 7587
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7588
            cp 1		; Hyp.cls 7589
            jp z, asm_1_6069_n_es_init		; Hyp.cls 7590
            cp 2		; Hyp.cls 7591
            jp z, asm_1_6069_n_es_off		; Hyp.cls 7592
            cp 8		; Hyp.cls 7593
            jp z, asm_1_6069_n_es_info		; Hyp.cls 7594
            cp 9		; Hyp.cls 7595
            jp z, asm_1_6069_n_es_set		; Hyp.cls 7596
            cp 10		; Hyp.cls 7597
            jp z, asm_1_6069_n_es_list		; Hyp.cls 7598
            jp asm_1_6069_n_nt_20a               ; (3-7: the clock, the host ... - not the network's) [7599]
asm_1_6069_n_es_n0:		; Hyp.cls 7600
            ld a, (asm_1_6069_n_nt_rom)          ; 0: 255 off, else on [7601]
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7602
asm_1_6069_n_es_n1:		; Hyp.cls 7603
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 7604
            inc a		; Hyp.cls 7605
            jp z, asm_1_6069_n_sv_err            ; (no network) [7606]
            call asm_1_6069_n_es_pump		; Hyp.cls 7607
            ld a, (asm_1_6069_n_sv_blk)          ; (the op again: es_pump used B) [7608]
            ld b, a		; Hyp.cls 7609
            cp 21		; Hyp.cls 7610
            jp z, asm_1_6069_n_es_look		; Hyp.cls 7611
            cp 23		; Hyp.cls 7612
            jp z, asm_1_6069_n_es_sock		; Hyp.cls 7613
            call asm_1_6069_n_nt_chk             ; (the rest: one of the slot's sockets) [7614]
            ld a, b		; Hyp.cls 7615
            cp 22		; Hyp.cls 7616
            jp z, asm_1_6069_n_es_stat		; Hyp.cls 7617
            cp 24		; Hyp.cls 7618
            jp z, asm_1_6069_n_es_conn		; Hyp.cls 7619
            cp 25		; Hyp.cls 7620
            jp z, asm_1_6069_n_es_send		; Hyp.cls 7621
            cp 26		; Hyp.cls 7622
            jp z, asm_1_6069_n_es_recv		; Hyp.cls 7623
            ld a, (asm_1_6069_n_sv_blk + 1)      ; 27 [7624]
            call asm_1_6069_n_nt_close		; Hyp.cls 7625
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7626

; 20/1: on - the ESP's UART chosen, 115200 from the video timing's clock, then AT, ATE0, every
; link closed, AT+CIPMUX=1, AT+CIPRECVMODE=1 (a firmware without passive receive: not on)
asm_1_6069_n_es_init:		; Hyp.cls 7630
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 7631
            inc a		; Hyp.cls 7632
            jp nz, asm_1_6069_n_sv_ok            ; (on already) [7633]
            ld bc, asm_1_6069_n_ES_SEL		; Hyp.cls 7634
            xor a		; Hyp.cls 7635
            out (c), a              ; the ESP's UART [7636]
            ld bc, #243B		; Hyp.cls 7637
            ld a, #11		; Hyp.cls 7638
            out (c), a		; Hyp.cls 7639
            inc b		; Hyp.cls 7640
            in a, (c)               ; the video timing: its clock [7641]
            and 7		; Hyp.cls 7642
            add a, a		; Hyp.cls 7643
            ld e, a		; Hyp.cls 7644
            ld d, 0		; Hyp.cls 7645
            ld hl, asm_1_6069_n_es_baud		; Hyp.cls 7646
            add hl, de		; Hyp.cls 7647
            ld e, (hl)		; Hyp.cls 7648
            inc hl		; Hyp.cls 7649
            ld d, (hl)              ; DE = clock / 115200 [7650]
            ld bc, asm_1_6069_n_ES_RX		; Hyp.cls 7651
            ld a, e		; Hyp.cls 7652
            and #7F		; Hyp.cls 7653
            out (c), a              ; its low 7 bits [7654]
            sla e		; Hyp.cls 7655
            rl d		; Hyp.cls 7656
            ld a, d		; Hyp.cls 7657
            and #7F		; Hyp.cls 7658
            or #80		; Hyp.cls 7659
            out (c), a              ; the next 7 [7660]
            call asm_1_6069_n_es_flush		; Hyp.cls 7661
            xor a		; Hyp.cls 7662
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 7663
            ld hl, asm_1_6069_n_es_tab		; Hyp.cls 7664
            ld b, 48		; Hyp.cls 7665
asm_1_6069_n_es_i0:		; Hyp.cls 7666
            ld (hl), a		; Hyp.cls 7667
            inc hl		; Hyp.cls 7668
            djnz asm_1_6069_n_es_i0		; Hyp.cls 7669
            ld hl, asm_1_6069_n_es_s_at          ; AT (twice: the first may meet half a line) [7670]
            call asm_1_6069_n_es_sync		; Hyp.cls 7671
            ld hl, asm_1_6069_n_es_s_at		; Hyp.cls 7672
            call asm_1_6069_n_es_sync		; Hyp.cls 7673
            jr nz, asm_1_6069_n_es_ifail		; Hyp.cls 7674
            ld hl, asm_1_6069_n_es_s_e0		; Hyp.cls 7675
            call asm_1_6069_n_es_sync		; Hyp.cls 7676
            ld hl, asm_1_6069_n_es_s_cl5		; Hyp.cls 7677
            call asm_1_6069_n_es_sync            ; (every link closed: an error is all right) [7678]
            ld hl, asm_1_6069_n_es_s_mux		; Hyp.cls 7679
            call asm_1_6069_n_es_sync		; Hyp.cls 7680
            jr nz, asm_1_6069_n_es_ifail		; Hyp.cls 7681
            ld hl, asm_1_6069_n_es_s_rcv		; Hyp.cls 7682
            call asm_1_6069_n_es_sync		; Hyp.cls 7683
            jr nz, asm_1_6069_n_es_ifail		; Hyp.cls 7684
            xor a		; Hyp.cls 7685
            ld (asm_1_6069_n_nt_rom), a          ; on (0: the ESP, as the M4's ROM number would be) [7686]
            inc a		; Hyp.cls 7687
            ld (var_hyp_ntu), a           ; the network indicator: up [7688]
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7689
asm_1_6069_n_es_ifail:		; Hyp.cls 7690
            ld a, 1		; Hyp.cls 7691
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7692
asm_1_6069_n_es_baud:    dw 243, 248, 256, 260, 269, 278, 286, 234   ; 28.0 28.57 29.46 30 31 32 33 27 MHz / 115200 [7693]

; 20/2: off - every link closed
asm_1_6069_n_es_off:		; Hyp.cls 7696
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 7697
            inc a		; Hyp.cls 7698
            jp z, asm_1_6069_n_sv_ok		; Hyp.cls 7699
            call asm_1_6069_n_es_idle		; Hyp.cls 7700
            ld hl, asm_1_6069_n_es_s_cl5		; Hyp.cls 7701
            call asm_1_6069_n_es_sync		; Hyp.cls 7702
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 7703
            ld b, asm_1_6069_n_NT_N		; Hyp.cls 7704
asm_1_6069_n_es_o1:		; Hyp.cls 7705
            ld (hl), 0		; Hyp.cls 7706
            inc hl		; Hyp.cls 7707
            djnz asm_1_6069_n_es_o1		; Hyp.cls 7708
            ld a, 255		; Hyp.cls 7709
            ld (asm_1_6069_n_nt_rom), a		; Hyp.cls 7710
            xor a		; Hyp.cls 7711
            ld (var_hyp_ntu), a		; Hyp.cls 7712
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7713

; 21: a name looked up (Word(2), Byte(4) its length): AT+CIPDOMAIN="name" - 1: started (22 with
; 255: 5 looking, 0 found, its IP at +4; 255 not found)
asm_1_6069_n_es_look:		; Hyp.cls 7717
            ld a, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7718
            cp 64		; Hyp.cls 7719
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 7720
            ld c, a		; Hyp.cls 7721
            ld b, 0		; Hyp.cls 7722
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7723
            ld de, asm_1_6069_n_nt_pk		; Hyp.cls 7724
            push bc		; Hyp.cls 7725
            call asm_1_6069_n_sv_in		; Hyp.cls 7726
            pop bc		; Hyp.cls 7727
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 7728
            add hl, bc		; Hyp.cls 7729
            ld (hl), 0		; Hyp.cls 7730
            call asm_1_6069_n_es_idle		; Hyp.cls 7731
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 7732
            ld hl, asm_1_6069_n_es_s_dom		; Hyp.cls 7733
            call asm_1_6069_n_es_puts		; Hyp.cls 7734
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 7735
            call asm_1_6069_n_es_puts		; Hyp.cls 7736
            ld a, '"'		; Hyp.cls 7737
            call asm_1_6069_n_es_put		; Hyp.cls 7738
            call asm_1_6069_n_es_crlf		; Hyp.cls 7739
            ld a, 5		; Hyp.cls 7740
            ld (asm_1_6069_n_es_tab + 40), a     ; the lookup's: looking [7741]
            ld a, 5		; Hyp.cls 7742
            ld (asm_1_6069_n_es_bl), a		; Hyp.cls 7743
            ld a, 2		; Hyp.cls 7744
            call asm_1_6069_n_es_start		; Hyp.cls 7745
            ld a, 1		; Hyp.cls 7746
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7747

; 22: socket Byte(1)'s 16 bytes to Word(2) (255: the lookup's) - its state
asm_1_6069_n_es_stat:		; Hyp.cls 7750
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7751
            call asm_1_6069_n_es_ent		; Hyp.cls 7752
            ld de, asm_1_6069_n_sv_tmp		; Hyp.cls 7753
            ld bc, 8		; Hyp.cls 7754
            ldir		; Hyp.cls 7755
            ld hl, asm_1_6069_n_sv_tmp + 8		; Hyp.cls 7756
            ld b, 8		; Hyp.cls 7757
asm_1_6069_n_es_st1:		; Hyp.cls 7758
            ld (hl), 0		; Hyp.cls 7759
            inc hl		; Hyp.cls 7760
            djnz asm_1_6069_n_es_st1		; Hyp.cls 7761
            ld hl, asm_1_6069_n_sv_tmp		; Hyp.cls 7762
            ld de, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7763
            ld bc, 16		; Hyp.cls 7764
            call asm_1_6069_n_sv_out		; Hyp.cls 7765
            ld a, (asm_1_6069_n_sv_tmp)		; Hyp.cls 7766
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7767

; 23: a socket: a free link (255 none)
asm_1_6069_n_es_sock:		; Hyp.cls 7770
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 7771
            ld b, 0		; Hyp.cls 7772
asm_1_6069_n_es_sk1:		; Hyp.cls 7773
            ld a, (hl)		; Hyp.cls 7774
            or a		; Hyp.cls 7775
            jr z, asm_1_6069_n_es_sk2		; Hyp.cls 7776
            inc hl		; Hyp.cls 7777
            inc b		; Hyp.cls 7778
            ld a, b		; Hyp.cls 7779
            cp asm_1_6069_n_ES_NL		; Hyp.cls 7780
            jr c, asm_1_6069_n_es_sk1		; Hyp.cls 7781
            ld a, 255		; Hyp.cls 7782
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7783
asm_1_6069_n_es_sk2:		; Hyp.cls 7784
            ld a, (var_hyp_svc_t)		; Hyp.cls 7785
            ld (hl), a              ; the slot's now [7786]
            ld a, b		; Hyp.cls 7787
            ld (asm_1_6069_n_sv_tmp), a		; Hyp.cls 7788
            call asm_1_6069_n_es_ent		; Hyp.cls 7789
            ld b, 8		; Hyp.cls 7790
asm_1_6069_n_es_sk3:		; Hyp.cls 7791
            ld (hl), 0		; Hyp.cls 7792
            inc hl		; Hyp.cls 7793
            djnz asm_1_6069_n_es_sk3		; Hyp.cls 7794
            ld a, (asm_1_6069_n_sv_tmp)		; Hyp.cls 7795
            jp asm_1_6069_n_nt_ret		; Hyp.cls 7796

; 24: socket Byte(1) connected to IP Byte(2-5), port Word(6): AT+CIPSTART=n,"TCP","a.b.c.d",port
asm_1_6069_n_es_conn:		; Hyp.cls 7799
            call asm_1_6069_n_es_idle		; Hyp.cls 7800
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 7801
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7802
            call asm_1_6069_n_es_ent		; Hyp.cls 7803
            push hl		; Hyp.cls 7804
            ld (hl), 1              ; connecting [7805]
            ld de, 4		; Hyp.cls 7806
            add hl, de		; Hyp.cls 7807
            ex de, hl		; Hyp.cls 7808
            ld hl, asm_1_6069_n_sv_blk + 2       ; its IP kept (NETSTAT) [7809]
            ld bc, 4		; Hyp.cls 7810
            ldir		; Hyp.cls 7811
            pop hl		; Hyp.cls 7812
            ld hl, asm_1_6069_n_es_s_start		; Hyp.cls 7813
            call asm_1_6069_n_es_puts		; Hyp.cls 7814
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7815
            add a, '0'		; Hyp.cls 7816
            call asm_1_6069_n_es_put		; Hyp.cls 7817
            ld hl, asm_1_6069_n_es_s_tcp		; Hyp.cls 7818
            call asm_1_6069_n_es_puts		; Hyp.cls 7819
            ld b, 4		; Hyp.cls 7820
            ld hl, asm_1_6069_n_sv_blk + 2		; Hyp.cls 7821
asm_1_6069_n_es_c1:		; Hyp.cls 7822
            push bc		; Hyp.cls 7823
            push hl		; Hyp.cls 7824
            ld l, (hl)		; Hyp.cls 7825
            ld h, 0		; Hyp.cls 7826
            call asm_1_6069_n_es_putdec		; Hyp.cls 7827
            pop hl		; Hyp.cls 7828
            pop bc		; Hyp.cls 7829
            inc hl		; Hyp.cls 7830
            ld a, b		; Hyp.cls 7831
            cp 1		; Hyp.cls 7832
            ld a, '.'		; Hyp.cls 7833
            call nz, asm_1_6069_n_es_put		; Hyp.cls 7834
            djnz asm_1_6069_n_es_c1		; Hyp.cls 7835
            ld a, '"'		; Hyp.cls 7836
            call asm_1_6069_n_es_put		; Hyp.cls 7837
            ld a, ','		; Hyp.cls 7838
            call asm_1_6069_n_es_put		; Hyp.cls 7839
            ld hl, (asm_1_6069_n_sv_blk + 6)		; Hyp.cls 7840
            call asm_1_6069_n_es_putdec		; Hyp.cls 7841
            call asm_1_6069_n_es_crlf		; Hyp.cls 7842
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7843
            ld (asm_1_6069_n_es_bl), a		; Hyp.cls 7844
            ld a, 3		; Hyp.cls 7845
            call asm_1_6069_n_es_start		; Hyp.cls 7846
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7847

; 25: Word(4) bytes (1-240) from Word(2) sent on socket Byte(1): AT+CIPSEND=n,len, then (es_pump)
; the data at the ESP's > and SEND OK - the state 2 meanwhile
asm_1_6069_n_es_send:		; Hyp.cls 7851
            ld hl, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7852
            ld a, h		; Hyp.cls 7853
            or a		; Hyp.cls 7854
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 7855
            ld a, l		; Hyp.cls 7856
            or a		; Hyp.cls 7857
            jp z, asm_1_6069_n_sv_err		; Hyp.cls 7858
            cp 241		; Hyp.cls 7859
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 7860
            call asm_1_6069_n_es_idle		; Hyp.cls 7861
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 7862
            ld bc, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7863
            ld (asm_1_6069_n_es_sl), bc		; Hyp.cls 7864
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7865
            ld de, asm_1_6069_n_nt_pk		; Hyp.cls 7866
            call asm_1_6069_n_sv_in		; Hyp.cls 7867
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7868
            call asm_1_6069_n_es_ent		; Hyp.cls 7869
            ld (hl), 2              ; sending [7870]
            ld hl, asm_1_6069_n_es_s_send		; Hyp.cls 7871
            call asm_1_6069_n_es_puts		; Hyp.cls 7872
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7873
            add a, '0'		; Hyp.cls 7874
            call asm_1_6069_n_es_put		; Hyp.cls 7875
            ld a, ','		; Hyp.cls 7876
            call asm_1_6069_n_es_put		; Hyp.cls 7877
            ld hl, (asm_1_6069_n_es_sl)		; Hyp.cls 7878
            call asm_1_6069_n_es_putdec		; Hyp.cls 7879
            call asm_1_6069_n_es_crlf		; Hyp.cls 7880
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7881
            ld (asm_1_6069_n_es_bl), a		; Hyp.cls 7882
            ld a, 4		; Hyp.cls 7883
            call asm_1_6069_n_es_start		; Hyp.cls 7884
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7885

; 26: up to Word(4) bytes of socket Byte(1)'s to Word(2) - how many to the request's Word(6). The
; ESP has them (passive): AT+CIPRECVDATA=n,len, its answer +CIPRECVDATA,len:data (or
; +CIPRECVDATA:len,data) waited for here - 160 at most a call (14 ms at 115200: within a frame)
asm_1_6069_n_es_recv:		; Hyp.cls 7890
            ld hl, 0		; Hyp.cls 7891
            ld (asm_1_6069_n_es_rn), hl		; Hyp.cls 7892
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7893
            call asm_1_6069_n_es_ent		; Hyp.cls 7894
            inc hl		; Hyp.cls 7895
            inc hl		; Hyp.cls 7896
            ld a, (hl)		; Hyp.cls 7897
            inc hl		; Hyp.cls 7898
            or (hl)		; Hyp.cls 7899
            jp z, asm_1_6069_n_es_r9             ; (nothing waiting) [7900]
            call asm_1_6069_n_es_idle		; Hyp.cls 7901
            jp nz, asm_1_6069_n_es_r9            ; (the ESP busy: none this time) [7902]
            ld hl, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 7903
            ld de, 161		; Hyp.cls 7904
            or a		; Hyp.cls 7905
            sbc hl, de		; Hyp.cls 7906
            add hl, de		; Hyp.cls 7907
            jr c, asm_1_6069_n_es_r1		; Hyp.cls 7908
            ld hl, 160		; Hyp.cls 7909
asm_1_6069_n_es_r1:		; Hyp.cls 7910
            ld a, h		; Hyp.cls 7911
            or l		; Hyp.cls 7912
            jp z, asm_1_6069_n_es_r9		; Hyp.cls 7913
            push hl		; Hyp.cls 7914
            ld hl, asm_1_6069_n_es_s_rdat		; Hyp.cls 7915
            call asm_1_6069_n_es_puts		; Hyp.cls 7916
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 7917
            add a, '0'		; Hyp.cls 7918
            call asm_1_6069_n_es_put		; Hyp.cls 7919
            ld a, ','		; Hyp.cls 7920
            call asm_1_6069_n_es_put		; Hyp.cls 7921
            pop hl		; Hyp.cls 7922
            call asm_1_6069_n_es_putdec		; Hyp.cls 7923
            call asm_1_6069_n_es_crlf		; Hyp.cls 7924
            ld a, 7                 ; (7: a receive - es_line hands its data line here) [7925]
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 7926
            ld hl, 0		; Hyp.cls 7927
            ld (asm_1_6069_n_es_rn), hl		; Hyp.cls 7928
            call msx_t300		; Hyp.cls 7929
            ld (asm_1_6069_n_es_t0), hl		; Hyp.cls 7930
            call asm_1_6069_n_es_now		; Hyp.cls 7931
            ld (asm_1_6069_n_es_f0), hl		; Hyp.cls 7932
asm_1_6069_n_es_r2:		; Hyp.cls 7933
            call asm_1_6069_n_es_pump            ; until its OK (es_busy 0) - 2 s at most [7934]
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 7935
            or a		; Hyp.cls 7936
            jr z, asm_1_6069_n_es_r3		; Hyp.cls 7937
            call asm_1_6069_n_es_since		; Hyp.cls 7938
            ld de, 100		; Hyp.cls 7939
            or a		; Hyp.cls 7940
            sbc hl, de		; Hyp.cls 7941
            jr c, asm_1_6069_n_es_r2		; Hyp.cls 7942
            xor a		; Hyp.cls 7943
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 7944
asm_1_6069_n_es_r3:		; Hyp.cls 7945
            ld hl, (asm_1_6069_n_es_rn)          ; how many came [7946]
            ld (asm_1_6069_n_es_rn), hl		; Hyp.cls 7947
            ld a, h		; Hyp.cls 7948
            or l		; Hyp.cls 7949
            jr z, asm_1_6069_n_es_r4		; Hyp.cls 7950
            push hl		; Hyp.cls 7951
            ld b, h		; Hyp.cls 7952
            ld c, l		; Hyp.cls 7953
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 7954
            ld de, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 7955
            call asm_1_6069_n_sv_out		; Hyp.cls 7956
            pop bc		; Hyp.cls 7957
asm_1_6069_n_es_r4:		; Hyp.cls 7958
            ld a, (asm_1_6069_n_sv_blk + 1)      ; the bytes waiting less those [7959]
            call asm_1_6069_n_es_ent		; Hyp.cls 7960
            inc hl		; Hyp.cls 7961
            inc hl		; Hyp.cls 7962
            ld e, (hl)		; Hyp.cls 7963
            inc hl		; Hyp.cls 7964
            ld d, (hl)		; Hyp.cls 7965
            ex de, hl		; Hyp.cls 7966
            ld bc, (asm_1_6069_n_es_rn)		; Hyp.cls 7967
            ld a, b		; Hyp.cls 7968
            or c		; Hyp.cls 7969
            jr z, asm_1_6069_n_es_r5             ; (none came: none waiting) [7970]
            or a		; Hyp.cls 7971
            sbc hl, bc		; Hyp.cls 7972
            jr nc, asm_1_6069_n_es_r6		; Hyp.cls 7973
asm_1_6069_n_es_r5:		; Hyp.cls 7974
            ld hl, 0		; Hyp.cls 7975
asm_1_6069_n_es_r6:		; Hyp.cls 7976
            ex de, hl		; Hyp.cls 7977
            ld (hl), d		; Hyp.cls 7978
            dec hl		; Hyp.cls 7979
            ld (hl), e		; Hyp.cls 7980
asm_1_6069_n_es_r9:		; Hyp.cls 7981
            ld hl, (asm_1_6069_n_es_rn)		; Hyp.cls 7982
            ld (asm_1_6069_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [7983]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7984
            ld de, 6		; Hyp.cls 7985
            add hl, de		; Hyp.cls 7986
            ex de, hl		; Hyp.cls 7987
            ld hl, asm_1_6069_n_sv_tmp + 4		; Hyp.cls 7988
            ld bc, 2		; Hyp.cls 7989
            call asm_1_6069_n_sv_out		; Hyp.cls 7990
            jp asm_1_6069_n_sv_ok		; Hyp.cls 7991

; 20/8: the details (IPCONFIG) - 64 bytes to Word(2), as the CPC's: AT+CWJAP_CUR? (the network's
; name, the signal), AT+CIPSTA_CUR? (the IP, gateway, netmask), AT+CIPSTAMAC_CUR? (the MAC)
asm_1_6069_n_es_info:		; Hyp.cls 7995
            ld hl, asm_1_6069_n_nt_pk + 192		; Hyp.cls 7996
            ld b, 64		; Hyp.cls 7997
asm_1_6069_n_es_fz:		; Hyp.cls 7998
            ld (hl), 0		; Hyp.cls 7999
            inc hl		; Hyp.cls 8000
            djnz asm_1_6069_n_es_fz		; Hyp.cls 8001
            ld a, 255		; Hyp.cls 8002
            ld (asm_1_6069_n_nt_pk + 193), a		; Hyp.cls 8003
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 8004
            inc a		; Hyp.cls 8005
            jr z, asm_1_6069_n_es_f9		; Hyp.cls 8006
            ld a, 1		; Hyp.cls 8007
            ld (asm_1_6069_n_nt_pk + 192), a     ; on [8008]
            call asm_1_6069_n_es_idle		; Hyp.cls 8009
            jr nz, asm_1_6069_n_es_f9		; Hyp.cls 8010
            ld a, 1		; Hyp.cls 8011
            ld (asm_1_6069_n_es_cap), a          ; (lines starting +CWJAP / +CIPSTA: es_capl) [8012]
            ld hl, asm_1_6069_n_es_s_jap		; Hyp.cls 8013
            call asm_1_6069_n_es_sync		; Hyp.cls 8014
            ld hl, asm_1_6069_n_es_s_sta		; Hyp.cls 8015
            call asm_1_6069_n_es_sync		; Hyp.cls 8016
            ld hl, asm_1_6069_n_es_s_mac		; Hyp.cls 8017
            call asm_1_6069_n_es_sync		; Hyp.cls 8018
            xor a		; Hyp.cls 8019
            ld (asm_1_6069_n_es_cap), a		; Hyp.cls 8020
asm_1_6069_n_es_f9:		; Hyp.cls 8021
            ld hl, asm_1_6069_n_nt_pk + 192		; Hyp.cls 8022
            ld de, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 8023
            ld bc, 64		; Hyp.cls 8024
            call asm_1_6069_n_sv_out		; Hyp.cls 8025
            ld a, (asm_1_6069_n_nt_pk + 192)		; Hyp.cls 8026
            jp asm_1_6069_n_nt_ret		; Hyp.cls 8027

; 20/9: the network joined - Word(2), Byte(4): name,password -> AT+CWJAP_DEF="name","password"
; (kept by the ESP; in the background: IPCONFIG shows it when joined)
asm_1_6069_n_es_set:		; Hyp.cls 8031
            ld a, (asm_1_6069_n_sv_blk + 4)		; Hyp.cls 8032
            cp 100		; Hyp.cls 8033
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 8034
            ld c, a		; Hyp.cls 8035
            ld b, 0		; Hyp.cls 8036
            ld hl, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 8037
            ld de, asm_1_6069_n_nt_pk		; Hyp.cls 8038
            push bc		; Hyp.cls 8039
            call asm_1_6069_n_sv_in		; Hyp.cls 8040
            pop bc		; Hyp.cls 8041
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 8042
            add hl, bc		; Hyp.cls 8043
            ld (hl), 0		; Hyp.cls 8044
            call asm_1_6069_n_es_idle		; Hyp.cls 8045
            jp nz, asm_1_6069_n_sv_err		; Hyp.cls 8046
            ld hl, asm_1_6069_n_es_s_join		; Hyp.cls 8047
            call asm_1_6069_n_es_puts		; Hyp.cls 8048
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 8049
asm_1_6069_n_es_j1:		; Hyp.cls 8050
            ld a, (hl)		; Hyp.cls 8051
            or a		; Hyp.cls 8052
            jr z, asm_1_6069_n_es_j2		; Hyp.cls 8053
            cp ','		; Hyp.cls 8054
            jr nz, asm_1_6069_n_es_j3		; Hyp.cls 8055
            ld a, '"'		; Hyp.cls 8056
            call asm_1_6069_n_es_put		; Hyp.cls 8057
            ld a, ','		; Hyp.cls 8058
            call asm_1_6069_n_es_put		; Hyp.cls 8059
            ld a, '"'		; Hyp.cls 8060
asm_1_6069_n_es_j3:		; Hyp.cls 8061
            call asm_1_6069_n_es_put		; Hyp.cls 8062
            inc hl		; Hyp.cls 8063
            jr asm_1_6069_n_es_j1		; Hyp.cls 8064
asm_1_6069_n_es_j2:		; Hyp.cls 8065
            ld a, '"'		; Hyp.cls 8066
            call asm_1_6069_n_es_put		; Hyp.cls 8067
            call asm_1_6069_n_es_crlf		; Hyp.cls 8068
            ld a, 1		; Hyp.cls 8069
            call asm_1_6069_n_es_start		; Hyp.cls 8070
            jp asm_1_6069_n_sv_ok		; Hyp.cls 8071

; 20/10: the sockets (NETSTAT) - 8 bytes each to Word(2): the slot, the state, the bytes
; waiting, the IP - A how many in use
asm_1_6069_n_es_list:		; Hyp.cls 8075
            ld hl, asm_1_6069_n_nt_pk + 192		; Hyp.cls 8076
            ld b, 64		; Hyp.cls 8077
asm_1_6069_n_es_l0:		; Hyp.cls 8078
            ld (hl), 0		; Hyp.cls 8079
            inc hl		; Hyp.cls 8080
            djnz asm_1_6069_n_es_l0		; Hyp.cls 8081
            ld c, 0		; Hyp.cls 8082
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 8083
            inc a		; Hyp.cls 8084
            jr z, asm_1_6069_n_es_l9		; Hyp.cls 8085
            ld b, 0		; Hyp.cls 8086
asm_1_6069_n_es_l1:		; Hyp.cls 8087
            push bc		; Hyp.cls 8088
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 8089
            ld e, b		; Hyp.cls 8090
            ld d, 0		; Hyp.cls 8091
            add hl, de		; Hyp.cls 8092
            ld a, (hl)		; Hyp.cls 8093
            or a		; Hyp.cls 8094
            jr z, asm_1_6069_n_es_l2		; Hyp.cls 8095
            ld l, b		; Hyp.cls 8096
            ld h, 0		; Hyp.cls 8097
            add hl, hl		; Hyp.cls 8098
            add hl, hl		; Hyp.cls 8099
            add hl, hl		; Hyp.cls 8100
            ld de, asm_1_6069_n_nt_pk + 192		; Hyp.cls 8101
            add hl, de		; Hyp.cls 8102
            ld (hl), a              ; the slot [8103]
            inc hl		; Hyp.cls 8104
            push hl		; Hyp.cls 8105
            ld a, b		; Hyp.cls 8106
            call asm_1_6069_n_es_ent		; Hyp.cls 8107
            pop de		; Hyp.cls 8108
            ldi                     ; the state [8109]
            inc hl		; Hyp.cls 8110
            ldi                     ; the bytes waiting [8111]
            ldi		; Hyp.cls 8112
            ldi                     ; the IP [8113]
            ldi		; Hyp.cls 8114
            ldi		; Hyp.cls 8115
            ldi		; Hyp.cls 8116
            pop bc		; Hyp.cls 8117
            inc c		; Hyp.cls 8118
            push bc		; Hyp.cls 8119
asm_1_6069_n_es_l2:		; Hyp.cls 8120
            pop bc		; Hyp.cls 8121
            inc b		; Hyp.cls 8122
            ld a, b		; Hyp.cls 8123
            cp asm_1_6069_n_ES_NL		; Hyp.cls 8124
            jr c, asm_1_6069_n_es_l1		; Hyp.cls 8125
asm_1_6069_n_es_l9:		; Hyp.cls 8126
            ld a, c		; Hyp.cls 8127
            ld (asm_1_6069_n_sv_tmp), a		; Hyp.cls 8128
            ld hl, asm_1_6069_n_nt_pk + 192		; Hyp.cls 8129
            ld de, (asm_1_6069_n_sv_blk + 2)		; Hyp.cls 8130
            ld bc, 64		; Hyp.cls 8131
            call asm_1_6069_n_sv_out		; Hyp.cls 8132
            ld a, (asm_1_6069_n_sv_tmp)		; Hyp.cls 8133
            jp asm_1_6069_n_nt_ret		; Hyp.cls 8134

; es_close - link A closed (nt_close's, on the Next): no longer anyone's; AT+CIPCLOSE=n if it was
; connected (in the background)
asm_1_6069_n_es_close:		; Hyp.cls 8138
            cp asm_1_6069_n_ES_NL		; Hyp.cls 8139
            ret nc		; Hyp.cls 8140
            ld c, a		; Hyp.cls 8141
            ld e, a		; Hyp.cls 8142
            ld d, 0		; Hyp.cls 8143
            ld hl, asm_1_6069_n_nt_own		; Hyp.cls 8144
            add hl, de		; Hyp.cls 8145
            ld (hl), 0		; Hyp.cls 8146
            ld a, c		; Hyp.cls 8147
            call asm_1_6069_n_es_ent		; Hyp.cls 8148
            ld a, (hl)		; Hyp.cls 8149
            ld (hl), 0		; Hyp.cls 8150
            inc hl		; Hyp.cls 8151
            ld (hl), 0		; Hyp.cls 8152
            inc hl		; Hyp.cls 8153
            ld (hl), 0		; Hyp.cls 8154
            inc hl		; Hyp.cls 8155
            ld (hl), 0		; Hyp.cls 8156
            cp 3		; Hyp.cls 8157
            ret z                   ; (closed already) [8158]
            ld a, (asm_1_6069_n_nt_rom)		; Hyp.cls 8159
            inc a		; Hyp.cls 8160
            ret z		; Hyp.cls 8161
            push bc		; Hyp.cls 8162
            call asm_1_6069_n_es_idle		; Hyp.cls 8163
            pop bc		; Hyp.cls 8164
            ret nz		; Hyp.cls 8165
            ld hl, asm_1_6069_n_es_s_close		; Hyp.cls 8166
            call asm_1_6069_n_es_puts		; Hyp.cls 8167
            ld a, c		; Hyp.cls 8168
            add a, '0'		; Hyp.cls 8169
            call asm_1_6069_n_es_put		; Hyp.cls 8170
            call asm_1_6069_n_es_crlf		; Hyp.cls 8171
            ld a, 6		; Hyp.cls 8172
            jp asm_1_6069_n_es_start		; Hyp.cls 8173

; ---- the ESP's talk
; es_start - a command sent (kind A: 1 OK / ERROR awaited, 2 a lookup, 3 a connect, 4 a send's >,
; 6 a close): in flight from now (es_pump moves it on); its clock started
asm_1_6069_n_es_start:		; Hyp.cls 8178
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 8179
            call msx_t300		; Hyp.cls 8180
            ld (asm_1_6069_n_es_t0), hl		; Hyp.cls 8181
            ret		; Hyp.cls 8182
; es_now - HL = frames counted from the raster (a service runs with interrupts off: the clock
; stands still, so a wait here counts the raster's returns to its top - called often enough to see
; each: every wait below calls it each time round)
asm_1_6069_n_es_now:		; Hyp.cls 8186
            push bc		; Hyp.cls 8187
            push de		; Hyp.cls 8188
            ld bc, #243B		; Hyp.cls 8189
asm_1_6069_n_es_nw1:		; Hyp.cls 8190
            ld a, #1E		; Hyp.cls 8191
            out (c), a		; Hyp.cls 8192
            inc b		; Hyp.cls 8193
            in d, (c)		; Hyp.cls 8194
            dec b		; Hyp.cls 8195
            ld a, #1F		; Hyp.cls 8196
            out (c), a		; Hyp.cls 8197
            inc b		; Hyp.cls 8198
            in e, (c)		; Hyp.cls 8199
            dec b		; Hyp.cls 8200
            ld a, #1E		; Hyp.cls 8201
            out (c), a		; Hyp.cls 8202
            inc b		; Hyp.cls 8203
            in a, (c)		; Hyp.cls 8204
            dec b		; Hyp.cls 8205
            cp d		; Hyp.cls 8206
            jr nz, asm_1_6069_n_es_nw1		; Hyp.cls 8207
            and 1		; Hyp.cls 8208
            ld d, a                 ; DE = the line now [8209]
            ld hl, (asm_1_6069_n_es_lln)		; Hyp.cls 8210
            ld (asm_1_6069_n_es_lln), de		; Hyp.cls 8211
            or a		; Hyp.cls 8212
            sbc hl, de		; Hyp.cls 8213
            jr c, asm_1_6069_n_es_nw2		; Hyp.cls 8214
            jr z, asm_1_6069_n_es_nw2		; Hyp.cls 8215
            ld hl, (asm_1_6069_n_es_frm)         ; (lower than before: a new frame) [8216]
            inc hl		; Hyp.cls 8217
            ld (asm_1_6069_n_es_frm), hl		; Hyp.cls 8218
asm_1_6069_n_es_nw2:		; Hyp.cls 8219
            ld hl, (asm_1_6069_n_es_frm)		; Hyp.cls 8220
            pop de		; Hyp.cls 8221
            pop bc		; Hyp.cls 8222
            ret		; Hyp.cls 8223
; es_since - HL = frames since es_f0
asm_1_6069_n_es_since:		; Hyp.cls 8225
            call asm_1_6069_n_es_now		; Hyp.cls 8226
            ld de, (asm_1_6069_n_es_f0)		; Hyp.cls 8227
            or a		; Hyp.cls 8228
            sbc hl, de		; Hyp.cls 8229
            ret		; Hyp.cls 8230
; es_idle - NZ when a command is still in flight after waiting (0.3 s) for it
asm_1_6069_n_es_idle:		; Hyp.cls 8232
            call asm_1_6069_n_es_now		; Hyp.cls 8233
            ld (asm_1_6069_n_es_f0), hl		; Hyp.cls 8234
asm_1_6069_n_es_id1:		; Hyp.cls 8235
            call asm_1_6069_n_es_pump		; Hyp.cls 8236
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 8237
            or a		; Hyp.cls 8238
            ret z		; Hyp.cls 8239
            call asm_1_6069_n_es_since		; Hyp.cls 8240
            ld de, 15		; Hyp.cls 8241
            or a		; Hyp.cls 8242
            sbc hl, de		; Hyp.cls 8243
            jr c, asm_1_6069_n_es_id1		; Hyp.cls 8244
            or 1		; Hyp.cls 8245
            ret		; Hyp.cls 8246
; es_sync - command HL sent, its OK / ERROR waited for (1 s): Z when OK
asm_1_6069_n_es_sync:		; Hyp.cls 8248
            call asm_1_6069_n_es_puts		; Hyp.cls 8249
            call asm_1_6069_n_es_crlf		; Hyp.cls 8250
            ld a, 1		; Hyp.cls 8251
            call asm_1_6069_n_es_start		; Hyp.cls 8252
            call asm_1_6069_n_es_now		; Hyp.cls 8253
            ld (asm_1_6069_n_es_f0), hl		; Hyp.cls 8254
asm_1_6069_n_es_sy1:		; Hyp.cls 8255
            call asm_1_6069_n_es_pump		; Hyp.cls 8256
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 8257
            or a		; Hyp.cls 8258
            jr z, asm_1_6069_n_es_sy2		; Hyp.cls 8259
            call asm_1_6069_n_es_since		; Hyp.cls 8260
            ld de, 50		; Hyp.cls 8261
            or a		; Hyp.cls 8262
            sbc hl, de		; Hyp.cls 8263
            jr c, asm_1_6069_n_es_sy1		; Hyp.cls 8264
            xor a		; Hyp.cls 8265
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 8266
            or 1		; Hyp.cls 8267
            ret		; Hyp.cls 8268
asm_1_6069_n_es_sy2:		; Hyp.cls 8269
            ld a, (asm_1_6069_n_es_res)		; Hyp.cls 8270
            or a		; Hyp.cls 8271
            ret		; Hyp.cls 8272
; es_pump - what the ESP has said read: lines (es_line); a send's > (its data sent); a
; receive's data (es_busy 7: the count after +CIPRECVDATA, then that many bytes); and a command
; that has waited 15 s given up
asm_1_6069_n_es_pump:		; Hyp.cls 8276
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 8277
            or a		; Hyp.cls 8278
            jr z, asm_1_6069_n_es_pu1		; Hyp.cls 8279
            call msx_t300		; Hyp.cls 8280
            ld de, (asm_1_6069_n_es_t0)		; Hyp.cls 8281
            or a		; Hyp.cls 8282
            sbc hl, de		; Hyp.cls 8283
            ld de, 4500		; Hyp.cls 8284
            or a		; Hyp.cls 8285
            sbc hl, de		; Hyp.cls 8286
            jr c, asm_1_6069_n_es_pu1		; Hyp.cls 8287
            call asm_1_6069_n_es_fail            ; (15 s: no answer) [8288]
asm_1_6069_n_es_pu1:		; Hyp.cls 8289
            ld bc, asm_1_6069_n_ES_TX		; Hyp.cls 8290
            in a, (c)		; Hyp.cls 8291
            and 1		; Hyp.cls 8292
            ret z		; Hyp.cls 8293
            ld bc, asm_1_6069_n_ES_RX		; Hyp.cls 8294
            in a, (c)		; Hyp.cls 8295
            ld c, a		; Hyp.cls 8296
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 8297
            cp 4		; Hyp.cls 8298
            jr nz, asm_1_6069_n_es_pu2		; Hyp.cls 8299
            ld a, c		; Hyp.cls 8300
            cp '>'		; Hyp.cls 8301
            jr nz, asm_1_6069_n_es_pu2		; Hyp.cls 8302
            call asm_1_6069_n_es_data            ; the send's data, now [8303]
            jr asm_1_6069_n_es_pu1		; Hyp.cls 8304
asm_1_6069_n_es_pu2:		; Hyp.cls 8305
            ld a, c		; Hyp.cls 8306
            cp 13		; Hyp.cls 8307
            jr z, asm_1_6069_n_es_pu1		; Hyp.cls 8308
            cp 10		; Hyp.cls 8309
            jr z, asm_1_6069_n_es_pu4		; Hyp.cls 8310
            ld hl, asm_1_6069_n_es_lp		; Hyp.cls 8311
            ld e, (hl)		; Hyp.cls 8312
            ld a, e		; Hyp.cls 8313
            cp 95		; Hyp.cls 8314
            jr nc, asm_1_6069_n_es_pu1		; Hyp.cls 8315
            inc (hl)		; Hyp.cls 8316
            ld d, 0		; Hyp.cls 8317
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8318
            add hl, de		; Hyp.cls 8319
            ld (hl), c		; Hyp.cls 8320
            inc hl		; Hyp.cls 8321
            ld (hl), 0		; Hyp.cls 8322
            ld a, (asm_1_6069_n_es_busy)         ; a receive: +CIPRECVDATA,n: (or :n,) - the data follows now [8323]
            cp 7		; Hyp.cls 8324
            jr nz, asm_1_6069_n_es_pu1		; Hyp.cls 8325
            ld a, c		; Hyp.cls 8326
            cp ':'		; Hyp.cls 8327
            jr z, asm_1_6069_n_es_pu3		; Hyp.cls 8328
            cp ','		; Hyp.cls 8329
            jr nz, asm_1_6069_n_es_pu1		; Hyp.cls 8330
asm_1_6069_n_es_pu3:		; Hyp.cls 8331
            call asm_1_6069_n_es_rhead		; Hyp.cls 8332
            jr asm_1_6069_n_es_pu1		; Hyp.cls 8333
asm_1_6069_n_es_pu4:		; Hyp.cls 8334
            ld a, (asm_1_6069_n_es_lp)		; Hyp.cls 8335
            or a		; Hyp.cls 8336
            call nz, asm_1_6069_n_es_line		; Hyp.cls 8337
            xor a		; Hyp.cls 8338
            ld (asm_1_6069_n_es_lp), a		; Hyp.cls 8339
            ld (asm_1_6069_n_es_ln), a		; Hyp.cls 8340
            jr asm_1_6069_n_es_pu1		; Hyp.cls 8341
; es_rhead - in a receive, es_ln so far "+CIPRECVDATA,n:" or "+CIPRECVDATA:n," : n read, then
; that many bytes into nt_pk (es_rn)
asm_1_6069_n_es_rhead:		; Hyp.cls 8344
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8345
            ld de, asm_1_6069_n_es_k_rdat		; Hyp.cls 8346
            call asm_1_6069_n_es_pfx		; Hyp.cls 8347
            ret nz		; Hyp.cls 8348
            ld a, (hl)              ; the count: after , or : [8349]
            cp ','		; Hyp.cls 8350
            jr z, asm_1_6069_n_es_rh1		; Hyp.cls 8351
            cp ':'		; Hyp.cls 8352
            ret nz		; Hyp.cls 8353
asm_1_6069_n_es_rh1:		; Hyp.cls 8354
            inc hl		; Hyp.cls 8355
            ld a, (hl)		; Hyp.cls 8356
            cp '0'		; Hyp.cls 8357
            ret c		; Hyp.cls 8358
            cp '9' + 1		; Hyp.cls 8359
            ret nc		; Hyp.cls 8360
            call asm_1_6069_n_es_num             ; DE = n, HL past it [8361]
            ld a, (hl)		; Hyp.cls 8362
            or a		; Hyp.cls 8363
            jr nz, asm_1_6069_n_es_rh2           ; (no separator yet: not all there) [8364]
            ret		; Hyp.cls 8365
asm_1_6069_n_es_rh2:		; Hyp.cls 8366
            ld a, (asm_1_6069_n_es_lp)           ; ("+CIPRECVDATA:n," ends with , ; ",n:" with : - the last character) [8367]
            dec a		; Hyp.cls 8368
            ld c, a		; Hyp.cls 8369
            ld b, 0		; Hyp.cls 8370
            push hl		; Hyp.cls 8371
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8372
            add hl, bc		; Hyp.cls 8373
            ld a, (hl)		; Hyp.cls 8374
            pop hl		; Hyp.cls 8375
            ld b, a		; Hyp.cls 8376
            ld a, (asm_1_6069_n_es_ln + 12)      ; the character after +CIPRECVDATA [8377]
            cp ','		; Hyp.cls 8378
            jr nz, asm_1_6069_n_es_rh3		; Hyp.cls 8379
            ld a, b		; Hyp.cls 8380
            cp ':'		; Hyp.cls 8381
            ret nz		; Hyp.cls 8382
            jr asm_1_6069_n_es_rh4		; Hyp.cls 8383
asm_1_6069_n_es_rh3:		; Hyp.cls 8384
            ld a, b		; Hyp.cls 8385
            cp ','		; Hyp.cls 8386
            ret nz		; Hyp.cls 8387
asm_1_6069_n_es_rh4:		; Hyp.cls 8388
            ld hl, 160              ; (no more than asked: 160) [8389]
            or a		; Hyp.cls 8390
            sbc hl, de		; Hyp.cls 8391
            ret c		; Hyp.cls 8392
            ld (asm_1_6069_n_es_rn), de		; Hyp.cls 8393
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 8394
asm_1_6069_n_es_rh5:		; Hyp.cls 8395
            ld a, d		; Hyp.cls 8396
            or e		; Hyp.cls 8397
            jr z, asm_1_6069_n_es_rh7		; Hyp.cls 8398
            push hl		; Hyp.cls 8399
            push de		; Hyp.cls 8400
            call asm_1_6069_n_es_now             ; (each byte waited for - 0.5 s) [8401]
            ld (asm_1_6069_n_es_f1), hl		; Hyp.cls 8402
            pop de		; Hyp.cls 8403
            pop hl		; Hyp.cls 8404
asm_1_6069_n_es_rh6:		; Hyp.cls 8405
            ld bc, asm_1_6069_n_ES_TX		; Hyp.cls 8406
            in a, (c)		; Hyp.cls 8407
            and 1		; Hyp.cls 8408
            jr nz, asm_1_6069_n_es_rh8		; Hyp.cls 8409
            push hl		; Hyp.cls 8410
            push de		; Hyp.cls 8411
            call asm_1_6069_n_es_now		; Hyp.cls 8412
            ld de, (asm_1_6069_n_es_f1)		; Hyp.cls 8413
            or a		; Hyp.cls 8414
            sbc hl, de		; Hyp.cls 8415
            ld de, 25		; Hyp.cls 8416
            or a		; Hyp.cls 8417
            sbc hl, de		; Hyp.cls 8418
            pop de		; Hyp.cls 8419
            pop hl		; Hyp.cls 8420
            jr c, asm_1_6069_n_es_rh6		; Hyp.cls 8421
            jr asm_1_6069_n_es_rh7		; Hyp.cls 8422
asm_1_6069_n_es_rh8:		; Hyp.cls 8423
            ld bc, asm_1_6069_n_ES_RX		; Hyp.cls 8424
            in a, (c)		; Hyp.cls 8425
            ld (hl), a		; Hyp.cls 8426
            inc hl		; Hyp.cls 8427
            dec de		; Hyp.cls 8428
            jr asm_1_6069_n_es_rh5		; Hyp.cls 8429
asm_1_6069_n_es_rh7:		; Hyp.cls 8430
            xor a		; Hyp.cls 8431
            ld (asm_1_6069_n_es_lp), a		; Hyp.cls 8432
            ld (asm_1_6069_n_es_ln), a		; Hyp.cls 8433
            ret		; Hyp.cls 8434
; es_data - the send's bytes (nt_pk, es_sl) to the ESP: then SEND OK awaited (5)
asm_1_6069_n_es_data:		; Hyp.cls 8436
            ld hl, asm_1_6069_n_nt_pk		; Hyp.cls 8437
            ld de, (asm_1_6069_n_es_sl)		; Hyp.cls 8438
asm_1_6069_n_es_da1:		; Hyp.cls 8439
            ld a, d		; Hyp.cls 8440
            or e		; Hyp.cls 8441
            jr z, asm_1_6069_n_es_da2		; Hyp.cls 8442
            ld a, (hl)		; Hyp.cls 8443
            call asm_1_6069_n_es_put		; Hyp.cls 8444
            inc hl		; Hyp.cls 8445
            dec de		; Hyp.cls 8446
            jr asm_1_6069_n_es_da1		; Hyp.cls 8447
asm_1_6069_n_es_da2:		; Hyp.cls 8448
            ld a, 5		; Hyp.cls 8449
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 8450
            ret		; Hyp.cls 8451
; es_line - a line the ESP said (es_ln, es_lp long)
asm_1_6069_n_es_line:		; Hyp.cls 8453
            ld a, (asm_1_6069_n_es_cap)          ; (IPCONFIG's: its lines first) [8454]
            or a		; Hyp.cls 8455
            call nz, asm_1_6069_n_es_capl		; Hyp.cls 8456
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8457
            ld de, asm_1_6069_n_es_k_ok		; Hyp.cls 8458
            call asm_1_6069_n_es_pfz		; Hyp.cls 8459
            jp z, asm_1_6069_n_es_ok		; Hyp.cls 8460
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8461
            ld de, asm_1_6069_n_es_k_sendok		; Hyp.cls 8462
            call asm_1_6069_n_es_pfz		; Hyp.cls 8463
            jp z, asm_1_6069_n_es_sendok		; Hyp.cls 8464
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8465
            ld de, asm_1_6069_n_es_k_err		; Hyp.cls 8466
            call asm_1_6069_n_es_pfz		; Hyp.cls 8467
            jp z, asm_1_6069_n_es_err		; Hyp.cls 8468
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8469
            ld de, asm_1_6069_n_es_k_fail		; Hyp.cls 8470
            call asm_1_6069_n_es_pfx		; Hyp.cls 8471
            jp z, asm_1_6069_n_es_err		; Hyp.cls 8472
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8473
            ld de, asm_1_6069_n_es_k_sfail		; Hyp.cls 8474
            call asm_1_6069_n_es_pfz		; Hyp.cls 8475
            jp z, asm_1_6069_n_es_err		; Hyp.cls 8476
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8477
            ld de, asm_1_6069_n_es_k_dom		; Hyp.cls 8478
            call asm_1_6069_n_es_pfx		; Hyp.cls 8479
            jp z, asm_1_6069_n_es_dom		; Hyp.cls 8480
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8481
            ld de, asm_1_6069_n_es_k_ipd		; Hyp.cls 8482
            call asm_1_6069_n_es_pfx		; Hyp.cls 8483
            jp z, asm_1_6069_n_es_ipd		; Hyp.cls 8484
            ld a, (asm_1_6069_n_es_ln)           ; n,CONNECT / n,CLOSED / n,CONNECT FAIL [8485]
            sub '0'		; Hyp.cls 8486
            cp asm_1_6069_n_ES_NL		; Hyp.cls 8487
            ret nc		; Hyp.cls 8488
            ld c, a		; Hyp.cls 8489
            ld a, (asm_1_6069_n_es_ln + 1)		; Hyp.cls 8490
            cp ','		; Hyp.cls 8491
            ret nz		; Hyp.cls 8492
            ld hl, asm_1_6069_n_es_ln + 2		; Hyp.cls 8493
            ld de, asm_1_6069_n_es_k_conn		; Hyp.cls 8494
            call asm_1_6069_n_es_pfz		; Hyp.cls 8495
            jp z, asm_1_6069_n_es_lconn		; Hyp.cls 8496
            ld hl, asm_1_6069_n_es_ln + 2		; Hyp.cls 8497
            ld de, asm_1_6069_n_es_k_closed		; Hyp.cls 8498
            call asm_1_6069_n_es_pfz		; Hyp.cls 8499
            ret nz		; Hyp.cls 8500
            ld a, c                 ; closed: by the other end (or by us) [8501]
            call asm_1_6069_n_es_ent		; Hyp.cls 8502
            ld (hl), 3		; Hyp.cls 8503
            ret		; Hyp.cls 8504
asm_1_6069_n_es_lconn:		; Hyp.cls 8505
            ld a, c		; Hyp.cls 8506
            call asm_1_6069_n_es_ent		; Hyp.cls 8507
            ld (hl), 0              ; connected: ready [8508]
            ret		; Hyp.cls 8509
asm_1_6069_n_es_ok:		; Hyp.cls 8510
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 8511
            cp 4		; Hyp.cls 8512
            ret z                   ; (a send: its > comes next) [8513]
            cp 5		; Hyp.cls 8514
            ret z                   ; (a send: SEND OK comes next) [8515]
            cp 7		; Hyp.cls 8516
            jr z, asm_1_6069_n_es_ok7		; Hyp.cls 8517
            cp 2		; Hyp.cls 8518
            jr nz, asm_1_6069_n_es_ok1		; Hyp.cls 8519
            ld a, (asm_1_6069_n_es_tab + 40)     ; a lookup ended without an address: not found [8520]
            cp 5		; Hyp.cls 8521
            jr nz, asm_1_6069_n_es_ok1		; Hyp.cls 8522
            ld a, 255		; Hyp.cls 8523
            ld (asm_1_6069_n_es_tab + 40), a		; Hyp.cls 8524
asm_1_6069_n_es_ok1:		; Hyp.cls 8525
            cp 3		; Hyp.cls 8526
            jr nz, asm_1_6069_n_es_ok2		; Hyp.cls 8527
            ld a, (asm_1_6069_n_es_bl)           ; a connect's OK: ready (its n,CONNECT may come first) [8528]
            call asm_1_6069_n_es_ent		; Hyp.cls 8529
            ld (hl), 0		; Hyp.cls 8530
asm_1_6069_n_es_ok2:		; Hyp.cls 8531
            xor a		; Hyp.cls 8532
            ld (asm_1_6069_n_es_res), a		; Hyp.cls 8533
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 8534
            ret		; Hyp.cls 8535
asm_1_6069_n_es_ok7:		; Hyp.cls 8536
            xor a		; Hyp.cls 8537
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 8538
            ret		; Hyp.cls 8539
asm_1_6069_n_es_sendok:		; Hyp.cls 8540
            ld a, (asm_1_6069_n_es_bl)		; Hyp.cls 8541
            call asm_1_6069_n_es_ent		; Hyp.cls 8542
            ld (hl), 0              ; sent: ready [8543]
            xor a		; Hyp.cls 8544
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 8545
            ret		; Hyp.cls 8546
asm_1_6069_n_es_err:		; Hyp.cls 8547
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 8548
            or a		; Hyp.cls 8549
            ret z		; Hyp.cls 8550
asm_1_6069_n_es_fail:                            ; the command in flight failed [8551]
            ld a, (asm_1_6069_n_es_busy)		; Hyp.cls 8552
            cp 1		; Hyp.cls 8553
            jr z, asm_1_6069_n_es_e1		; Hyp.cls 8554
            cp 6		; Hyp.cls 8555
            jr z, asm_1_6069_n_es_e1		; Hyp.cls 8556
            cp 7		; Hyp.cls 8557
            jr z, asm_1_6069_n_es_e1		; Hyp.cls 8558
            ld a, (asm_1_6069_n_es_bl)		; Hyp.cls 8559
            call asm_1_6069_n_es_ent		; Hyp.cls 8560
            ld (hl), 255		; Hyp.cls 8561
asm_1_6069_n_es_e1:		; Hyp.cls 8562
            ld a, 1		; Hyp.cls 8563
            ld (asm_1_6069_n_es_res), a		; Hyp.cls 8564
            xor a		; Hyp.cls 8565
            ld (asm_1_6069_n_es_busy), a		; Hyp.cls 8566
            ret		; Hyp.cls 8567
asm_1_6069_n_es_dom:                             ; +CIPDOMAIN:a.b.c.d (or "a.b.c.d") [8568]
            ld de, asm_1_6069_n_es_tab + 44		; Hyp.cls 8569
            call asm_1_6069_n_es_ip		; Hyp.cls 8570
            xor a		; Hyp.cls 8571
            ld (asm_1_6069_n_es_tab + 40), a     ; found [8572]
            ret		; Hyp.cls 8573
asm_1_6069_n_es_ipd:                             ; +IPD,n,len: len more bytes waiting on link n [8574]
            ld a, (hl)		; Hyp.cls 8575
            sub '0'		; Hyp.cls 8576
            cp asm_1_6069_n_ES_NL		; Hyp.cls 8577
            ret nc		; Hyp.cls 8578
            ld c, a		; Hyp.cls 8579
            inc hl		; Hyp.cls 8580
            inc hl                  ; (past n,) [8581]
            call asm_1_6069_n_es_num             ; DE = len [8582]
            ld a, c		; Hyp.cls 8583
            push de		; Hyp.cls 8584
            call asm_1_6069_n_es_ent		; Hyp.cls 8585
            inc hl		; Hyp.cls 8586
            inc hl		; Hyp.cls 8587
            ld e, (hl)		; Hyp.cls 8588
            inc hl		; Hyp.cls 8589
            ld d, (hl)		; Hyp.cls 8590
            ex (sp), hl		; Hyp.cls 8591
            add hl, de		; Hyp.cls 8592
            ex de, hl		; Hyp.cls 8593
            pop hl		; Hyp.cls 8594
            ld (hl), d		; Hyp.cls 8595
            dec hl		; Hyp.cls 8596
            ld (hl), e		; Hyp.cls 8597
            ret		; Hyp.cls 8598
; es_capl - IPCONFIG's lines: +CWJAP_CUR:"name","bssid",ch,rssi - connected, its name and signal;
; +CIPSTA_CUR:ip:"a.b.c.d" (gateway:, netmask:); +CIPSTAMAC_CUR:"aa:bb:..."
asm_1_6069_n_es_capl:		; Hyp.cls 8601
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8602
            ld de, asm_1_6069_n_es_k_jap		; Hyp.cls 8603
            call asm_1_6069_n_es_pfx		; Hyp.cls 8604
            jr nz, asm_1_6069_n_es_cp2		; Hyp.cls 8605
            ld a, 2		; Hyp.cls 8606
            ld (asm_1_6069_n_nt_pk + 192), a     ; connected [8607]
            ld de, asm_1_6069_n_nt_pk + 220      ; "Connected to " and the name [8608]
            push hl		; Hyp.cls 8609
            ld hl, asm_1_6069_n_es_k_conto		; Hyp.cls 8610
            ld bc, 13		; Hyp.cls 8611
            ldir		; Hyp.cls 8612
            pop hl		; Hyp.cls 8613
            inc hl                  ; (past ") [8614]
            ld b, 17		; Hyp.cls 8615
asm_1_6069_n_es_cp1:		; Hyp.cls 8616
            ld a, (hl)		; Hyp.cls 8617
            cp '"'		; Hyp.cls 8618
            jr z, asm_1_6069_n_es_cp1b		; Hyp.cls 8619
            or a		; Hyp.cls 8620
            jr z, asm_1_6069_n_es_cp1b		; Hyp.cls 8621
            ld (de), a		; Hyp.cls 8622
            inc hl		; Hyp.cls 8623
            inc de		; Hyp.cls 8624
            djnz asm_1_6069_n_es_cp1		; Hyp.cls 8625
asm_1_6069_n_es_cp1b:		; Hyp.cls 8626
            ld hl, asm_1_6069_n_es_ln            ; the signal: after the last comma, -n [8627]
            ld a, (asm_1_6069_n_es_lp)		; Hyp.cls 8628
            ld e, a		; Hyp.cls 8629
            ld d, 0		; Hyp.cls 8630
            add hl, de		; Hyp.cls 8631
asm_1_6069_n_es_cp1c:		; Hyp.cls 8632
            dec hl		; Hyp.cls 8633
            ld a, (hl)		; Hyp.cls 8634
            cp ','		; Hyp.cls 8635
            jr nz, asm_1_6069_n_es_cp1c		; Hyp.cls 8636
            inc hl		; Hyp.cls 8637
            ld a, (hl)		; Hyp.cls 8638
            cp '-'		; Hyp.cls 8639
            ret nz		; Hyp.cls 8640
            inc hl		; Hyp.cls 8641
            call asm_1_6069_n_es_num		; Hyp.cls 8642
            ld a, e		; Hyp.cls 8643
            ld (asm_1_6069_n_nt_pk + 193), a		; Hyp.cls 8644
            ret		; Hyp.cls 8645
asm_1_6069_n_es_cp2:		; Hyp.cls 8646
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8647
            ld de, asm_1_6069_n_es_k_sta		; Hyp.cls 8648
            call asm_1_6069_n_es_pfx		; Hyp.cls 8649
            jr nz, asm_1_6069_n_es_cp5		; Hyp.cls 8650
            ld de, asm_1_6069_n_es_k_ip		; Hyp.cls 8651
            push hl		; Hyp.cls 8652
            call asm_1_6069_n_es_pfx		; Hyp.cls 8653
            pop bc		; Hyp.cls 8654
            jr nz, asm_1_6069_n_es_cp3		; Hyp.cls 8655
            ld de, asm_1_6069_n_nt_pk + 194		; Hyp.cls 8656
            jp asm_1_6069_n_es_ip		; Hyp.cls 8657
asm_1_6069_n_es_cp3:		; Hyp.cls 8658
            ld h, b		; Hyp.cls 8659
            ld l, c		; Hyp.cls 8660
            ld de, asm_1_6069_n_es_k_mask		; Hyp.cls 8661
            push hl		; Hyp.cls 8662
            call asm_1_6069_n_es_pfx		; Hyp.cls 8663
            pop bc		; Hyp.cls 8664
            jr nz, asm_1_6069_n_es_cp4		; Hyp.cls 8665
            ld de, asm_1_6069_n_nt_pk + 198		; Hyp.cls 8666
            jp asm_1_6069_n_es_ip		; Hyp.cls 8667
asm_1_6069_n_es_cp4:		; Hyp.cls 8668
            ld h, b		; Hyp.cls 8669
            ld l, c		; Hyp.cls 8670
            ld de, asm_1_6069_n_es_k_gw		; Hyp.cls 8671
            call asm_1_6069_n_es_pfx		; Hyp.cls 8672
            ret nz		; Hyp.cls 8673
            ld de, asm_1_6069_n_nt_pk + 202		; Hyp.cls 8674
            jp asm_1_6069_n_es_ip		; Hyp.cls 8675
asm_1_6069_n_es_cp5:		; Hyp.cls 8676
            ld hl, asm_1_6069_n_es_ln		; Hyp.cls 8677
            ld de, asm_1_6069_n_es_k_mac		; Hyp.cls 8678
            call asm_1_6069_n_es_pfx		; Hyp.cls 8679
            ret nz		; Hyp.cls 8680
            inc hl                  ; (past ") [8681]
            ld de, asm_1_6069_n_nt_pk + 214		; Hyp.cls 8682
            ld b, 6		; Hyp.cls 8683
asm_1_6069_n_es_cp6:		; Hyp.cls 8684
            call asm_1_6069_n_es_hex2		; Hyp.cls 8685
            ld (de), a		; Hyp.cls 8686
            inc de		; Hyp.cls 8687
            inc hl                  ; (past :) [8688]
            djnz asm_1_6069_n_es_cp6		; Hyp.cls 8689
            ret		; Hyp.cls 8690
; ---- the pieces
; es_pfx - Z when the text at HL starts with DE's (0 at its end); HL then past it
asm_1_6069_n_es_pfx:		; Hyp.cls 8693
            ld a, (de)		; Hyp.cls 8694
            or a		; Hyp.cls 8695
            ret z		; Hyp.cls 8696
            cp (hl)		; Hyp.cls 8697
            ret nz		; Hyp.cls 8698
            inc hl		; Hyp.cls 8699
            inc de		; Hyp.cls 8700
            jr asm_1_6069_n_es_pfx		; Hyp.cls 8701
; es_pfz - Z when the text at HL is DE's, all of it
asm_1_6069_n_es_pfz:		; Hyp.cls 8703
            call asm_1_6069_n_es_pfx		; Hyp.cls 8704
            ret nz		; Hyp.cls 8705
            ld a, (hl)		; Hyp.cls 8706
            or a		; Hyp.cls 8707
            ret		; Hyp.cls 8708
; es_num - DE = the decimal number at HL (HL past it)
asm_1_6069_n_es_num:		; Hyp.cls 8710
            ld de, 0		; Hyp.cls 8711
asm_1_6069_n_es_nu1:		; Hyp.cls 8712
            ld a, (hl)		; Hyp.cls 8713
            sub '0'		; Hyp.cls 8714
            ret c		; Hyp.cls 8715
            cp 10		; Hyp.cls 8716
            ret nc		; Hyp.cls 8717
            push hl		; Hyp.cls 8718
            ld h, d		; Hyp.cls 8719
            ld l, e		; Hyp.cls 8720
            add hl, hl		; Hyp.cls 8721
            add hl, hl		; Hyp.cls 8722
            add hl, de		; Hyp.cls 8723
            add hl, hl		; Hyp.cls 8724
            ld e, a		; Hyp.cls 8725
            ld d, 0		; Hyp.cls 8726
            add hl, de		; Hyp.cls 8727
            ex de, hl		; Hyp.cls 8728
            pop hl		; Hyp.cls 8729
            inc hl		; Hyp.cls 8730
            jr asm_1_6069_n_es_nu1		; Hyp.cls 8731
; es_ip - a.b.c.d at HL (a " before it skipped) into the 4 bytes at DE
asm_1_6069_n_es_ip:		; Hyp.cls 8733
            ld a, (hl)		; Hyp.cls 8734
            cp '"'		; Hyp.cls 8735
            jr nz, asm_1_6069_n_es_ip1		; Hyp.cls 8736
            inc hl		; Hyp.cls 8737
asm_1_6069_n_es_ip1:		; Hyp.cls 8738
            ld b, 4		; Hyp.cls 8739
asm_1_6069_n_es_ip2:		; Hyp.cls 8740
            push de		; Hyp.cls 8741
            call asm_1_6069_n_es_num		; Hyp.cls 8742
            ld a, e		; Hyp.cls 8743
            pop de		; Hyp.cls 8744
            ld (de), a		; Hyp.cls 8745
            inc de		; Hyp.cls 8746
            inc hl                  ; (past .) [8747]
            djnz asm_1_6069_n_es_ip2		; Hyp.cls 8748
            ret		; Hyp.cls 8749
; es_hex2 - A = the two hex digits at HL (HL past them)
asm_1_6069_n_es_hex2:		; Hyp.cls 8751
            call asm_1_6069_n_es_hex1		; Hyp.cls 8752
            add a, a		; Hyp.cls 8753
            add a, a		; Hyp.cls 8754
            add a, a		; Hyp.cls 8755
            add a, a		; Hyp.cls 8756
            ld c, a		; Hyp.cls 8757
            call asm_1_6069_n_es_hex1		; Hyp.cls 8758
            or c		; Hyp.cls 8759
            ret		; Hyp.cls 8760
asm_1_6069_n_es_hex1:		; Hyp.cls 8761
            ld a, (hl)		; Hyp.cls 8762
            inc hl		; Hyp.cls 8763
            or #20		; Hyp.cls 8764
            sub '0'		; Hyp.cls 8765
            cp 10		; Hyp.cls 8766
            ret c		; Hyp.cls 8767
            sub 'a' - '0' - 10		; Hyp.cls 8768
            and 15		; Hyp.cls 8769
            ret		; Hyp.cls 8770
; es_ent - HL = link A's 8 bytes in es_tab (255: the lookup's, the sixth)
asm_1_6069_n_es_ent:		; Hyp.cls 8772
            cp 255		; Hyp.cls 8773
            jr nz, asm_1_6069_n_es_en1		; Hyp.cls 8774
            ld a, 5		; Hyp.cls 8775
asm_1_6069_n_es_en1:		; Hyp.cls 8776
            ld l, a		; Hyp.cls 8777
            ld h, 0		; Hyp.cls 8778
            add hl, hl		; Hyp.cls 8779
            add hl, hl		; Hyp.cls 8780
            add hl, hl		; Hyp.cls 8781
            ld de, asm_1_6069_n_es_tab		; Hyp.cls 8782
            add hl, de		; Hyp.cls 8783
            ret		; Hyp.cls 8784
; es_put - A to the ESP (when its send buffer has room); es_puts - the text at HL (0 at its end)
asm_1_6069_n_es_put:		; Hyp.cls 8786
            push bc		; Hyp.cls 8787
            push af		; Hyp.cls 8788
            ld bc, asm_1_6069_n_ES_TX		; Hyp.cls 8789
asm_1_6069_n_es_pt1:		; Hyp.cls 8790
            in a, (c)		; Hyp.cls 8791
            and 2		; Hyp.cls 8792
            jr nz, asm_1_6069_n_es_pt1		; Hyp.cls 8793
            pop af		; Hyp.cls 8794
            out (c), a		; Hyp.cls 8795
            pop bc		; Hyp.cls 8796
            ret		; Hyp.cls 8797
asm_1_6069_n_es_puts:		; Hyp.cls 8798
            ld a, (hl)		; Hyp.cls 8799
            or a		; Hyp.cls 8800
            ret z		; Hyp.cls 8801
            call asm_1_6069_n_es_put		; Hyp.cls 8802
            inc hl		; Hyp.cls 8803
            jr asm_1_6069_n_es_puts		; Hyp.cls 8804
asm_1_6069_n_es_crlf:		; Hyp.cls 8805
            ld a, 13		; Hyp.cls 8806
            call asm_1_6069_n_es_put		; Hyp.cls 8807
            ld a, 10		; Hyp.cls 8808
            jr asm_1_6069_n_es_put		; Hyp.cls 8809
; es_putdec - HL in decimal to the ESP
asm_1_6069_n_es_putdec:		; Hyp.cls 8811
            ld de, 10000		; Hyp.cls 8812
            ld b, 0                 ; (B: a digit sent - the noughts after it too) [8813]
            call asm_1_6069_n_es_pd1		; Hyp.cls 8814
            ld de, 1000		; Hyp.cls 8815
            call asm_1_6069_n_es_pd1		; Hyp.cls 8816
            ld de, 100		; Hyp.cls 8817
            call asm_1_6069_n_es_pd1		; Hyp.cls 8818
            ld de, 10		; Hyp.cls 8819
            call asm_1_6069_n_es_pd1		; Hyp.cls 8820
            ld a, l		; Hyp.cls 8821
            add a, '0'		; Hyp.cls 8822
            jr asm_1_6069_n_es_put		; Hyp.cls 8823
asm_1_6069_n_es_pd1:		; Hyp.cls 8824
            ld a, '0' - 1		; Hyp.cls 8825
asm_1_6069_n_es_pd2:		; Hyp.cls 8826
            inc a		; Hyp.cls 8827
            or a		; Hyp.cls 8828
            sbc hl, de		; Hyp.cls 8829
            jr nc, asm_1_6069_n_es_pd2		; Hyp.cls 8830
            add hl, de		; Hyp.cls 8831
            cp '0'		; Hyp.cls 8832
            jr nz, asm_1_6069_n_es_pd3		; Hyp.cls 8833
            inc b		; Hyp.cls 8834
            dec b		; Hyp.cls 8835
            ret z		; Hyp.cls 8836
asm_1_6069_n_es_pd3:		; Hyp.cls 8837
            ld b, 1		; Hyp.cls 8838
            jr asm_1_6069_n_es_put		; Hyp.cls 8839
; es_flush - what the ESP has said so far thrown away
asm_1_6069_n_es_flush:		; Hyp.cls 8841
            ld bc, asm_1_6069_n_ES_TX		; Hyp.cls 8842
            in a, (c)		; Hyp.cls 8843
            and 1		; Hyp.cls 8844
            ret z		; Hyp.cls 8845
            ld bc, asm_1_6069_n_ES_RX		; Hyp.cls 8846
            in a, (c)		; Hyp.cls 8847
            jr asm_1_6069_n_es_flush		; Hyp.cls 8848
asm_1_6069_n_es_s_at:    db "AT", 0		; Hyp.cls 8849
asm_1_6069_n_es_s_e0:    db "ATE0", 0		; Hyp.cls 8850
asm_1_6069_n_es_s_cl5:   db "AT+CIPCLOSE=5", 0		; Hyp.cls 8851
asm_1_6069_n_es_s_mux:   db "AT+CIPMUX=1", 0		; Hyp.cls 8852
asm_1_6069_n_es_s_rcv:   db "AT+CIPRECVMODE=1", 0		; Hyp.cls 8853
asm_1_6069_n_es_s_dom:   db "AT+CIPDOMAIN=", 34, 0		; Hyp.cls 8854
asm_1_6069_n_es_s_start: db "AT+CIPSTART=", 0		; Hyp.cls 8855
asm_1_6069_n_es_s_tcp:   db ",", 34, "TCP", 34, ",", 34, 0		; Hyp.cls 8856
asm_1_6069_n_es_s_send:  db "AT+CIPSEND=", 0		; Hyp.cls 8857
asm_1_6069_n_es_s_rdat:  db "AT+CIPRECVDATA=", 0		; Hyp.cls 8858
asm_1_6069_n_es_s_close: db "AT+CIPCLOSE=", 0		; Hyp.cls 8859
asm_1_6069_n_es_s_jap:   db "AT+CWJAP_CUR?", 0		; Hyp.cls 8860
asm_1_6069_n_es_s_sta:   db "AT+CIPSTA_CUR?", 0		; Hyp.cls 8861
asm_1_6069_n_es_s_mac:   db "AT+CIPSTAMAC_CUR?", 0		; Hyp.cls 8862
asm_1_6069_n_es_s_join:  db "AT+CWJAP_DEF=", 34, 0		; Hyp.cls 8863
asm_1_6069_n_es_k_ok:    db "OK", 0		; Hyp.cls 8864
asm_1_6069_n_es_k_sendok: db "SEND OK", 0		; Hyp.cls 8865
asm_1_6069_n_es_k_err:   db "ERROR", 0		; Hyp.cls 8866
asm_1_6069_n_es_k_fail:  db "FAIL", 0		; Hyp.cls 8867
asm_1_6069_n_es_k_sfail: db "SEND FAIL", 0		; Hyp.cls 8868
asm_1_6069_n_es_k_dom:   db "+CIPDOMAIN:", 0		; Hyp.cls 8869
asm_1_6069_n_es_k_ipd:   db "+IPD,", 0		; Hyp.cls 8870
asm_1_6069_n_es_k_conn:  db "CONNECT", 0		; Hyp.cls 8871
asm_1_6069_n_es_k_closed: db "CLOSED", 0		; Hyp.cls 8872
asm_1_6069_n_es_k_rdat:  db "+CIPRECVDATA", 0		; Hyp.cls 8873
asm_1_6069_n_es_k_jap:   db "+CWJAP_CUR:", 0		; Hyp.cls 8874
asm_1_6069_n_es_k_sta:   db "+CIPSTA_CUR:", 0		; Hyp.cls 8875
asm_1_6069_n_es_k_ip:    db "ip:", 0		; Hyp.cls 8876
asm_1_6069_n_es_k_mask:  db "netmask:", 0		; Hyp.cls 8877
asm_1_6069_n_es_k_gw:    db "gateway:", 0		; Hyp.cls 8878
asm_1_6069_n_es_k_mac:   db "+CIPSTAMAC_CUR:", 0		; Hyp.cls 8879
asm_1_6069_n_es_k_conto: db "Connected to "		; Hyp.cls 8880
asm_1_6069_n_es_busy:    db 0                    ; the command in flight: 0 none, 1 OK awaited, 2 a lookup, 3 a connect, [8881]
asm_1_6069_n_es_bl:      db 0                    ; 4 a send's >, 5 its SEND OK, 6 a close, 7 a receive; es_bl its link [8882]
asm_1_6069_n_es_res:     db 0                    ; the last one's end: 0 OK, 1 an error [8883]
asm_1_6069_n_es_cap:     db 0                    ; 1: IPCONFIG's lines to es_capl [8884]
asm_1_6069_n_es_lp:      db 0                    ; the line so far: its length, its text [8885]
asm_1_6069_n_es_ln:      ds 96		; Hyp.cls 8886
asm_1_6069_n_es_tab:     ds 48                   ; links 0-4 and the lookup's: 8 bytes each [8887]
asm_1_6069_n_es_sl:      dw 0                    ; a send's length (its data in nt_pk) [8888]
asm_1_6069_n_es_rn:      dw 0                    ; a receive's: how many came (in nt_pk) [8889]
asm_1_6069_n_es_t0:      dw 0                    ; the clock when the command in flight was sent [8890]
asm_1_6069_n_es_f0:      dw 0                    ; frames (es_now) when a wait began [8891]
asm_1_6069_n_es_f1:      dw 0		; Hyp.cls 8892
asm_1_6069_n_es_frm:     dw 0                    ; frames counted [8893]
asm_1_6069_n_es_lln:     dw 0                    ; the raster's line last seen [8894]
    ENDIF		; Hyp.cls 8895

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
asm_1_6069_n_PT_N:       equ 8		; Hyp.cls 8912
asm_1_6069_n_PT_SZ:      equ 140		; Hyp.cls 8913
asm_1_6069_n_sv_port:		; Hyp.cls 8914
            ld (asm_1_6069_n_pt_op), a		; Hyp.cls 8915
            call asm_1_6069_n_pt_find            ; Z: HL = the port named Byte(2-9); pt_fr: a free record (0: none) [8916]
            ld (asm_1_6069_n_pt_rec), hl		; Hyp.cls 8917
            ld a, 0		; Hyp.cls 8918
            jr z, asm_1_6069_n_sp_f		; Hyp.cls 8919
            inc a		; Hyp.cls 8920
asm_1_6069_n_sp_f:		; Hyp.cls 8921
            ld (asm_1_6069_n_pt_has), a          ; 0 there, 1 not [8922]
            ld a, (var_hyp_svc_t)		; Hyp.cls 8923
            ld (asm_1_6069_n_pt_me), a		; Hyp.cls 8924
            ld a, (asm_1_6069_n_sv_blk + 12)     ; the length: 128 at most [8925]
            cp 129		; Hyp.cls 8926
            jr c, asm_1_6069_n_sp_l		; Hyp.cls 8927
            ld a, 128		; Hyp.cls 8928
            ld (asm_1_6069_n_sv_blk + 12), a		; Hyp.cls 8929
asm_1_6069_n_sp_l:		; Hyp.cls 8930
            ld a, (asm_1_6069_n_pt_op)		; Hyp.cls 8931
            cp 28		; Hyp.cls 8932
            jr z, asm_1_6069_n_pt_open		; Hyp.cls 8933
            ld a, (asm_1_6069_n_pt_has)		; Hyp.cls 8934
            or a		; Hyp.cls 8935
            jr nz, asm_1_6069_n_pt_two           ; (no such port) [8936]
            ld hl, (asm_1_6069_n_pt_rec)		; Hyp.cls 8937
            ld a, (asm_1_6069_n_pt_op)		; Hyp.cls 8938
            cp 29		; Hyp.cls 8939
            jr z, asm_1_6069_n_pt_close		; Hyp.cls 8940
            cp 30		; Hyp.cls 8941
            jp z, asm_1_6069_n_pt_call		; Hyp.cls 8942
            cp 31		; Hyp.cls 8943
            jp z, asm_1_6069_n_pt_poll		; Hyp.cls 8944
            cp 32		; Hyp.cls 8945
            jp z, asm_1_6069_n_pt_recv		; Hyp.cls 8946
            jp asm_1_6069_n_pt_reply		; Hyp.cls 8947
asm_1_6069_n_pt_two:		; Hyp.cls 8948
            ld a, 2		; Hyp.cls 8949
            jr asm_1_6069_n_pt_ret		; Hyp.cls 8950
asm_1_6069_n_pt_one:		; Hyp.cls 8951
            ld a, 1		; Hyp.cls 8952
asm_1_6069_n_pt_ret:		; Hyp.cls 8953
            ld sp, (asm_1_6069_n_sv_sp)		; Hyp.cls 8954
            ret		; Hyp.cls 8955
; 28: open
asm_1_6069_n_pt_open:		; Hyp.cls 8957
            ld a, (asm_1_6069_n_pt_has)		; Hyp.cls 8958
            or a		; Hyp.cls 8959
            jr nz, asm_1_6069_n_po_new		; Hyp.cls 8960
            ld hl, (asm_1_6069_n_pt_rec)		; Hyp.cls 8961
            ld a, (asm_1_6069_n_pt_me)		; Hyp.cls 8962
            cp (hl)		; Hyp.cls 8963
            jp z, asm_1_6069_n_sv_ok		; Hyp.cls 8964
            jr asm_1_6069_n_pt_two		; Hyp.cls 8965
asm_1_6069_n_po_new:		; Hyp.cls 8966
            ld hl, (asm_1_6069_n_pt_fr)		; Hyp.cls 8967
            ld a, h		; Hyp.cls 8968
            or l		; Hyp.cls 8969
            jp z, asm_1_6069_n_sv_err		; Hyp.cls 8970
            ld a, (asm_1_6069_n_pt_me)		; Hyp.cls 8971
            ld (hl), a		; Hyp.cls 8972
            inc hl		; Hyp.cls 8973
            ex de, hl		; Hyp.cls 8974
            ld hl, asm_1_6069_n_sv_blk + 2		; Hyp.cls 8975
            ld bc, 8		; Hyp.cls 8976
            ldir		; Hyp.cls 8977
            ex de, hl		; Hyp.cls 8978
            xor a		; Hyp.cls 8979
            ld (hl), a              ; free [8980]
            inc hl		; Hyp.cls 8981
            ld (hl), a              ; no caller [8982]
            jp asm_1_6069_n_sv_ok		; Hyp.cls 8983
; 29: close
asm_1_6069_n_pt_close:		; Hyp.cls 8985
            ld a, (asm_1_6069_n_pt_me)		; Hyp.cls 8986
            cp (hl)		; Hyp.cls 8987
            jr nz, asm_1_6069_n_pt_two		; Hyp.cls 8988
            ld (hl), 0		; Hyp.cls 8989
            jp asm_1_6069_n_sv_ok		; Hyp.cls 8990
; 30: call - the message into the box (the box busy: 1)
asm_1_6069_n_pt_call:		; Hyp.cls 8992
            ld de, 9		; Hyp.cls 8993
            add hl, de		; Hyp.cls 8994
            ld a, (hl)		; Hyp.cls 8995
            or a		; Hyp.cls 8996
            jr nz, asm_1_6069_n_pt_one		; Hyp.cls 8997
            inc hl		; Hyp.cls 8998
            ld a, (asm_1_6069_n_pt_me)		; Hyp.cls 8999
            ld (hl), a              ; the caller [9000]
            inc hl		; Hyp.cls 9001
            ld a, (asm_1_6069_n_sv_blk + 12)		; Hyp.cls 9002
            ld (hl), a              ; the length [9003]
            inc hl		; Hyp.cls 9004
            ex de, hl               ; DE = the box [9005]
            ld c, a		; Hyp.cls 9006
            ld b, 0		; Hyp.cls 9007
            ld a, b		; Hyp.cls 9008
            or c		; Hyp.cls 9009
            jr z, asm_1_6069_n_pc_0		; Hyp.cls 9010
            ld hl, (asm_1_6069_n_sv_blk + 10)		; Hyp.cls 9011
            call asm_1_6069_n_sv_in		; Hyp.cls 9012
asm_1_6069_n_pc_0:		; Hyp.cls 9013
            ld hl, (asm_1_6069_n_pt_rec)		; Hyp.cls 9014
            ld de, 9		; Hyp.cls 9015
            add hl, de		; Hyp.cls 9016
            ld (hl), 1              ; a message in [9017]
            jp asm_1_6069_n_sv_ok		; Hyp.cls 9018
; 31: the answer to this slot's call
asm_1_6069_n_pt_poll:		; Hyp.cls 9020
            ld de, 9		; Hyp.cls 9021
            add hl, de		; Hyp.cls 9022
            ld a, (hl)		; Hyp.cls 9023
            or a		; Hyp.cls 9024
            jp z, asm_1_6069_n_pt_two            ; (no call) [9025]
            inc hl		; Hyp.cls 9026
            ld a, (asm_1_6069_n_pt_me)		; Hyp.cls 9027
            cp (hl)		; Hyp.cls 9028
            jp nz, asm_1_6069_n_pt_two           ; (not this slot's call) [9029]
            dec hl		; Hyp.cls 9030
            ld a, (hl)		; Hyp.cls 9031
            cp 3		; Hyp.cls 9032
            jp nz, asm_1_6069_n_pt_one           ; not answered yet [9033]
            ld (hl), 0              ; the box free again [9034]
            inc hl		; Hyp.cls 9035
            ld (hl), 0		; Hyp.cls 9036
            call asm_1_6069_n_pt_give            ; the answer to the slot, its length to Byte(12) [9037]
            jp asm_1_6069_n_sv_ok		; Hyp.cls 9038
; 32: the server's next message
asm_1_6069_n_pt_recv:		; Hyp.cls 9040
            ld a, (asm_1_6069_n_pt_me)		; Hyp.cls 9041
            cp (hl)		; Hyp.cls 9042
            jp nz, asm_1_6069_n_pt_two		; Hyp.cls 9043
            ld de, 9		; Hyp.cls 9044
            add hl, de		; Hyp.cls 9045
            ld a, (hl)		; Hyp.cls 9046
            cp 1		; Hyp.cls 9047
            jp nz, asm_1_6069_n_pt_one           ; nothing in [9048]
            ld (hl), 2              ; received [9049]
            call asm_1_6069_n_pt_give		; Hyp.cls 9050
            jp asm_1_6069_n_sv_ok		; Hyp.cls 9051
; 33: the server's reply
asm_1_6069_n_pt_reply:		; Hyp.cls 9053
            ld a, (asm_1_6069_n_pt_me)		; Hyp.cls 9054
            cp (hl)		; Hyp.cls 9055
            jp nz, asm_1_6069_n_pt_two		; Hyp.cls 9056
            ld de, 9		; Hyp.cls 9057
            add hl, de		; Hyp.cls 9058
            ld a, (hl)		; Hyp.cls 9059
            cp 2		; Hyp.cls 9060
            jp nz, asm_1_6069_n_pt_two           ; (nothing received to reply to) [9061]
            inc hl		; Hyp.cls 9062
            ld a, (hl)		; Hyp.cls 9063
            dec hl		; Hyp.cls 9064
            or a		; Hyp.cls 9065
            jr nz, asm_1_6069_n_pr_1		; Hyp.cls 9066
            ld (hl), a              ; its caller gone: dropped, the box free [9067]
            jp asm_1_6069_n_sv_ok		; Hyp.cls 9068
asm_1_6069_n_pr_1:		; Hyp.cls 9069
            ld (hl), 3              ; answered [9070]
            inc hl		; Hyp.cls 9071
            inc hl		; Hyp.cls 9072
            ld a, (asm_1_6069_n_sv_blk + 12)		; Hyp.cls 9073
            ld (hl), a		; Hyp.cls 9074
            inc hl		; Hyp.cls 9075
            ex de, hl		; Hyp.cls 9076
            ld c, a		; Hyp.cls 9077
            ld b, 0		; Hyp.cls 9078
            ld a, b		; Hyp.cls 9079
            or c		; Hyp.cls 9080
            jp z, asm_1_6069_n_sv_ok		; Hyp.cls 9081
            ld hl, (asm_1_6069_n_sv_blk + 10)		; Hyp.cls 9082
            call asm_1_6069_n_sv_in		; Hyp.cls 9083
            jp asm_1_6069_n_sv_ok		; Hyp.cls 9084
; 34: port Byte(1) (0-7) - its name to the request's Byte(2-9), its slot to Byte(10) (0: free);
; 255 no such port number (PROBE lists the services with it)
asm_1_6069_n_pt_list:		; Hyp.cls 9087
            ld a, (asm_1_6069_n_sv_blk + 1)		; Hyp.cls 9088
            cp asm_1_6069_n_PT_N		; Hyp.cls 9089
            jp nc, asm_1_6069_n_sv_err		; Hyp.cls 9090
            ld hl, asm_1_6069_n_pt_tab		; Hyp.cls 9091
            ld de, asm_1_6069_n_PT_SZ		; Hyp.cls 9092
            or a		; Hyp.cls 9093
            jr z, asm_1_6069_n_pl_2		; Hyp.cls 9094
            ld b, a		; Hyp.cls 9095
asm_1_6069_n_pl_1:		; Hyp.cls 9096
            add hl, de		; Hyp.cls 9097
            djnz asm_1_6069_n_pl_1		; Hyp.cls 9098
asm_1_6069_n_pl_2:		; Hyp.cls 9099
            ld a, (hl)              ; the slot (0 free) [9100]
            inc hl		; Hyp.cls 9101
            ld de, asm_1_6069_n_sv_rec		; Hyp.cls 9102
            ld bc, 8		; Hyp.cls 9103
            ldir		; Hyp.cls 9104
            ld (de), a		; Hyp.cls 9105
            ld hl, (var_hyp_svc_p)		; Hyp.cls 9106
            ld de, 2		; Hyp.cls 9107
            add hl, de		; Hyp.cls 9108
            ex de, hl		; Hyp.cls 9109
            ld hl, asm_1_6069_n_sv_rec		; Hyp.cls 9110
            ld bc, 9		; Hyp.cls 9111
            call asm_1_6069_n_sv_out		; Hyp.cls 9112
            jp asm_1_6069_n_sv_ok		; Hyp.cls 9113
; pt_give - the port's box (pt_rec) to the slot's Word(10); its length and the caller to the
; request's Byte(12), Byte(13)
asm_1_6069_n_pt_give:		; Hyp.cls 9116
            ld hl, (asm_1_6069_n_pt_rec)		; Hyp.cls 9117
            ld de, 10		; Hyp.cls 9118
            add hl, de		; Hyp.cls 9119
            ld a, (hl)		; Hyp.cls 9120
            ld (asm_1_6069_n_pt_tmp + 1), a      ; the caller [9121]
            inc hl		; Hyp.cls 9122
            ld a, (hl)		; Hyp.cls 9123
            ld (asm_1_6069_n_pt_tmp), a          ; the length [9124]
            inc hl		; Hyp.cls 9125
            ld c, a		; Hyp.cls 9126
            ld b, 0		; Hyp.cls 9127
            or a		; Hyp.cls 9128
            jr z, asm_1_6069_n_pg_0		; Hyp.cls 9129
            ld de, (asm_1_6069_n_sv_blk + 10)		; Hyp.cls 9130
            call asm_1_6069_n_sv_out		; Hyp.cls 9131
asm_1_6069_n_pg_0:		; Hyp.cls 9132
            ld hl, (var_hyp_svc_p)		; Hyp.cls 9133
            ld de, 12		; Hyp.cls 9134
            add hl, de		; Hyp.cls 9135
            ex de, hl		; Hyp.cls 9136
            ld hl, asm_1_6069_n_pt_tmp		; Hyp.cls 9137
            ld bc, 2		; Hyp.cls 9138
            jp asm_1_6069_n_sv_out		; Hyp.cls 9139
; pt_find - Z: HL = the port named sv_blk's Byte(2-9), else NZ; pt_fr: a free record (0 none)
asm_1_6069_n_pt_find:		; Hyp.cls 9141
            ld hl, 0		; Hyp.cls 9142
            ld (asm_1_6069_n_pt_fr), hl		; Hyp.cls 9143
            ld hl, asm_1_6069_n_pt_tab		; Hyp.cls 9144
            ld b, asm_1_6069_n_PT_N		; Hyp.cls 9145
asm_1_6069_n_pf_1:		; Hyp.cls 9146
            ld a, (hl)		; Hyp.cls 9147
            or a		; Hyp.cls 9148
            jr nz, asm_1_6069_n_pf_2		; Hyp.cls 9149
            ld a, (asm_1_6069_n_pt_fr + 1)		; Hyp.cls 9150
            or a		; Hyp.cls 9151
            jr nz, asm_1_6069_n_pf_n		; Hyp.cls 9152
            ld (asm_1_6069_n_pt_fr), hl		; Hyp.cls 9153
            jr asm_1_6069_n_pf_n		; Hyp.cls 9154
asm_1_6069_n_pf_2:		; Hyp.cls 9155
            push hl		; Hyp.cls 9156
            push bc		; Hyp.cls 9157
            inc hl		; Hyp.cls 9158
            ld de, asm_1_6069_n_sv_blk + 2		; Hyp.cls 9159
            ld b, 8		; Hyp.cls 9160
asm_1_6069_n_pf_3:		; Hyp.cls 9161
            ld a, (de)		; Hyp.cls 9162
            cp (hl)		; Hyp.cls 9163
            jr nz, asm_1_6069_n_pf_4		; Hyp.cls 9164
            inc hl		; Hyp.cls 9165
            inc de		; Hyp.cls 9166
            djnz asm_1_6069_n_pf_3		; Hyp.cls 9167
asm_1_6069_n_pf_4:		; Hyp.cls 9168
            pop bc		; Hyp.cls 9169
            pop hl		; Hyp.cls 9170
            ret z		; Hyp.cls 9171
asm_1_6069_n_pf_n:		; Hyp.cls 9172
            ld de, asm_1_6069_n_PT_SZ		; Hyp.cls 9173
            add hl, de		; Hyp.cls 9174
            djnz asm_1_6069_n_pf_1		; Hyp.cls 9175
            or 1		; Hyp.cls 9176
            ret		; Hyp.cls 9177
; pt_free - slot C's ports closed; its calls forgotten (a message not received yet, an answer not
; taken: the box free; one being worked on: its reply dropped). Keeps C
asm_1_6069_n_pt_free:		; Hyp.cls 9180
            ld hl, asm_1_6069_n_pt_tab		; Hyp.cls 9181
            ld b, asm_1_6069_n_PT_N		; Hyp.cls 9182
asm_1_6069_n_pt_fr1:		; Hyp.cls 9183
            ld a, (hl)		; Hyp.cls 9184
            cp c		; Hyp.cls 9185
            jr nz, asm_1_6069_n_pt_fr2		; Hyp.cls 9186
            ld (hl), 0		; Hyp.cls 9187
asm_1_6069_n_pt_fr2:		; Hyp.cls 9188
            push hl		; Hyp.cls 9189
            ld de, 10		; Hyp.cls 9190
            add hl, de		; Hyp.cls 9191
            ld a, (hl)		; Hyp.cls 9192
            cp c		; Hyp.cls 9193
            jr nz, asm_1_6069_n_pt_fr4		; Hyp.cls 9194
            ld (hl), 0              ; no caller [9195]
            dec hl		; Hyp.cls 9196
            ld a, (hl)		; Hyp.cls 9197
            cp 2		; Hyp.cls 9198
            jr z, asm_1_6069_n_pt_fr4            ; (being worked on: its reply dropped then) [9199]
            ld (hl), 0		; Hyp.cls 9200
asm_1_6069_n_pt_fr4:		; Hyp.cls 9201
            pop hl		; Hyp.cls 9202
            ld de, asm_1_6069_n_PT_SZ		; Hyp.cls 9203
            add hl, de		; Hyp.cls 9204
            djnz asm_1_6069_n_pt_fr1		; Hyp.cls 9205
            ret		; Hyp.cls 9206
asm_1_6069_n_pt_op:      db 0		; Hyp.cls 9207
asm_1_6069_n_pt_has:     db 0		; Hyp.cls 9208
asm_1_6069_n_pt_me:      db 0		; Hyp.cls 9209
asm_1_6069_n_pt_rec:     dw 0		; Hyp.cls 9210
asm_1_6069_n_pt_fr:      dw 0		; Hyp.cls 9211
asm_1_6069_n_pt_tmp:     dw 0		; Hyp.cls 9212
asm_1_6069_n_nt_rom:     db 255		; Hyp.cls 9213
asm_1_6069_n_nt_old:     dw 0		; Hyp.cls 9214
asm_1_6069_n_nt_rsp:     dw 0		; Hyp.cls 9215
asm_1_6069_n_nt_skt:     dw 0		; Hyp.cls 9216
asm_1_6069_n_nt_own:     ds asm_1_6069_n_NT_N		; Hyp.cls 9217
asm_1_6069_n_sv_sp:      dw 0		; Hyp.cls 9218
asm_1_6069_n_sv_n:       dw 0		; Hyp.cls 9219
asm_1_6069_n_sv_c:       dw 0		; Hyp.cls 9220
asm_1_6069_n_sv_sk:      db 0		; Hyp.cls 9221
asm_1_6069_n_sv_ss:      dw 0		; Hyp.cls 9222
asm_1_6069_n_sv_sa:      dw 0		; Hyp.cls 9223
asm_1_6069_n_sv_dk:      db 0		; Hyp.cls 9224
asm_1_6069_n_sv_ds:      dw 0		; Hyp.cls 9225
asm_1_6069_n_sv_da:      dw 0		; Hyp.cls 9226
asm_1_6069_n_sv_stop:    db 0		; Hyp.cls 9227
asm_1_6069_n_sv_tj:      db 0		; Hyp.cls 9228
asm_1_6069_n_sv_tn:      db 0		; Hyp.cls 9229
asm_1_6069_n_sv_tsg:     dw 0		; Hyp.cls 9230
asm_1_6069_n_sv_blk:     ds 16		; Hyp.cls 9231
asm_1_6069_n_sv_tmp:     ds 16		; Hyp.cls 9232
asm_1_6069_n_sv_rec:     ds 128		; Hyp.cls 9233
asm_1_6069_n_sv_cl:      ds asm_1_6069_n_CL_N * 10            ; the claims (16-19; table 4) [9234]
asm_1_6069_n_nt_pk:      ds 256                  ; a packet to the M4 (21-27) [9235]
asm_1_6069_n_pt_tab:     ds asm_1_6069_n_PT_N * asm_1_6069_n_PT_SZ         ; the ports (28-33) [9236]
asm_1_6069_n_sv_end:		; Hyp.cls 9237
            ASSERT asm_1_6069_n_sv_end <= #8000, "the service page's code"		; Hyp.cls 9238
			ENDM
; ============================================================
; NTC program - generated by NTC BASIC (VB style BASIC to NTC)
; platform: msxdos (MSX-DOS 2 / Nextor (a .COM: the mapper, the frame interrupt)), starts in normal mode
; ============================================================

			org #0100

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
NTC_PLATRSV	equ 0		; 1 = the platform's fixed areas (;@reserved) are Reserved in the memory map: the build goes round them (the old top-of-RAM asserts are off)
; MSX-DOS 2 / Nextor: NTC_MSXDOS defined (the Memory class's mapper: asm/ntc_lib_msx.asm)
			DEFINE NTC_MSXDOS
; the interrupt handler passes 1 in C at a frame's interrupt (ntc_isl_tick: not the CPC's vertical sync)
			DEFINE NTC_ISLC
NTC_CPMGFX	equ 0		; 1 = CP/M: Graphics draws on an Amstrad CPC's screen (2.2: #C000, Plus: block 1 from common memory)

ntc_start:
			di
			ld sp, #C000		; the platform's own real stack
			ld (ntc_csp), sp
			ld a, 1
			ld (ntc_nmode), a		; normal mode: waits let interrupts in
			; Option Class Interrupt: the classes' Tick subs, run at safe points (normal mode)
			ld hl, 1		; hot: every 1 interrupts
			ld (ntc_isl + 2), hl
			ld hl, 2			; the first after one period (+ the slot, so they take turns)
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
ntc_rg1:
; ============================================================
; Main Thread
; ============================================================

main_thread:
			dw kw_bssinit, ntc_bss, ntc_bss_size		; the arrays: do they fit, clear them

			; Main.bas 73: For i = 1 To Peek(&H80)                         ' (read first: a BDOS call can use #0080)
			dw kw_ltov, 1, var_i
			dw kw_lptrtov8, 128, for1_l
			dw kw_forupv_n, var_i, for1_l, for1_e
for1_t:

			; Main.bas 74: If i <= 72 Then tl = tl + Chr$(Peek(&H80 + i))
			dw kw_scplevl, var_i, 72
			dw kw_goto_iffalse_n, if2_1
			dw kw_addl, var_i, 128, tmp1
			dw kw_vptrtov8, tmp1, tmp1
			dw kw_strchr, stmp1, tmp1
			dw kw_strcat, var_tl, stmp1
if2_1:

			; Main.bas 75: Next
			dw kw_next1v_n, var_i, for1_l, for1_t
for1_e:

			; Main.bas 76: tl = UCase$(tl)
			dw kw_strucase, var_tl, var_tl

			; Main.bas 77: Mode 2
			dw kw_model, 2

			; Main.bas 78: #asm
			dw asm_0_78_n

			; Main.bas 149: If InStr(tl, "NOV9990") = 0 Then               ' a V9990 (GFX9000, Video9000 at #60): the console on
			dw kw_strinstr, lit_1, var_tl, str0, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if3_1

			; Main.bas 150: If V9.Probe() Then V9.Init (Peek(&HFFE8) \ 2) And 1   ' it (V9.cls: B3, 80 x 26) - PAL as the MSX
			dw p_v9_probe_c
			dw kw_goto_ifzero_n, var_v9_probe_probe, if4_1
			dw kw_lptrtov8, -24, tmp0
			dw kw_divvl, tmp0, 2, tmp0
			dw kw_andvl, tmp0, 1, tmp0
			dw p_v9_init_c, tmp0
if4_1:

			; Main.bas 151: End If
if3_1:

			; Main.bas 162: Hyp.Vdu 0                         ' the firmware's text off (TXT VDU DISABLE): AMSDOS says "NAME.CYB not
			dw p_hyp_vdu_c, lit_0

			; Main.bas 166: k = Memory.Banks()
			dw fn_memory_banks, var_k

			; Main.bas 168: If k < 4 Then Hyp.Vdu 1 : Print "CyborgOS needs 320K" : End
			dw kw_scpltvl, var_k, 4
			dw kw_goto_iffalse_n, if5_1
			dw p_hyp_vdu_c, lit_1
			dw kw_printstrvar, str1
			dw kw_printnl
			dw kw_printnl0
			dw kw_printstrvar, str2
			dw kw_waitkey
			dw kw_stop
if5_1:

			; Main.bas 172: ns = k \ 2                                      ' half the banks are slots (the first bank never:
			dw kw_divvl, var_k, 2, var_ns

			; Main.bas 173: If ns > MAXS Then ns = MAXS                     ' its pages are the hypervisor's)
			dw kw_scpgtvl, var_ns, 20
			dw kw_goto_iffalse_n, if6_1
			dw kw_ltov, 20, var_ns
if6_1:

			; Main.bas 174: Hot.Slots ns                                    ' (more than 10: Control + a number twice is 11-20)
			dw p_hot_slots_c, var_ns

			; Main.bas 178: i = Memory.AllocPage(Memory.TypeUser)           ' (page 1)
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 179: hp = Memory.AllocPage(Memory.TypeUser)          ' bank 1's page 0 (C4): the disc buffers ...
			dw fn_memory_allocpage, lit_85, var_hp

			; Main.bas 180: Memory.SelectPage hp
			dw fn_memory_selectpage, var_hp, var_memory_selectpage_selectpage

			; Main.bas 181: Hyp.UsePage                                     ' (its RAM setting, for Hyp.FileCall)
			dw fn_hyp_usepage

			; Main.bas 182: Hyp.FontInit                                    ' (the font into it, at #5000)
			dw fn_hyp_fontinit

			; Main.bas 183: i = Memory.AllocPage(Memory.TypeUser)           ' bank 1's page 1 (C5): the services (Hyp.Svc: BDOS
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 184: Memory.SelectPage i                             ' 131 ops 10-15), out of main RAM
			dw fn_memory_selectpage, var_i, var_memory_selectpage_selectpage

			; Main.bas 185: Hyp.UseSvc
			dw fn_hyp_usesvc

			; Main.bas 186: Hyp.SvcVars VarPtr(st), VarPtr(sg), VarPtr(ns), VarPtr(front), VarPtr(dp)
			dw p_hyp_svcvars_c, vp_arr_st, vp_arr_sg, vp_var_ns, vp_var_front, vp_var_dp

			; Main.bas 187: bz = Hyp.FileCall(99, 0, 0, 0, 0, 0, VarPtr(rb)) ' (the bank image and FileCall's page code into it,
			dw p_hyp_filecall_c, lit_99, lit_0, lit_0, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_bz

			; Main.bas 190: i = Hyp.Svc(0, 0, 0, VarPtr(rb))                ' (the services' code into the service page: #6000 on)
			dw p_hyp_svc_c, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_i

			; Main.bas 191: For i = 0 To ns                                 ' the kernel's bank (0), then the slots'
			dw kw_ztov, var_i
			dw kw_vtov, var_ns, for7_l
			dw kw_forupv_n, var_i, for7_l, for7_e
for7_t:

			; Main.bas 192: bk(i) = Memory.AllocBank()
			dw fn_memory_allocbank, var_memory_allocbank_allocbank
			dw kw_aset, arr_bk, var_i, var_memory_allocbank_allocbank

			; Main.bas 193: Memory.SelectPage Memory.BankPage(bk(i), 0)
			dw kw_aget, arr_bk, var_i, tmp0
			dw p_memory_bankpage_c, tmp0, lit_0
			dw kw_vtov, var_memory_bankpage_bankpage, tmp0
			dw fn_memory_selectpage, tmp0, var_memory_selectpage_selectpage

			; Main.bas 194: sg(i) = Hyp.Setting()
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_aset, arr_sg, var_i, var_hyp_setting_setting

			; Main.bas 195: wp(i) = (sg(i) And &HFFF8) Or 7                ' its page 3 (#C000-#FFFF: OBUF, the console) in the window
			dw kw_aget, arr_sg, var_i, tmp1
			dw kw_andvl, tmp1, -8, tmp1
			dw kw_orvl, tmp1, 7, tmp1
			dw kw_aset, arr_wp, var_i, tmp1

			; Main.bas 196: For k = 0 To 3
			dw kw_ztov, var_k
for8_t:

			; Main.bas 197: bpg(i * 4 + k) = Memory.BankPage(bk(i), k)
			dw kw_4x, var_i, tmp0
			dw kw_add, tmp0, var_k, tmp0
			dw kw_aget, arr_bk, var_i, tmp1
			dw p_memory_bankpage_c, tmp1, var_k
			dw kw_aset, arr_bpg, tmp0, var_memory_bankpage_bankpage

			; Main.bas 198: Next
			dw kw_next1l_n, var_k, 3, for8_t
for8_e:

			; Main.bas 205: Next
			dw kw_next1v_n, var_i, for7_l, for7_t
for7_e:

			; Main.bas 206: kwp = wp(0)
			dw kw_vtov, arr_wp, var_kwp

			; Main.bas 209: a = ""
			dw kw_strcpy, var_a, str3

			; Main.bas 210: If Peek(&HBE80) = 67 And Peek(&HBE81) = 89 And Peek(&HBE82) = 66 And Peek(&HBE83) = 32 Then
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

			; Main.bas 211: i = &HBE84
			dw kw_ltov, -16764, var_i

			; Main.bas 212: Do While Peek(i) <> 0 And i < &HBEC0
do10_t:
			dw kw_vptrtov8, var_i, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_i, -16704
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do10_e

			; Main.bas 213: a = a + Chr$(Peek(i))
			dw kw_vptrtov8, var_i, tmp1
			dw kw_strchr, stmp1, tmp1
			dw kw_strcat, var_a, stmp1

			; Main.bas 214: i = i + 1
			dw kw_inc, var_i

			; Main.bas 215: Loop
			dw do10_t_go
do10_e:

			; Main.bas 216: a = UCase$(a)
			dw kw_strucase, var_a, var_a

			; Main.bas 217: End If
if9_1:

			; Main.bas 218: i = InStr(a, " KEYREP ")
			dw kw_strinstr, lit_1, var_a, str4, var_i

			; Main.bas 219: If i > 0 Then
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if11_1

			; Main.bas 220: k = Val(Mid$(a, i + 8))
			dw kw_addl, var_i, 8, tmp1
			dw kw_strmid, stmp0, var_a, tmp1, lit_255
			dw kw_strval, stmp0, var_k

			; Main.bas 221: If k > 1 Then Hyp.KeyRep k : Hot.Speed k             ' (the double tap's time too: real time, not ticks)
			dw kw_scpgtvl, var_k, 1
			dw kw_goto_iffalse_n, if12_1
			dw p_hyp_keyrep_c, var_k
			dw p_hot_speed_c, var_k
if12_1:

			; Main.bas 222: End If
if11_1:

			; Main.bas 223: bd = 65                                         ' the boot drive: "CYB d" (A without it)
			dw kw_ltov, 65, var_bd

			; Main.bas 225: bd = bz                                         ' MSX: the DOS's current drive (FileCall 99's answer)
			dw kw_vtov, var_bz, var_bd

			; Main.bas 227: If a <> "" Then bd = Asc(a)
			dw kw_strcmpne, var_a, str3
			dw kw_goto_iffalse_n, if13_1
			dw kw_strasc, var_a, var_bd
if13_1:

			; Main.bas 228: mz = 0 : nz = 0
			dw kw_ztov, var_mz
			dw kw_ztov, var_nz

			; Main.bas 230: i = ProbeDiscs()                                ' MSX: no Z made at boot - the commands run from the boot
			dw p_probediscs_c
			dw kw_vtov, var_probediscs_probediscs, var_i

			; Main.bas 250: i = Hyp.Drive(bd)
			dw p_hyp_drive_c, var_bd
			dw kw_vtov, var_hyp_drive_drive, var_i

			; Main.bas 251: dn = "KERNEL.CYB"
			dw kw_strcpy, var_dn, str5

			; Main.bas 252: If Hyp.FileCall(100, VarPtr(dn), 0, 0, Len(dn), 0, 0) <> 0 Then
			dw kw_strlen, var_dn, tmp4
			dw p_hyp_filecall_c, lit_100, vp_var_dn, lit_0, lit_0, tmp4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if14_1

			; Main.bas 253: Hyp.Vdu 1 : Mode 1
			dw p_hyp_vdu_c, lit_1
			dw kw_model, 1

			; Main.bas 254: Print "CyborgOS: no KERNEL.CYB"
			dw kw_printstrvar, str6
			dw kw_printnl

			; Main.bas 255: End
			dw kw_printnl0
			dw kw_printstrvar, str2
			dw kw_waitkey
			dw kw_stop

			; Main.bas 256: End If
if14_1:

			; Main.bas 257: stamp = BankStamp()                               ' (the bank image's: REVIVE takes a bank DUMP wrote only from this build)
			dw p_bankstamp_c
			dw kw_vtov, var_bankstamp_bankstamp, var_stamp

			; Main.bas 258: Install 0
			dw p_install_c, lit_0

			; Main.bas 259: i = Hyp.FileCall(103, KB - &H100, 0, sg(0), &H100, 0, VarPtr(rb))   ' (#0100 to its block)
			dw p_hyp_filecall_c, lit_103, lit_m4864, lit_0, arr_sg, lit_256, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 260: i = Hyp.FileCall(102, 0, 0, 0, 0, 0, 0)
			dw p_hyp_filecall_c, lit_102, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 261: Launch 0
			dw p_launch_c, lit_0

			; Main.bas 262: Memory.WriteByte Far(0, &H80), 0                ' (no command tail)
			dw p_far_c, lit_0, lit_128
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 263: kra = 0
			dw kw_ztov, var_kra

			; Main.bas 264: Do
do15_t:

			; Main.bas 265: Hyp.Reply kra, kra
			dw p_hyp_reply_c, var_kra, var_kra

			; Main.bas 266: k = Hyp.Run(sg(0))
			dw p_hyp_run_c, arr_sg
			dw kw_vtov, var_hyp_run_run, var_k

			; Main.bas 267: kra = 0
			dw kw_ztov, var_kra

			; Main.bas 268: i = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, var_i

			; Main.bas 269: If i > 0 Then KShow i
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if16_1
			dw p_kshow_c, var_i
if16_1:

			; Main.bas 270: If k = 1 Then
			dw kw_cpeqvl, var_k, 1
			dw kw_goto_iffalse_n, do15_t

			; Main.bas 271: i = Hyp.Fn()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_i

			; Main.bas 272: If i = 132 Then
			dw kw_cpeqvl, var_i, 132
			dw kw_goto_iffalse_n, if18_1

			; Main.bas 273: Serve
			dw p_serve_c

			; Main.bas 274: ElseIf i = 0 Then
			dw do15_t_go
if18_1:
			dw kw_cpeqvl, var_i, 0
			dw kw_goto_iffalse_n, if18_2

			; Main.bas 275: Quit -1                     ' (the kernel ended: a fault in it)
			dw p_quit_c, lit_m1

			; Main.bas 276: ElseIf i <> 128 And i <> 129 Then
			dw do15_t_go
if18_2:
			dw kw_cpnevl, var_i, 128
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_i, 129
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do15_t

			; Main.bas 277: kra = 255
			dw kw_ltov, 255, var_kra

			; Main.bas 278: End If
if18_3:
if18_e:

			; Main.bas 279: End If
if17_1:

			; Main.bas 280: Loop
			dw do15_t_go
do15_e:
			dw kw_printnl0
			dw kw_printstrvar, str2
			dw kw_waitkey
			dw kw_stop

ntc_rg1_e:
			IF ($ < 32768) && (ntc_rg2_e - ntc_rg2 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg2:
; ============================================================
; sub serve (normal mode)
; ============================================================

p_serve:

			; Main.bas 295: Dim t As Integer, c As Integer

			; Main.bas 296: KIn
			dw fn_kin

			; Main.bas 297: t = kw(1)
			dw kw_vtov, arr_kw+2, var_serve_t

			; Main.bas 298: Select Case kw(0)                               ' (the op: the kernel's word, high byte 0)
			dw kw_vtov, arr_kw, var_serve___sel21

			; Main.bas 299: Case 12                                       ' RUN t a k n: up to n And 255 slices, n \ 256 calls here
			dw kw_cpeqvl, var_serve___sel21, 12
			dw kw_goto_iffalse_n, sel21_1
sel21_b1:

			; Main.bas 300: Hyp.Reply kw(2), kw(2)
			dw p_hyp_reply_c, arr_kw+4, arr_kw+4

			; Main.bas 301: kw(11) = 0 : kw(13) = 0 : kw(14) = 0
			dw kw_ztov, arr_kw+22
			dw kw_ztov, arr_kw+26
			dw kw_ztov, arr_kw+28

			; Main.bas 302: c = kw(4) \ 256
			dw kw_divvl, arr_kw+8, 256, var_serve_c

			; Main.bas 303: Do
do22_t:

			; Main.bas 304: kw(8) = Hyp.Run(sg(t))
			dw kw_aget, arr_sg, var_serve_t, tmp0
			dw p_hyp_run_c, tmp0
			dw kw_vtov, var_hyp_run_run, arr_kw+16

			; Main.bas 305: kw(13) = kw(13) + 1
			dw kw_inc, arr_kw+26

			; Main.bas 306: kw(9) = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, arr_kw+18

			; Main.bas 307: If kw(9) > 0 Then Hyp.Con wp(t), 0, kw(9), IIf(t = front, 1, 0) : kw(11) = kw(11) + kw(9)   ' straight from the bank
			dw kw_scpgtvl, arr_kw+18, 0
			dw kw_goto_iffalse_n, if23_1
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw kw_cpeqvv, var_serve_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch24_0
			dw kw_ltov, 1, tmp3
			dw ch24_e_go
ch24_0:
			dw kw_ztov, tmp3
			dw ch24_e_go
ch24_1:
			dw kw_ztov, tmp3
ch24_e:
			dw p_hyp_con_c, tmp0, lit_0, arr_kw+18, tmp3
			dw kw_add, arr_kw+22, arr_kw+18, arr_kw+22
if23_1:

			; Main.bas 308: If kw(8) = 0 Then
			dw kw_cpeqvl, arr_kw+16, 0
			dw kw_goto_iffalse_n, if25_1

			; Main.bas 309: kw(14) = kw(14) + 1                     ' a slice used
			dw kw_inc, arr_kw+28

			; Main.bas 310: If kw(14) >= (kw(4) And 255) Then Exit Do
			dw kw_andvl, arr_kw+8, 255, tmp1
			dw kw_scpgevv, arr_kw+28, tmp1
			dw kw_goto_iffalse_n, do22_t
			dw do22_e_go
if26_1:

			; Main.bas 311: Else
			dw do22_t_go
if25_1:

			; Main.bas 312: OwnCall t                               ' a BDOS call: answered here if it is C0's (cw 0 on,
			dw p_owncall_c, var_serve_t

			; Main.bas 313: If cw = 1 Then                          ' 2 the turn over, 3 a port's wait), else the kernel's
			dw kw_cpeqvl, var_cw, 1
			dw kw_goto_iffalse_n, if27_1

			; Main.bas 314: kw(9) = Hyp.Fn() : kw(10) = Hyp.Arg()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, arr_kw+18
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, arr_kw+20

			; Main.bas 315: Exit Do
			dw do22_e_go

			; Main.bas 316: End If
if27_1:

			; Main.bas 317: Hyp.Reply ca, ca
			dw p_hyp_reply_c, var_ca, var_ca

			; Main.bas 318: c = c - 1
			dw kw_dec, var_serve_c

			; Main.bas 319: If cw <> 0 Or c <= 0 Then
			dw kw_cpnevl, var_cw, 0
			dw kw_ftov, tmp0
			dw kw_scplevl, var_serve_c, 0
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do22_t

			; Main.bas 320: kw(8) = cw : kw(9) = ca
			dw kw_vtov, var_cw, arr_kw+16
			dw kw_vtov, var_ca, arr_kw+18

			; Main.bas 321: If cw = 0 Then kw(8) = 2
			dw kw_cpeqvl, var_cw, 0
			dw kw_goto_iffalse_n, do22_e
			dw kw_ltov, 2, arr_kw+16
if29_1:

			; Main.bas 322: Exit Do
			dw do22_e_go

			; Main.bas 323: End If
if28_1:

			; Main.bas 324: End If
if25_e:

			; Main.bas 325: Loop
			dw do22_t_go
do22_e:

			; Main.bas 326: If kw(3) <> 0 Then kw(12) = Memory.ReadByte(Far(t, Hyp.KEY))
			dw kw_cpnevl, arr_kw+6, 0
			dw kw_goto_iffalse_n, sel21_e
			dw p_far_c, var_serve_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, arr_kw+24
if30_1:

			; Main.bas 327: Case 22                                       ' HOT w (once a pass of the kernel's loop)
			dw sel21_e_go
sel21_1:
			dw kw_cpeqvl, var_serve___sel21, 22
			dw kw_goto_iffalse_n, sel21_2
sel21_b2:

			; Main.bas 328: kw(8) = Hot.Take()
			dw p_hot_take_c
			dw kw_vtov, var_hot_take_take, arr_kw+16

			; Main.bas 329: If kw(8) = 0 And t <> 0 Then kw(9) = Inkey : kw(10) = Hot.Control() : kw(11) = Hot.Held()
			dw kw_cpeqvl, arr_kw+16, 0
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_serve_t, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, sel21_e
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, arr_kw+18
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, arr_kw+20
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, arr_kw+22
if31_1:

			; Main.bas 330: Case 1
			dw sel21_e_go
sel21_2:
			dw kw_cpeqvl, var_serve___sel21, 1
			dw kw_goto_iffalse_n, sel21_3
sel21_b3:

			; Main.bas 331: kw(8) = Memory.ReadByte(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, arr_kw+16

			; Main.bas 332: Case 2
			dw sel21_e_go
sel21_3:
			dw kw_cpeqvl, var_serve___sel21, 2
			dw kw_goto_iffalse_n, sel21_4
sel21_b4:

			; Main.bas 333: Memory.WriteByte Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, arr_kw+6

			; Main.bas 334: Case 7                                        ' CON t n f
			dw sel21_e_go
sel21_4:
			dw kw_cpeqvl, var_serve___sel21, 7
			dw kw_goto_iffalse_n, sel21_5
sel21_b5:

			; Main.bas 335: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 336: Hyp.Con wp(t), VarPtr(kd), kw(2), kw(3)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, vp_arr_kd, arr_kw+4, arr_kw+6

			; Main.bas 337: Case 32
			dw sel21_e_go
sel21_5:
			dw kw_cpeqvl, var_serve___sel21, 32
			dw kw_goto_iffalse_n, sel21_6
sel21_b6:

			; Main.bas 338: kw(8) = Inkey : kw(9) = Hot.Control() : kw(10) = Hot.Held()
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, arr_kw+16
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, arr_kw+18
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, arr_kw+20

			; Main.bas 339: Case 3
			dw sel21_e_go
sel21_6:
			dw kw_cpeqvl, var_serve___sel21, 3
			dw kw_goto_iffalse_n, sel21_7
sel21_b7:

			; Main.bas 340: kw(8) = Memory.ReadWord(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readword, ltmp0, arr_kw+16

			; Main.bas 341: Case 4
			dw sel21_e_go
sel21_7:
			dw kw_cpeqvl, var_serve___sel21, 4
			dw kw_goto_iffalse_n, sel21_8
sel21_b8:

			; Main.bas 342: Memory.WriteWord Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, arr_kw+6

			; Main.bas 343: Case 5                                        ' TOSLOT t a n
			dw sel21_e_go
sel21_8:
			dw kw_cpeqvl, var_serve___sel21, 5
			dw kw_goto_iffalse_n, sel21_9
sel21_b9:

			; Main.bas 344: KDIn VarPtr(kd), kw(3)
			dw p_kdin_c, vp_arr_kd, arr_kw+6

			; Main.bas 345: Memory.Copy NearP(VarPtr(kd)), Far(t, kw(2)), kw(3)
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 346: Case 6                                        ' FROMSLOT t a n
			dw sel21_e_go
sel21_9:
			dw kw_cpeqvl, var_serve___sel21, 6
			dw kw_goto_iffalse_n, sel21_10
sel21_b10:

			; Main.bas 347: Memory.Copy Far(t, kw(2)), NearP(VarPtr(kd)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 348: KDOut VarPtr(kd), kw(3)
			dw p_kdout_c, vp_arr_kd, arr_kw+6

			; Main.bas 349: Case 8
			dw sel21_e_go
sel21_10:
			dw kw_cpeqvl, var_serve___sel21, 8
			dw kw_goto_iffalse_n, sel21_11
sel21_b11:

			; Main.bas 350: Hyp.Con wp(t), kw(2), kw(3), kw(4)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, arr_kw+4, arr_kw+6, arr_kw+8

			; Main.bas 351: Case 9
			dw sel21_e_go
sel21_11:
			dw kw_cpeqvl, var_serve___sel21, 9
			dw kw_goto_iffalse_n, sel21_12
sel21_b12:

			; Main.bas 352: kw(8) = Hyp.Scr(t, kw(2))
			dw p_hyp_scr_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_hyp_scr_scr, arr_kw+16

			; Main.bas 353: Case 13                                       ' FILE f x t d
			dw sel21_e_go
sel21_12:
			dw kw_cpeqvl, var_serve___sel21, 13
			dw kw_goto_iffalse_n, sel21_13
sel21_b13:

			; Main.bas 354: If t = 100 Then
			dw kw_cpeqvl, var_serve_t, 100
			dw kw_goto_iffalse_n, if32_1

			; Main.bas 355: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 356: kw(8) = Hyp.FileCall(100, VarPtr(kd), 0, 0, kw(2), 0, 0)
			dw p_hyp_filecall_c, lit_100, vp_arr_kd, lit_0, lit_0, arr_kw+4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 357: KDOut VarPtr(kd), kw(2)                  ' (NAME.CYB not there, NAME.COM: the name back)
			dw p_kdout_c, vp_arr_kd, arr_kw+4

			; Main.bas 358: ElseIf t >= 100 Then
			dw sel21_e_go
if32_1:
			dw kw_scpgevl, var_serve_t, 100
			dw kw_goto_iffalse_n, if32_2

			; Main.bas 359: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), kw(4), 0, VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, arr_kw+8, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 360: Else
			dw sel21_e_go
if32_2:

			; Main.bas 361: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), dm(kw(3)), dv(kw(3)), VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw kw_aget, arr_dm, arr_kw+6, tmp4
			dw kw_aget, arr_dv, arr_kw+6, tmp5
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 362: End If
if32_e:

			; Main.bas 363: Case 14
			dw sel21_e_go
sel21_13:
			dw kw_cpeqvl, var_serve___sel21, 14
			dw kw_goto_iffalse_n, sel21_14
sel21_b14:

			; Main.bas 364: kw(8) = Hyp.Drive(t)
			dw p_hyp_drive_c, var_serve_t
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 365: Case 28
			dw sel21_e_go
sel21_14:
			dw kw_cpeqvl, var_serve___sel21, 28
			dw kw_goto_iffalse_n, sel21_15
sel21_b15:

			; Main.bas 366: kw(8) = dv(t)
			dw kw_aget, arr_dv, var_serve_t, arr_kw+16

			; Main.bas 367: Case 29
			dw sel21_e_go
sel21_15:
			dw kw_cpeqvl, var_serve___sel21, 29
			dw kw_goto_iffalse_n, sel21_16
sel21_b16:

			; Main.bas 368: dv(t) = kw(2)
			dw kw_aset, arr_dv, var_serve_t, arr_kw+4

			; Main.bas 369: Case 31                                       ' OWNDRIVE t
			dw sel21_e_go
sel21_16:
			dw kw_cpeqvl, var_serve___sel21, 31
			dw kw_goto_iffalse_n, sel21_17
sel21_b17:

			; Main.bas 370: If dv(t) = 0 Then dv(t) = bd
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if33_1
			dw kw_aset, arr_dv, var_serve_t, var_bd
if33_1:

			; Main.bas 371: kw(8) = Hyp.Drive(dv(t))
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw p_hyp_drive_c, tmp0
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 372: Case 16
			dw sel21_e_go
sel21_17:
			dw kw_cpeqvl, var_serve___sel21, 16
			dw kw_goto_iffalse_n, sel21_18
sel21_b18:

			; Main.bas 373: kw(8) = Hyp.Svc(t, kw(2), sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_serve_t, tmp2
			dw p_hyp_svc_c, var_serve_t, arr_kw+4, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, arr_kw+16

			; Main.bas 374: Case 11                                       ' SAY n col row
			dw sel21_e_go
sel21_18:
			dw kw_cpeqvl, var_serve___sel21, 11
			dw kw_goto_iffalse_n, sel21_19
sel21_b19:

			; Main.bas 375: KDIn VarPtr(kd), t
			dw p_kdin_c, vp_arr_kd, var_serve_t

			; Main.bas 376: Hyp.Say VarPtr(kd), t, kw(2), kw(3)
			dw p_hyp_say_c, vp_arr_kd, var_serve_t, arr_kw+4, arr_kw+6

			; Main.bas 377: Case 10
			dw sel21_e_go
sel21_19:
			dw kw_cpeqvl, var_serve___sel21, 10
			dw kw_goto_iffalse_n, sel21_20
sel21_b20:

			; Main.bas 378: Hyp.Inks t, kw(2), kw(3)                    ' (the MSX: on a V9990 only)
			dw p_hyp_inks_c, var_serve_t, arr_kw+4, arr_kw+6

			; Main.bas 379: Case 23
			dw sel21_e_go
sel21_20:
			dw kw_cpeqvl, var_serve___sel21, 23
			dw kw_goto_iffalse_n, sel21_21
sel21_b21:

			; Main.bas 387: Case 24
			dw sel21_e_go
sel21_21:
			dw kw_cpeqvl, var_serve___sel21, 24
			dw kw_goto_iffalse_n, sel21_22
sel21_b22:

			; Main.bas 388: st(t) = kw(2)
			dw kw_aset, arr_st, var_serve_t, arr_kw+4

			; Main.bas 389: Case 25
			dw sel21_e_go
sel21_22:
			dw kw_cpeqvl, var_serve___sel21, 25
			dw kw_goto_iffalse_n, sel21_23
sel21_b23:

			; Main.bas 390: front = t
			dw kw_vtov, var_serve_t, var_front

			; Main.bas 391: Case 19
			dw sel21_e_go
sel21_23:
			dw kw_cpeqvl, var_serve___sel21, 19
			dw kw_goto_iffalse_n, sel21_24
sel21_b24:

			; Main.bas 392: Install t
			dw p_install_c, var_serve_t

			; Main.bas 393: Case 30
			dw sel21_e_go
sel21_24:
			dw kw_cpeqvl, var_serve___sel21, 30
			dw kw_goto_iffalse_n, sel21_25
sel21_b25:

			; Main.bas 394: Launch t
			dw p_launch_c, var_serve_t

			; Main.bas 395: Case 15
			dw sel21_e_go
sel21_25:
			dw kw_cpeqvl, var_serve___sel21, 15
			dw kw_goto_iffalse_n, sel21_26
sel21_b26:

			; Main.bas 396: Hyp.FileShut t
			dw p_hyp_fileshut_c, var_serve_t

			; Main.bas 397: c = Hyp.Svc(t, 0, 0, VarPtr(rb))           ' its claims freed (the service page)
			dw p_hyp_svc_c, var_serve_t, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_serve_c

			; Main.bas 398: Case 17
			dw sel21_e_go
sel21_26:
			dw kw_cpeqvl, var_serve___sel21, 17
			dw kw_goto_iffalse_n, sel21_27
sel21_b27:

			; Main.bas 399: kw(8) = RamDisc(t, kw(2))
			dw p_ramdisc_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_ramdisc_ramdisc, arr_kw+16

			; Main.bas 400: Case 18
			dw sel21_e_go
sel21_27:
			dw kw_cpeqvl, var_serve___sel21, 18
			dw kw_goto_iffalse_n, sel21_28
sel21_b28:

			; Main.bas 401: kw(8) = StoreSize(t, kw(2))
			dw p_storesize_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_storesize_storesize, arr_kw+16

			; Main.bas 402: Case 43                                       ' PAGE p: p 0 a free page for the kernel's lists (r0 its number, 0 none),
			dw sel21_e_go
sel21_28:
			dw kw_cpeqvl, var_serve___sel21, 43
			dw kw_goto_iffalse_n, sel21_29
sel21_b29:

			; Main.bas 403: If kw(2) = 0 Then kw(8) = Memory.AllocPage(Memory.TypeUser) Else kw(8) = Memory.FreePage(kw(2))   ' else page p given back
			dw kw_cpeqvl, arr_kw+4, 0
			dw kw_goto_iffalse_n, if34_1
			dw fn_memory_allocpage, lit_85, arr_kw+16
			dw sel21_e_go
if34_1:
			dw fn_memory_freepage, arr_kw+4, arr_kw+16
if34_e:

			; Main.bas 404: Case 44, 45                                   ' COPY (44: page p at o to slot t at a; 45: the other way): n bytes (1K at
			dw sel21_e_go
sel21_29:
			dw kw_cpeqvl, var_serve___sel21, 44
			dw kw_goto_iftrue_n, sel21_b30
			dw kw_cpeqvl, var_serve___sel21, 45
			dw kw_goto_iffalse_n, sel21_30
sel21_b30:

			; Main.bas 405: c = (kw(1) \ 32) And &H3FF                  ' most) - p1 = t + 32 * n (t 0: the kernel's bank), p2 p, p3 o, p4 a
			dw kw_divvl, arr_kw+2, 32, tmp0
			dw kw_andvl, tmp0, 1023, var_serve_c

			; Main.bas 406: If c = 0 Then c = 1024
			dw kw_cpeqvl, var_serve_c, 0
			dw kw_goto_iffalse_n, if35_1
			dw kw_ltov, 1024, var_serve_c
if35_1:

			; Main.bas 407: t = kw(1) And 31
			dw kw_andvl, arr_kw+2, 31, var_serve_t

			; Main.bas 408: If kw(0) = 44 Then                          ' read: the page -> the slot (Memory.Copy is src, dst, n)
			dw kw_cpeqvl, arr_kw, 44
			dw kw_goto_iffalse_n, if36_1

			; Main.bas 409: Memory.Copy Hyp.FarPtr(kw(2), kw(3)), Far(t, kw(4)), c
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 410: Else                                        ' write: the slot -> the page
			dw sel21_e_go
if36_1:

			; Main.bas 411: Memory.Copy Far(t, kw(4)), Hyp.FarPtr(kw(2), kw(3)), c
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 412: End If
if36_e:

			; Main.bas 413: Case 20                                       ' MEMINFO
			dw sel21_e_go
sel21_30:
			dw kw_cpeqvl, var_serve___sel21, 20
			dw kw_goto_iffalse_n, sel21_31
sel21_b31:

			; Main.bas 414: kw(8) = Memory.TableEnd() : kw(9) = Memory.Top() : kw(10) = Memory.Pages()
			dw fn_memory_tableend, arr_kw+16
			dw fn_memory_top, arr_kw+18
			dw fn_memory_pages, arr_kw+20

			; Main.bas 415: kw(11) = Memory.RamSize() : kw(12) = Memory.FreePages()
			dw fn_memory_ramsize, arr_kw+22
			dw fn_memory_freepages, arr_kw+24

			; Main.bas 416: Case 21                                       ' MEMMAP p
			dw sel21_e_go
sel21_31:
			dw kw_cpeqvl, var_serve___sel21, 21
			dw kw_goto_iffalse_n, sel21_32
sel21_b32:

			; Main.bas 417: en = Memory.Map(t, 32)
			dw fn_memory_map, var_serve_t, lit_32, var_memory_map_map
			dw kw_strcpy, var_en, var_memory_map_map

			; Main.bas 418: kw(8) = Len(en)
			dw kw_strlen, var_en, arr_kw+16

			; Main.bas 419: KDOut VarPtr(en), Len(en)
			dw kw_strlen, var_en, tmp1
			dw p_kdout_c, vp_var_en, tmp1

			; Main.bas 420: Case 26                                       ' BOOT
			dw sel21_e_go
sel21_32:
			dw kw_cpeqvl, var_serve___sel21, 26
			dw kw_goto_iffalse_n, sel21_33
sel21_b33:

			; Main.bas 421: kw(8) = ns : kw(9) = bd : kw(11) = mz : kw(12) = LNMAX : kw(13) = nz
			dw kw_vtov, var_ns, arr_kw+16
			dw kw_vtov, var_bd, arr_kw+18
			dw kw_vtov, var_mz, arr_kw+22
			dw kw_ltov, 65, arr_kw+24
			dw kw_vtov, var_nz, arr_kw+26

			; Main.bas 423: kw(10) = 3                                  ' (the host: the MSX - C0 runs the slots, the CPC's keys)
			dw kw_ltov, 3, arr_kw+20

			; Main.bas 427: Case 33                                       ' BOOTDONE
			dw sel21_e_go
sel21_33:
			dw kw_cpeqvl, var_serve___sel21, 33
			dw kw_goto_iffalse_n, sel21_34
sel21_b34:

			; Main.bas 428: Hyp.BootDrive bd, VarPtr(dv)                ' Z, which is made from the archive (RAMDISC.CYB is on A).
			dw p_hyp_bootdrive_c, var_bd, vp_arr_dv

			; Main.bas 429: kw(8) = bd                                  ' (CybSys.BootDrive: CD on it takes a free letter, as on A)
			dw kw_vtov, var_bd, arr_kw+16

			; Main.bas 430: kw(9) = Hyp.ShiftDown()                     ' (Shift held: no AUTOEXEC)
			dw p_hyp_shiftdown_c
			dw kw_vtov, var_hyp_shiftdown_shiftdown, arr_kw+18

			; Main.bas 431: Case 27
			dw sel21_e_go
sel21_34:
			dw kw_cpeqvl, var_serve___sel21, 27
			dw kw_goto_iffalse_n, sel21_35
sel21_b35:

			; Main.bas 432: Quit t
			dw p_quit_c, var_serve_t

			; Main.bas 433: Case 37                                       ' SLOT t g v: r0 its DMA, r1 True when it has a file open,
			dw sel21_e_go
sel21_35:
			dw kw_cpeqvl, var_serve___sel21, 37
			dw kw_goto_iffalse_n, sel21_36
sel21_b36:

			; Main.bas 434: If kw(2) = 1 Then dm(t) = kw(3)             ' r2 the build's stamp (DUMP / REVIVE); g 1: its DMA = v, 3:
			dw kw_cpeqvl, arr_kw+4, 1
			dw kw_goto_iffalse_n, if37_1
			dw kw_aset, arr_dm, var_serve_t, arr_kw+6
if37_1:

			; Main.bas 435: If kw(2) = 3 Then SlotKeep t                ' its own words kept (the scrollback's, #FF20-#FF27), 2: its
			dw kw_cpeqvl, arr_kw+4, 3
			dw kw_goto_iffalse_n, if38_1
			dw p_slotkeep_c, var_serve_t
if38_1:

			; Main.bas 436: If kw(2) = 2 Then SlotBack t                ' bank made its own again after REVIVE wrote a dumped one
			dw kw_cpeqvl, arr_kw+4, 2
			dw kw_goto_iffalse_n, if39_1
			dw p_slotback_c, var_serve_t
if39_1:

			; Main.bas 437: kw(8) = dm(t) : kw(9) = Hyp.FileOwns(t) : kw(10) = stamp
			dw kw_aget, arr_dm, var_serve_t, arr_kw+16
			dw p_hyp_fileowns_c, var_serve_t
			dw kw_vtov, var_hyp_fileowns_fileowns, arr_kw+18
			dw kw_vtov, var_stamp, arr_kw+20

			; Main.bas 438: End Select
sel21_36:
sel21_e:

			; Main.bas 439: kw(15) = Hyp.T300()
			dw p_hyp_t300_c
			dw kw_vtov, var_hyp_t300_t300, arr_kw+30

			; Main.bas 440: KOut
			dw fn_kout
			dw p_serve_r

ntc_rg2_e:
			IF ($ < 32768) && (ntc_rg3_e - ntc_rg3 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg3:
; ============================================================
; sub kdin (normal mode)
; ============================================================

p_kdin:

			; Main.bas 496: #asm
			dw asm_0_496_n
			dw p_kdin_r

ntc_rg3_e:
			IF ($ < 32768) && (ntc_rg4_e - ntc_rg4 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg4:
; ============================================================
; sub kdout (normal mode)
; ============================================================

p_kdout:

			; Main.bas 527: #asm
			dw asm_0_527_n
			dw p_kdout_r

ntc_rg4_e:
			IF ($ < 32768) && (ntc_rg5_e - ntc_rg5 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg5:
; ============================================================
; sub kshow (normal mode)
; ============================================================

p_kshow:

			; Main.bas 557: Dim t As Integer

			; Main.bas 558: t = front
			dw kw_vtov, var_front, var_kshow_t

			; Main.bas 559: If t = 0 Then t = 1
			dw kw_cpeqvl, var_kshow_t, 0
			dw kw_goto_iffalse_n, if40_1
			dw kw_ltov, 1, var_kshow_t
if40_1:

			; Main.bas 560: Memory.Copy Far(0, Hyp.OBUF), NearP(VarPtr(kd)), n
			dw p_far_c, lit_0, lit_m2560
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_kshow_n, var_memory_copy_copy

			; Main.bas 561: Hyp.Con wp(t), VarPtr(kd), n, IIf(t = front, 1, 0)
			dw kw_aget, arr_wp, var_kshow_t, tmp0
			dw kw_cpeqvv, var_kshow_t, var_front
			dw kw_ftov, tmp3
			dw kw_goto_ifzero_n, tmp3, ch41_0
			dw kw_ltov, 1, tmp3
			dw ch41_e_go
ch41_0:
			dw kw_ztov, tmp3
			dw ch41_e_go
ch41_1:
			dw kw_ztov, tmp3
ch41_e:
			dw p_hyp_con_c, tmp0, vp_arr_kd, var_kshow_n, tmp3
			dw p_kshow_r

ntc_rg5_e:
			IF ($ < 32768) && (ntc_rg6_e - ntc_rg6 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg6:
; ============================================================
; sub quit (normal mode)
; ============================================================

p_quit:

			; Main.bas 566: i = Hyp.Scr(0, 2)               ' the screen as at the start (80 x 25)
			dw p_hyp_scr_c, lit_0, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_i

			; Main.bas 567: Hyp.Vdu 1
			dw p_hyp_vdu_c, lit_1

			; Main.bas 568: Mode 1
			dw kw_model, 1

			; Main.bas 569: If n < 0 Then
			dw kw_scpltvl, var_quit_n, 0
			dw kw_goto_iffalse_n, if42_1

			; Main.bas 570: Print "CyborgOS: the kernel ended"
			dw kw_printstrvar, str7
			dw kw_printnl

			; Main.bas 571: Else
			dw if42_e_go
if42_1:

			; Main.bas 572: Print "CyborgOS ended, "; n; " programs ran"
			dw kw_printstrvar, str8
			dw kw_printint, var_quit_n
			dw kw_printstrvar, str9
			dw kw_printnl

			; Main.bas 573: End If
if42_e:

			; Main.bas 574: End
			dw kw_printnl0
			dw kw_printstrvar, str2
			dw kw_waitkey
			dw kw_stop

ntc_rg6_e:
			IF ($ < 32768) && (ntc_rg7_e - ntc_rg7 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg7:
; ============================================================
; sub owncall (normal mode)
; ============================================================

p_owncall:

			; Main.bas 581: Dim f As Integer, e As Integer, j As Integer, o As Integer

			; Main.bas 582: f = Hyp.Fn() : e = Hyp.Arg()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_owncall_f
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, var_owncall_e

			; Main.bas 583: ca = 0 : cw = 0
			dw kw_ztov, var_ca
			dw kw_ztov, var_cw

			; Main.bas 584: Select Case f
			dw kw_vtov, var_owncall_f, var_owncall___sel43

			; Main.bas 585: Case 128                                      ' only the characters (already shown)
			dw kw_cpeqvl, var_owncall___sel43, 128
			dw kw_goto_iffalse_n, sel43_1
sel43_b1:

			; Main.bas 586: Case 26                                       ' the DMA address (CP/M's record buffer)
			dw sel43_e_go
sel43_1:
			dw kw_cpeqvl, var_owncall___sel43, 26
			dw kw_goto_iffalse_n, sel43_2
sel43_b2:

			; Main.bas 587: dm(t) = e
			dw kw_aset, arr_dm, var_owncall_t, var_owncall_e

			; Main.bas 588: Case 14                                       ' select a disc: the slot's drive (as CD)
			dw sel43_e_go
sel43_2:
			dw kw_cpeqvl, var_owncall___sel43, 14
			dw kw_goto_iffalse_n, sel43_3
sel43_b3:

			; Main.bas 589: dv(t) = 65 + (e And 255)
			dw kw_andvl, var_owncall_e, 255, tmp2
			dw kw_addl, tmp2, 65, tmp1
			dw kw_aset, arr_dv, var_owncall_t, tmp1

			; Main.bas 590: Case 25
			dw sel43_e_go
sel43_3:
			dw kw_cpeqvl, var_owncall___sel43, 25
			dw kw_goto_iffalse_n, sel43_4
sel43_b4:

			; Main.bas 591: If dv(t) <> 0 Then ca = dv(t) - 65
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel43_e
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, var_ca
if44_1:

			; Main.bas 592: Case 24                                       ' the login vector: the slot's drive (a bit a drive:
			dw sel43_e_go
sel43_4:
			dw kw_cpeqvl, var_owncall___sel43, 24
			dw kw_goto_iffalse_n, sel43_5
sel43_b5:

			; Main.bas 593: ca = 1                                      ' A 1, B 2, C 4 - A to H: the low byte)
			dw kw_ltov, 1, var_ca

			; Main.bas 594: If dv(t) <> 0 Then
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel43_e

			; Main.bas 595: For j = 1 To (dv(t) - 65) And 7
			dw kw_ltov, 1, var_owncall_j
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, tmp0
			dw kw_andvl, tmp0, 7, for46_l
			dw kw_forupv_n, var_owncall_j, for46_l, sel43_e
for46_t:

			; Main.bas 596: ca = ca * 2
			dw kw_2x, var_ca, var_ca

			; Main.bas 597: Next
			dw kw_next1v_n, var_owncall_j, for46_l, for46_t
for46_e:

			; Main.bas 598: End If
if45_1:

			; Main.bas 599: Case 13, 32                                   ' reset the discs; user number: nothing to do
			dw sel43_e_go
sel43_5:
			dw kw_cpeqvl, var_owncall___sel43, 13
			dw kw_goto_iftrue_n, sel43_e
			dw kw_cpeqvl, var_owncall___sel43, 32
			dw kw_goto_iffalse_n, sel43_6
sel43_b6:

			; Main.bas 600: Case 15 To 36                                 ' files: Hyp.FileCall
			dw sel43_e_go
sel43_6:
			dw kw_scpltvl, var_owncall___sel43, 15
			dw kw_goto_iftrue_n, sel43_7
			dw kw_scplevl, var_owncall___sel43, 36
			dw kw_goto_iffalse_n, sel43_7
sel43_b7:

			; Main.bas 601: ca = Hyp.FileCall(f, e, t, sg(t), dm(t), dv(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, var_owncall_f, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca

			; Main.bas 602: Case 131                                      ' CyborgOS's own: memory, the pointer, the store's
			dw sel43_e_go
sel43_7:
			dw kw_cpeqvl, var_owncall___sel43, 131
			dw kw_goto_iffalse_n, sel43_8
sel43_b8:

			; Main.bas 603: o = Memory.ReadByte(Far(t, e))              ' blocks, tables, the claims (16-19), the network,
			dw p_far_c, var_owncall_t, var_owncall_e
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_owncall_o

			; Main.bas 604: If o = 42 Then                              ' the stubs' frame resume points (SlotFrame)
			dw kw_cpeqvl, var_owncall_o, 42
			dw kw_goto_iffalse_n, if47_1

			; Main.bas 605: Memory.WriteWord Far(t, e + 2), Hyp.Info(7)   ' (5, 6 here: the switch-back receiver's)
			dw kw_addl, var_owncall_e, 2, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_7, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 606: Memory.WriteWord Far(t, e + 4), Hyp.Info(8)
			dw kw_addl, var_owncall_e, 4, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_8, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 607: ca = 0
			dw kw_ztov, var_ca

			; Main.bas 608: ElseIf o >= 48 And o < 64 Then          ' the lists (48-63): the kernel's
			dw sel43_e_go
if47_1:
			dw kw_scpgevl, var_owncall_o, 48
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_owncall_o, 64
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if47_2

			; Main.bas 609: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 610: ElseIf o = 10 Or o = 11 Or o >= 13 Then        ' the ports (28-33): in the service page
			dw sel43_e_go
if47_2:
			dw kw_cpeqvl, var_owncall_o, 10
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_owncall_o, 11
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_scpgevl, var_owncall_o, 13
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if47_3

			; Main.bas 611: ca = Hyp.Svc(t, e, sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp2
			dw p_hyp_svc_c, var_owncall_t, var_owncall_e, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_ca

			; Main.bas 612: If ca = 1 And o >= 30 Then cw = 3         ' (a port's "not yet": the slot sleeps a tick)
			dw kw_cpeqvl, var_ca, 1
			dw kw_ftov, tmp0
			dw kw_scpgevl, var_owncall_o, 30
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, sel43_e
			dw kw_ltov, 3, var_cw
if48_1:

			; Main.bas 613: ElseIf o = 12 Then                          ' the slot's store: Word(2) K
			dw sel43_e_go
if47_3:
			dw kw_cpeqvl, var_owncall_o, 12
			dw kw_goto_iffalse_n, if47_4

			; Main.bas 614: ca = StoreSize(t, Memory.ReadWord(Far(t, e + 2)))
			dw kw_addl, var_owncall_e, 2, tmp2
			dw p_far_c, var_owncall_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_storesize_c, var_owncall_t, tmp1
			dw kw_vtov, var_storesize_storesize, var_ca

			; Main.bas 615: Else
			dw sel43_e_go
if47_4:

			; Main.bas 616: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 617: End If
if47_e:

			; Main.bas 618: Case 12
			dw sel43_e_go
sel43_8:
			dw kw_cpeqvl, var_owncall___sel43, 12
			dw kw_goto_iffalse_n, sel43_9
sel43_b9:

			; Main.bas 619: ca = &H22 : cw = 2                          ' CP/M 2.2
			dw kw_ltov, 34, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 620: Case 40                                       ' write random with zero fill: as 34
			dw sel43_e_go
sel43_9:
			dw kw_cpeqvl, var_owncall___sel43, 40
			dw kw_goto_iffalse_n, sel43_10
sel43_b10:

			; Main.bas 621: ca = Hyp.FileCall(34, e, t, sg(t), dm(t), dv(t), VarPtr(rb)) : cw = 2
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, lit_34, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 622: Case 130                                      ' RAMDISC.CYB: the RAM discs' driver
			dw sel43_e_go
sel43_10:
			dw kw_cpeqvl, var_owncall___sel43, 130
			dw kw_goto_iffalse_n, sel43_11
sel43_b11:

			; Main.bas 623: ca = RamDisc(t, e) : cw = 2
			dw p_ramdisc_c, var_owncall_t, var_owncall_e
			dw kw_vtov, var_ramdisc_ramdisc, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 624: Case Else
			dw sel43_e_go
sel43_11:

			; Main.bas 625: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 626: End Select
sel43_e:
			dw p_owncall_r

ntc_rg7_e:
			IF ($ < 32768) && (ntc_rg8_e - ntc_rg8 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg8:
; ============================================================
; function ramdisc (normal mode)
; ============================================================

p_ramdisc:

			; Main.bas 636: Dim g As Integer, o As Integer, f As Long

			; Main.bas 637: o = Memory.ReadByte(Far(t, p))
			dw p_far_c, var_ramdisc_t, var_ramdisc_p
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_ramdisc_o

			; Main.bas 638: If dp = 0 Then
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if49_1

			; Main.bas 639: RamDisc = 255
			dw kw_ltov, 255, var_ramdisc_ramdisc

			; Main.bas 640: If o = 3 Then Exit Function                              ' (the list: none)
			dw kw_cpeqvl, var_ramdisc_o, 3
			dw kw_goto_iffalse_n, if50_1
			dw p_ramdisc_r
if50_1:

			; Main.bas 641: dp = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_dp

			; Main.bas 642: If dp = 0 Then RamDisc = 2 : Exit Function
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if51_1
			dw kw_ltov, 2, var_ramdisc_ramdisc
			dw p_ramdisc_r
if51_1:

			; Main.bas 643: f = Far(t, Memory.ReadWord(Far(t, p + 2)))                 ' (Far's FarPtr: one result for all calls)
			dw kw_addl, var_ramdisc_p, 2, tmp2
			dw p_far_c, var_ramdisc_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_far_c, var_ramdisc_t, tmp1
			dw kw_l_mov, var_far_far, var_ramdisc_f

			; Main.bas 644: Memory.Copy f, Hyp.FarPtr(dp, 0), Memory.ReadWord(Far(t, p + 4))
			dw fn_hyp_farptr, var_dp, lit_0, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw kw_addl, var_ramdisc_p, 4, tmp3
			dw p_far_c, var_ramdisc_t, tmp3
			dw kw_l_mov, var_far_far, ltmp2
			dw fn_memory_readword, ltmp2, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp2
			dw fn_memory_copy, var_ramdisc_f, ltmp1, tmp2, var_memory_copy_copy

			; Main.bas 645: g = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_ramdisc_g

			; Main.bas 646: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 647: g = Hyp.FileCall(110, 0, 0, 0, 0, 0, 0)                    ' (its tables cleared)
			dw p_hyp_filecall_c, lit_110, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_g

			; Main.bas 648: End If
if49_1:

			; Main.bas 649: g = 0
			dw kw_ztov, var_ramdisc_g

			; Main.bas 650: If o = 2 Then
			dw kw_cpeqvl, var_ramdisc_o, 2
			dw kw_goto_iffalse_n, if52_1

			; Main.bas 651: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_ramdisc_g

			; Main.bas 652: RamDisc = 2
			dw kw_ltov, 2, var_ramdisc_ramdisc

			; Main.bas 653: If g = 0 Then Exit Function
			dw kw_cpeqvl, var_ramdisc_g, 0
			dw kw_goto_iffalse_n, if53_1
			dw p_ramdisc_r
if53_1:

			; Main.bas 654: RamDisc = Memory.SelectPage(g)
			dw fn_memory_selectpage, var_ramdisc_g, var_ramdisc_ramdisc

			; Main.bas 655: End If
if52_1:

			; Main.bas 656: RamDisc = Hyp.FileCall(116, p, t, sg(t), g, Hyp.Setting(), 0)
			dw kw_aget, arr_sg, var_ramdisc_t, tmp3
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_vtov, var_hyp_setting_setting, tmp5
			dw p_hyp_filecall_c, lit_116, var_ramdisc_p, var_ramdisc_t, tmp3, var_ramdisc_g, tmp5, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_ramdisc

			; Main.bas 657: If RamDisc < 0 Then RamDisc = Memory.FreePage(RamDisc And &H7FFF) : RamDisc = 0   ' (a page back: + #8000)
			dw kw_scpltvl, var_ramdisc_ramdisc, 0
			dw kw_goto_iffalse_n, if54_1
			dw kw_andvl, var_ramdisc_ramdisc, 32767, tmp0
			dw fn_memory_freepage, tmp0, var_ramdisc_ramdisc
			dw kw_ztov, var_ramdisc_ramdisc
if54_1:

			; Main.bas 658: If g <> 0 And RamDisc <> 0 Then RamDisc = Memory.FreePage(g) : RamDisc = 2
			dw kw_cpnevl, var_ramdisc_g, 0
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_ramdisc_ramdisc, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if55_1
			dw fn_memory_freepage, var_ramdisc_g, var_ramdisc_ramdisc
			dw kw_ltov, 2, var_ramdisc_ramdisc
if55_1:
			dw p_ramdisc_r

ntc_rg8_e:
			IF ($ < 32768) && (ntc_rg9_e - ntc_rg9 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg9:
; ============================================================
; function storesize (normal mode)
; ============================================================

p_storesize:

			; Main.bas 666: Dim n As Integer, j As Integer, g As Integer

			; Main.bas 667: n = (kb + 15) \ 16
			dw kw_addl, var_storesize_kb, 15, tmp0
			dw kw_divvl, tmp0, 16, var_storesize_n

			; Main.bas 668: If kb < 0 Or n > 32 Then n = 32
			dw kw_scpltvl, var_storesize_kb, 0
			dw kw_ftov, tmp0
			dw kw_scpgtvl, var_storesize_n, 32
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if56_1
			dw kw_ltov, 32, var_storesize_n
if56_1:

			; Main.bas 669: For j = 0 To 31
			dw kw_ztov, var_storesize_j
for57_t:

			; Main.bas 670: g = Memory.ReadByte(Far(t, STORE + j))
			dw kw_addl, var_storesize_j, -256, tmp1
			dw p_far_c, var_storesize_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_storesize_g

			; Main.bas 671: If j < n And g = 0 Then
			dw kw_scpltvv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if58_1

			; Main.bas 672: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_storesize_g

			; Main.bas 673: If g = 0 Then StoreSize = 2 : Exit Function
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_goto_iffalse_n, if59_1
			dw kw_ltov, 2, var_storesize_storesize
			dw p_storesize_r
if59_1:

			; Main.bas 674: Memory.WriteByte Far(t, STORE + j), g
			dw kw_addl, var_storesize_j, -256, tmp1
			dw p_far_c, var_storesize_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_storesize_g

			; Main.bas 675: ElseIf j >= n And g <> 0 Then
			dw if58_e_go
if58_1:
			dw kw_scpgevv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if58_2

			; Main.bas 676: g = Memory.FreePage(g)
			dw fn_memory_freepage, var_storesize_g, var_memory_freepage_freepage
			dw kw_vtov, var_memory_freepage_freepage, var_storesize_g

			; Main.bas 677: Memory.WriteByte Far(t, STORE + j), 0
			dw kw_addl, var_storesize_j, -256, tmp1
			dw p_far_c, var_storesize_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 678: End If
if58_2:
if58_e:

			; Main.bas 679: Next
			dw kw_next1l_n, var_storesize_j, 31, for57_t
for57_e:
			dw p_storesize_r

ntc_rg9_e:
			IF ($ < 32768) && (ntc_rg10_e - ntc_rg10 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg10:
; ============================================================
; function probediscs (normal mode)
; ============================================================

p_probediscs:

			; Main.bas 686: Dim p As Integer, su As Integer, j As Integer, a As Integer, pg As Integer, r As Integer

			; Main.bas 687: ProbeDiscs = 0
			dw kw_ztov, var_probediscs_probediscs

			; Main.bas 688: For p = 2 To Memory.Pages()
			dw kw_ltov, 2, var_probediscs_p
			dw fn_memory_pages, for60_l
			dw kw_forupv_n, var_probediscs_p, for60_l, for60_e
for60_t:

			; Main.bas 689: If Memory.PageType(p) = Memory.TypeFree Then
			dw fn_memory_pagetype, var_probediscs_p, var_memory_pagetype_pagetype
			dw kw_vtov, var_memory_pagetype_pagetype, tmp0
			dw kw_cpeqvl, tmp0, 45
			dw kw_goto_iffalse_n, if61_1

			; Main.bas 690: r = Memory.SelectPage(p)
			dw fn_memory_selectpage, var_probediscs_p, var_probediscs_r

			; Main.bas 691: If Peek(&H7F00) = 67 And Peek(&H7F01) = 89 And Peek(&H7F02) = 66 And Peek(&H7F03) = 68 And Peek(&H7F04) = &H5A And Peek(&H7F05) = &HCB Then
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
			dw kw_goto_ifzero_n, tmp0, if62_1

			; Main.bas 692: su = 0
			dw kw_ztov, var_probediscs_su

			; Main.bas 693: For j = &H5400 To &H59FF
			dw kw_ltov, 21504, var_probediscs_j
for63_t:

			; Main.bas 694: su = (su + Peek(j)) And &HFFFF
			dw kw_vptrtov8, var_probediscs_j, tmp1
			dw kw_add, var_probediscs_su, tmp1, tmp0
			dw kw_vtov, tmp0, var_probediscs_su

			; Main.bas 695: Next
			dw kw_next1l_n, var_probediscs_j, 23039, for63_t
for63_e:

			; Main.bas 696: If su = Peek(&H7F06) + Peek(&H7F07) * 256 Then
			dw kw_lptrtov8, 32518, tmp1
			dw kw_lptrtov8, 32519, tmp2
			dw kw_mulvl, tmp2, 256, tmp2
			dw kw_add, tmp1, tmp2, tmp1
			dw kw_cpeqvv, var_probediscs_su, tmp1
			dw kw_goto_iffalse_n, if64_1

			; Main.bas 697: dp = Hyp.ClaimPage(p)
			dw p_hyp_claimpage_c, var_probediscs_p
			dw kw_vtov, var_hyp_claimpage_claimpage, var_dp

			; Main.bas 698: For j = 0 To 255                       ' the pages D_POOL lists (owner <> 0) back too
			dw kw_ztov, var_probediscs_j
for65_t:

			; Main.bas 699: a = &H5400 + j * 6
			dw kw_mulvl, var_probediscs_j, 6, tmp1
			dw kw_addl, tmp1, 21504, var_probediscs_a

			; Main.bas 700: If Peek(a) <> 0 Then
			dw kw_vptrtov8, var_probediscs_a, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if66_1

			; Main.bas 701: pg = Peek(a + 2) + Peek(a + 3) * 256
			dw kw_addl, var_probediscs_a, 2, tmp0
			dw kw_vptrtov8, tmp0, tmp0
			dw kw_addl, var_probediscs_a, 3, tmp1
			dw kw_vptrtov8, tmp1, tmp1
			dw kw_mulvl, tmp1, 256, tmp1
			dw kw_add, tmp0, tmp1, var_probediscs_pg

			; Main.bas 702: r = Hyp.ClaimPage(pg)
			dw p_hyp_claimpage_c, var_probediscs_pg
			dw kw_vtov, var_hyp_claimpage_claimpage, var_probediscs_r

			; Main.bas 703: End If
if66_1:

			; Main.bas 704: Next
			dw kw_next1l_n, var_probediscs_j, 255, for65_t
for65_e:

			; Main.bas 705: r = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_probediscs_r

			; Main.bas 706: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 707: ProbeDiscs = -1
			dw kw_ltov, -1, var_probediscs_probediscs

			; Main.bas 708: Exit Function
			dw p_probediscs_r

			; Main.bas 709: End If
if64_1:

			; Main.bas 710: End If
if62_1:

			; Main.bas 711: End If
if61_1:

			; Main.bas 712: Next
			dw kw_next1v_n, var_probediscs_p, for60_l, for60_t
for60_e:
			dw p_probediscs_r

ntc_rg10_e:
			IF ($ < 32768) && (ntc_rg11_e - ntc_rg11 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg11:
; ============================================================
; function nearp (normal mode)
; ============================================================

p_nearp:

			; Main.bas 718: NearP = CLng(p)
			dw kw_l_itol, var_nearp_p, var_nearp_nearp

			; Main.bas 719: If p < 0 Then NearP = NearP + 65536
			dw kw_scpltvl, var_nearp_p, 0
			dw kw_goto_iffalse_n, if67_1
			dw kw_l_add, var_nearp_nearp, llit_65536, var_nearp_nearp
if67_1:
			dw p_nearp_r

ntc_rg11_e:
			IF ($ < 32768) && (ntc_rg12_e - ntc_rg12 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg12:
; ============================================================
; function far (normal mode)
; ============================================================

p_far:

			; Main.bas 726: #asm
			dw asm_0_726_n
			dw p_far_r

ntc_rg12_e:
			IF ($ < 32768) && (ntc_rg13_e - ntc_rg13 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg13:
; ============================================================
; sub install (normal mode)
; ============================================================

p_install:

			; Main.bas 756: Dim p As Integer, n As Integer

			; Main.bas 757: p = Hyp.Info(0) : n = Hyp.Info(1)             ' (one Info result each: it is one variable)
			dw fn_hyp_info, lit_0, var_install_p
			dw fn_hyp_info, lit_1, var_install_n

			; Main.bas 758: Memory.Copy Hyp.FarPtr(hp, p), Far(t, 0), n   ' (from the hypervisor's page)
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_0
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 759: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_install_p
			dw fn_hyp_info, lit_3, var_install_n

			; Main.bas 760: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.STUB), n
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m4352
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 761: Memory.Copy Hyp.FarPtr(hp, Hyp.HFONT), Far(t, Hyp.FONT), 768   ' the font (Con draws from it)
			dw fn_hyp_farptr, var_hp, lit_4096, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m3328
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_768, var_memory_copy_copy

			; Main.bas 763: p = Hyp.Info(5) : n = Hyp.Info(6)
			dw fn_hyp_info, lit_5, var_install_p
			dw fn_hyp_info, lit_6, var_install_n

			; Main.bas 764: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.HISW), n   ' the switch both ways (sb_hin, sb_hout), below #FFFE
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m48
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 765: For n = 0 To 2                                  ' its immediates: the bank's segments, the hypervisor's
			dw kw_ztov, var_install_n
for68_t:

			; Main.bas 766: Memory.WriteByte Far(t, Hyp.HISW + 1 + n * 4), Hyp.Seg((sg(t) And &HFFF8) Or (4 + n))
			dw kw_4x, var_install_n, tmp2
			dw kw_addl, tmp2, -47, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_sg, var_install_t, tmp1
			dw kw_andvl, tmp1, -8, tmp1
			dw kw_addl, var_install_n, 4, tmp2
			dw kw_orvv, tmp1, tmp2, tmp1
			dw fn_hyp_seg, tmp1, var_hyp_seg_seg
			dw kw_vtov, var_hyp_seg_seg, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 767: Memory.WriteByte Far(t, Hyp.HISW + 27 + n * 4), Hyp.Seg(n)
			dw kw_4x, var_install_n, tmp2
			dw kw_addl, tmp2, -21, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_seg, var_install_n, var_hyp_seg_seg
			dw kw_vtov, var_hyp_seg_seg, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 768: Next
			dw kw_next1l_n, var_install_n, 2, for68_t
for68_e:

			; Main.bas 770: Memory.WriteByte Far(t, Hyp.OBUF + 128), 0      ' no characters collected
			dw p_far_c, var_install_t, lit_m2432
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 771: Memory.WriteByte Far(t, Hyp.KEY), 0             ' no key waiting
			dw p_far_c, var_install_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 772: For n = 0 To 31                                 ' no store yet
			dw kw_ztov, var_install_n
for69_t:

			; Main.bas 773: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_install_n, -256, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 774: Next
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
ntc_rg14:
; ============================================================
; sub slotkeep (normal mode)
; ============================================================

p_slotkeep:

			; Main.bas 781: Dim n As Integer

			; Main.bas 782: For n = 0 To 7
			dw kw_ztov, var_slotkeep_n
for70_t:

			; Main.bas 783: pk(t * 8 + n) = Memory.ReadByte(Far(t, &HFF20 + n))
			dw kw_mulvl, var_slotkeep_t, 8, tmp0
			dw kw_add, tmp0, var_slotkeep_n, tmp0
			dw kw_addl, var_slotkeep_n, -224, tmp2
			dw p_far_c, var_slotkeep_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_aset8, arr_pk, tmp0, var_memory_readbyte_readbyte

			; Main.bas 784: Next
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
ntc_rg15:
; ============================================================
; sub slotback (normal mode)
; ============================================================

p_slotback:

			; Main.bas 788: Dim n As Integer, p As Integer

			; Main.bas 789: For n = 0 To 7
			dw kw_ztov, var_slotback_n
for71_t:

			; Main.bas 790: Memory.WriteByte Far(t, &HFF20 + n), pk(t * 8 + n)
			dw kw_addl, var_slotback_n, -224, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_mulvl, var_slotback_t, 8, tmp1
			dw kw_add, tmp1, var_slotback_n, tmp1
			dw kw_aget8, arr_pk, tmp1, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 791: Next
			dw kw_next1l_n, var_slotback_n, 7, for71_t
for71_e:

			; Main.bas 792: For n = 0 To 31
			dw kw_ztov, var_slotback_n
for72_t:

			; Main.bas 793: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_slotback_n, -256, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 794: Next
			dw kw_next1l_n, var_slotback_n, 31, for72_t
for72_e:

			; Main.bas 796: p = Hyp.Info(5) : n = Hyp.Info(6)                ' the switch both ways below #FFFE, its own immediates
			dw fn_hyp_info, lit_5, var_slotback_p
			dw fn_hyp_info, lit_6, var_slotback_n

			; Main.bas 797: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.HISW), n
			dw fn_hyp_farptr, var_hp, var_slotback_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_slotback_t, lit_m48
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_slotback_n, var_memory_copy_copy

			; Main.bas 798: For n = 0 To 2
			dw kw_ztov, var_slotback_n
for73_t:

			; Main.bas 799: Memory.WriteByte Far(t, Hyp.HISW + 1 + n * 4), Hyp.Seg((sg(t) And &HFFF8) Or (4 + n))
			dw kw_4x, var_slotback_n, tmp2
			dw kw_addl, tmp2, -47, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_aget, arr_sg, var_slotback_t, tmp1
			dw kw_andvl, tmp1, -8, tmp1
			dw kw_addl, var_slotback_n, 4, tmp2
			dw kw_orvv, tmp1, tmp2, tmp1
			dw fn_hyp_seg, tmp1, var_hyp_seg_seg
			dw kw_vtov, var_hyp_seg_seg, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 800: Memory.WriteByte Far(t, Hyp.HISW + 27 + n * 4), Hyp.Seg(n)
			dw kw_4x, var_slotback_n, tmp2
			dw kw_addl, tmp2, -21, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_seg, var_slotback_n, var_hyp_seg_seg
			dw kw_vtov, var_hyp_seg_seg, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 801: Next
			dw kw_next1l_n, var_slotback_n, 2, for73_t
for73_e:
			dw p_slotback_r

ntc_rg15_e:
			IF ($ < 32768) && (ntc_rg16_e - ntc_rg16 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg16:
; ============================================================
; function bankstamp (normal mode)
; ============================================================

p_bankstamp:

			; Main.bas 808: Dim p As Integer, n As Integer, i As Integer, s As Integer

			; Main.bas 809: s = 5381
			dw kw_ltov, 5381, var_bankstamp_s

			; Main.bas 810: p = Hyp.Info(0) : n = Hyp.Info(1)
			dw fn_hyp_info, lit_0, var_bankstamp_p
			dw fn_hyp_info, lit_1, var_bankstamp_n

			; Main.bas 811: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for74_l
			dw kw_forupv_n, var_bankstamp_i, for74_l, for74_e
for74_t:

			; Main.bas 812: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 813: Next
			dw kw_next1v_n, var_bankstamp_i, for74_l, for74_t
for74_e:

			; Main.bas 814: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_bankstamp_p
			dw fn_hyp_info, lit_3, var_bankstamp_n

			; Main.bas 815: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for75_l
			dw kw_forupv_n, var_bankstamp_i, for75_l, for75_e
for75_t:

			; Main.bas 816: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 817: Next
			dw kw_next1v_n, var_bankstamp_i, for75_l, for75_t
for75_e:

			; Main.bas 818: BankStamp = s
			dw kw_vtov, var_bankstamp_s, var_bankstamp_bankstamp
			dw p_bankstamp_r

ntc_rg16_e:
			IF ($ < 32768) && (ntc_rg17_e - ntc_rg17 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg17:
; ============================================================
; sub launch (normal mode)
; ============================================================

p_launch:

			; Main.bas 825: dm(s) = &H80                                   ' CP/M's record buffer to start with
			dw kw_asetl, arr_dm, var_launch_s, 128

			; Main.bas 826: Memory.WriteByte Far(s, &HF685), 0             ' no escape sequence rest half done (its console)
			dw p_far_c, var_launch_s, lit_m2427
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 827: Memory.WriteWord Far(s, &HF2FC), Hyp.Info(4)
			dw p_far_c, var_launch_s, lit_m3332
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_4, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 828: Memory.WriteWord Far(s, &HF2FE), 0
			dw p_far_c, var_launch_s, lit_m3330
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_0

			; Main.bas 829: Memory.WriteWord Far(s, &HFFFE), &HF2FC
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
ntc_rg20:
; ============================================================
; function shiftdown (normal mode)
; ============================================================

p_hyp_shiftdown:

			; Hyp.cls 126: #asm
			dw asm_1_126_n
			dw p_hyp_shiftdown_r

ntc_rg20_e:
			IF ($ < 32768) && (ntc_rg21_e - ntc_rg21 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg21:
; ============================================================
; sub con (normal mode)
; ============================================================

p_hyp_con:

			; Hyp.cls 323: #asm
			dw asm_1_323_n
			dw p_hyp_con_r

ntc_rg21_e:
			IF ($ < 32768) && (ntc_rg22_e - ntc_rg22 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg22:
; ============================================================
; sub say (normal mode)
; ============================================================

p_hyp_say:

			; Hyp.cls 1702: #asm
			dw asm_1_1702_n
			dw p_hyp_say_r

ntc_rg22_e:
			IF ($ < 32768) && (ntc_rg23_e - ntc_rg23 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg23:
; ============================================================
; function scr (normal mode)
; ============================================================

p_hyp_scr:

			; Hyp.cls 1850: #asm
			dw asm_1_1850_n
			dw p_hyp_scr_r

ntc_rg23_e:
			IF ($ < 32768) && (ntc_rg24_e - ntc_rg24 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg24:
; ============================================================
; sub inks (normal mode)
; ============================================================

p_hyp_inks:

			; Hyp.cls 1976: #asm
			dw asm_1_1976_n
			dw p_hyp_inks_r

ntc_rg24_e:
			IF ($ < 32768) && (ntc_rg25_e - ntc_rg25 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg25:
; ============================================================
; sub keyrep (normal mode)
; ============================================================

p_hyp_keyrep:

			; Hyp.cls 2038: #asm
			dw asm_1_2038_n
			dw p_hyp_keyrep_r

ntc_rg25_e:
			IF ($ < 32768) && (ntc_rg26_e - ntc_rg26 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg26:
; ============================================================
; sub reply (normal mode)
; ============================================================

p_hyp_reply:

			; Hyp.cls 2088: ra = a : rhl = hl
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
ntc_rg27:
; ============================================================
; function fn (normal mode)
; ============================================================

p_hyp_fn:

			; Hyp.cls 2092: Fn = rfn And 255
			dw kw_andvl, var_hyp_rfn, 255, var_hyp_fn_fn
			dw p_hyp_fn_r

ntc_rg27_e:
			IF ($ < 32768) && (ntc_rg28_e - ntc_rg28 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg28:
; ============================================================
; function arg (normal mode)
; ============================================================

p_hyp_arg:

			; Hyp.cls 2096: Arg = rde
			dw kw_vtov, var_hyp_rde, var_hyp_arg_arg
			dw p_hyp_arg_r

ntc_rg28_e:
			IF ($ < 32768) && (ntc_rg29_e - ntc_rg29 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg29:
; ============================================================
; function count (normal mode)
; ============================================================

p_hyp_count:

			; Hyp.cls 2101: Count = rcnt
			dw kw_vtov, var_hyp_rcnt, var_hyp_count_count
			dw p_hyp_count_r

ntc_rg29_e:
			IF ($ < 32768) && (ntc_rg30_e - ntc_rg30 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg30:
; ============================================================
; function run (normal mode)
; ============================================================

p_hyp_run:

			; Hyp.cls 2106: #asm
			dw asm_1_2106_n
			dw p_hyp_run_r

ntc_rg30_e:
			IF ($ < 32768) && (ntc_rg31_e - ntc_rg31 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg31:
; ============================================================
; function t300 (normal mode)
; ============================================================

p_hyp_t300:

			; Hyp.cls 2223: #asm
			dw asm_1_2223_n
			dw p_hyp_t300_r

ntc_rg31_e:
			IF ($ < 32768) && (ntc_rg32_e - ntc_rg32 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg32:
; ============================================================
; sub vdu (normal mode)
; ============================================================

p_hyp_vdu:

			; Hyp.cls 3870: #asm
			dw asm_1_3870_n
			dw p_hyp_vdu_r

ntc_rg32_e:
			IF ($ < 32768) && (ntc_rg33_e - ntc_rg33 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg33:
; ============================================================
; function filecall (normal mode)
; ============================================================

p_hyp_filecall:

			; Hyp.cls 3930: #asm
			dw asm_1_3930_n
			dw p_hyp_filecall_r

ntc_rg33_e:
			IF ($ < 32768) && (ntc_rg34_e - ntc_rg34 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg34:
; ============================================================
; function fileowns (normal mode)
; ============================================================

p_hyp_fileowns:

			; Hyp.cls 5974: FileOwns = (fin = slot) Or (fout = slot)
			dw kw_cpeqvv, var_hyp_fin, var_hyp_fileowns_slot
			dw kw_ftov, tmp0
			dw kw_cpeqvv, var_hyp_fout, var_hyp_fileowns_slot
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, var_hyp_fileowns_fileowns
			dw p_hyp_fileowns_r

ntc_rg34_e:
			IF ($ < 32768) && (ntc_rg35_e - ntc_rg35 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg35:
; ============================================================
; sub fileshut (normal mode)
; ============================================================

p_hyp_fileshut:

			; Hyp.cls 5979: #asm
			dw asm_1_5979_n
			dw p_hyp_fileshut_r

ntc_rg35_e:
			IF ($ < 32768) && (ntc_rg36_e - ntc_rg36 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg36:
; ============================================================
; sub svcvars (normal mode)
; ============================================================

p_hyp_svcvars:

			; Hyp.cls 6057: svst = vst : svsg = vsg : svns = vns : svfr = vfr : svdp = vdp
			dw kw_vtov, var_hyp_svcvars_vst, var_hyp_svst
			dw kw_vtov, var_hyp_svcvars_vsg, var_hyp_svsg
			dw kw_vtov, var_hyp_svcvars_vns, var_hyp_svns
			dw kw_vtov, var_hyp_svcvars_vfr, var_hyp_svfr
			dw kw_vtov, var_hyp_svcvars_vdp, var_hyp_svdp
			dw p_hyp_svcvars_r

ntc_rg36_e:
			IF ($ < 32768) && (ntc_rg37_e - ntc_rg37 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg37:
; ============================================================
; sub bootdrive (normal mode)
; ============================================================

p_hyp_bootdrive:

			; Hyp.cls 6062: svbd = d : svdv = vdv                         ' (and the slots' drives, dv(): 20/7)
			dw kw_vtov, var_hyp_bootdrive_d, var_hyp_svbd
			dw kw_vtov, var_hyp_bootdrive_vdv, var_hyp_svdv
			dw p_hyp_bootdrive_r

ntc_rg37_e:
			IF ($ < 32768) && (ntc_rg38_e - ntc_rg38 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg38:
; ============================================================
; function svc (normal mode)
; ============================================================

p_hyp_svc:

			; Hyp.cls 6069: #asm
			dw asm_1_6069_n
			dw p_hyp_svc_r

ntc_rg38_e:
			IF ($ < 32768) && (ntc_rg39_e - ntc_rg39 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg39:
; ============================================================
; function drive (normal mode)
; ============================================================

p_hyp_drive:

			; Hyp.cls 9252: #asm
			dw asm_1_9252_n
			dw p_hyp_drive_r

ntc_rg39_e:
			IF ($ < 32768) && (ntc_rg40_e - ntc_rg40 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg40:
; ============================================================
; sub speed (normal mode)
; ============================================================

p_hot_speed:

			; Hot.cls 19: If f < 1 Then f = 1
			dw kw_scpltvl, var_hot_speed_f, 1
			dw kw_goto_iffalse_n, if76_1
			dw kw_ltov, 1, var_hot_speed_f
if76_1:

			; Hot.cls 20: If f > 40 Then f = 40
			dw kw_scpgtvl, var_hot_speed_f, 40
			dw kw_goto_iffalse_n, if77_1
			dw kw_ltov, 40, var_hot_speed_f
if77_1:

			; Hot.cls 21: dbl = DOUBLE * f
			dw kw_mulvl, var_hot_speed_f, 15, var_hot_dbl
			dw p_hot_speed_r

ntc_rg40_e:
			IF ($ < 32768) && (ntc_rg41_e - ntc_rg41 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg41:
; ============================================================
; sub slots (normal mode)
; ============================================================

p_hot_slots:

			; Hot.cls 25: ns = n
			dw kw_vtov, var_hot_slots_n, var_hot_ns
			dw p_hot_slots_r

ntc_rg41_e:
			IF ($ < 32768) && (ntc_rg42_e - ntc_rg42 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg42:
; ============================================================
; sub tick (normal mode)
; ============================================================

p_hot_tick:

			; Hot.cls 29: Dim k As Integer

			; Hot.cls 31: Dim i As Integer, j As Integer

			; Hot.cls 36: ctl = ((Row(6) And 2) = 0)
			dw fn_hot_row, lit_6, var_hot_row_row
			dw kw_vtov, var_hot_row_row, tmp6
			dw kw_andvl, tmp6, 2, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_ftov, var_hot_ctl

			; Hot.cls 37: If ctl Then
			dw kw_goto_ifzero_n, var_hot_ctl, if78_1

			; Hot.cls 38: i = Row(0)
			dw fn_hot_row, lit_0, var_hot_tick_i

			; Hot.cls 39: j = 2
			dw kw_ltov, 2, var_hot_tick_j

			; Hot.cls 40: For k = 1 To 7
			dw kw_ltov, 1, var_hot_tick_k
for79_t:

			; Hot.cls 41: If (i And j) = 0 Then Exit For
			dw kw_andvv, var_hot_tick_i, var_hot_tick_j, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if80_1
			dw for79_e_go
if80_1:

			; Hot.cls 42: j = j * 2
			dw kw_2x, var_hot_tick_j, var_hot_tick_j

			; Hot.cls 43: Next
			dw kw_next1l_n, var_hot_tick_k, 7, for79_t
for79_e:

			; Hot.cls 44: If k > 7 Then k = 0
			dw kw_scpgtvl, var_hot_tick_k, 7
			dw kw_goto_iffalse_n, if81_1
			dw kw_ztov, var_hot_tick_k
if81_1:

			; Hot.cls 45: If (i And 1) = 0 Then k = 10
			dw kw_andvl, var_hot_tick_i, 1, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if82_1
			dw kw_ltov, 10, var_hot_tick_k
if82_1:

			; Hot.cls 46: i = Row(1)
			dw fn_hot_row, lit_1, var_hot_tick_i

			; Hot.cls 47: If (i And 1) = 0 Then k = 8
			dw kw_andvl, var_hot_tick_i, 1, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if83_1
			dw kw_ltov, 8, var_hot_tick_k
if83_1:

			; Hot.cls 48: If (i And 2) = 0 Then k = 9
			dw kw_andvl, var_hot_tick_i, 2, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if84_1
			dw kw_ltov, 9, var_hot_tick_k
if84_1:

			; Hot.cls 49: If (Row(7) And 4) = 0 Then k = TOPKEY
			dw fn_hot_row, lit_7, var_hot_row_row
			dw kw_vtov, var_hot_row_row, tmp6
			dw kw_andvl, tmp6, 4, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if85_1
			dw kw_ltov, 99, var_hot_tick_k
if85_1:

			; Hot.cls 50: End If
if78_1:

			; Hot.cls 67: If k <> 0 And k <> last Then
			dw kw_cpnevl, var_hot_tick_k, 0
			dw kw_ftov, tmp6
			dw kw_cpnevv, var_hot_tick_k, var_hot_last
			dw kw_ftov, tmp7
			dw kw_andvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if86_1

			; Hot.cls 68: If k = TOPKEY Or ns <= 10 Then
			dw kw_cpeqvl, var_hot_tick_k, 99
			dw kw_ftov, tmp6
			dw kw_scplevl, var_hot_ns, 10
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if87_1

			; Hot.cls 69: If one <> 0 Then one = 0
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if88_1
			dw kw_ztov, var_hot_one
if88_1:

			; Hot.cls 70: pend = k                          ' at once (no double taps to wait for)
			dw kw_vtov, var_hot_tick_k, var_hot_pend

			; Hot.cls 71: ElseIf one = k Then
			dw if87_e_go
if87_1:
			dw kw_cpeqvv, var_hot_one, var_hot_tick_k
			dw kw_goto_iffalse_n, if87_2

			; Hot.cls 72: one = 0
			dw kw_ztov, var_hot_one

			; Hot.cls 73: If k + 10 <= ns Then pend = k + 10 Else pend = k  ' the second press: slot 11-20
			dw kw_addl, var_hot_tick_k, 10, tmp6
			dw kw_scplevv, tmp6, var_hot_ns
			dw kw_goto_iffalse_n, if89_1
			dw kw_addl, var_hot_tick_k, 10, var_hot_pend
			dw if87_e_go
if89_1:
			dw kw_vtov, var_hot_tick_k, var_hot_pend
if89_e:

			; Hot.cls 74: Else
			dw if87_e_go
if87_2:

			; Hot.cls 75: If one <> 0 Then pend = one       ' another number: the waiting one counts now
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if90_1
			dw kw_vtov, var_hot_one, var_hot_pend
if90_1:

			; Hot.cls 76: one = k : age = 0
			dw kw_vtov, var_hot_tick_k, var_hot_one
			dw kw_ztov, var_hot_age

			; Hot.cls 77: End If
if87_e:

			; Hot.cls 78: End If
if86_1:

			; Hot.cls 79: If one <> 0 Then
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if91_1

			; Hot.cls 80: age = age + 1
			dw kw_inc, var_hot_age

			; Hot.cls 81: If dbl = 0 Then dbl = DOUBLE
			dw kw_cpeqvl, var_hot_dbl, 0
			dw kw_goto_iffalse_n, if92_1
			dw kw_ltov, 15, var_hot_dbl
if92_1:

			; Hot.cls 82: If age > dbl Or ctl = 0 Then pend = one : one = 0       ' no second press (or Control let go)
			dw kw_scpgtvv, var_hot_age, var_hot_dbl
			dw kw_ftov, tmp6
			dw kw_cpeqvl, var_hot_ctl, 0
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if93_1
			dw kw_vtov, var_hot_one, var_hot_pend
			dw kw_ztov, var_hot_one
if93_1:

			; Hot.cls 83: End If
if91_1:

			; Hot.cls 84: last = k
			dw kw_vtov, var_hot_tick_k, var_hot_last
			dw p_hot_tick_r

ntc_rg42_e:
			IF ($ < 32768) && (ntc_rg43_e - ntc_rg43 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg43:
; ============================================================
; function take (normal mode)
; ============================================================

p_hot_take:

			; Hot.cls 108: Take = pend
			dw kw_vtov, var_hot_pend, var_hot_take_take

			; Hot.cls 109: pend = 0
			dw kw_ztov, var_hot_pend
			dw p_hot_take_r

ntc_rg43_e:
			IF ($ < 32768) && (ntc_rg44_e - ntc_rg44 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg44:
; ============================================================
; function control (normal mode)
; ============================================================

p_hot_control:

			; Hot.cls 114: Control = ctl
			dw kw_vtov, var_hot_ctl, var_hot_control_control
			dw p_hot_control_r

ntc_rg44_e:
			IF ($ < 32768) && (ntc_rg45_e - ntc_rg45 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg45:
; ============================================================
; function held (normal mode)
; ============================================================

p_hot_held:

			; Hot.cls 120: Held = last
			dw kw_vtov, var_hot_last, var_hot_held_held
			dw p_hot_held_r

ntc_rg45_e:
			IF ($ < 32768) && (ntc_rg46_e - ntc_rg46 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg46:
; ============================================================
; function probe (normal mode)
; ============================================================

p_v9_probe:

			; V9.cls 29: #asm
			dw asm_5_29_n
			dw p_v9_probe_r

ntc_rg46_e:
			IF ($ < 32768) && (ntc_rg47_e - ntc_rg47 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg47:
; ============================================================
; sub init (normal mode)
; ============================================================

p_v9_init:

			; V9.cls 67: #asm
			dw asm_5_67_n
			dw p_v9_init_r

ntc_rg47_e:
			IF ($ < 32768) && (ntc_rg48_e - ntc_rg48 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg48:
; ============================================================
; function bankpage (normal mode)
; ============================================================

p_memory_bankpage:

			; Memory.cls 450: BankPage = 4 * bank - 2 + n
			dw kw_4x, var_memory_bankpage_bank, tmp1
			dw kw_addl, tmp1, -2, tmp1
			dw kw_add, tmp1, var_memory_bankpage_n, var_memory_bankpage_bankpage
			dw p_memory_bankpage_r

ntc_rg48_e:
			IF ($ < 32768) && (ntc_rg49_e - ntc_rg49 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg49:
; ============================================================
; Jump stubs (code, ROMable)
;   label_go: GOTO label
;   label_gs: GOSUB label, return point -> label_rs (RAM)
;   label_rt: RETURN from label
;   p_name_c: call a procedure, p_name_r: end of it
;   turbo mode ends with ret, normal mode with jp ntc_xn
; ============================================================

do10_t_go:			ld sp, do10_t
			jp ntc_xn
do15_t_go:			ld sp, do15_t
			jp ntc_xn
ch24_e_go:			ld sp, ch24_e
			jp ntc_xn
do22_e_go:			ld sp, do22_e
			jp ntc_xn
do22_t_go:			ld sp, do22_t
			jp ntc_xn
sel21_e_go:			ld sp, sel21_e
			jp ntc_xn
ch41_e_go:			ld sp, ch41_e
			jp ntc_xn
if42_e_go:			ld sp, if42_e
			jp ntc_xn
sel43_e_go:			ld sp, sel43_e
			jp ntc_xn
if58_e_go:			ld sp, if58_e
			jp ntc_xn
for79_e_go:			ld sp, for79_e
			jp ntc_xn
if87_e_go:			ld sp, if87_e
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
p_hyp_shiftdown_c:		; call shiftdown (normal)
			ld hl, 0
			ld (var_hyp_shiftdown_shiftdown), hl
			ld (p_hyp_shiftdown_rs), sp
			ld sp, p_hyp_shiftdown
			jp ntc_xn
p_hyp_shiftdown_r:		; end of shiftdown
			ld sp, (p_hyp_shiftdown_rs)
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
p_hyp_t300_c:		; call t300 (normal)
			ld hl, 0
			ld (var_hyp_t300_t300), hl
			ld (p_hyp_t300_rs), sp
			ld sp, p_hyp_t300
			jp ntc_xn
p_hyp_t300_r:		; end of t300
			ld sp, (p_hyp_t300_rs)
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
			ld (var_hot_tick_i), hl
			ld (var_hot_tick_j), hl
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

ntc_rg49_e:
			IF ($ < 32768) && (ntc_rg50_e - ntc_rg50 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg50:
; ============================================================
; Inline assembly (#asm ... #endasm)
; ============================================================

asm_0_78_n:		; #asm, Main.bas line 78 (normal)
    IFDEF NTC_MSXDOS		; Main.bas 79
            ; MSX: the screen TEXT 2 (80 columns) on the V9938 straight (not the BIOS's: its
            ; name table a ring of 32 rows for the vertical scroll, Hyp's msx_vrow), the font from
            ; the main ROM's (CGTABL, through RDSLT: the DOS's page 0) into its pattern table
            ld (ntc_ip), sp		; Main.bas 83
            ld sp, (ntc_csp)		; Main.bas 84
            di		; Main.bas 85
            ld hl, asm_0_78_n_vdp_regs		; Main.bas 86
asm_0_78_n_vdp_rl:     ld a, (hl)		; Main.bas 87
            inc hl		; Main.bas 88
            cp #FF		; Main.bas 89
            jr z, asm_0_78_n_vdp_rd		; Main.bas 90
            out (#99), a		; Main.bas 91
            ld a, (hl)		; Main.bas 92
            inc hl		; Main.bas 93
            out (#99), a		; Main.bas 94
            jr asm_0_78_n_vdp_rl		; Main.bas 95
asm_0_78_n_vdp_rd:     ld a, (#FFE8)          ; R#9: 212 lines (26.5 rows), the PAL / NTSC bit as the BIOS had it [96]
            and #02		; Main.bas 97
            or #80		; Main.bas 98
            out (#99), a		; Main.bas 99
            ld a, #80 + 9		; Main.bas 100
            out (#99), a		; Main.bas 101
            ld hl, #0A00           ; the blink table: none [102]
            call msx_vwa		; Main.bas 103
            ld b, 0		; Main.bas 104
            xor a		; Main.bas 105
asm_0_78_n_vdp_bl:     out (#98), a		; Main.bas 106
            djnz asm_0_78_n_vdp_bl		; Main.bas 107
            call msx_vclr		; Main.bas 108
            ld a, (#FCC1)          ; EXPTBL: the main ROM's slot [109]
            ld hl, 4               ; CGTABL: where its font is [110]
            push af		; Main.bas 111
            call #000C             ; RDSLT [112]
            ld e, a		; Main.bas 113
            pop af		; Main.bas 114
            push af		; Main.bas 115
            inc hl		; Main.bas 116
            call #000C		; Main.bas 117
            ld d, a		; Main.bas 118
            pop af		; Main.bas 119
            ex de, hl              ; HL = the font [120]
            push af		; Main.bas 121
            push hl		; Main.bas 122
            ld hl, #1000           ; the pattern table [123]
            call msx_vwa		; Main.bas 124
            pop hl		; Main.bas 125
            pop af		; Main.bas 126
            ld bc, #0008           ; 2048 bytes: B 0 (256), C 8 [127]
asm_0_78_n_vdp_fl:     push af		; Main.bas 128
            push bc		; Main.bas 129
            call #000C             ; (interrupts off after it) [130]
            out (#98), a		; Main.bas 131
            pop bc		; Main.bas 132
            pop af		; Main.bas 133
            inc hl		; Main.bas 134
            djnz asm_0_78_n_vdp_fl		; Main.bas 135
            dec c		; Main.bas 136
            jr nz, asm_0_78_n_vdp_fl		; Main.bas 137
            di		; Main.bas 138
            ld sp, (ntc_ip)		; Main.bas 139
            jr asm_0_78_n_vdp_end		; Main.bas 140
; R#0 TEXT 2, R#1 on + the frame interrupt + text, R#2 the name table #0000, R#3 / R#10 the blink
; table #0A00, R#4 the patterns #1000, R#7 light yellow on dark blue (the CPC's colours), R#8 as
; the BIOS's, R#12 / R#13 no blink, R#14 0, R#23 0 (the scroll)
asm_0_78_n_vdp_regs:   db #04, #80, #70, #81, #03, #82, #2F, #83, #00, #8A, #02, #84, #B4, #87, #08, #88		; Main.bas 144
            db #00, #8C, #00, #8D, #00, #8E, #00, #97, #FF		; Main.bas 145
asm_0_78_n_vdp_end:		; Main.bas 146
    ENDIF		; Main.bas 147
			ret			; end of #asm

fn_kin:		; sub kin (asm keyword), Main.bas line 446
            ld (var_ksp), sp          ; (the real stack: the Next's window is a call) [447]
            ld sp, (ntc_csp)		; Main.bas 448
            ld bc, (var_kwp)          ; the kernel's page 3 in the window: its #EE00 at #6E00 [449]
    IFDEF NTC_MSXDOS		; Main.bas 450
            call msx_win		; Main.bas 451
    ELSE		; Main.bas 452
            out (c), c		; Main.bas 453
    ENDIF		; Main.bas 454
            ld hl, 60928 - #8000		; Main.bas 455
            ld de, arr_kw		; Main.bas 456
            ld bc, 32		; Main.bas 457
            ldir		; Main.bas 458
            ld bc, (ntc_rampt)      ; the page that was in the window back [459]
    IFDEF NTC_MSXDOS		; Main.bas 460
            call msx_win		; Main.bas 461
    ELSE		; Main.bas 462
            out (c), c		; Main.bas 463
    ENDIF		; Main.bas 464
            ld sp, (var_ksp)		; Main.bas 465
			ret			; end of #asm

fn_kout:		; sub kout (asm keyword), Main.bas line 471
            ld (var_ksp), sp		; Main.bas 472
            ld sp, (ntc_csp)		; Main.bas 473
            ld bc, (var_kwp)		; Main.bas 474
    IFDEF NTC_MSXDOS		; Main.bas 475
            call msx_win		; Main.bas 476
    ELSE		; Main.bas 477
            out (c), c		; Main.bas 478
    ENDIF		; Main.bas 479
            ld hl, arr_kw + 16		; Main.bas 480
            ld de, 60928 - #8000 + 16		; Main.bas 481
            ld bc, 16		; Main.bas 482
            ldir		; Main.bas 483
            ld bc, (ntc_rampt)		; Main.bas 484
    IFDEF NTC_MSXDOS		; Main.bas 485
            call msx_win		; Main.bas 486
    ELSE		; Main.bas 487
            out (c), c		; Main.bas 488
    ENDIF		; Main.bas 489
            ld sp, (var_ksp)		; Main.bas 490
			ret			; end of #asm

asm_0_496_n:		; #asm, Main.bas line 496 (normal)
            ld (var_ksp), sp		; Main.bas 497
            ld sp, (ntc_csp)		; Main.bas 498
            ld bc, (var_kwp)		; Main.bas 499
    IFDEF NTC_MSXDOS		; Main.bas 500
            call msx_win		; Main.bas 501
    ELSE		; Main.bas 502
            out (c), c		; Main.bas 503
    ENDIF		; Main.bas 504
            ld hl, 60928 - #8000 + 32		; Main.bas 505
            ld de, (var_kdin_p)		; Main.bas 506
            ld bc, (var_kdin_n)		; Main.bas 507
            ld a, b		; Main.bas 508
            or c		; Main.bas 509
            jr z, asm_0_496_n_kdi_none		; Main.bas 510
            ldir		; Main.bas 511
asm_0_496_n_kdi_none:		; Main.bas 512
            xor a		; Main.bas 513
            ld (de), a		; Main.bas 514
            ld bc, (ntc_rampt)		; Main.bas 515
    IFDEF NTC_MSXDOS		; Main.bas 516
            call msx_win		; Main.bas 517
    ELSE		; Main.bas 518
            out (c), c		; Main.bas 519
    ENDIF		; Main.bas 520
            ld sp, (var_ksp)		; Main.bas 521
			ret			; end of #asm

asm_0_527_n:		; #asm, Main.bas line 527 (normal)
            ld (var_ksp), sp		; Main.bas 528
            ld sp, (ntc_csp)		; Main.bas 529
            ld bc, (var_kwp)		; Main.bas 530
    IFDEF NTC_MSXDOS		; Main.bas 531
            call msx_win		; Main.bas 532
    ELSE		; Main.bas 533
            out (c), c		; Main.bas 534
    ENDIF		; Main.bas 535
            ld hl, (var_kdout_p)		; Main.bas 536
            ld de, 60928 - #8000 + 32		; Main.bas 537
            ld bc, (var_kdout_n)		; Main.bas 538
            ld a, b		; Main.bas 539
            or c		; Main.bas 540
            jr z, asm_0_527_n_kdo_none		; Main.bas 541
            ldir		; Main.bas 542
asm_0_527_n_kdo_none:		; Main.bas 543
            ld bc, (ntc_rampt)		; Main.bas 544
    IFDEF NTC_MSXDOS		; Main.bas 545
            call msx_win		; Main.bas 546
    ELSE		; Main.bas 547
            out (c), c		; Main.bas 548
    ENDIF		; Main.bas 549
            ld sp, (var_ksp)		; Main.bas 550
			ret			; end of #asm

asm_0_726_n:		; #asm, Main.bas line 726 (normal)
            ld a, (var_far_t)		; Main.bas 727
            add a, a		; Main.bas 728
            add a, a                ; t * 4 [729]
            ld e, a		; Main.bas 730
            ld a, (var_far_a + 1)		; Main.bas 731
            rlca		; Main.bas 732
            rlca		; Main.bas 733
            and 3                   ; + the address's 16K page [734]
            add a, e		; Main.bas 735
            ld e, a		; Main.bas 736
            ld d, 0		; Main.bas 737
            ld hl, arr_bpg		; Main.bas 738
            add hl, de		; Main.bas 739
            add hl, de		; Main.bas 740
            ld c, (hl)		; Main.bas 741
            inc hl		; Main.bas 742
            ld b, (hl)              ; BC = the page [743]
            ld hl, (var_far_a)		; Main.bas 744
            ld a, h		; Main.bas 745
            and #3F		; Main.bas 746
            or #40		; Main.bas 747
            ld h, a                 ; HL = #4000 + the low 14 bits [748]
            ld (var_far_far), hl		; Main.bas 749
            ld (var_far_far + 2), bc		; Main.bas 750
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

asm_1_126_n:		; #asm, Hyp.cls line 126 (normal)
            in a, (#AA)		; Hyp.cls 127
            and #F0		; Hyp.cls 128
            or 6		; Hyp.cls 129
            out (#AA), a		; Hyp.cls 130
            in a, (#A9)		; Hyp.cls 131
            and 1		; Hyp.cls 132
            xor 1		; Hyp.cls 133
            ld l, a		; Hyp.cls 134
            ld h, 0		; Hyp.cls 135
            ld (var_hyp_shiftdown_shiftdown), hl		; Hyp.cls 136
			ret			; end of #asm

fn_hyp_farptr:		; function farptr (asm keyword), Hyp.cls line 141
            pop hl		; Hyp.cls 142
            ld c, (hl)		; Hyp.cls 143
            inc hl		; Hyp.cls 144
            ld b, (hl)              ; BC = page [145]
            pop hl		; Hyp.cls 146
            ld e, (hl)		; Hyp.cls 147
            inc hl		; Hyp.cls 148
            ld a, (hl)		; Hyp.cls 149
            and #3F		; Hyp.cls 150
            or #40		; Hyp.cls 151
            ld d, a                 ; DE = #4000 + the address's low 14 bits [152]
            pop hl		; Hyp.cls 153
            ld (hl), e		; Hyp.cls 154
            inc hl		; Hyp.cls 155
            ld (hl), d		; Hyp.cls 156
            inc hl		; Hyp.cls 157
            ld (hl), c		; Hyp.cls 158
            inc hl		; Hyp.cls 159
            ld (hl), b		; Hyp.cls 160
			ret			; end of #asm

fn_hyp_fontinit:		; sub fontinit (asm keyword), Hyp.cls line 194
    IFDEF NTC_MSXDOS		; Hyp.cls 195
            ret                     ; ZX Next: the tilemap renders char codes via its own tiles; [196]
                                    ; no CPC font needed, and #F300 would clobber the tiles
    ELSE		; Hyp.cls 198
            ld (var_hyp_hsp), sp		; Hyp.cls 199
            ld sp, (ntc_csp)		; Hyp.cls 200
            ld bc, (var_hyp_hps)		; Hyp.cls 201
            out (c), c		; Hyp.cls 202
            ld de, 32               ; D = 0: a table, E = its first character [203]
            ld hl, #4000 + 4096		; Hyp.cls 204
            call #BBAB              ; TXT SET M TABLE (the matrices from 32 on, copied there) [205]
            di		; Hyp.cls 206
            ld de, #FF00            ; D <> 0: no table of its own any more [207]
            call #BBAB		; Hyp.cls 208
            di		; Hyp.cls 209
            ld bc, (ntc_rampt)		; Hyp.cls 210
            out (c), c		; Hyp.cls 211
            ld sp, (var_hyp_hsp)		; Hyp.cls 212
    ENDIF		; Hyp.cls 213
			ret			; end of #asm

asm_1_323_n:		; #asm, Hyp.cls line 323 (normal)
; CN_SB 1: the scrollback (Shift + Up / Down: 48 rows a slot, kept in a 16K page Main gives - #If
; SCROLLBACK in Main.bas, set the two together). Off for now: 526 bytes of main RAM (2026-10-16)
asm_1_323_n_CN_SB:      equ 0		; Hyp.cls 326
            ld (var_hyp_hsp), sp		; Hyp.cls 327
            ld sp, (ntc_csp)		; Hyp.cls 328
            ld bc, (var_hyp_con_pg)		; Hyp.cls 329
    IFNDEF NTC_MSXDOS		; Hyp.cls 330
            out (c), c              ; the slot's page 3 at #4000: OBUF #7600, state #7682, page #7700 [331]
    ELSE		; Hyp.cls 332
            call msx_win            ; zxn: the slot's page 3 (its setting or 7, as the CPC's) into the window via the MMU [333]
    ENDIF		; Hyp.cls 334
            IF asm_1_323_n_CN_SB		; Hyp.cls 335
            ld (asm_1_323_n_cn_pg), bc		; Hyp.cls 336
            ENDIF		; Hyp.cls 337
            xor a		; Hyp.cls 338
            ld (asm_1_323_n_cn_pv), a		; Hyp.cls 339
            ld a, (var_hyp_con_front)		; Hyp.cls 340
            ld (asm_1_323_n_cn_front), a		; Hyp.cls 341
            ld a, (#7687)           ; its columns and rows (MODE) [342]
            ld (asm_1_323_n_cn_c), a		; Hyp.cls 343
            ld a, (#7688)		; Hyp.cls 344
            ld (asm_1_323_n_cn_r), a		; Hyp.cls 345
            ld a, (var_hyp_ccu)           ; the cursor off first, whatever comes (it was on: cn_was) [346]
            ld (asm_1_323_n_cn_was), a		; Hyp.cls 347
            or a		; Hyp.cls 348
            call nz, asm_1_323_n_cn_cuxor		; Hyp.cls 349
            ld hl, (var_hyp_con_n)		; Hyp.cls 350
            bit 7, h		; Hyp.cls 351
            jp nz, asm_1_323_n_cn_neg		; Hyp.cls 352
            ld (asm_1_323_n_cn_left), hl		; Hyp.cls 353
            IF asm_1_323_n_CN_SB		; Hyp.cls 354
            ld a, (asm_1_323_n_cn_front)        ; in front and looking back (scrollback): the page again first [355]
            or a		; Hyp.cls 356
            jr z, asm_1_323_n_cn_live		; Hyp.cls 357
            ld a, (#7F26)		; Hyp.cls 358
            or a		; Hyp.cls 359
            jr z, asm_1_323_n_cn_live		; Hyp.cls 360
            xor a		; Hyp.cls 361
            ld (#7F26), a		; Hyp.cls 362
            call asm_1_323_n_cn_cls		; Hyp.cls 363
            call asm_1_323_n_cn_strip		; Hyp.cls 364
            call asm_1_323_n_cn_draw		; Hyp.cls 365
            ld hl, (asm_1_323_n_cn_left)		; Hyp.cls 366
asm_1_323_n_cn_live:		; Hyp.cls 367
            ENDIF		; Hyp.cls 368
            ld hl, (var_hyp_con_src)		; Hyp.cls 369
            ld a, h		; Hyp.cls 370
            or l		; Hyp.cls 371
            jr nz, asm_1_323_n_cn_src		; Hyp.cls 372
            ld hl, #7600            ; src 0: the characters the program collected (OBUF) [373]
asm_1_323_n_cn_src:		; Hyp.cls 374
            ld (asm_1_323_n_cn_ptr), hl		; Hyp.cls 375
asm_1_323_n_cn_lp:		; Hyp.cls 376
            ld hl, (asm_1_323_n_cn_left)		; Hyp.cls 377
            ld a, h		; Hyp.cls 378
            or l		; Hyp.cls 379
            jr z, asm_1_323_n_cn_done		; Hyp.cls 380
            dec hl		; Hyp.cls 381
            ld (asm_1_323_n_cn_left), hl		; Hyp.cls 382
            ld hl, (asm_1_323_n_cn_ptr)		; Hyp.cls 383
            ld a, (hl)		; Hyp.cls 384
            inc hl		; Hyp.cls 385
            ld (asm_1_323_n_cn_ptr), hl		; Hyp.cls 386
            call asm_1_323_n_cn_char		; Hyp.cls 387
            jr asm_1_323_n_cn_lp		; Hyp.cls 388
asm_1_323_n_cn_done:		; Hyp.cls 389
            ld bc, (ntc_rampt)      ; the window's page back [390]
    IFDEF NTC_MSXDOS		; Hyp.cls 391
            call msx_win		; Hyp.cls 392
    ELSE		; Hyp.cls 393
            out (c), c		; Hyp.cls 394
    ENDIF		; Hyp.cls 395
            ld sp, (var_hyp_hsp)		; Hyp.cls 396
            jp asm_1_323_n_cn_end		; Hyp.cls 397

; n < 0: -1 the whole page to the screen (it was cleared: Show), not looking back any more; -2
; the scrollback (src: the key - #F4 Shift + Up a screen back, #F5 Shift + Down one on), drawn
asm_1_323_n_cn_neg:		; Hyp.cls 401
            ld a, l		; Hyp.cls 402
            cp #FD                  ; -3: the cursor flashes - on (it was off), an underline XORed [403]
            jr nz, asm_1_323_n_cn_neg1          ; where the next character goes; off (it was on: done above) [404]
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 405
            or a		; Hyp.cls 406
            jr z, asm_1_323_n_cn_done		; Hyp.cls 407
            ld a, (var_hyp_nta)           ; the network blink: advance it (0.5s) while there's traffic [408]
            or a		; Hyp.cls 409
            jr z, asm_1_323_n_cn_nt1		; Hyp.cls 410
            dec a		; Hyp.cls 411
            ld (var_hyp_nta), a		; Hyp.cls 412
            ld a, (var_hyp_ntb)		; Hyp.cls 413
            xor 1		; Hyp.cls 414
            ld (var_hyp_ntb), a		; Hyp.cls 415
asm_1_323_n_cn_nt1:		; Hyp.cls 416
            call asm_1_323_n_cn_net		; Hyp.cls 417
            ld a, (asm_1_323_n_cn_was)		; Hyp.cls 418
            or a		; Hyp.cls 419
            jr nz, asm_1_323_n_cn_done		; Hyp.cls 420
            ld a, (#7682)		; Hyp.cls 421
            ld d, a		; Hyp.cls 422
            ld a, (#7683)		; Hyp.cls 423
            ld e, a		; Hyp.cls 424
            call asm_1_323_n_cn_scr		; Hyp.cls 425
    IFNDEF NTC_MSXDOS		; Hyp.cls 426
            ld a, h		; Hyp.cls 427
            add a, #38              ; (its cell's last pixel line) [428]
            ld h, a		; Hyp.cls 429
    ENDIF		; Hyp.cls 430
            ld (asm_1_323_n_cn_ca), hl          ; zxn: cn_ca = the logical cell address as is [431]
            call asm_1_323_n_cn_cuxor		; Hyp.cls 432
            jr asm_1_323_n_cn_done		; Hyp.cls 433
asm_1_323_n_cn_neg1:		; Hyp.cls 434
            IF asm_1_323_n_CN_SB		; Hyp.cls 435
            inc hl		; Hyp.cls 436
            ld a, h		; Hyp.cls 437
            or l		; Hyp.cls 438
            jr nz, asm_1_323_n_cn_view		; Hyp.cls 439
            ld (#7F26), a		; Hyp.cls 440
            ENDIF		; Hyp.cls 441
asm_1_323_n_cn_show:		; Hyp.cls 442
            call asm_1_323_n_cn_strip		; Hyp.cls 443
            call asm_1_323_n_cn_draw		; Hyp.cls 444
            jr asm_1_323_n_cn_done		; Hyp.cls 445
            IF asm_1_323_n_CN_SB		; Hyp.cls 446
asm_1_323_n_cn_view:		; Hyp.cls 447
            ld a, (#7F21)           ; (no history page: nothing) [448]
            or a		; Hyp.cls 449
            jr z, asm_1_323_n_cn_done		; Hyp.cls 450
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 451
            dec a		; Hyp.cls 452
            ld b, a                 ; a screen: its rows - 1 [453]
            ld a, (var_hyp_con_src)		; Hyp.cls 454
            cp #F4		; Hyp.cls 455
            ld a, (#7F26)		; Hyp.cls 456
            jr nz, asm_1_323_n_cn_vw_dn		; Hyp.cls 457
            add a, b		; Hyp.cls 458
            ld hl, #7F25		; Hyp.cls 459
            cp (hl)		; Hyp.cls 460
            jr c, asm_1_323_n_cn_vw_set		; Hyp.cls 461
            ld a, (hl)              ; (not past the oldest row kept) [462]
            jr asm_1_323_n_cn_vw_set		; Hyp.cls 463
asm_1_323_n_cn_vw_dn:		; Hyp.cls 464
            sub b		; Hyp.cls 465
            jr nc, asm_1_323_n_cn_vw_set		; Hyp.cls 466
            xor a		; Hyp.cls 467
asm_1_323_n_cn_vw_set:		; Hyp.cls 468
            ld hl, #7F26		; Hyp.cls 469
            cp (hl)		; Hyp.cls 470
            jr z, asm_1_323_n_cn_done		; Hyp.cls 471
            ld (hl), a		; Hyp.cls 472
            call asm_1_323_n_cn_cls		; Hyp.cls 473
            jr asm_1_323_n_cn_show		; Hyp.cls 474

            ENDIF		; Hyp.cls 476

; the screen's rows: the page's - or, looking back (#FF26 rows), the history's first, then the
; page's. Row e shows line count + e - back of history + page (count the rows kept, #FF25)
asm_1_323_n_cn_draw:		; Hyp.cls 480
            ld e, 0		; Hyp.cls 481
            IF asm_1_323_n_CN_SB		; Hyp.cls 482
asm_1_323_n_cn_dr_row:		; Hyp.cls 483
            push de		; Hyp.cls 484
            ld a, (#7F25)		; Hyp.cls 485
            add a, e		; Hyp.cls 486
            ld hl, #7F26		; Hyp.cls 487
            sub (hl)                ; the line: count + e - back [488]
            ld hl, #7F25		; Hyp.cls 489
            sub (hl)		; Hyp.cls 490
            jr c, asm_1_323_n_cn_dr_h		; Hyp.cls 491
            call asm_1_323_n_cn_rowa            ; HL = row (line - count) of the page [492]
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 493
            jr asm_1_323_n_cn_dr_go		; Hyp.cls 494
asm_1_323_n_cn_dr_h:		; Hyp.cls 495
            add a, (hl)		; Hyp.cls 496
            call asm_1_323_n_cn_hget            ; HL = the history's row (copied in), 80 characters at most [497]
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 498
            cp asm_1_323_n_HW		; Hyp.cls 499
            jr c, asm_1_323_n_cn_dr_go		; Hyp.cls 500
            ld a, asm_1_323_n_HW		; Hyp.cls 501
asm_1_323_n_cn_dr_go:		; Hyp.cls 502
            ld b, a		; Hyp.cls 503
            pop de		; Hyp.cls 504
            push de		; Hyp.cls 505
            ld d, 0		; Hyp.cls 506
asm_1_323_n_cn_dr_col:		; Hyp.cls 507
            ld a, (hl)		; Hyp.cls 508
            inc hl		; Hyp.cls 509
            cp 33		; Hyp.cls 510
            jr c, asm_1_323_n_cn_dr_sk		; Hyp.cls 511
            push hl		; Hyp.cls 512
            push de		; Hyp.cls 513
            push bc		; Hyp.cls 514
            call asm_1_323_n_cn_glyph		; Hyp.cls 515
            pop bc		; Hyp.cls 516
            pop de		; Hyp.cls 517
            pop hl		; Hyp.cls 518
asm_1_323_n_cn_dr_sk:		; Hyp.cls 519
            inc d		; Hyp.cls 520
            djnz asm_1_323_n_cn_dr_col		; Hyp.cls 521
            pop de		; Hyp.cls 522
            inc e		; Hyp.cls 523
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 524
            dec a		; Hyp.cls 525
            cp e		; Hyp.cls 526
            jr nc, asm_1_323_n_cn_dr_row		; Hyp.cls 527
            ret		; Hyp.cls 528
            ELSE		; Hyp.cls 529
asm_1_323_n_cn_sh_row:                          ; (no scrollback: the page's rows as they are) [530]
            push de		; Hyp.cls 531
            ld a, e		; Hyp.cls 532
            call asm_1_323_n_cn_rowa            ; HL = row e of the page [533]
            pop de		; Hyp.cls 534
            ld d, 0		; Hyp.cls 535
asm_1_323_n_cn_sh_col:		; Hyp.cls 536
            ld a, (hl)		; Hyp.cls 537
            inc hl		; Hyp.cls 538
            cp 33		; Hyp.cls 539
            jr c, asm_1_323_n_cn_sh_skip		; Hyp.cls 540
            push hl		; Hyp.cls 541
            push de		; Hyp.cls 542
            call asm_1_323_n_cn_glyph		; Hyp.cls 543
            pop de		; Hyp.cls 544
            pop hl		; Hyp.cls 545
asm_1_323_n_cn_sh_skip:		; Hyp.cls 546
            inc d		; Hyp.cls 547
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 548
            dec a		; Hyp.cls 549
            cp d		; Hyp.cls 550
            jr nc, asm_1_323_n_cn_sh_col		; Hyp.cls 551
            inc e		; Hyp.cls 552
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 553
            dec a		; Hyp.cls 554
            cp e		; Hyp.cls 555
            jr nc, asm_1_323_n_cn_sh_row		; Hyp.cls 556
            ret		; Hyp.cls 557
            ENDIF		; Hyp.cls 558

            IF asm_1_323_n_CN_SB		; Hyp.cls 560
; the scrollback: each row that scrolls off the top of the page - its first HW characters - goes
; to the slot's history: HROWS rows (a ring) in a 16K page of its own that Main gave it (#FF20:
; its RAM setting, 0 none; #FF22 where in it; #FF24 the next row written, #FF25 how many, #FF26
; how far back the screen looks). Copied 8 bytes at a time through the stack - only the window
; changes, so no main RAM for a buffer
asm_1_323_n_HW:         equ 80		; Hyp.cls 566
asm_1_323_n_HROWS:      equ 48		; Hyp.cls 567
asm_1_323_n_cn_hput:                            ; HL = the row going (the page) [568]
            ld a, (#7F21)		; Hyp.cls 569
            or a		; Hyp.cls 570
            ret z		; Hyp.cls 571
            ld (asm_1_323_n_cn_hs), hl		; Hyp.cls 572
            ld hl, (asm_1_323_n_cn_pg)		; Hyp.cls 573
            ld (asm_1_323_n_cn_h1), hl		; Hyp.cls 574
            ld hl, (#7F20)		; Hyp.cls 575
            ld (asm_1_323_n_cn_h2), hl		; Hyp.cls 576
            ld a, (#7F24)		; Hyp.cls 577
            call asm_1_323_n_cn_haddr		; Hyp.cls 578
            ld (asm_1_323_n_cn_hd), hl		; Hyp.cls 579
            ld hl, #7F24            ; the next row on, one more kept [580]
            ld a, (hl)		; Hyp.cls 581
            inc a		; Hyp.cls 582
            cp asm_1_323_n_HROWS		; Hyp.cls 583
            jr c, asm_1_323_n_cn_hp_h		; Hyp.cls 584
            xor a		; Hyp.cls 585
asm_1_323_n_cn_hp_h:		; Hyp.cls 586
            ld (hl), a		; Hyp.cls 587
            inc hl		; Hyp.cls 588
            ld a, (hl)		; Hyp.cls 589
            cp asm_1_323_n_HROWS		; Hyp.cls 590
            jr nc, asm_1_323_n_cn_hcp		; Hyp.cls 591
            inc (hl)		; Hyp.cls 592
; cn_hcp: HW bytes from cn_hs in RAM setting cn_h1 to cn_hd in cn_h2, then the slot's page back
asm_1_323_n_cn_hcp:		; Hyp.cls 594
            ld a, asm_1_323_n_HW / 8		; Hyp.cls 595
asm_1_323_n_cn_hc_lp:		; Hyp.cls 596
            ld (asm_1_323_n_cn_hn), a		; Hyp.cls 597
            ld bc, (asm_1_323_n_cn_h1)		; Hyp.cls 598
    IFDEF NTC_MSXDOS		; Hyp.cls 599
            call msx_win		; Hyp.cls 600
    ELSE		; Hyp.cls 601
            out (c), c		; Hyp.cls 602
    ENDIF		; Hyp.cls 603
            ld hl, (asm_1_323_n_cn_hs)		; Hyp.cls 604
            ld b, 4		; Hyp.cls 605
asm_1_323_n_cn_hc_in:		; Hyp.cls 606
            ld e, (hl)		; Hyp.cls 607
            inc hl		; Hyp.cls 608
            ld d, (hl)		; Hyp.cls 609
            inc hl		; Hyp.cls 610
            push de		; Hyp.cls 611
            djnz asm_1_323_n_cn_hc_in		; Hyp.cls 612
            ld (asm_1_323_n_cn_hs), hl		; Hyp.cls 613
            ld bc, (asm_1_323_n_cn_h2)		; Hyp.cls 614
    IFDEF NTC_MSXDOS		; Hyp.cls 615
            call msx_win		; Hyp.cls 616
    ELSE		; Hyp.cls 617
            out (c), c		; Hyp.cls 618
    ENDIF		; Hyp.cls 619
            ld hl, (asm_1_323_n_cn_hd)		; Hyp.cls 620
            ld de, 8		; Hyp.cls 621
            add hl, de		; Hyp.cls 622
            ld (asm_1_323_n_cn_hd), hl		; Hyp.cls 623
            ld b, 4		; Hyp.cls 624
asm_1_323_n_cn_hc_out:		; Hyp.cls 625
            pop de		; Hyp.cls 626
            dec hl		; Hyp.cls 627
            ld (hl), d		; Hyp.cls 628
            dec hl		; Hyp.cls 629
            ld (hl), e		; Hyp.cls 630
            djnz asm_1_323_n_cn_hc_out		; Hyp.cls 631
            ld a, (asm_1_323_n_cn_hn)		; Hyp.cls 632
            dec a		; Hyp.cls 633
            jr nz, asm_1_323_n_cn_hc_lp		; Hyp.cls 634
            ld bc, (asm_1_323_n_cn_pg)		; Hyp.cls 635
    IFDEF NTC_MSXDOS		; Hyp.cls 636
            call msx_win		; Hyp.cls 637
    ELSE		; Hyp.cls 638
            out (c), c		; Hyp.cls 639
    ENDIF		; Hyp.cls 640
            ret		; Hyp.cls 641
asm_1_323_n_cn_hget:                            ; A = a line of the history (0 the oldest kept): copied to [642]
            ld hl, #7F24            ; #FF30 in the slot's page (HL) [643]
            add a, (hl)		; Hyp.cls 644
            inc hl		; Hyp.cls 645
            sub (hl)		; Hyp.cls 646
            jr nc, asm_1_323_n_cn_hg_r		; Hyp.cls 647
            add a, asm_1_323_n_HROWS		; Hyp.cls 648
asm_1_323_n_cn_hg_r:		; Hyp.cls 649
            call asm_1_323_n_cn_haddr		; Hyp.cls 650
            ld (asm_1_323_n_cn_hs), hl		; Hyp.cls 651
            ld hl, (#7F20)		; Hyp.cls 652
            ld (asm_1_323_n_cn_h1), hl		; Hyp.cls 653
            ld hl, (asm_1_323_n_cn_pg)		; Hyp.cls 654
            ld (asm_1_323_n_cn_h2), hl		; Hyp.cls 655
            ld hl, #7F30		; Hyp.cls 656
            ld (asm_1_323_n_cn_hd), hl		; Hyp.cls 657
            call asm_1_323_n_cn_hcp		; Hyp.cls 658
            ld hl, #7F30		; Hyp.cls 659
            ret		; Hyp.cls 660
asm_1_323_n_cn_haddr:                           ; A = a history row: HL = its address in the history page [661]
            ld e, a		; Hyp.cls 662
            ld a, asm_1_323_n_HW		; Hyp.cls 663
            call asm_1_323_n_cn_mul		; Hyp.cls 664
            ld de, (#7F22)		; Hyp.cls 665
            add hl, de		; Hyp.cls 666
            ret		; Hyp.cls 667
; cn_cls: the screen cleared (written only: the Library: ROM build's keyword ROM may be over it)
asm_1_323_n_cn_cls:		; Hyp.cls 669
    IFDEF NTC_MSXDOS		; Hyp.cls 670
            jp msx_vclr             ; MSX: the name table (32 rows) all spaces [671]
    ENDIF		; Hyp.cls 672
            ld hl, #C000		; Hyp.cls 673
            ld bc, #4000		; Hyp.cls 674
asm_1_323_n_cn_cl_lp:		; Hyp.cls 675
            ld (hl), 0		; Hyp.cls 676
            inc hl		; Hyp.cls 677
            dec bc		; Hyp.cls 678
            ld a, b		; Hyp.cls 679
            or c		; Hyp.cls 680
            jr nz, asm_1_323_n_cn_cl_lp		; Hyp.cls 681
            ret		; Hyp.cls 682
            ENDIF		; Hyp.cls 683

; cn_char: A = one character
asm_1_323_n_cn_char:		; Hyp.cls 686
            ld b, a		; Hyp.cls 687
            ld a, (#7685)           ; in an escape sequence? [688]
            or a		; Hyp.cls 689
            jr nz, asm_1_323_n_cn_esc0		; Hyp.cls 690
            ld a, b		; Hyp.cls 691
            cp 32		; Hyp.cls 692
            jp nc, asm_1_323_n_cn_print		; Hyp.cls 693
            ld hl, asm_1_323_n_cn_pv            ; a control code: the cursor may move (the pointers redone) [694]
            ld (hl), 0		; Hyp.cls 695
            cp 27		; Hyp.cls 696
            jr z, asm_1_323_n_cn_setesc		; Hyp.cls 697
            cp 13		; Hyp.cls 698
            jr z, asm_1_323_n_cn_cr		; Hyp.cls 699
            cp 10		; Hyp.cls 700
            jp z, asm_1_323_n_cn_nl		; Hyp.cls 701
            cp 9		; Hyp.cls 702
            jr z, asm_1_323_n_cn_tab		; Hyp.cls 703
            cp 8		; Hyp.cls 704
            ret nz                  ; other control codes: nothing [705]
            ld a, (#7682)           ; BS: back one (not past the start of the row) [706]
            or a		; Hyp.cls 707
            ret z		; Hyp.cls 708
            dec a		; Hyp.cls 709
            ld (#7682), a		; Hyp.cls 710
            ret		; Hyp.cls 711
asm_1_323_n_cn_tab:                             ; TAB: spaces to the next column of 8 [712]
            ld b, ' '		; Hyp.cls 713
            call asm_1_323_n_cn_print		; Hyp.cls 714
            ld a, (#7682)		; Hyp.cls 715
            and 7		; Hyp.cls 716
            jr nz, asm_1_323_n_cn_tab		; Hyp.cls 717
            ret		; Hyp.cls 718
asm_1_323_n_cn_setesc:		; Hyp.cls 719
            ld a, 1		; Hyp.cls 720
            ld (#7685), a		; Hyp.cls 721
            ret		; Hyp.cls 722
asm_1_323_n_cn_cr:		; Hyp.cls 723
            xor a		; Hyp.cls 724
            ld (#7682), a		; Hyp.cls 725
            ret		; Hyp.cls 726
asm_1_323_n_cn_esc0:		; Hyp.cls 727
            ld hl, asm_1_323_n_cn_pv		; Hyp.cls 728
            ld (hl), 0		; Hyp.cls 729
asm_1_323_n_cn_esc:		; Hyp.cls 730
            cp 1		; Hyp.cls 731
            jr nz, asm_1_323_n_cn_esc2		; Hyp.cls 732
            xor a                   ; ESC x [733]
            ld (#7685), a		; Hyp.cls 734
            ld a, b		; Hyp.cls 735
            cp 'E'		; Hyp.cls 736
            jp z, asm_1_323_n_cn_clear		; Hyp.cls 737
            cp 'H'		; Hyp.cls 738
            jr z, asm_1_323_n_cn_home		; Hyp.cls 739
            cp 'I'		; Hyp.cls 740
            jp z, asm_1_323_n_cn_rev		; Hyp.cls 741
            cp 'Y'		; Hyp.cls 742
            jr z, asm_1_323_n_cn_sety		; Hyp.cls 743
            cp 'A'		; Hyp.cls 744
            jr z, asm_1_323_n_cn_up		; Hyp.cls 745
            cp 'B'		; Hyp.cls 746
            jr z, asm_1_323_n_cn_down		; Hyp.cls 747
            cp 'C'		; Hyp.cls 748
            jr z, asm_1_323_n_cn_right		; Hyp.cls 749
            cp 'D'		; Hyp.cls 750
            jr z, asm_1_323_n_cn_lft		; Hyp.cls 751
            cp 'K'		; Hyp.cls 752
            jp z, asm_1_323_n_cn_eol		; Hyp.cls 753
            cp 'J'		; Hyp.cls 754
            jp z, asm_1_323_n_cn_eos		; Hyp.cls 755
            cp 'l'		; Hyp.cls 756
            jp z, asm_1_323_n_cn_eln		; Hyp.cls 757
            cp 'o'		; Hyp.cls 758
            jp z, asm_1_323_n_cn_sol		; Hyp.cls 759
            cp 'd'		; Hyp.cls 760
            jp z, asm_1_323_n_cn_sos		; Hyp.cls 761
            cp 'M'		; Hyp.cls 762
            jp z, asm_1_323_n_cn_dell		; Hyp.cls 763
            cp 'L'		; Hyp.cls 764
            jp z, asm_1_323_n_cn_insl		; Hyp.cls 765
            ret                     ; (the rest - e f j k p q ...: nothing) [766]
asm_1_323_n_cn_sety:		; Hyp.cls 767
            ld a, 2		; Hyp.cls 768
            ld (#7685), a		; Hyp.cls 769
            ret		; Hyp.cls 770
asm_1_323_n_cn_up:                              ; ESC A, B, C, D: up, down, right, left (not past the edge) [771]
            ld hl, #7683		; Hyp.cls 772
            jr asm_1_323_n_cn_dec		; Hyp.cls 773
asm_1_323_n_cn_lft:		; Hyp.cls 774
            ld hl, #7682		; Hyp.cls 775
asm_1_323_n_cn_dec:		; Hyp.cls 776
            ld a, (hl)		; Hyp.cls 777
            or a		; Hyp.cls 778
            ret z		; Hyp.cls 779
            dec (hl)		; Hyp.cls 780
            ret		; Hyp.cls 781
asm_1_323_n_cn_down:		; Hyp.cls 782
            ld de, #7683		; Hyp.cls 783
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 784
            jr asm_1_323_n_cn_inc		; Hyp.cls 785
asm_1_323_n_cn_right:		; Hyp.cls 786
            ld de, #7682		; Hyp.cls 787
            ld hl, asm_1_323_n_cn_c		; Hyp.cls 788
asm_1_323_n_cn_inc:		; Hyp.cls 789
            ld a, (de)		; Hyp.cls 790
            inc a		; Hyp.cls 791
            cp (hl)		; Hyp.cls 792
            ret nc		; Hyp.cls 793
            ld (de), a		; Hyp.cls 794
            ret		; Hyp.cls 795
asm_1_323_n_cn_home:		; Hyp.cls 796
            xor a		; Hyp.cls 797
            ld (#7682), a		; Hyp.cls 798
            ld (#7683), a		; Hyp.cls 799
            ret		; Hyp.cls 800
asm_1_323_n_cn_esc2:		; Hyp.cls 801
            cp 2		; Hyp.cls 802
            jr nz, asm_1_323_n_cn_esc3		; Hyp.cls 803
            ld a, b                 ; ESC Y row [804]
            sub 32		; Hyp.cls 805
            ld (#7686), a		; Hyp.cls 806
            ld a, 3		; Hyp.cls 807
            ld (#7685), a		; Hyp.cls 808
            ret		; Hyp.cls 809
asm_1_323_n_cn_esc3:		; Hyp.cls 810
            xor a                   ; ESC Y row col [811]
            ld (#7685), a		; Hyp.cls 812
            ld a, b		; Hyp.cls 813
            sub 32		; Hyp.cls 814
            ld hl, asm_1_323_n_cn_c		; Hyp.cls 815
            cp (hl)		; Hyp.cls 816
            jr c, asm_1_323_n_cn_e3_col		; Hyp.cls 817
            xor a		; Hyp.cls 818
asm_1_323_n_cn_e3_col:		; Hyp.cls 819
            ld (#7682), a		; Hyp.cls 820
            ld a, (#7686)		; Hyp.cls 821
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 822
            cp (hl)		; Hyp.cls 823
            jr c, asm_1_323_n_cn_e3_row		; Hyp.cls 824
            xor a		; Hyp.cls 825
asm_1_323_n_cn_e3_row:		; Hyp.cls 826
            ld (#7683), a		; Hyp.cls 827
            ret		; Hyp.cls 828

; a printable character (B): into the page, on the screen if in front, the column on. The page
; and screen pointers are worked out at the first character after the cursor moved (cn_pv 0),
; then just stepped on - a run of characters costs the 8 screen bytes each, not a sum each
asm_1_323_n_cn_print:		; Hyp.cls 833
            ld a, (asm_1_323_n_cn_pv)		; Hyp.cls 834
            or a		; Hyp.cls 835
            jr nz, asm_1_323_n_cn_pr_have		; Hyp.cls 836
            ld a, (#7683)		; Hyp.cls 837
            call asm_1_323_n_cn_rowa		; Hyp.cls 838
            ld a, (#7682)		; Hyp.cls 839
            ld e, a		; Hyp.cls 840
            ld d, 0		; Hyp.cls 841
            add hl, de		; Hyp.cls 842
            ld (asm_1_323_n_cn_pp), hl		; Hyp.cls 843
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 844
            or a		; Hyp.cls 845
            jr z, asm_1_323_n_cn_pr_set		; Hyp.cls 846
            ld a, (#7682)		; Hyp.cls 847
            ld d, a		; Hyp.cls 848
            ld a, (#7683)		; Hyp.cls 849
            ld e, a		; Hyp.cls 850
            push bc                 ; (B: the character) [851]
            call asm_1_323_n_cn_scr		; Hyp.cls 852
            pop bc		; Hyp.cls 853
            ld (asm_1_323_n_cn_sp), hl		; Hyp.cls 854
asm_1_323_n_cn_pr_set:		; Hyp.cls 855
            ld a, 1		; Hyp.cls 856
            ld (asm_1_323_n_cn_pv), a		; Hyp.cls 857
asm_1_323_n_cn_pr_have:		; Hyp.cls 858
            ld hl, (asm_1_323_n_cn_pp)          ; the page [859]
            ld (hl), b		; Hyp.cls 860
            inc hl		; Hyp.cls 861
            ld (asm_1_323_n_cn_pp), hl		; Hyp.cls 862
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 863
            or a		; Hyp.cls 864
            jr z, asm_1_323_n_cn_pr_adv		; Hyp.cls 865
            ld hl, (asm_1_323_n_cn_sp)          ; the screen [866]
            push hl		; Hyp.cls 867
            ld a, b		; Hyp.cls 868
            call asm_1_323_n_cn_glyph8		; Hyp.cls 869
            pop hl		; Hyp.cls 870
            call asm_1_323_n_cn_next		; Hyp.cls 871
            ld (asm_1_323_n_cn_sp), hl		; Hyp.cls 872
asm_1_323_n_cn_pr_adv:		; Hyp.cls 873
            ld hl, #7682		; Hyp.cls 874
            inc (hl)		; Hyp.cls 875
            ld a, (hl)		; Hyp.cls 876
            ld hl, asm_1_323_n_cn_c		; Hyp.cls 877
            cp (hl)		; Hyp.cls 878
            ret c		; Hyp.cls 879
            xor a                   ; past the last column: the next row [880]
            ld (#7682), a		; Hyp.cls 881
            ld (asm_1_323_n_cn_pv), a		; Hyp.cls 882
; a line feed: the next row, or the page (and the screen) scroll
asm_1_323_n_cn_nl:		; Hyp.cls 884
            ld a, (#7683)		; Hyp.cls 885
            inc a		; Hyp.cls 886
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 887
            cp (hl)		; Hyp.cls 888
            jr nc, asm_1_323_n_cn_scroll		; Hyp.cls 889
            ld (#7683), a		; Hyp.cls 890
            ret		; Hyp.cls 891
asm_1_323_n_cn_scroll:		; Hyp.cls 892
            ld a, (#7684)           ; the ring's top row moves on (no copy) [893]
            inc a		; Hyp.cls 894
            cp (hl)		; Hyp.cls 895
            jr c, asm_1_323_n_cn_sc_top		; Hyp.cls 896
            xor a		; Hyp.cls 897
asm_1_323_n_cn_sc_top:		; Hyp.cls 898
            ld (#7684), a		; Hyp.cls 899
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 900
            dec a		; Hyp.cls 901
            call asm_1_323_n_cn_rowa            ; the new last row cleared (the old top row: kept first) [902]
            IF asm_1_323_n_CN_SB		; Hyp.cls 903
            push hl		; Hyp.cls 904
            call asm_1_323_n_cn_hput		; Hyp.cls 905
            pop hl		; Hyp.cls 906
            ENDIF		; Hyp.cls 907
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 908
            ld b, a		; Hyp.cls 909
asm_1_323_n_cn_sc_cl:		; Hyp.cls 910
            ld (hl), ' '		; Hyp.cls 911
            inc hl		; Hyp.cls 912
            djnz asm_1_323_n_cn_sc_cl		; Hyp.cls 913
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 914
            or a		; Hyp.cls 915
            ret z		; Hyp.cls 916
    IFDEF NTC_MSXDOS		; Hyp.cls 917
            ld a, (var_hyp_sco)           ; MSX: the screen's top row (of the name table's 32) a row on - the [918]
            inc a                   ; V9938's vertical scroll (R#23) -, the new last row cleared [919]
            and 31		; Hyp.cls 920
            ld (var_hyp_sco), a		; Hyp.cls 921
            call asm_1_323_n_cn_crtc		; Hyp.cls 922
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 923
            dec a		; Hyp.cls 924
            ld e, a		; Hyp.cls 925
            jp asm_1_323_n_cn_sc_clr		; Hyp.cls 926
    ENDIF		; Hyp.cls 927
            ld hl, (var_hyp_sco)          ; the screen: its start a row on (R12, R13), the new last row [928]
            ld de, (var_hyp_scc)          ; cleared, the status strip again (it went off the top) [929]
            add hl, de		; Hyp.cls 930
            ld a, h		; Hyp.cls 931
            and #07		; Hyp.cls 932
            ld h, a		; Hyp.cls 933
            ld (var_hyp_sco), hl		; Hyp.cls 934
            call asm_1_323_n_cn_crtc		; Hyp.cls 935
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 936
            dec a		; Hyp.cls 937
            ld e, a		; Hyp.cls 938
asm_1_323_n_cn_sc_clr:                          ; E = a screen row: cleared, then the status strip again [939]
    IFDEF NTC_MSXDOS		; Hyp.cls 940
            ld a, e                 ; MSX: that row, and the rows under the console down to the [941]
            call msx_vclrow         ; screen's last (26: TEXT 2's 26.5) - the scroll brings old [942]
            ld a, (asm_1_323_n_cn_r)            ; rows of the name table's ring in there [943]
asm_1_323_n_cn_sc_ms:		; Hyp.cls 944
            cp 27		; Hyp.cls 945
            jp nc, asm_1_323_n_cn_strip		; Hyp.cls 946
            push af		; Hyp.cls 947
            call msx_vclrow		; Hyp.cls 948
            pop af		; Hyp.cls 949
            inc a		; Hyp.cls 950
            jr asm_1_323_n_cn_sc_ms		; Hyp.cls 951
    ENDIF		; Hyp.cls 952
            ld d, 0		; Hyp.cls 953
            call asm_1_323_n_cn_scr		; Hyp.cls 954
            ld b, 8		; Hyp.cls 955
asm_1_323_n_cn_sc_ln:		; Hyp.cls 956
            push bc		; Hyp.cls 957
            push hl		; Hyp.cls 958
            ld a, (var_hyp_scc)		; Hyp.cls 959
            ld b, a		; Hyp.cls 960
asm_1_323_n_cn_sc_b:		; Hyp.cls 961
            ld (hl), 0		; Hyp.cls 962
            call asm_1_323_n_cn_next		; Hyp.cls 963
            djnz asm_1_323_n_cn_sc_b		; Hyp.cls 964
            pop hl		; Hyp.cls 965
            ld a, h		; Hyp.cls 966
            add a, 8		; Hyp.cls 967
            ld h, a		; Hyp.cls 968
            pop bc		; Hyp.cls 969
            djnz asm_1_323_n_cn_sc_ln		; Hyp.cls 970
            jp asm_1_323_n_cn_strip		; Hyp.cls 971

; ESC I (reverse line feed): the row before, or on the top row the page (and the screen) scroll
; back: the ring's top row a row back, the new top row cleared; on the screen its start a row
; back (R12, R13) and the new top row cleared - the line feed's scroll the other way
asm_1_323_n_cn_rev:		; Hyp.cls 976
            ld a, (#7683)		; Hyp.cls 977
            or a		; Hyp.cls 978
            jr z, asm_1_323_n_cn_rv_sc		; Hyp.cls 979
            dec a		; Hyp.cls 980
            ld (#7683), a		; Hyp.cls 981
            ret		; Hyp.cls 982
asm_1_323_n_cn_rv_sc:		; Hyp.cls 983
            ld a, (#7684)		; Hyp.cls 984
            or a		; Hyp.cls 985
            jr nz, asm_1_323_n_cn_rv_top		; Hyp.cls 986
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 987
asm_1_323_n_cn_rv_top:		; Hyp.cls 988
            dec a		; Hyp.cls 989
            ld (#7684), a		; Hyp.cls 990
            xor a		; Hyp.cls 991
            call asm_1_323_n_cn_rowa            ; (row 0 of the page now) [992]
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 993
            ld b, a		; Hyp.cls 994
asm_1_323_n_cn_rv_cl:		; Hyp.cls 995
            ld (hl), ' '		; Hyp.cls 996
            inc hl		; Hyp.cls 997
            djnz asm_1_323_n_cn_rv_cl		; Hyp.cls 998
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 999
            or a		; Hyp.cls 1000
            ret z		; Hyp.cls 1001
    IFDEF NTC_MSXDOS		; Hyp.cls 1002
            ld a, (var_hyp_sco)           ; MSX: the top row a row back (R#23), the new top row cleared [1003]
            dec a		; Hyp.cls 1004
            and 31		; Hyp.cls 1005
            ld (var_hyp_sco), a		; Hyp.cls 1006
            call asm_1_323_n_cn_crtc		; Hyp.cls 1007
            ld e, 0		; Hyp.cls 1008
            jp asm_1_323_n_cn_sc_clr		; Hyp.cls 1009
    ENDIF		; Hyp.cls 1010
            ld hl, (var_hyp_sco)		; Hyp.cls 1011
            ld de, (var_hyp_scc)		; Hyp.cls 1012
            or a		; Hyp.cls 1013
            sbc hl, de		; Hyp.cls 1014
            ld a, h		; Hyp.cls 1015
            and #07		; Hyp.cls 1016
            ld h, a		; Hyp.cls 1017
            ld (var_hyp_sco), hl		; Hyp.cls 1018
            call asm_1_323_n_cn_crtc		; Hyp.cls 1019
            ld e, 0		; Hyp.cls 1020
            jp asm_1_323_n_cn_sc_clr		; Hyp.cls 1021

; ESC K the row from the cursor on cleared, J the rest of the page too, l the whole row, o the
; row up to the cursor, d the page up to it; M the cursor's row deleted (those below up a row, a
; blank one at the end), L a blank one put in (those below down, the last gone) - the column 0.
; The page changed first, then its rows drawn again on the screen when in front
asm_1_323_n_cn_eol:		; Hyp.cls 1027
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1028
            ld hl, #7682		; Hyp.cls 1029
            sub (hl)		; Hyp.cls 1030
            ld b, a		; Hyp.cls 1031
            ld d, (hl)		; Hyp.cls 1032
            ld a, (#7683)		; Hyp.cls 1033
            ld e, a		; Hyp.cls 1034
            jp asm_1_323_n_cn_wipen		; Hyp.cls 1035
asm_1_323_n_cn_eos:		; Hyp.cls 1036
            call asm_1_323_n_cn_eol		; Hyp.cls 1037
            ld a, (#7683)		; Hyp.cls 1038
asm_1_323_n_cn_eos_lp:		; Hyp.cls 1039
            inc a		; Hyp.cls 1040
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 1041
            cp (hl)		; Hyp.cls 1042
            ret nc		; Hyp.cls 1043
            push af		; Hyp.cls 1044
            ld e, a		; Hyp.cls 1045
            call asm_1_323_n_cn_wrow		; Hyp.cls 1046
            pop af		; Hyp.cls 1047
            jr asm_1_323_n_cn_eos_lp		; Hyp.cls 1048
asm_1_323_n_cn_eln:		; Hyp.cls 1049
            ld a, (#7683)		; Hyp.cls 1050
            ld e, a		; Hyp.cls 1051
            jp asm_1_323_n_cn_wrow		; Hyp.cls 1052
asm_1_323_n_cn_sol:		; Hyp.cls 1053
            ld a, (#7682)		; Hyp.cls 1054
            inc a		; Hyp.cls 1055
            ld b, a		; Hyp.cls 1056
            ld d, 0		; Hyp.cls 1057
            ld a, (#7683)		; Hyp.cls 1058
            ld e, a		; Hyp.cls 1059
            jp asm_1_323_n_cn_wipen		; Hyp.cls 1060
asm_1_323_n_cn_sos:		; Hyp.cls 1061
            call asm_1_323_n_cn_sol		; Hyp.cls 1062
            ld a, (#7683)		; Hyp.cls 1063
asm_1_323_n_cn_sos_lp:		; Hyp.cls 1064
            or a		; Hyp.cls 1065
            ret z		; Hyp.cls 1066
            dec a		; Hyp.cls 1067
            push af		; Hyp.cls 1068
            ld e, a		; Hyp.cls 1069
            call asm_1_323_n_cn_wrow		; Hyp.cls 1070
            pop af		; Hyp.cls 1071
            jr asm_1_323_n_cn_sos_lp		; Hyp.cls 1072
asm_1_323_n_cn_dell:		; Hyp.cls 1073
            xor a		; Hyp.cls 1074
            ld (#7682), a		; Hyp.cls 1075
            ld a, (#7683)		; Hyp.cls 1076
            ld b, a                 ; B: the row filled from the one below [1077]
asm_1_323_n_cn_dl_lp:		; Hyp.cls 1078
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1079
            dec a		; Hyp.cls 1080
            cp b		; Hyp.cls 1081
            jr z, asm_1_323_n_cn_dl_end		; Hyp.cls 1082
            ld c, b		; Hyp.cls 1083
            inc c		; Hyp.cls 1084
            ld a, b		; Hyp.cls 1085
            push bc		; Hyp.cls 1086
            call asm_1_323_n_cn_cpr		; Hyp.cls 1087
            pop bc		; Hyp.cls 1088
            inc b		; Hyp.cls 1089
            jr asm_1_323_n_cn_dl_lp		; Hyp.cls 1090
asm_1_323_n_cn_dl_end:		; Hyp.cls 1091
            ld e, b		; Hyp.cls 1092
            call asm_1_323_n_cn_wrow            ; the last row blank [1093]
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1094
            dec a		; Hyp.cls 1095
            ld c, a		; Hyp.cls 1096
            ld a, (#7683)		; Hyp.cls 1097
            jr asm_1_323_n_cn_redr		; Hyp.cls 1098
asm_1_323_n_cn_insl:		; Hyp.cls 1099
            xor a		; Hyp.cls 1100
            ld (#7682), a		; Hyp.cls 1101
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1102
            dec a		; Hyp.cls 1103
            ld b, a                 ; B: the row filled from the one above [1104]
asm_1_323_n_cn_il_lp:		; Hyp.cls 1105
            ld a, (#7683)		; Hyp.cls 1106
            cp b		; Hyp.cls 1107
            jr z, asm_1_323_n_cn_il_end		; Hyp.cls 1108
            ld c, b		; Hyp.cls 1109
            dec c		; Hyp.cls 1110
            ld a, b		; Hyp.cls 1111
            push bc		; Hyp.cls 1112
            call asm_1_323_n_cn_cpr		; Hyp.cls 1113
            pop bc		; Hyp.cls 1114
            dec b		; Hyp.cls 1115
            jr asm_1_323_n_cn_il_lp		; Hyp.cls 1116
asm_1_323_n_cn_il_end:		; Hyp.cls 1117
            ld e, b		; Hyp.cls 1118
            call asm_1_323_n_cn_wrow            ; the cursor's row blank [1119]
            ld a, (asm_1_323_n_cn_r)		; Hyp.cls 1120
            ld c, a		; Hyp.cls 1121
            ld a, (#7683)		; Hyp.cls 1122
            inc a		; Hyp.cls 1123
; cn_redr: rows A to C - 1 drawn again from the page
asm_1_323_n_cn_redr:		; Hyp.cls 1125
            cp c		; Hyp.cls 1126
            ret nc		; Hyp.cls 1127
            push af		; Hyp.cls 1128
            push bc		; Hyp.cls 1129
            ld e, a		; Hyp.cls 1130
            ld d, 0		; Hyp.cls 1131
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1132
            ld b, a		; Hyp.cls 1133
            call asm_1_323_n_cn_drwn		; Hyp.cls 1134
            pop bc		; Hyp.cls 1135
            pop af		; Hyp.cls 1136
            inc a		; Hyp.cls 1137
            jr asm_1_323_n_cn_redr		; Hyp.cls 1138
; cn_cpr: the page's row C copied to its row A
asm_1_323_n_cn_cpr:		; Hyp.cls 1140
            push af		; Hyp.cls 1141
            ld a, c		; Hyp.cls 1142
            call asm_1_323_n_cn_rowa		; Hyp.cls 1143
            pop af		; Hyp.cls 1144
            push hl		; Hyp.cls 1145
            call asm_1_323_n_cn_rowa		; Hyp.cls 1146
            ex de, hl		; Hyp.cls 1147
            pop hl		; Hyp.cls 1148
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1149
            ld c, a		; Hyp.cls 1150
            ld b, 0		; Hyp.cls 1151
            ldir		; Hyp.cls 1152
            ret		; Hyp.cls 1153
; cn_wrow: row E blank; cn_wipen: B characters of row E from column D blank (B > 0) - in the page,
; then drawn (cn_drwn: B characters of row E from column D, from the page, when in front)
asm_1_323_n_cn_wrow:		; Hyp.cls 1156
            ld d, 0		; Hyp.cls 1157
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1158
            ld b, a		; Hyp.cls 1159
asm_1_323_n_cn_wipen:		; Hyp.cls 1160
            push de		; Hyp.cls 1161
            push bc		; Hyp.cls 1162
            ld a, e		; Hyp.cls 1163
            call asm_1_323_n_cn_rowa		; Hyp.cls 1164
            pop bc		; Hyp.cls 1165
            pop de		; Hyp.cls 1166
            push bc		; Hyp.cls 1167
            ld a, l		; Hyp.cls 1168
            add a, d		; Hyp.cls 1169
            ld l, a		; Hyp.cls 1170
            jr nc, asm_1_323_n_cn_wn_lp		; Hyp.cls 1171
            inc h		; Hyp.cls 1172
asm_1_323_n_cn_wn_lp:		; Hyp.cls 1173
            ld (hl), ' '		; Hyp.cls 1174
            inc hl		; Hyp.cls 1175
            djnz asm_1_323_n_cn_wn_lp		; Hyp.cls 1176
            pop bc		; Hyp.cls 1177
asm_1_323_n_cn_drwn:		; Hyp.cls 1178
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1179
            or a		; Hyp.cls 1180
            ret z		; Hyp.cls 1181
            push de		; Hyp.cls 1182
            push bc		; Hyp.cls 1183
            ld a, e		; Hyp.cls 1184
            call asm_1_323_n_cn_rowa		; Hyp.cls 1185
            pop bc		; Hyp.cls 1186
            pop de		; Hyp.cls 1187
            ld a, l		; Hyp.cls 1188
            add a, d		; Hyp.cls 1189
            ld l, a		; Hyp.cls 1190
            jr nc, asm_1_323_n_cn_dw_p		; Hyp.cls 1191
            inc h		; Hyp.cls 1192
asm_1_323_n_cn_dw_p:                            ; the screen address worked out once, then stepped on (as [1193]
            push hl                 ; cn_print: a sum each character was a fifth of the time [1194]
            push bc                 ; a screen of text took - ESC K's) [1195]
            call asm_1_323_n_cn_scr		; Hyp.cls 1196
            pop bc		; Hyp.cls 1197
            pop de                  ; DE: the page's characters, HL the screen [1198]
asm_1_323_n_cn_dw_lp:		; Hyp.cls 1199
            ld a, (de)		; Hyp.cls 1200
            inc de		; Hyp.cls 1201
            push hl		; Hyp.cls 1202
            push de		; Hyp.cls 1203
            push bc		; Hyp.cls 1204
            call asm_1_323_n_cn_glyph8		; Hyp.cls 1205
            pop bc		; Hyp.cls 1206
            pop de		; Hyp.cls 1207
            pop hl		; Hyp.cls 1208
            call asm_1_323_n_cn_next		; Hyp.cls 1209
            djnz asm_1_323_n_cn_dw_lp		; Hyp.cls 1210
            ret		; Hyp.cls 1211

; ESC E: the page cleared, column, row and ring back to 0; the screen too if in front (written,
; not copied: the Library: ROM build may have the keyword ROM over it for reads)
asm_1_323_n_cn_clear:		; Hyp.cls 1215
            ld hl, #7700		; Hyp.cls 1216
            ld de, #7701		; Hyp.cls 1217
            ld (hl), ' '		; Hyp.cls 1218
            ld bc, 2047		; Hyp.cls 1219
            ldir		; Hyp.cls 1220
            xor a		; Hyp.cls 1221
            ld (#7682), a		; Hyp.cls 1222
            ld (#7683), a		; Hyp.cls 1223
            ld (#7684), a		; Hyp.cls 1224
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1225
            or a		; Hyp.cls 1226
            ret z		; Hyp.cls 1227
            ld hl, 0		; Hyp.cls 1228
            ld (var_hyp_sco), hl		; Hyp.cls 1229
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1230]
            call asm_1_323_n_cn_crtc		; Hyp.cls 1231
    IFDEF NTC_MSXDOS		; Hyp.cls 1232
            call msx_vclr           ; MSX: the name table all spaces (sco 0, R#23 0: above) [1233]
    ELSE		; Hyp.cls 1234
            xor a		; Hyp.cls 1235
            ld hl, #C000		; Hyp.cls 1236
            ld c, #40		; Hyp.cls 1237
asm_1_323_n_cn_cl_l:		; Hyp.cls 1238
            ld b, 0		; Hyp.cls 1239
asm_1_323_n_cn_cl_b:		; Hyp.cls 1240
            ld (hl), a		; Hyp.cls 1241
            inc hl		; Hyp.cls 1242
            djnz asm_1_323_n_cn_cl_b		; Hyp.cls 1243
            dec c		; Hyp.cls 1244
            jr nz, asm_1_323_n_cn_cl_l		; Hyp.cls 1245
    ENDIF		; Hyp.cls 1246
; cn_strip: MODE S (the screen wider than the console): the status strip's 4 characters (#F68A)
; at the top of the columns right of the console
asm_1_323_n_cn_strip:		; Hyp.cls 1249
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1250
            or a		; Hyp.cls 1251
            ret z		; Hyp.cls 1252
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1253
            ld d, a		; Hyp.cls 1254
            ld a, (var_hyp_scc)		; Hyp.cls 1255
            cp d		; Hyp.cls 1256
            ret z		; Hyp.cls 1257
            ret c		; Hyp.cls 1258
            ld e, 0		; Hyp.cls 1259
            ld hl, #768A		; Hyp.cls 1260
            ld b, 4		; Hyp.cls 1261
asm_1_323_n_cn_st_lp:		; Hyp.cls 1262
            ld a, (hl)		; Hyp.cls 1263
            push hl		; Hyp.cls 1264
            push de		; Hyp.cls 1265
            push bc		; Hyp.cls 1266
            call asm_1_323_n_cn_glyph		; Hyp.cls 1267
            pop bc		; Hyp.cls 1268
            pop de		; Hyp.cls 1269
            pop hl		; Hyp.cls 1270
            inc hl		; Hyp.cls 1271
            inc d		; Hyp.cls 1272
            djnz asm_1_323_n_cn_st_lp		; Hyp.cls 1273
            jp asm_1_323_n_cn_net                       ; then the network indicator, two rows down [1274]

; cn_net: the network indicator - the status strip's row 2 (row 1 left blank under [1]). 'N' when
; the network's up and idle; it blinks N / blank while there's traffic (nta, counted down by the
; 0.5s cursor-flash tick); the cell is left BLANK when the network's off, so nothing shows until a
; network is turned on (the screen is unchanged from before this feature). The cell is system-wide
; (not a slot's), so its state is in class vars (ntu / nta / ntb), reachable from the NET service
asm_1_323_n_cn_net:		; Hyp.cls 1281
            ld a, (asm_1_323_n_cn_front)		; Hyp.cls 1282
            or a		; Hyp.cls 1283
            ret z		; Hyp.cls 1284
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1285
            ld d, a		; Hyp.cls 1286
            ld a, (var_hyp_scc)		; Hyp.cls 1287
            cp d		; Hyp.cls 1288
            ret z		; Hyp.cls 1289
            ret c		; Hyp.cls 1290
            ld hl, asm_1_323_n_cn_nblk                  ; the network's off: a blank cell (nothing shown) [1291]
            ld a, (var_hyp_ntu)		; Hyp.cls 1292
            or a		; Hyp.cls 1293
            jr z, asm_1_323_n_cn_net_draw		; Hyp.cls 1294
            ld a, (var_hyp_nta)                   ; up: steady 'N', or blank on the odd blink while busy [1295]
            or a		; Hyp.cls 1296
            ld a, 78		; Hyp.cls 1297
            jr z, asm_1_323_n_cn_net_put		; Hyp.cls 1298
            ld a, (var_hyp_ntb)		; Hyp.cls 1299
            and 1		; Hyp.cls 1300
            ld a, 78		; Hyp.cls 1301
            jr z, asm_1_323_n_cn_net_put		; Hyp.cls 1302
            ld a, 32		; Hyp.cls 1303
asm_1_323_n_cn_net_put:		; Hyp.cls 1304
            ld (asm_1_323_n_cn_nbuf + 1), a		; Hyp.cls 1305
            ld hl, asm_1_323_n_cn_nbuf		; Hyp.cls 1306
asm_1_323_n_cn_net_draw:		; Hyp.cls 1307
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1308
            ld d, a                         ; the first strip column [1309]
            ld e, 2                         ; row 2 (row 1 blank, under [1] at row 0) [1310]
            ld b, 4		; Hyp.cls 1311
asm_1_323_n_cn_net_lp:		; Hyp.cls 1312
            ld a, (hl)		; Hyp.cls 1313
            push hl		; Hyp.cls 1314
            push de		; Hyp.cls 1315
            push bc		; Hyp.cls 1316
            call asm_1_323_n_cn_glyph		; Hyp.cls 1317
            pop bc		; Hyp.cls 1318
            pop de		; Hyp.cls 1319
            pop hl		; Hyp.cls 1320
            inc hl		; Hyp.cls 1321
            inc d		; Hyp.cls 1322
            djnz asm_1_323_n_cn_net_lp		; Hyp.cls 1323
            ret		; Hyp.cls 1324
asm_1_323_n_cn_nbuf:    db 91, 78, 93, 32               ; "[N] " when up; +1 overwritten with N / blank (blink) [1325]
asm_1_323_n_cn_nblk:    db 32, 32, 32, 32               ; a blank cell (network off: nothing shown) [1326]

; cn_crtc: the screen's start (sco, bytes) to the CRTC: R12 = #30 + its words' high 2 bits, R13
; the low 8 (#C000, MA10 / MA11 clear: kept within 2K, never the carry into the next 16K)
asm_1_323_n_cn_crtc:		; Hyp.cls 1330
    IFDEF NTC_MSXDOS		; Hyp.cls 1331
            jp msx_vr23             ; MSX: R#23 = the top row * 8 [1332]
    ENDIF		; Hyp.cls 1333
            ld hl, (var_hyp_sco)		; Hyp.cls 1334
            srl h		; Hyp.cls 1335
            rr l		; Hyp.cls 1336
            ld a, h		; Hyp.cls 1337
            and 3		; Hyp.cls 1338
            or #30		; Hyp.cls 1339
            ld bc, #BC0C		; Hyp.cls 1340
            out (c), c		; Hyp.cls 1341
            inc b		; Hyp.cls 1342
            out (c), a		; Hyp.cls 1343
            ld bc, #BC0D		; Hyp.cls 1344
            out (c), c		; Hyp.cls 1345
            inc b		; Hyp.cls 1346
            out (c), l		; Hyp.cls 1347
            ret		; Hyp.cls 1348

; cn_rowa: A = row of the screen -> HL = its row in the page ring (#7700 + ((top + A) mod rows)
; * columns)
asm_1_323_n_cn_rowa:		; Hyp.cls 1352
            ld hl, #7684		; Hyp.cls 1353
            add a, (hl)		; Hyp.cls 1354
            ld hl, asm_1_323_n_cn_r		; Hyp.cls 1355
            cp (hl)		; Hyp.cls 1356
            jr c, asm_1_323_n_cn_ra_in		; Hyp.cls 1357
            sub (hl)		; Hyp.cls 1358
asm_1_323_n_cn_ra_in:		; Hyp.cls 1359
            ld e, a		; Hyp.cls 1360
            ld a, (asm_1_323_n_cn_c)		; Hyp.cls 1361
            call asm_1_323_n_cn_mul		; Hyp.cls 1362
            ld de, #7700		; Hyp.cls 1363
            add hl, de		; Hyp.cls 1364
            ret		; Hyp.cls 1365

; cn_mul: HL = A * E (BC kept; D = 0 after)
asm_1_323_n_cn_mul:		; Hyp.cls 1368
            push bc		; Hyp.cls 1369
            ld hl, 0		; Hyp.cls 1370
            ld d, 0		; Hyp.cls 1371
            ld b, 8		; Hyp.cls 1372
asm_1_323_n_cn_mu_lp:		; Hyp.cls 1373
            add hl, hl		; Hyp.cls 1374
            rlca		; Hyp.cls 1375
            jr nc, asm_1_323_n_cn_mu_n		; Hyp.cls 1376
            add hl, de		; Hyp.cls 1377
asm_1_323_n_cn_mu_n:		; Hyp.cls 1378
            djnz asm_1_323_n_cn_mu_lp		; Hyp.cls 1379
            pop bc		; Hyp.cls 1380
            ret		; Hyp.cls 1381

; cn_next: HL = the next screen byte: + 1 within its 2K line block (BC kept)
asm_1_323_n_cn_next:		; Hyp.cls 1384
    IFDEF NTC_MSXDOS		; Hyp.cls 1385
            inc l                   ; ZX Next: the tilemap is linear - plain 16-bit increment [1386]
            ret nz		; Hyp.cls 1387
            inc h		; Hyp.cls 1388
            ret		; Hyp.cls 1389
    ENDIF		; Hyp.cls 1390
            inc l		; Hyp.cls 1391
            ret nz		; Hyp.cls 1392
            ld a, h		; Hyp.cls 1393
            inc a		; Hyp.cls 1394
            and #07		; Hyp.cls 1395
            push bc		; Hyp.cls 1396
            ld c, a		; Hyp.cls 1397
            ld a, h		; Hyp.cls 1398
            and #F8		; Hyp.cls 1399
            or c		; Hyp.cls 1400
            ld h, a		; Hyp.cls 1401
            pop bc		; Hyp.cls 1402
            ret		; Hyp.cls 1403

; cn_glyph: A = character, D = column, E = row: drawn (cn_show)
asm_1_323_n_cn_glyph:		; Hyp.cls 1406
            push af		; Hyp.cls 1407
            call asm_1_323_n_cn_scr		; Hyp.cls 1408
            pop af		; Hyp.cls 1409
; cn_glyph8: A = character, HL = its screen address: its 8 bytes into screen memory (mode 2, pen
; 1 on paper 0), one per pixel line (#800 apart; unrolled)
asm_1_323_n_cn_glyph8:		; Hyp.cls 1412
    IFDEF NTC_MSXDOS		; Hyp.cls 1413
            ld c, a                 ; (the V9990: H the ring's row, L the column - V9.cls) [1414]
            ld a, (v9_on)		; Hyp.cls 1415
            or a		; Hyp.cls 1416
            ld a, c		; Hyp.cls 1417
            jp nz, v9_cell		; Hyp.cls 1418
            ; MSX: the character into its cell of the name table (HL: cn_scr's VRAM address)
            ld a, l		; Hyp.cls 1420
            out (#99), a		; Hyp.cls 1421
            ld a, h		; Hyp.cls 1422
            or #40		; Hyp.cls 1423
            out (#99), a		; Hyp.cls 1424
            ld a, c		; Hyp.cls 1425
            out (#98), a		; Hyp.cls 1426
            ret		; Hyp.cls 1427
    ENDIF		; Hyp.cls 1428
            sub 32		; Hyp.cls 1429
            cp 96		; Hyp.cls 1430
            jr c, asm_1_323_n_cn_gl_ok		; Hyp.cls 1431
            ld a, '?' - 32		; Hyp.cls 1432
asm_1_323_n_cn_gl_ok:		; Hyp.cls 1433
            push hl		; Hyp.cls 1434
            ld l, a		; Hyp.cls 1435
            ld h, 0		; Hyp.cls 1436
            add hl, hl		; Hyp.cls 1437
            add hl, hl		; Hyp.cls 1438
            add hl, hl		; Hyp.cls 1439
            ld de, 62208 - #8000   ; (the bank's page 3 in the window: FONT - #C000 + #4000) [1440]
            add hl, de		; Hyp.cls 1441
            ex de, hl               ; DE = its matrix [1442]
            pop hl		; Hyp.cls 1443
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
            inc de		; Hyp.cls 1470
            ld a, h		; Hyp.cls 1471
            add a, 8		; Hyp.cls 1472
            ld h, a		; Hyp.cls 1473
            ld a, (de)		; Hyp.cls 1474
            ld (hl), a		; Hyp.cls 1475
            inc de		; Hyp.cls 1476
            ld a, h		; Hyp.cls 1477
            add a, 8		; Hyp.cls 1478
            ld h, a		; Hyp.cls 1479
            ld a, (de)		; Hyp.cls 1480
            ld (hl), a		; Hyp.cls 1481
            inc de		; Hyp.cls 1482
            ld a, h		; Hyp.cls 1483
            add a, 8		; Hyp.cls 1484
            ld h, a		; Hyp.cls 1485
            ld a, (de)		; Hyp.cls 1486
            ld (hl), a		; Hyp.cls 1487
            ret		; Hyp.cls 1488
; cn_scr: D = column, E = row -> HL = the screen address: the screen's start (sco) + row *
; columns (scc) + column, within each 2K line block, at #C000
asm_1_323_n_cn_scr:		; Hyp.cls 1491
    IFDEF NTC_MSXDOS		; Hyp.cls 1492
            ld a, e                 ; MSX: the name table's row (the top row sco on, of 32) * 80 + [1493]
            push de                 ; the column (80 a row whatever the console's width) [1494]
            call msx_vrow		; Hyp.cls 1495
            pop de		; Hyp.cls 1496
            ld c, d		; Hyp.cls 1497
            ld b, 0		; Hyp.cls 1498
            add hl, bc		; Hyp.cls 1499
            ret		; Hyp.cls 1500
    ENDIF		; Hyp.cls 1501
            push de		; Hyp.cls 1502
            ld a, (var_hyp_scc)		; Hyp.cls 1503
            call asm_1_323_n_cn_mul		; Hyp.cls 1504
            pop de		; Hyp.cls 1505
            ld c, d		; Hyp.cls 1506
            ld b, 0		; Hyp.cls 1507
            add hl, bc		; Hyp.cls 1508
    IFDEF NTC_MSXDOS		; Hyp.cls 1509
            ret                     ; (MSX: not reached - cn_scr's own above) [1510]
    ENDIF		; Hyp.cls 1511
            ld bc, (var_hyp_sco)		; Hyp.cls 1512
            add hl, bc		; Hyp.cls 1513
            ld a, h		; Hyp.cls 1514
            and #07		; Hyp.cls 1515
            or #C0		; Hyp.cls 1516
            ld h, a		; Hyp.cls 1517
            ret		; Hyp.cls 1518
asm_1_323_n_cn_cuxor:                           ; the cursor's underline XORed at cn_ca, on <-> off [1519]
    IFDEF NTC_MSXDOS		; Hyp.cls 1520
            ld hl, (asm_1_323_n_cn_ca)          ; MSX: the cell - on: the character there kept (cn_cuch), an [1521]
            ld a, (var_hyp_ccu)           ; underline shown; off: the character back [1522]
            xor 1		; Hyp.cls 1523
            ld (var_hyp_ccu), a		; Hyp.cls 1524
            ld a, (v9_on)           ; (the V9990: the underline XORed - on and off the same) [1525]
            or a		; Hyp.cls 1526
            jp nz, v9_xcur		; Hyp.cls 1527
            ld a, (var_hyp_ccu)		; Hyp.cls 1528
            or a		; Hyp.cls 1529
            jr z, asm_1_323_n_cn_cuoff		; Hyp.cls 1530
            ld a, l		; Hyp.cls 1531
            out (#99), a		; Hyp.cls 1532
            ld a, h		; Hyp.cls 1533
            and #3F		; Hyp.cls 1534
            out (#99), a		; Hyp.cls 1535
            nop		; Hyp.cls 1536
            in a, (#98)		; Hyp.cls 1537
            ld (asm_1_323_n_cn_cuch), a		; Hyp.cls 1538
            ld a, '_'		; Hyp.cls 1539
            jp asm_1_323_n_cn_glyph8		; Hyp.cls 1540
asm_1_323_n_cn_cuoff:   ld a, (asm_1_323_n_cn_cuch)		; Hyp.cls 1541
            jp asm_1_323_n_cn_glyph8		; Hyp.cls 1542
asm_1_323_n_cn_cuch:    db ' '		; Hyp.cls 1543
; ---- the MSX's screen: TEXT 2 (80 columns) on the V9938, its name table at #0000 a ring of 32
; rows (2560 bytes), the screen's top row sco of them (R#23 = sco * 8: the vertical scroll), 26.5
; rows shown (the blink table at #0A00, out of the ring's way). Interrupts off throughout (the
; BIOS's handler reads the status: a half set address lost)
@msx_vrow:                          ; A = a screen row -> HL = its name table address. BC kept [1548]
            ld hl, var_hyp_sco		; Hyp.cls 1549
            add a, (hl)		; Hyp.cls 1550
            and 31		; Hyp.cls 1551
            ld l, a		; Hyp.cls 1552
            ld a, (v9_on)           ; (the V9990: H = the ring's row, L = 0 - the column added on) [1553]
            or a		; Hyp.cls 1554
            jr z, asm_1_323_n_msx_vr_v		; Hyp.cls 1555
            ld h, l		; Hyp.cls 1556
            ld l, 0		; Hyp.cls 1557
            ret		; Hyp.cls 1558
asm_1_323_n_msx_vr_v:		; Hyp.cls 1559
            ld h, 0		; Hyp.cls 1560
            add hl, hl		; Hyp.cls 1561
            add hl, hl		; Hyp.cls 1562
            add hl, hl		; Hyp.cls 1563
            add hl, hl              ; * 16 [1564]
            ld e, l		; Hyp.cls 1565
            ld d, h		; Hyp.cls 1566
            add hl, hl		; Hyp.cls 1567
            add hl, hl              ; * 64 [1568]
            add hl, de              ; * 80 [1569]
            ret		; Hyp.cls 1570
@msx_vwa:                           ; the VDP's address for writing = HL. A used [1571]
            ld a, l		; Hyp.cls 1572
            out (#99), a		; Hyp.cls 1573
            ld a, h		; Hyp.cls 1574
            and #3F		; Hyp.cls 1575
            or #40		; Hyp.cls 1576
            out (#99), a		; Hyp.cls 1577
            ret		; Hyp.cls 1578
@msx_vclrow:                        ; A = a screen row: all spaces. BC, DE, HL used [1579]
            ld e, a		; Hyp.cls 1580
            ld a, (v9_on)		; Hyp.cls 1581
            or a		; Hyp.cls 1582
            ld a, e		; Hyp.cls 1583
            jr z, asm_1_323_n_msx_vcr_v		; Hyp.cls 1584
            ld hl, var_hyp_sco            ; (the V9990: the ring's row cleared) [1585]
            add a, (hl)		; Hyp.cls 1586
            jp v9_clrow		; Hyp.cls 1587
asm_1_323_n_msx_vcr_v:		; Hyp.cls 1588
            call msx_vrow		; Hyp.cls 1589
            call msx_vwa		; Hyp.cls 1590
            ld b, 80		; Hyp.cls 1591
            ld a, ' '		; Hyp.cls 1592
asm_1_323_n_msx_vcr_lp:		; Hyp.cls 1593
            out (#98), a		; Hyp.cls 1594
            djnz asm_1_323_n_msx_vcr_lp		; Hyp.cls 1595
            ret		; Hyp.cls 1596
@msx_vclr:                          ; the whole name table spaces (sco, R#23 as they are) [1597]
            ld a, (v9_on)		; Hyp.cls 1598
            or a		; Hyp.cls 1599
            jp nz, v9_clrall        ; (the V9990: its ring) [1600]
            ld hl, 0		; Hyp.cls 1601
            call msx_vwa		; Hyp.cls 1602
            ld bc, 10               ; 2560: B 0 (256), C 10 [1603]
            ld a, ' '		; Hyp.cls 1604
asm_1_323_n_msx_vcl_lp:		; Hyp.cls 1605
            out (#98), a		; Hyp.cls 1606
            djnz asm_1_323_n_msx_vcl_lp		; Hyp.cls 1607
            dec c		; Hyp.cls 1608
            jr nz, asm_1_323_n_msx_vcl_lp		; Hyp.cls 1609
            ret		; Hyp.cls 1610
; msx_t300 - HL = the clock at 300 a second, as the CPC's (the kernel's, the services'): JIFFY
; (the frames) * 6 at 50 Hz, * 5 at 60 (R#9's PAL bit, as the BIOS keeps it), + a tick for each
; look within the frame (up to its last: never past the next frame's first). DE used
@msx_t300:		; Hyp.cls 1614
            ld hl, (#FC9E)		; Hyp.cls 1615
            ld de, (asm_1_323_n_msx_tj)		; Hyp.cls 1616
            ld (asm_1_323_n_msx_tj), hl		; Hyp.cls 1617
            or a		; Hyp.cls 1618
            sbc hl, de		; Hyp.cls 1619
            add hl, de		; Hyp.cls 1620
            ld a, 0		; Hyp.cls 1621
            jr nz, asm_1_323_n_msx_t3_new       ; (a new frame: its first tick) [1622]
            ld a, (asm_1_323_n_msx_ts)		; Hyp.cls 1623
            inc a		; Hyp.cls 1624
asm_1_323_n_msx_t3_new:		; Hyp.cls 1625
            ld e, l		; Hyp.cls 1626
            ld d, h		; Hyp.cls 1627
            add hl, hl		; Hyp.cls 1628
            add hl, hl		; Hyp.cls 1629
            add hl, de              ; * 5 [1630]
            ld e, a		; Hyp.cls 1631
            ld a, (#FFE8)		; Hyp.cls 1632
            and 2		; Hyp.cls 1633
            jr z, asm_1_323_n_msx_t3_60		; Hyp.cls 1634
            add hl, de              ; * 6 (50 Hz) [1635]
            ld a, e		; Hyp.cls 1636
            cp 6		; Hyp.cls 1637
            jr asm_1_323_n_msx_t3_sub		; Hyp.cls 1638
asm_1_323_n_msx_t3_60:		; Hyp.cls 1639
            ld a, e		; Hyp.cls 1640
            cp 5		; Hyp.cls 1641
asm_1_323_n_msx_t3_sub:		; Hyp.cls 1642
            jr c, asm_1_323_n_msx_t3_ok		; Hyp.cls 1643
            dec e                   ; (no further than the frame's last tick) [1644]
asm_1_323_n_msx_t3_ok:		; Hyp.cls 1645
            ld a, e		; Hyp.cls 1646
            ld (asm_1_323_n_msx_ts), a		; Hyp.cls 1647
            ld d, 0		; Hyp.cls 1648
            add hl, de              ; + the ticks seen within the frame [1649]
            ret		; Hyp.cls 1650
asm_1_323_n_msx_tj:     dw 0                    ; JIFFY when msx_t300 looked last [1651]
asm_1_323_n_msx_ts:     db 0                    ; the ticks given within that frame (0 - 5): each look moves the [1652]
                                    ; clock on one, so a slot asleep for a tick (the kernel's wk) runs
                                    ; again at its next pass, not a frame later
@msx_vr23:                          ; R#23 = sco * 8 [1655]
            ld a, (v9_on)		; Hyp.cls 1656
            or a		; Hyp.cls 1657
            ld a, (var_hyp_sco)		; Hyp.cls 1658
            jp nz, v9_top           ; (the V9990: its scroll) [1659]
            add a, a		; Hyp.cls 1660
            add a, a		; Hyp.cls 1661
            add a, a		; Hyp.cls 1662
            out (#99), a		; Hyp.cls 1663
            ld a, #80 + 23		; Hyp.cls 1664
            out (#99), a		; Hyp.cls 1665
            ret		; Hyp.cls 1666
    ENDIF		; Hyp.cls 1667
            ld hl, (asm_1_323_n_cn_ca)		; Hyp.cls 1668
            ld a, (hl)		; Hyp.cls 1669
            cpl		; Hyp.cls 1670
            ld (hl), a		; Hyp.cls 1671
            ld a, (var_hyp_ccu)		; Hyp.cls 1672
            xor 1		; Hyp.cls 1673
            ld (var_hyp_ccu), a		; Hyp.cls 1674
            ret		; Hyp.cls 1675
asm_1_323_n_cn_was:     db 0		; Hyp.cls 1676
asm_1_323_n_cn_ca:      dw 0		; Hyp.cls 1677
asm_1_323_n_cn_front:   db 0		; Hyp.cls 1678
asm_1_323_n_cn_c:       db 80                   ; the slot's columns, rows [1679]
asm_1_323_n_cn_r:       db 25		; Hyp.cls 1680
asm_1_323_n_cn_pv:      db 0                    ; cn_pp / cn_sp valid (0: the cursor moved) [1681]
asm_1_323_n_cn_pp:      dw 0                    ; the page byte for the next character [1682]
asm_1_323_n_cn_sp:      dw 0                    ; its screen address [1683]
asm_1_323_n_cn_left:    dw 0		; Hyp.cls 1684
asm_1_323_n_cn_ptr:     dw 0		; Hyp.cls 1685
            IF asm_1_323_n_CN_SB		; Hyp.cls 1686
asm_1_323_n_cn_pg:      dw 0                    ; the slot's page 3 setting (pg) [1687]
asm_1_323_n_cn_h1:      dw 0                    ; cn_hcp: from (its setting, address), to, 8-byte runs left [1688]
asm_1_323_n_cn_hs:      dw 0		; Hyp.cls 1689
asm_1_323_n_cn_h2:      dw 0		; Hyp.cls 1690
asm_1_323_n_cn_hd:      dw 0		; Hyp.cls 1691
asm_1_323_n_cn_hn:      db 0		; Hyp.cls 1692
            ENDIF		; Hyp.cls 1693
asm_1_323_n_cn_end:		; Hyp.cls 1694
			ret			; end of #asm

asm_1_1702_n:		; #asm, Hyp.cls line 1702 (normal)
    IFDEF NTC_MSXDOS		; Hyp.cls 1703
            ; MSX: straight into the name table, row, col on (msx_vrow: the scroll's top row)
            ld (var_hyp_hsp), sp		; Hyp.cls 1705
            ld sp, (ntc_csp)		; Hyp.cls 1706
            ld a, (var_hyp_say_n)		; Hyp.cls 1707
            or a		; Hyp.cls 1708
            jr z, asm_1_1702_n_sy_zdone		; Hyp.cls 1709
            ld b, a		; Hyp.cls 1710
            ld a, (var_hyp_say_row)		; Hyp.cls 1711
            call msx_vrow		; Hyp.cls 1712
            ld a, (var_hyp_say_col)		; Hyp.cls 1713
            ld e, a		; Hyp.cls 1714
            ld d, 0		; Hyp.cls 1715
            add hl, de		; Hyp.cls 1716
            ld a, (v9_on)		; Hyp.cls 1717
            or a		; Hyp.cls 1718
            jr nz, asm_1_1702_n_sy_v9		; Hyp.cls 1719
            call msx_vwa		; Hyp.cls 1720
            ld hl, (var_hyp_say_p)		; Hyp.cls 1721
            ld a, (var_hyp_say_col)		; Hyp.cls 1722
            ld c, a		; Hyp.cls 1723
asm_1_1702_n_sy_zlp:		; Hyp.cls 1724
            ld a, c		; Hyp.cls 1725
            cp 80		; Hyp.cls 1726
            jr nc, asm_1_1702_n_sy_zdone		; Hyp.cls 1727
            ld a, (hl)		; Hyp.cls 1728
            out (#98), a		; Hyp.cls 1729
            inc hl		; Hyp.cls 1730
            inc c		; Hyp.cls 1731
            djnz asm_1_1702_n_sy_zlp		; Hyp.cls 1732
asm_1_1702_n_sy_zdone:		; Hyp.cls 1733
            ld sp, (var_hyp_hsp)		; Hyp.cls 1734
            jp asm_1_1702_n_sy_end		; Hyp.cls 1735
asm_1_1702_n_sy_v9:                              ; the V9990: a cell at a time (H the ring's row, L the column) [1736]
            ex de, hl		; Hyp.cls 1737
            ld hl, (var_hyp_say_p)		; Hyp.cls 1738
asm_1_1702_n_sy_v9lp:		; Hyp.cls 1739
            ld a, e		; Hyp.cls 1740
            cp 80		; Hyp.cls 1741
            jr nc, asm_1_1702_n_sy_zdone		; Hyp.cls 1742
            ld a, (hl)		; Hyp.cls 1743
            inc hl		; Hyp.cls 1744
            push hl		; Hyp.cls 1745
            push de		; Hyp.cls 1746
            push bc		; Hyp.cls 1747
            ex de, hl		; Hyp.cls 1748
            call v9_cell		; Hyp.cls 1749
            pop bc		; Hyp.cls 1750
            pop de		; Hyp.cls 1751
            pop hl		; Hyp.cls 1752
            inc e		; Hyp.cls 1753
            djnz asm_1_1702_n_sy_v9lp		; Hyp.cls 1754
            jr asm_1_1702_n_sy_zdone		; Hyp.cls 1755
    ENDIF		; Hyp.cls 1756
            ld (var_hyp_hsp), sp		; Hyp.cls 1757
            ld sp, (ntc_csp)		; Hyp.cls 1758
            ld bc, (var_hyp_hps)          ; the hypervisor's page in the window: the font [1759]
            out (c), c		; Hyp.cls 1760
            ld hl, (var_hyp_sco)          ; the screen's start (TOP is shown in MODE 2: 80 columns) [1761]
            ld (asm_1_1702_n_sy_off), hl		; Hyp.cls 1762
            ld hl, (var_hyp_say_p)		; Hyp.cls 1763
            ld a, (var_hyp_say_n)		; Hyp.cls 1764
            ld b, a		; Hyp.cls 1765
            ld a, (var_hyp_say_col)		; Hyp.cls 1766
            ld d, a		; Hyp.cls 1767
            ld a, (var_hyp_say_row)		; Hyp.cls 1768
            ld e, a		; Hyp.cls 1769
            inc b		; Hyp.cls 1770
asm_1_1702_n_sy_lp:		; Hyp.cls 1771
            dec b		; Hyp.cls 1772
            jr z, asm_1_1702_n_sy_done		; Hyp.cls 1773
            ld a, d		; Hyp.cls 1774
            cp 80		; Hyp.cls 1775
            jr nc, asm_1_1702_n_sy_done		; Hyp.cls 1776
            ld a, (hl)		; Hyp.cls 1777
            inc hl		; Hyp.cls 1778
            push hl		; Hyp.cls 1779
            push bc		; Hyp.cls 1780
            push de		; Hyp.cls 1781
            sub 32                  ; the character's matrix [1782]
            cp 96		; Hyp.cls 1783
            jr c, asm_1_1702_n_sy_ok		; Hyp.cls 1784
            ld a, '?' - 32		; Hyp.cls 1785
asm_1_1702_n_sy_ok:		; Hyp.cls 1786
            ld l, a		; Hyp.cls 1787
            ld h, 0		; Hyp.cls 1788
            add hl, hl		; Hyp.cls 1789
            add hl, hl		; Hyp.cls 1790
            add hl, hl		; Hyp.cls 1791
            ld bc, #4000 + 4096  ; (the hypervisor's page in the window) [1792]
            add hl, bc		; Hyp.cls 1793
            push hl		; Hyp.cls 1794
            ld l, e                 ; its screen address: start + row * 80 + column, in 2K [1795]
            ld h, 0		; Hyp.cls 1796
            add hl, hl		; Hyp.cls 1797
            add hl, hl		; Hyp.cls 1798
            add hl, hl		; Hyp.cls 1799
            add hl, hl		; Hyp.cls 1800
            push hl		; Hyp.cls 1801
            add hl, hl		; Hyp.cls 1802
            add hl, hl		; Hyp.cls 1803
            pop bc		; Hyp.cls 1804
            add hl, bc		; Hyp.cls 1805
            ld c, d		; Hyp.cls 1806
            ld b, 0		; Hyp.cls 1807
            add hl, bc		; Hyp.cls 1808
            ld bc, (asm_1_1702_n_sy_off)		; Hyp.cls 1809
            add hl, bc		; Hyp.cls 1810
            ld a, h		; Hyp.cls 1811
            and #07		; Hyp.cls 1812
            or #C0		; Hyp.cls 1813
            ld h, a		; Hyp.cls 1814
            pop de		; Hyp.cls 1815
            ld b, 8		; Hyp.cls 1816
asm_1_1702_n_sy_ln:		; Hyp.cls 1817
            ld a, (de)		; Hyp.cls 1818
            ld (hl), a		; Hyp.cls 1819
            inc de		; Hyp.cls 1820
            ld a, h		; Hyp.cls 1821
            add a, 8		; Hyp.cls 1822
            ld h, a		; Hyp.cls 1823
            djnz asm_1_1702_n_sy_ln		; Hyp.cls 1824
            pop de		; Hyp.cls 1825
            pop bc		; Hyp.cls 1826
            pop hl		; Hyp.cls 1827
            inc d		; Hyp.cls 1828
            jr asm_1_1702_n_sy_lp		; Hyp.cls 1829
asm_1_1702_n_sy_done:		; Hyp.cls 1830
            ld bc, (ntc_rampt)		; Hyp.cls 1831
            out (c), c		; Hyp.cls 1832
            ld sp, (var_hyp_hsp)		; Hyp.cls 1833
            jr asm_1_1702_n_sy_end		; Hyp.cls 1834
asm_1_1702_n_sy_off:     dw 0		; Hyp.cls 1835
asm_1_1702_n_sy_end:		; Hyp.cls 1836
			ret			; end of #asm

asm_1_1850_n:		; #asm, Hyp.cls line 1850 (normal)
            ld (var_hyp_hsp), sp          ; (the real stack: SP is the thread) [1851]
            ld sp, (ntc_csp)		; Hyp.cls 1852
            xor a		; Hyp.cls 1853
            ld (var_hyp_ccu), a           ; (the screen cleared: no cursor on it) [1854]
            ld a, (var_hyp_scr_m)		; Hyp.cls 1855
            cp 6		; Hyp.cls 1856
            jr c, asm_1_1850_n_sm_ok		; Hyp.cls 1857
            xor a		; Hyp.cls 1858
asm_1_1850_n_sm_ok:		; Hyp.cls 1859
            ld l, a                 ; the mode's row of the table (6 bytes) [1860]
            add a, a		; Hyp.cls 1861
            add a, l		; Hyp.cls 1862
            add a, a		; Hyp.cls 1863
            ld e, a		; Hyp.cls 1864
            ld d, 0		; Hyp.cls 1865
            ld hl, asm_1_1850_n_sm_tab		; Hyp.cls 1866
    IFDEF NTC_MSXDOS		; Hyp.cls 1867
            ld hl, asm_1_1850_n_zxn_sm_tab       ; MSX: TEXT 2's modes (80 columns at most) [1868]
    ENDIF		; Hyp.cls 1869
            add hl, de		; Hyp.cls 1870
            ld a, (var_hyp_scr_k)		; Hyp.cls 1871
            or a		; Hyp.cls 1872
            jr z, asm_1_1850_n_sm_cols		; Hyp.cls 1873
            dec a		; Hyp.cls 1874
            jr z, asm_1_1850_n_sm_rows		; Hyp.cls 1875
            push hl                 ; 2: the screen [1876]
            ld e, (hl)              ; its columns [1877]
            ld d, 0		; Hyp.cls 1878
            ld (var_hyp_scc), de		; Hyp.cls 1879
            srl e		; Hyp.cls 1880
            ld (var_hyp_scw), de		; Hyp.cls 1881
            ld hl, 0		; Hyp.cls 1882
            ld (var_hyp_sco), hl		; Hyp.cls 1883
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1884]
            pop hl		; Hyp.cls 1885
    IFNDEF NTC_MSXDOS		; Hyp.cls 1886
            inc hl		; Hyp.cls 1887
            inc hl                  ; R1, R2, R6, R7 [1888]
            di		; Hyp.cls 1889
            ld d, 1		; Hyp.cls 1890
            call asm_1_1850_n_sm_crtc		; Hyp.cls 1891
            ld d, 2		; Hyp.cls 1892
            call asm_1_1850_n_sm_crtc		; Hyp.cls 1893
            ld d, 6		; Hyp.cls 1894
            call asm_1_1850_n_sm_crtc		; Hyp.cls 1895
            ld d, 7		; Hyp.cls 1896
            call asm_1_1850_n_sm_crtc		; Hyp.cls 1897
            ld hl, asm_1_1850_n_sm_start         ; R12, R13: #C000 [1898]
            ld d, 12		; Hyp.cls 1899
            call asm_1_1850_n_sm_crtc		; Hyp.cls 1900
            ld d, 13		; Hyp.cls 1901
            call asm_1_1850_n_sm_crtc		; Hyp.cls 1902
            xor a                   ; cleared (written, not copied: the Library: ROM build may [1903]
            ld hl, #C000            ; have the keyword ROM over it for reads) [1904]
            ld c, #40		; Hyp.cls 1905
asm_1_1850_n_sm_cl:		; Hyp.cls 1906
            ld b, 0		; Hyp.cls 1907
asm_1_1850_n_sm_cl1:		; Hyp.cls 1908
            ld (hl), a		; Hyp.cls 1909
            inc hl		; Hyp.cls 1910
            djnz asm_1_1850_n_sm_cl1		; Hyp.cls 1911
            dec c		; Hyp.cls 1912
            jr nz, asm_1_1850_n_sm_cl		; Hyp.cls 1913
    ELSE                            ; MSX: no CRTC; the name table cleared, its top row 0 (R#23) [1914]
            ld a, (v9_on)           ; (the V9990: the text in the middle of its 512) [1915]
            or a		; Hyp.cls 1916
            ld a, (var_hyp_scc)		; Hyp.cls 1917
            call nz, v9_cols		; Hyp.cls 1918
            call msx_vclr		; Hyp.cls 1919
            call msx_vr23		; Hyp.cls 1920
    ENDIF		; Hyp.cls 1921
            ld hl, 0		; Hyp.cls 1922
            jr asm_1_1850_n_sm_res		; Hyp.cls 1923
asm_1_1850_n_sm_cols:		; Hyp.cls 1924
            ld a, (hl)              ; the console's: the screen's, less the status strip's 4 (S) [1925]
            inc hl		; Hyp.cls 1926
            sub (hl)		; Hyp.cls 1927
            jr asm_1_1850_n_sm_a		; Hyp.cls 1928
asm_1_1850_n_sm_rows:		; Hyp.cls 1929
            inc hl		; Hyp.cls 1930
            inc hl		; Hyp.cls 1931
            inc hl		; Hyp.cls 1932
            inc hl		; Hyp.cls 1933
            ld a, (hl)		; Hyp.cls 1934
asm_1_1850_n_sm_a:		; Hyp.cls 1935
            ld l, a		; Hyp.cls 1936
            ld h, 0		; Hyp.cls 1937
asm_1_1850_n_sm_res:		; Hyp.cls 1938
            ld (var_hyp_scr_scr), hl		; Hyp.cls 1939
            ld sp, (var_hyp_hsp)		; Hyp.cls 1940
            ret                     ; (on with the thread) [1941]
asm_1_1850_n_sm_crtc:                            ; CRTC register D = (HL), HL on [1942]
            ld bc, #BC00		; Hyp.cls 1943
            out (c), d		; Hyp.cls 1944
            ld b, #BD		; Hyp.cls 1945
            ld a, (hl)		; Hyp.cls 1946
            out (c), a		; Hyp.cls 1947
            inc hl		; Hyp.cls 1948
            ret		; Hyp.cls 1949
asm_1_1850_n_sm_start:   db #30, 0		; Hyp.cls 1950
; columns, the status strip's, R1 (words a row), R2 (horizontal sync), R6 (rows), R7 (vertical sync)
asm_1_1850_n_sm_tab:     db 80, 0, 40, 46, 25, 30		; Hyp.cls 1952
            db 84, 4, 42, 47, 24, 30		; Hyp.cls 1953
            db 88, 0, 44, 48, 23, 29		; Hyp.cls 1954
            db 96, 0, 48, 50, 21, 28		; Hyp.cls 1955
            db 64, 0, 32, 42, 32, 34		; Hyp.cls 1956
            db 84, 0, 42, 47, 24, 30		; Hyp.cls 1957
    IFDEF NTC_MSXDOS		; Hyp.cls 1958
; MSX: TEXT 2, 80 x 26 at most (msx_vrow). cols (the status strip's in them), the strip's, (R1 R2
; unused), rows, (R7 unused). The CPC's wider modes (88, 96 columns) are 80 here
asm_1_1850_n_zxn_sm_tab: db 80, 0, 0, 0, 25, 0   ; MODE 2  80 x 25 [1961]
            db 80, 4, 0, 0, 24, 0   ; MODE S  console 76 + 4 status, 24 rows [1962]
            db 80, 0, 0, 0, 23, 0   ; MODE W  (88 x 23 on the CPC) [1963]
            db 80, 0, 0, 0, 21, 0   ; MODE UW (96 x 21) [1964]
            db 64, 0, 0, 0, 26, 0   ; MODE P  64 x 26 (TEXT 2 shows 26 rows; the CPC's 64 x 32) [1965]
            db 80, 0, 0, 0, 24, 0   ; MODE F  (84 x 24) [1966]
    ENDIF		; Hyp.cls 1967
			ret			; end of #asm

asm_1_1976_n:		; #asm, Hyp.cls line 1976 (normal)
    IFNDEF NTC_MSXDOS		; Hyp.cls 1977
            ld (var_hyp_hsp), sp		; Hyp.cls 1978
            ld sp, (ntc_csp)		; Hyp.cls 1979
            ld a, (var_hyp_inks_p)		; Hyp.cls 1980
            or a		; Hyp.cls 1981
            jr nz, asm_1_1976_n_ik_p		; Hyp.cls 1982
            ld a, 2                 ; (blue + 1) [1983]
asm_1_1976_n_ik_p:       dec a		; Hyp.cls 1984
            ld b, a		; Hyp.cls 1985
            ld c, a		; Hyp.cls 1986
            xor a                   ; ink 0 [1987]
            call #BC32              ; SCR SET INK [1988]
            di		; Hyp.cls 1989
            ld a, (var_hyp_inks_q)		; Hyp.cls 1990
            or a		; Hyp.cls 1991
            jr nz, asm_1_1976_n_ik_q		; Hyp.cls 1992
            ld a, 25                ; (bright yellow + 1) [1993]
asm_1_1976_n_ik_q:       dec a		; Hyp.cls 1994
            ld b, a		; Hyp.cls 1995
            ld c, a		; Hyp.cls 1996
            ld a, 1                 ; ink 1 [1997]
            call #BC32		; Hyp.cls 1998
            di		; Hyp.cls 1999
            ld a, (var_hyp_inks_b)		; Hyp.cls 2000
            or a		; Hyp.cls 2001
            jr nz, asm_1_1976_n_ik_b		; Hyp.cls 2002
            ld a, 2		; Hyp.cls 2003
asm_1_1976_n_ik_b:       dec a		; Hyp.cls 2004
            ld b, a		; Hyp.cls 2005
            ld c, a		; Hyp.cls 2006
            call #BC38              ; SCR SET BORDER [2007]
            di		; Hyp.cls 2008
            ld sp, (var_hyp_hsp)		; Hyp.cls 2009
    ELSE		; Hyp.cls 2010
            ld a, (v9_on)           ; MSX: on the V9990 its palette 0 and 1 (the border is palette 0 [2011]
            or a                    ; there); TEXT 2: nothing [2012]
            jr z, asm_1_1976_n_ik_msx		; Hyp.cls 2013
            ld (var_hyp_hsp), sp		; Hyp.cls 2014
            ld sp, (ntc_csp)		; Hyp.cls 2015
            ld a, (var_hyp_inks_p)		; Hyp.cls 2016
            or a		; Hyp.cls 2017
            jr nz, asm_1_1976_n_ik_mp		; Hyp.cls 2018
            ld a, 2                 ; (blue + 1) [2019]
asm_1_1976_n_ik_mp:      dec a		; Hyp.cls 2020
            ld d, a		; Hyp.cls 2021
            ld a, (var_hyp_inks_q)		; Hyp.cls 2022
            or a		; Hyp.cls 2023
            jr nz, asm_1_1976_n_ik_mq		; Hyp.cls 2024
            ld a, 25                ; (bright yellow + 1) [2025]
asm_1_1976_n_ik_mq:      dec a		; Hyp.cls 2026
            ld e, a		; Hyp.cls 2027
            call v9_pal		; Hyp.cls 2028
            ld sp, (var_hyp_hsp)		; Hyp.cls 2029
asm_1_1976_n_ik_msx:		; Hyp.cls 2030
    ENDIF		; Hyp.cls 2031
			ret			; end of #asm

asm_1_2038_n:		; #asm, Hyp.cls line 2038 (normal)
    IFDEF NTC_MSXDOS		; Hyp.cls 2039
            ret                     ; ZX Next: no CPC firmware key-repeat (platform-specific) [2040]
    ELSE		; Hyp.cls 2041
            ld (var_hyp_hsp), sp		; Hyp.cls 2042
            ld sp, (ntc_csp)		; Hyp.cls 2043
            call #BB42              ; KM GET DELAY: H the start delay, L the repeat [2044]
            di		; Hyp.cls 2045
            ld a, h		; Hyp.cls 2046
            call asm_1_2038_n_kr_mul		; Hyp.cls 2047
            ld h, a		; Hyp.cls 2048
            ld a, l		; Hyp.cls 2049
            call asm_1_2038_n_kr_mul		; Hyp.cls 2050
            ld l, a		; Hyp.cls 2051
            call #BB3F              ; KM SET DELAY [2052]
            di		; Hyp.cls 2053
            ld sp, (var_hyp_hsp)		; Hyp.cls 2054
            jr asm_1_2038_n_kr_end		; Hyp.cls 2055
asm_1_2038_n_kr_mul:                             ; A = A x f, 255 at most (0: 256 to the firmware - kept) [2056]
            or a		; Hyp.cls 2057
            ret z		; Hyp.cls 2058
            push hl		; Hyp.cls 2059
            ld e, a		; Hyp.cls 2060
            ld d, 0		; Hyp.cls 2061
            ld hl, 0		; Hyp.cls 2062
            ld a, (var_hyp_keyrep_f)		; Hyp.cls 2063
            ld b, a		; Hyp.cls 2064
asm_1_2038_n_kr_lp:		; Hyp.cls 2065
            add hl, de		; Hyp.cls 2066
            djnz asm_1_2038_n_kr_lp		; Hyp.cls 2067
            ld a, h		; Hyp.cls 2068
            or a		; Hyp.cls 2069
            ld a, l		; Hyp.cls 2070
            pop hl		; Hyp.cls 2071
            ret z		; Hyp.cls 2072
            ld a, 255		; Hyp.cls 2073
            ret		; Hyp.cls 2074
asm_1_2038_n_kr_end:		; Hyp.cls 2075
    ENDIF		; Hyp.cls 2076
			ret			; end of #asm

asm_1_2106_n:		; #asm, Hyp.cls line 2106 (normal)
            ld (var_hyp_sps), sp		; Hyp.cls 2107
            ld sp, (ntc_csp)		; Hyp.cls 2108
    IFNDEF NTC_MSXDOS		; Hyp.cls 2109
            call #B903              ; KL U ROM DISABLE: the task's top 16K, not a ROM (Library: [2110]
    ELSE		; Hyp.cls 2111
            xor a                   ; zxn: no ROMs to disable [2112]
    ENDIF		; Hyp.cls 2113
            di                      ; ROM has the keyword ROM on), while it runs [2114]
            ld (var_hyp_rrom), a		; Hyp.cls 2115
            ld a, 6		; Hyp.cls 2116
            ld (var_hyp_slc), a		; Hyp.cls 2117
            ld a, 1                 ; from BASIC: it has taken the characters (Collected) [2118]
            ld (var_hyp_rclr), a		; Hyp.cls 2119
asm_1_2106_n_rn_again:		; Hyp.cls 2120
            push ix                 ; IX, IY and [2121]
            push iy		; Hyp.cls 2122
            db #08                  ; ex af, af': the alternate registers kept - the [2123]
            exx                     ; firmware's (BC' = its ROM / mode setting); a task [2124]
            push af                 ; may use them [2125]
            push bc		; Hyp.cls 2126
            push de		; Hyp.cls 2127
            push hl		; Hyp.cls 2128
            exx		; Hyp.cls 2129
            db #08		; Hyp.cls 2130
            ld hl, asm_1_2106_n_rn_back		; Hyp.cls 2131
            push hl                 ; where main RAM carries on [2132]
            ld (ntc_bk_sp), sp		; Hyp.cls 2133
            ld a, (var_hyp_rclr)		; Hyp.cls 2134
            ld e, a                 ; E = 1: the bank empties its characters out (BASIC has them) [2135]
            ld a, (var_hyp_ra)		; Hyp.cls 2136
            ld hl, (var_hyp_rhl)		; Hyp.cls 2137
            ld bc, (var_hyp_run_setting)		; Hyp.cls 2138
    IFDEF NTC_MSXDOS		; Hyp.cls 2139
            ; hyp -> task: the task's page 3 first (out (#FF): this code is in pages 0-2, the
            ; hypervisor's stack in page 3 is gone from here on - no push, no call), ra / rclr /
            ; rhl into the task's SWAP, then its sb_hin (HISW) maps pages 0-2 and lands it
            ld a, c		; Hyp.cls 2143
            or 7                                ; its page 3's setting (C2 + 5 = ordinal * 8 + 7) [2144]
            ld c, a		; Hyp.cls 2145
            call msx_mem_bank                   ; A = its segment [2146]
            out (#FF), a		; Hyp.cls 2147
            ld a, (var_hyp_rclr)		; Hyp.cls 2148
            ld (63185 + 2), a		; Hyp.cls 2149
            ld hl, (var_hyp_rhl)		; Hyp.cls 2150
            ld (63185 + 3), hl		; Hyp.cls 2151
            ld a, (var_hyp_ra)		; Hyp.cls 2152
            ld (63185 + 1), a		; Hyp.cls 2153
            jp 65488		; Hyp.cls 2154
; msx_recv: task -> hyp, from the bank's sb_hout (pages 0-2 already the hypervisor's, A and its
; carry in AF'): page 3 back, the hypervisor's SP, ret to rn_back. DE, HL, IX as the task left them
@msx_recv:		; Hyp.cls 2157
            ld a, (msx_tpa + 3)		; Hyp.cls 2158
            out (#FF), a		; Hyp.cls 2159
            db #08		; Hyp.cls 2160
            ld sp, (ntc_bk_sp)		; Hyp.cls 2161
            ret		; Hyp.cls 2162
@ntc_bk_sp: dw 0                                ; the hypervisor's SP while a task runs [2163]
    ELSE		; Hyp.cls 2164
            jp ntc_bk_out           ; out (c), c: the task's bank; its #0046 lands it [2165]
    ENDIF		; Hyp.cls 2166
asm_1_2106_n_rn_back:		; Hyp.cls 2167
            ld (var_hyp_rcnt), ix         ; the characters it collected (the stubs put them in IX) [2168]
            db #08                  ; ex af, af' [2169]
            exx		; Hyp.cls 2170
            pop hl                  ; the alternate registers back [2171]
            pop de		; Hyp.cls 2172
            pop bc		; Hyp.cls 2173
            pop af		; Hyp.cls 2174
            exx		; Hyp.cls 2175
            db #08		; Hyp.cls 2176
            pop iy		; Hyp.cls 2177
            pop ix		; Hyp.cls 2178
            push af                 ; carry: a BDOS call (A = C, DE = DE) [2179]
            push bc		; Hyp.cls 2180
            ld bc, (ntc_rampt)      ; the window's page back [2181]
    IFDEF NTC_MSXDOS		; Hyp.cls 2182
            call msx_win		; Hyp.cls 2183
    ELSE		; Hyp.cls 2184
            out (c), c		; Hyp.cls 2185
    ENDIF		; Hyp.cls 2186
            pop bc		; Hyp.cls 2187
            pop af		; Hyp.cls 2188
            jr c, asm_1_2106_n_rn_far		; Hyp.cls 2189
            rst #38                 ; an interrupt stopped the task: the firmware's handler [2190]
            di		; Hyp.cls 2191
            ld hl, var_hyp_slc            ; a time slice is SLICE interrupts: until it is used up the [2192]
            dec (hl)                ; task carries on straight away (no trip through BASIC) [2193]
            jr z, asm_1_2106_n_rn_int		; Hyp.cls 2194
            ld a, (ntc_isldue)      ; ... unless an interrupt class (the system keys) is due [2195]
            or a		; Hyp.cls 2196
            jr nz, asm_1_2106_n_rn_int		; Hyp.cls 2197
            xor a                   ; its characters stay in its bank (and the count goes on) [2198]
            ld (var_hyp_rclr), a		; Hyp.cls 2199
            jp asm_1_2106_n_rn_again		; Hyp.cls 2200
asm_1_2106_n_rn_int:		; Hyp.cls 2201
            ld hl, 0		; Hyp.cls 2202
            jr asm_1_2106_n_rn_end		; Hyp.cls 2203
asm_1_2106_n_rn_far:		; Hyp.cls 2204
            ld (var_hyp_rfn), a		; Hyp.cls 2205
            ld (var_hyp_rde), de		; Hyp.cls 2206
            ld hl, 1		; Hyp.cls 2207
asm_1_2106_n_rn_end:		; Hyp.cls 2208
            ld (var_hyp_run_run), hl		; Hyp.cls 2209
            ld a, (var_hyp_rrom)		; Hyp.cls 2210
    IFNDEF NTC_MSXDOS		; Hyp.cls 2211
            call #B90C              ; KL ROM RESTORE [2212]
    ENDIF		; Hyp.cls 2213
            di		; Hyp.cls 2214
            ld sp, (var_hyp_sps)		; Hyp.cls 2215

			ret			; end of #asm

asm_1_2223_n:		; #asm, Hyp.cls line 2223 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 2224
            ld sp, (ntc_csp)		; Hyp.cls 2225
            call msx_t300		; Hyp.cls 2226
            ld (var_hyp_t300_t300), hl		; Hyp.cls 2227
            ld sp, (var_hyp_hsp)		; Hyp.cls 2228
			ret			; end of #asm

fn_hyp_seg:		; function seg (asm keyword), Hyp.cls line 2235
            pop hl		; Hyp.cls 2236
            ld c, (hl)		; Hyp.cls 2237
            inc hl		; Hyp.cls 2238
            ld b, (hl)		; Hyp.cls 2239
            ld a, b		; Hyp.cls 2240
            or a		; Hyp.cls 2241
            jr nz, fn_hyp_seg_sg_bank		; Hyp.cls 2242
            ld a, c		; Hyp.cls 2243
            cp 4		; Hyp.cls 2244
            jr nc, fn_hyp_seg_sg_bank		; Hyp.cls 2245
            ld e, a		; Hyp.cls 2246
            ld d, 0		; Hyp.cls 2247
            ld hl, msx_tpa		; Hyp.cls 2248
            add hl, de		; Hyp.cls 2249
            ld a, (hl)		; Hyp.cls 2250
            jr fn_hyp_seg_sg_e		; Hyp.cls 2251
fn_hyp_seg_sg_bank:		; Hyp.cls 2252
            ld (var_hyp_hsp), sp          ; (the real stack for the call: SP is the thread) [2253]
            ld sp, (ntc_csp)		; Hyp.cls 2254
            call msx_mem_bank		; Hyp.cls 2255
            ld sp, (var_hyp_hsp)		; Hyp.cls 2256
fn_hyp_seg_sg_e:		; Hyp.cls 2257
            pop hl		; Hyp.cls 2258
            ld (hl), a		; Hyp.cls 2259
            inc hl		; Hyp.cls 2260
            ld (hl), 0		; Hyp.cls 2261
            ret		; Hyp.cls 2262
			ret			; end of #asm

fn_hyp_info:		; function info (asm keyword), Hyp.cls line 2272
            pop hl		; Hyp.cls 2273
            ld a, (hl)		; Hyp.cls 2274
            ld hl, fn_hyp_info_hi_p0		; Hyp.cls 2275
            or a		; Hyp.cls 2276
            jr z, fn_hyp_info_in_e		; Hyp.cls 2277
            ld hl, fn_hyp_info_hi_p0e - fn_hyp_info_hi_p0		; Hyp.cls 2278
            dec a		; Hyp.cls 2279
            jr z, fn_hyp_info_in_e		; Hyp.cls 2280
            ld hl, fn_hyp_info_sb_img		; Hyp.cls 2281
            dec a		; Hyp.cls 2282
            jr z, fn_hyp_info_in_e		; Hyp.cls 2283
            ld hl, fn_hyp_info_sb_end - fn_hyp_info_sb_start		; Hyp.cls 2284
            dec a		; Hyp.cls 2285
            jr z, fn_hyp_info_in_e		; Hyp.cls 2286
            ld hl, fn_hyp_info_sb_init		; Hyp.cls 2287
    IFDEF NTC_MSXDOS		; Hyp.cls 2288
            dec a		; Hyp.cls 2289
            jr z, fn_hyp_info_in_e		; Hyp.cls 2290
            ld hl, fn_hyp_info_hi_sw                        ; 5: the switch-back receiver's source (window image) [2291]
            dec a		; Hyp.cls 2292
            jr z, fn_hyp_info_in_e		; Hyp.cls 2293
            ld hl, fn_hyp_info_hi_swe - fn_hyp_info_hi_sw               ; 6: its length (copied below #FFFE: HISW) [2294]
    ENDIF		; Hyp.cls 2295
            dec a		; Hyp.cls 2296
            jr z, fn_hyp_info_in_e		; Hyp.cls 2297
            ld hl, fn_hyp_info_sb_rest                      ; 7: an interrupt frame's resume point (SlotFrame) [2298]
            dec a		; Hyp.cls 2299
            jr z, fn_hyp_info_in_e		; Hyp.cls 2300
            ld hl, fn_hyp_info_sb_far                       ; 8: a call frame's [2301]
fn_hyp_info_in_e:		; Hyp.cls 2302
            ex de, hl		; Hyp.cls 2303
            pop hl		; Hyp.cls 2304
            ld (hl), e		; Hyp.cls 2305
            inc hl		; Hyp.cls 2306
            ld (hl), d		; Hyp.cls 2307
            ret		; Hyp.cls 2308

			ret			; end of #asm

asm_1_3870_n:		; #asm, Hyp.cls line 3870 (normal)
    IFDEF NTC_MSXDOS		; Hyp.cls 3871
            ld a, (var_hyp_vdu_on)            ; MSX: Vdu 1 - the DOS's screen back (the BIOS's INITXT through [3872]
            or a                    ; CALSLT, R#23 0 first: the BIOS doesn't know of the scroll); [3873]
            jr z, asm_1_3870_n_vd_msx            ; Vdu 0 - nothing (CyborgOS's screen is set at the start) [3874]
            ld (var_hyp_hsp), sp		; Hyp.cls 3875
            ld sp, (ntc_csp)		; Hyp.cls 3876
            ld a, (v9_on)           ; (the V9990's picture off) [3877]
            or a		; Hyp.cls 3878
            call nz, v9_off		; Hyp.cls 3879
            push ix		; Hyp.cls 3880
            push iy		; Hyp.cls 3881
            xor a		; Hyp.cls 3882
            out (#99), a		; Hyp.cls 3883
            ld a, #80 + 23		; Hyp.cls 3884
            out (#99), a		; Hyp.cls 3885
            ld a, (#FCC1)           ; EXPTBL: the main ROM's slot [3886]
            ld iyh, a		; Hyp.cls 3887
            ld ix, #006C            ; INITXT [3888]
            call #001C              ; CALSLT [3889]
            di		; Hyp.cls 3890
            ld bc, #7FC0            ; the program's own page 1 in the window again (MSX-DOS 2 frees [3891]
            call msx_win            ; the segments it gave at the end: none of them left in a page) [3892]
            pop iy		; Hyp.cls 3893
            pop ix		; Hyp.cls 3894
            ld sp, (var_hyp_hsp)		; Hyp.cls 3895
asm_1_3870_n_vd_msx:		; Hyp.cls 3896
    ELSE		; Hyp.cls 3897
            ld (var_hyp_hsp), sp		; Hyp.cls 3898
            ld sp, (ntc_csp)		; Hyp.cls 3899
            ld a, (var_hyp_vdu_on)		; Hyp.cls 3900
            or a		; Hyp.cls 3901
            jr z, asm_1_3870_n_vd_off		; Hyp.cls 3902
            call #BB54              ; TXT VDU ENABLE [3903]
            jr asm_1_3870_n_vd_done		; Hyp.cls 3904
asm_1_3870_n_vd_off:		; Hyp.cls 3905
            call #BB57              ; TXT VDU DISABLE [3906]
asm_1_3870_n_vd_done:		; Hyp.cls 3907
            di		; Hyp.cls 3908
            ld sp, (var_hyp_hsp)		; Hyp.cls 3909
    ENDIF		; Hyp.cls 3910
			ret			; end of #asm

asm_1_3930_n:		; #asm, Hyp.cls line 3930 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 3931
            ld sp, (ntc_csp)		; Hyp.cls 3932
            ld (asm_1_3930_n_fl_ix), ix		; Hyp.cls 3933
            ld (asm_1_3930_n_fl_iy), iy		; Hyp.cls 3934
            ld a, 255		; Hyp.cls 3935
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 3936
            ld a, (var_hyp_filecall_slot)		; Hyp.cls 3937
            ld (asm_1_3930_n_fl_slot), a		; Hyp.cls 3938
            ld a, (var_hyp_filecall_f)		; Hyp.cls 3939
            cp 99		; Hyp.cls 3940
            jp z, asm_1_3930_n_fl_inst		; Hyp.cls 3941
            IF NTC_ROMLIB = 0		; Hyp.cls 3942
; the RAM discs' driver (RAMDISC.CYB's, in a page of its own at #4000) sees the call first:
; carry - it was one of its drives' (HL the answer), else on to the disc ROM. It gets IX = the
; call (f, fcb, slot, setting, dma, drive, buf; 100-105: drive = the hypervisor's drive), at
; #4003 a jump to fl_dx (its copies: it runs in the window, so can't switch it itself), at
; #4006 its page's RAM setting
            ASSERT var_hyp_filecall_buf - var_hyp_filecall_f = 12, "FileCall's parameters, one after another"		; Hyp.cls 3948
            ld a, (var_hyp_drs + 1)		; Hyp.cls 3949
            or a		; Hyp.cls 3950
            jr z, asm_1_3930_n_fl_nodrv		; Hyp.cls 3951
            di		; Hyp.cls 3952
            ld a, (var_hyp_filecall_f)		; Hyp.cls 3953
            cp 100		; Hyp.cls 3954
            jr c, asm_1_3930_n_fl_dr_go		; Hyp.cls 3955
            cp 106		; Hyp.cls 3956
            jr nc, asm_1_3930_n_fl_dr_go		; Hyp.cls 3957
            ld hl, (var_hyp_hdr)		; Hyp.cls 3958
            ld (var_hyp_filecall_drive), hl		; Hyp.cls 3959
asm_1_3930_n_fl_dr_go:		; Hyp.cls 3960
            ld bc, (var_hyp_drs)		; Hyp.cls 3961
    IFDEF NTC_MSXDOS		; Hyp.cls 3962
            call msx_win		; Hyp.cls 3963
    ELSE		; Hyp.cls 3964
            out (c), c		; Hyp.cls 3965
    ENDIF		; Hyp.cls 3966
            ld hl, asm_1_3930_n_fl_dx		; Hyp.cls 3967
            ld (#4004), hl		; Hyp.cls 3968
            ld hl, (var_hyp_drs)		; Hyp.cls 3969
            ld (#4006), hl		; Hyp.cls 3970
            ld ix, var_hyp_filecall_f		; Hyp.cls 3971
            call #4000		; Hyp.cls 3972
            jr nc, asm_1_3930_n_fl_nodrv		; Hyp.cls 3973
            ld (asm_1_3930_n_fl_res16), hl		; Hyp.cls 3974
            ld a, 1		; Hyp.cls 3975
            ld (asm_1_3930_n_fl_r16), a		; Hyp.cls 3976
            jp asm_1_3930_n_fl_done		; Hyp.cls 3977
; fl_dx - A bytes (1-128) from HL to DE through dxb: IX = HL's RAM setting, IY = DE's (0:
; main RAM, no switch); the driver's page back in the window after. HL, DE on past them
asm_1_3930_n_fl_dx:		; Hyp.cls 3980
            ld (asm_1_3930_n_fl_dxn), a		; Hyp.cls 3981
            push de		; Hyp.cls 3982
            ld de, (var_hyp_dxb)		; Hyp.cls 3983
            push ix		; Hyp.cls 3984
            pop bc		; Hyp.cls 3985
            inc b		; Hyp.cls 3986
            dec b		; Hyp.cls 3987
            jr z, asm_1_3930_n_fl_dx1		; Hyp.cls 3988
    IFDEF NTC_MSXDOS		; Hyp.cls 3989
            call msx_win		; Hyp.cls 3990
    ELSE		; Hyp.cls 3991
            out (c), c		; Hyp.cls 3992
    ENDIF		; Hyp.cls 3993
asm_1_3930_n_fl_dx1:		; Hyp.cls 3994
            ld c, a		; Hyp.cls 3995
            ld b, 0		; Hyp.cls 3996
            ldir		; Hyp.cls 3997
            pop de		; Hyp.cls 3998
            push hl		; Hyp.cls 3999
            push iy		; Hyp.cls 4000
            pop bc		; Hyp.cls 4001
            inc b		; Hyp.cls 4002
            dec b		; Hyp.cls 4003
            jr z, asm_1_3930_n_fl_dx2		; Hyp.cls 4004
    IFDEF NTC_MSXDOS		; Hyp.cls 4005
            call msx_win		; Hyp.cls 4006
    ELSE		; Hyp.cls 4007
            out (c), c		; Hyp.cls 4008
    ENDIF		; Hyp.cls 4009
asm_1_3930_n_fl_dx2:		; Hyp.cls 4010
            ld hl, (var_hyp_dxb)		; Hyp.cls 4011
            ld a, (asm_1_3930_n_fl_dxn)		; Hyp.cls 4012
            ld c, a		; Hyp.cls 4013
            ld b, 0		; Hyp.cls 4014
            ldir		; Hyp.cls 4015
            pop hl		; Hyp.cls 4016
            ld bc, (var_hyp_drs)		; Hyp.cls 4017
    IFDEF NTC_MSXDOS		; Hyp.cls 4018
            call msx_win		; Hyp.cls 4019
    ELSE		; Hyp.cls 4020
            out (c), c		; Hyp.cls 4021
    ENDIF		; Hyp.cls 4022
            ret		; Hyp.cls 4023
asm_1_3930_n_fl_dxn:     db 0		; Hyp.cls 4024
asm_1_3930_n_fl_nodrv:		; Hyp.cls 4025
            ENDIF		; Hyp.cls 4026
            di		; Hyp.cls 4027
            ld bc, (var_hyp_hps)          ; the rest runs in the hypervisor's page (window data from [4028]
    IFDEF NTC_MSXDOS		; Hyp.cls 4029
            call msx_win  ; #5300: fp_go) [4030]
    ELSE		; Hyp.cls 4031
            out (c), c  ; #5300: fp_go) [4032]
    ENDIF		; Hyp.cls 4033
            call asm_1_3930_n_fp_go		; Hyp.cls 4034
            jp asm_1_3930_n_fl_done		; Hyp.cls 4035
; 99: the window data (#5300 to fp_end: the bank image, the page code) copied from main RAM's
; own #4000-#7FFF (where the file put it) into the hypervisor's page, through buf; once, at the
; start, before anything else uses main RAM's #4000-#7FFF
asm_1_3930_n_fl_inst:		; Hyp.cls 4039
    IFDEF NTC_MSXDOS		; Hyp.cls 4040
            ld hl, #4000            ; (zxn: the SD card's code is there) [4041]
    ELSE		; Hyp.cls 4042
            ld hl, #5300		; Hyp.cls 4043
    ENDIF		; Hyp.cls 4044
asm_1_3930_n_fl_in_lp:		; Hyp.cls 4045
            push hl		; Hyp.cls 4046
            ld bc, #7FC0            ; main RAM's own (zxn: bank 9 = the hypervisor's own pages 18, 19, holding the loaded image) [4047]
    IFDEF NTC_MSXDOS		; Hyp.cls 4048
            call asm_1_3930_n_fl_zxn_map		; Hyp.cls 4049
    ELSE		; Hyp.cls 4050
            out (c), c		; Hyp.cls 4051
    ENDIF		; Hyp.cls 4052
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4053
            ld bc, 128		; Hyp.cls 4054
            ldir		; Hyp.cls 4055
            ld bc, (var_hyp_hps)		; Hyp.cls 4056
    IFDEF NTC_MSXDOS		; Hyp.cls 4057
            call asm_1_3930_n_fl_zxn_map		; Hyp.cls 4058
    ELSE		; Hyp.cls 4059
            out (c), c		; Hyp.cls 4060
    ENDIF		; Hyp.cls 4061
            pop de		; Hyp.cls 4062
            push de		; Hyp.cls 4063
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 4064
            ld bc, 128		; Hyp.cls 4065
            ldir		; Hyp.cls 4066
            pop hl		; Hyp.cls 4067
            ld bc, 128		; Hyp.cls 4068
            add hl, bc		; Hyp.cls 4069
            ld de, asm_1_3930_n_fp_end		; Hyp.cls 4070
            or a		; Hyp.cls 4071
            sbc hl, de		; Hyp.cls 4072
            add hl, de		; Hyp.cls 4073
            jr c, asm_1_3930_n_fl_in_lp		; Hyp.cls 4074
            xor a		; Hyp.cls 4075
            ld (asm_1_3930_n_fl_res), a		; Hyp.cls 4076
    IFDEF NTC_MSXDOS		; Hyp.cls 4077
            ld hl, var_hyp_filecall_f              ; (the SD card: its drive set up, with where these are; then fl_done) [4078]
            ld de, var_hyp_fin		; Hyp.cls 4079
            ld bc, var_hyp_fout		; Hyp.cls 4080
            jp sd_h_init		; Hyp.cls 4081
    ELSE		; Hyp.cls 4082
            jp asm_1_3930_n_fl_done		; Hyp.cls 4083
    ENDIF		; Hyp.cls 4084
    IFDEF NTC_MSXDOS		; Hyp.cls 4085
; fl_zxn_map - BC = a RAM setting -> its 16K bank into the window (slots 2, 3) via the MMU
; (msx_win), noted in ntc_rampt as the Memory class's mem_se_out notes its. Keeps every register
asm_1_3930_n_fl_zxn_map:		; Hyp.cls 4088
            ld (ntc_rampt), bc		; Hyp.cls 4089
            jp msx_win		; Hyp.cls 4090
    ENDIF		; Hyp.cls 4091
; ---- what the page code can't do itself (it runs in the window): switch the window to a slot's
; page and back. Each puts the hypervisor's page back in the window
asm_1_3930_n_fl_sel:                             ; the slot's page holding HL in the window: HL = there [4094]
            push de		; Hyp.cls 4095
            ld a, h		; Hyp.cls 4096
            rlca		; Hyp.cls 4097
            rlca		; Hyp.cls 4098
            and 3		; Hyp.cls 4099
            add a, 4		; Hyp.cls 4100
            ld e, a		; Hyp.cls 4101
            ld bc, (var_hyp_filecall_setting)		; Hyp.cls 4102
            ld a, c		; Hyp.cls 4103
            and #F8		; Hyp.cls 4104
            or e		; Hyp.cls 4105
            ld c, a		; Hyp.cls 4106
    IFDEF NTC_MSXDOS		; Hyp.cls 4107
            call msx_win		; Hyp.cls 4108
    ELSE		; Hyp.cls 4109
            out (c), c		; Hyp.cls 4110
    ENDIF		; Hyp.cls 4111
            ld a, h		; Hyp.cls 4112
            and #3F		; Hyp.cls 4113
            or #40		; Hyp.cls 4114
            ld h, a		; Hyp.cls 4115
            pop de		; Hyp.cls 4116
            ret		; Hyp.cls 4117
asm_1_3930_n_fl_peek:                            ; A = the slot's byte at HL (BC, DE, HL kept) [4118]
            push bc		; Hyp.cls 4119
            push hl		; Hyp.cls 4120
            call asm_1_3930_n_fl_sel		; Hyp.cls 4121
            ld a, (hl)		; Hyp.cls 4122
asm_1_3930_n_fl_pk_back:		; Hyp.cls 4123
            ld bc, (var_hyp_hps)		; Hyp.cls 4124
    IFDEF NTC_MSXDOS		; Hyp.cls 4125
            call msx_win		; Hyp.cls 4126
    ELSE		; Hyp.cls 4127
            out (c), c		; Hyp.cls 4128
    ENDIF		; Hyp.cls 4129
            pop hl		; Hyp.cls 4130
            pop bc		; Hyp.cls 4131
            ret		; Hyp.cls 4132
asm_1_3930_n_fl_poke:                            ; the slot's byte at HL = A (BC, DE, HL kept) [4133]
            push bc		; Hyp.cls 4134
            push hl		; Hyp.cls 4135
            push af		; Hyp.cls 4136
            call asm_1_3930_n_fl_sel		; Hyp.cls 4137
            pop af		; Hyp.cls 4138
            ld (hl), a		; Hyp.cls 4139
            jr asm_1_3930_n_fl_pk_back		; Hyp.cls 4140
asm_1_3930_n_fl_toslot:                          ; BC bytes from DE (main RAM) to the slot's HL (all in one of [4141]
            push bc                 ; its pages: fl_fits) [4142]
            call asm_1_3930_n_fl_sel		; Hyp.cls 4143
            pop bc		; Hyp.cls 4144
            ex de, hl		; Hyp.cls 4145
            ldir		; Hyp.cls 4146
            jr asm_1_3930_n_fl_blk_back		; Hyp.cls 4147
asm_1_3930_n_fl_fromslot:                        ; BC bytes from the slot's HL (in one page) to DE (main RAM) [4148]
            push bc		; Hyp.cls 4149
            call asm_1_3930_n_fl_sel		; Hyp.cls 4150
            pop bc		; Hyp.cls 4151
            ldir		; Hyp.cls 4152
asm_1_3930_n_fl_blk_back:		; Hyp.cls 4153
            ld bc, (var_hyp_hps)		; Hyp.cls 4154
    IFDEF NTC_MSXDOS		; Hyp.cls 4155
            call msx_win		; Hyp.cls 4156
    ELSE		; Hyp.cls 4157
            out (c), c		; Hyp.cls 4158
    ENDIF		; Hyp.cls 4159
            ret		; Hyp.cls 4160
asm_1_3930_n_fl_done:		; Hyp.cls 4161
            di		; Hyp.cls 4162
            ld bc, (ntc_rampt)      ; the page that was in the window back [4163]
    IFDEF NTC_MSXDOS		; Hyp.cls 4164
            call msx_win		; Hyp.cls 4165
    ELSE		; Hyp.cls 4166
            out (c), c		; Hyp.cls 4167
    ENDIF		; Hyp.cls 4168
            ld a, (asm_1_3930_n_fl_res)		; Hyp.cls 4169
            ld l, a		; Hyp.cls 4170
            ld h, 0		; Hyp.cls 4171
            ld a, (asm_1_3930_n_fl_r16)		; Hyp.cls 4172
            or a		; Hyp.cls 4173
            jr z, asm_1_3930_n_fl_d8		; Hyp.cls 4174
            ld hl, (asm_1_3930_n_fl_res16)		; Hyp.cls 4175
            xor a		; Hyp.cls 4176
            ld (asm_1_3930_n_fl_r16), a		; Hyp.cls 4177
asm_1_3930_n_fl_d8:		; Hyp.cls 4178
            ld (var_hyp_filecall_filecall), hl		; Hyp.cls 4179
            ld ix, (asm_1_3930_n_fl_ix)		; Hyp.cls 4180
            ld iy, (asm_1_3930_n_fl_iy)		; Hyp.cls 4181
            ld sp, (var_hyp_hsp)		; Hyp.cls 4182
            jp asm_1_3930_n_fl_exit		; Hyp.cls 4183
asm_1_3930_n_fl_ix:      dw 0		; Hyp.cls 4184
asm_1_3930_n_fl_iy:      dw 0		; Hyp.cls 4185
asm_1_3930_n_fl_res:     db 0		; Hyp.cls 4186
asm_1_3930_n_fl_r16:     db 0                    ; 1: the result is fl_res16 [4187]
asm_1_3930_n_fl_res16:   dw 0		; Hyp.cls 4188
asm_1_3930_n_fl_slot:    db 0		; Hyp.cls 4189
; (main RAM: the page code calls them - no room left in the page)
asm_1_3930_n_fl_isin:                            ; Z: the file being read is this slot's, this FCB [4191]
            ld a, (var_hyp_fin)		; Hyp.cls 4192
            ld hl, asm_1_3930_n_fl_infcb		; Hyp.cls 4193
            jr asm_1_3930_n_fl_is		; Hyp.cls 4194
asm_1_3930_n_fl_isout:		; Hyp.cls 4195
            ld a, (var_hyp_fout)		; Hyp.cls 4196
            ld hl, asm_1_3930_n_fl_outfcb		; Hyp.cls 4197
asm_1_3930_n_fl_is:                              ; (its FCB: the one it was opened with - or, the first [4198]
            ld b, a                 ; call after with another, that one: a program's own copy [4199]
            ld a, (asm_1_3930_n_fl_slot)         ; of it, BBC BASIC's channels) [4200]
            cp b		; Hyp.cls 4201
            ret nz		; Hyp.cls 4202
            ld e, (hl)		; Hyp.cls 4203
            inc hl		; Hyp.cls 4204
            ld d, (hl)		; Hyp.cls 4205
            inc hl		; Hyp.cls 4206
            push hl		; Hyp.cls 4207
            call asm_1_3930_n_fl_cmpf		; Hyp.cls 4208
            pop de		; Hyp.cls 4209
            ret z		; Hyp.cls 4210
            ld a, (de)              ; (the open's FCB still: this one from now on - unless it [4211]
            xor 1                   ; is the other file's: a program reading the record it [4212]
            ret nz                  ; writes, through that file's FCB) [4213]
            push de		; Hyp.cls 4214
            ld a, (var_hyp_fin)		; Hyp.cls 4215
            ld de, (asm_1_3930_n_fl_infcb)		; Hyp.cls 4216
            call asm_1_3930_n_fl_oth		; Hyp.cls 4217
            jr z, asm_1_3930_n_fl_is_no		; Hyp.cls 4218
            ld a, (var_hyp_fout)		; Hyp.cls 4219
            ld de, (asm_1_3930_n_fl_outfcb)		; Hyp.cls 4220
            call asm_1_3930_n_fl_oth		; Hyp.cls 4221
asm_1_3930_n_fl_is_no:		; Hyp.cls 4222
            pop de		; Hyp.cls 4223
            jr nz, asm_1_3930_n_fl_is_re		; Hyp.cls 4224
            inc a                   ; (NZ: not this one) [4225]
            ret		; Hyp.cls 4226
asm_1_3930_n_fl_is_re:		; Hyp.cls 4227
            xor a		; Hyp.cls 4228
            ld (de), a		; Hyp.cls 4229
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4230
            ex de, hl		; Hyp.cls 4231
            dec hl		; Hyp.cls 4232
            ld (hl), d		; Hyp.cls 4233
            dec hl		; Hyp.cls 4234
            ld (hl), e		; Hyp.cls 4235
            ret		; Hyp.cls 4236
asm_1_3930_n_fl_oth:                             ; Z: the slot's file (A: fin / fout), its FCB DE the call's [4237]
            ld b, a		; Hyp.cls 4238
            ld a, (asm_1_3930_n_fl_slot)		; Hyp.cls 4239
            cp b		; Hyp.cls 4240
            ret nz		; Hyp.cls 4241
asm_1_3930_n_fl_cmpf:                            ; Z: the call's FCB is DE [4242]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4243
            or a		; Hyp.cls 4244
            sbc hl, de		; Hyp.cls 4245
            ret		; Hyp.cls 4246
    IFDEF NTC_MSXDOS		; Hyp.cls 4247
; ---- zxn: the boot archive is the drive here - the NEX's data banks (Option NexData in Main.bas,
; made by tools/nexarc/nexarc.py): block 0 the directory ("CARC", the entries as a word at 4, then
; from 16 an entry of 16 bytes each: the name 8 + 3, the length 3 bytes, the first record 2 bytes -
; 128 byte records from the archive's start), then the files. Read only, as the CPC's CAS IN:
; a file opened by name, read a record at a time. A record's page is mapped into slot 6 (#C000-
; #DFFF: page 10 there otherwise, nothing of the hypervisor's) while it is copied. In main RAM (not
; the window data: the page code calls it here - room below #6000 there)
asm_1_3930_n_fl_aopen:   db 0                    ; 1: a file is open [4255]
asm_1_3930_n_fl_arec:    dw 0                    ; its record being read (from the archive's start) [4256]
asm_1_3930_n_fl_aoff:    db 0                    ; where in that record the next byte is (0-127) [4257]
asm_1_3930_n_fl_aleft:   dw 0                    ; bytes left in it (65535 at most: a file is read to its end) [4258]
asm_1_3930_n_fl_aname:   ds 11                   ; the name looked for, 8 + 3 (spaces, capitals) [4259]
; fl_arc_pg - HL = a record number: its page into slot 6, HL = the record's address there (#C000-
; #DF80). Keeps BC, DE
asm_1_3930_n_fl_arc_pg:                          ; MSX: no boot archive - an empty directory (no entries) [4262]
            ld hl, asm_1_3930_n_fl_arc_none		; Hyp.cls 4263
            ret		; Hyp.cls 4264
asm_1_3930_n_fl_arc_none: ds 8		; Hyp.cls 4265
asm_1_3930_n_fl_arc_off:		; Hyp.cls 4266
            ret		; Hyp.cls 4267
; fl_arc_nm - fl_aname = fl_name_s's NAME.EXT as 8 + 3 (a drive "X:" in front skipped; no paths)
asm_1_3930_n_fl_arc_nm:		; Hyp.cls 4269
            ld hl, asm_1_3930_n_fl_aname		; Hyp.cls 4270
            ld b, 11		; Hyp.cls 4271
asm_1_3930_n_fl_an_sp:		; Hyp.cls 4272
            ld (hl), ' '		; Hyp.cls 4273
            inc hl		; Hyp.cls 4274
            djnz asm_1_3930_n_fl_an_sp		; Hyp.cls 4275
            ld hl, asm_1_3930_n_fl_name_s		; Hyp.cls 4276
            ld a, (hl)		; Hyp.cls 4277
            or a		; Hyp.cls 4278
            ret z		; Hyp.cls 4279
            ld b, a		; Hyp.cls 4280
            inc hl		; Hyp.cls 4281
            ld a, b		; Hyp.cls 4282
            cp 2		; Hyp.cls 4283
            jr c, asm_1_3930_n_fl_an_go		; Hyp.cls 4284
            inc hl		; Hyp.cls 4285
            ld a, (hl)		; Hyp.cls 4286
            dec hl		; Hyp.cls 4287
            cp ':'		; Hyp.cls 4288
            jr nz, asm_1_3930_n_fl_an_go		; Hyp.cls 4289
            inc hl                  ; "X:" skipped [4290]
            inc hl		; Hyp.cls 4291
            dec b		; Hyp.cls 4292
            dec b		; Hyp.cls 4293
            ret z		; Hyp.cls 4294
asm_1_3930_n_fl_an_go:		; Hyp.cls 4295
            ld de, asm_1_3930_n_fl_aname		; Hyp.cls 4296
            ld c, 8                 ; characters left in this part [4297]
asm_1_3930_n_fl_an_lp:		; Hyp.cls 4298
            ld a, (hl)		; Hyp.cls 4299
            inc hl		; Hyp.cls 4300
            cp '.'		; Hyp.cls 4301
            jr nz, asm_1_3930_n_fl_an_c		; Hyp.cls 4302
            ld de, asm_1_3930_n_fl_aname + 8     ; the extension [4303]
            ld c, 3		; Hyp.cls 4304
            jr asm_1_3930_n_fl_an_nx		; Hyp.cls 4305
asm_1_3930_n_fl_an_c:                            ; (capitals already: an FCB's, or Main's command line) [4306]
            inc c		; Hyp.cls 4307
            dec c		; Hyp.cls 4308
            jr z, asm_1_3930_n_fl_an_nx          ; (a part longer than its 8 / 3: the rest dropped) [4309]
            ld (de), a		; Hyp.cls 4310
            inc de		; Hyp.cls 4311
            dec c		; Hyp.cls 4312
asm_1_3930_n_fl_an_nx:		; Hyp.cls 4313
            djnz asm_1_3930_n_fl_an_lp		; Hyp.cls 4314
            ret		; Hyp.cls 4315
; (fl_inopen, fl_rdrec, fl_inclose are the SD card's sd_h_* here, which come to these - the
; archive's - for a name with no path)
asm_1_3930_n_fl_inopen: EQU sd_h_inopen		; Hyp.cls 4318
asm_1_3930_n_fl_rdrec: EQU sd_h_rdrec		; Hyp.cls 4319
asm_1_3930_n_fl_inclose: EQU sd_h_inclose		; Hyp.cls 4320
asm_1_3930_n_fl_inopen_a:                        ; open fl_name_s to read: carry = done [4321]
            call asm_1_3930_n_fl_arc_nm		; Hyp.cls 4322
            ld hl, 0		; Hyp.cls 4323
            call asm_1_3930_n_fl_arc_pg          ; the directory: HL = #C000 [4324]
            ld de, 4		; Hyp.cls 4325
            add hl, de		; Hyp.cls 4326
            ld e, (hl)		; Hyp.cls 4327
            inc hl		; Hyp.cls 4328
            ld d, (hl)              ; DE = the entries [4329]
            ld bc, 0                ; BC = this entry [4330]
asm_1_3930_n_fl_ao_lp:		; Hyp.cls 4331
            ld a, c		; Hyp.cls 4332
            cp e		; Hyp.cls 4333
            ld a, b		; Hyp.cls 4334
            sbc a, d		; Hyp.cls 4335
            jr nc, asm_1_3930_n_fl_ao_no         ; (BC = DE: all seen) [4336]
            push bc		; Hyp.cls 4337
            push de		; Hyp.cls 4338
            inc bc                  ; the entry's record: (16 + 16 * n) / 128 = (n + 1) / 8 [4339]
            ld h, b		; Hyp.cls 4340
            ld l, c		; Hyp.cls 4341
            srl h		; Hyp.cls 4342
            rr l		; Hyp.cls 4343
            srl h		; Hyp.cls 4344
            rr l		; Hyp.cls 4345
            srl h		; Hyp.cls 4346
            rr l		; Hyp.cls 4347
            call asm_1_3930_n_fl_arc_pg		; Hyp.cls 4348
            ld a, c                 ; in it: ((n + 1) and 7) * 16 [4349]
            and 7		; Hyp.cls 4350
            add a, a		; Hyp.cls 4351
            add a, a		; Hyp.cls 4352
            add a, a		; Hyp.cls 4353
            add a, a		; Hyp.cls 4354
            add a, l		; Hyp.cls 4355
            ld l, a		; Hyp.cls 4356
            ld de, asm_1_3930_n_fl_aname		; Hyp.cls 4357
            ld b, 11		; Hyp.cls 4358
asm_1_3930_n_fl_ao_cmp:		; Hyp.cls 4359
            ld a, (de)		; Hyp.cls 4360
            cp (hl)		; Hyp.cls 4361
            jr nz, asm_1_3930_n_fl_ao_nx		; Hyp.cls 4362
            inc hl		; Hyp.cls 4363
            inc de		; Hyp.cls 4364
            djnz asm_1_3930_n_fl_ao_cmp		; Hyp.cls 4365
            ld e, (hl)              ; found: the length (its third byte: 65535 at most here) [4366]
            inc hl		; Hyp.cls 4367
            ld d, (hl)		; Hyp.cls 4368
            inc hl		; Hyp.cls 4369
            ld a, (hl)		; Hyp.cls 4370
            inc hl		; Hyp.cls 4371
            or a		; Hyp.cls 4372
            jr z, asm_1_3930_n_fl_ao_ln		; Hyp.cls 4373
            ld de, 65535		; Hyp.cls 4374
asm_1_3930_n_fl_ao_ln:		; Hyp.cls 4375
            ld (asm_1_3930_n_fl_aleft), de		; Hyp.cls 4376
            ld e, (hl)		; Hyp.cls 4377
            inc hl		; Hyp.cls 4378
            ld d, (hl)		; Hyp.cls 4379
            ld (asm_1_3930_n_fl_arec), de        ; its first record [4380]
            xor a		; Hyp.cls 4381
            ld (asm_1_3930_n_fl_aoff), a		; Hyp.cls 4382
            inc a		; Hyp.cls 4383
            ld (asm_1_3930_n_fl_aopen), a		; Hyp.cls 4384
            pop de		; Hyp.cls 4385
            pop bc		; Hyp.cls 4386
            call asm_1_3930_n_fl_arc_off         ; (fl_hdr not set: BDOS 30 #C7 isn't answered here) [4387]
            call sd_h_ahdr          ; an AMSDOS header read past (as AMSDOS does on the CPC) [4388]
            scf		; Hyp.cls 4389
            ret		; Hyp.cls 4390
asm_1_3930_n_fl_ao_nx:		; Hyp.cls 4391
            pop de		; Hyp.cls 4392
            pop bc		; Hyp.cls 4393
            inc bc		; Hyp.cls 4394
            jr asm_1_3930_n_fl_ao_lp		; Hyp.cls 4395
asm_1_3930_n_fl_ao_no:		; Hyp.cls 4396
            call asm_1_3930_n_fl_arc_off		; Hyp.cls 4397
            or a		; Hyp.cls 4398
            ret		; Hyp.cls 4399
asm_1_3930_n_fl_inclose_a:		; Hyp.cls 4400
            xor a		; Hyp.cls 4401
            ld (var_hyp_fin), a		; Hyp.cls 4402
            ld (asm_1_3930_n_fl_aopen), a		; Hyp.cls 4403
            ret		; Hyp.cls 4404
asm_1_3930_n_fl_rdrec_a:                         ; read up to fl_n bytes (128) into buf: A = how many (Z [4405]
            ld a, (asm_1_3930_n_fl_aopen)        ; none), HL past them [4406]
            or a		; Hyp.cls 4407
            jr z, asm_1_3930_n_fl_rr_none		; Hyp.cls 4408
            ld a, (asm_1_3930_n_fl_n)		; Hyp.cls 4409
            ld b, a                 ; B = wanted [4410]
            ld a, (asm_1_3930_n_fl_aoff)		; Hyp.cls 4411
            ld c, a		; Hyp.cls 4412
            ld a, 128		; Hyp.cls 4413
            sub c                   ; what is left of this record [4414]
            cp b		; Hyp.cls 4415
            jr nc, asm_1_3930_n_fl_rr_w1		; Hyp.cls 4416
            ld b, a                 ; (fewer: to its end) [4417]
asm_1_3930_n_fl_rr_w1:		; Hyp.cls 4418
            ld de, (asm_1_3930_n_fl_aleft)		; Hyp.cls 4419
            ld a, d		; Hyp.cls 4420
            or a		; Hyp.cls 4421
            jr nz, asm_1_3930_n_fl_rr_w2		; Hyp.cls 4422
            ld a, e		; Hyp.cls 4423
            cp b		; Hyp.cls 4424
            jr nc, asm_1_3930_n_fl_rr_w2		; Hyp.cls 4425
            ld b, e                 ; (fewer: to the file's end) [4426]
asm_1_3930_n_fl_rr_w2:		; Hyp.cls 4427
            ld a, b		; Hyp.cls 4428
            or a		; Hyp.cls 4429
            jr z, asm_1_3930_n_fl_rr_none		; Hyp.cls 4430
            ld a, e                 ; left - B [4431]
            sub b		; Hyp.cls 4432
            ld e, a		; Hyp.cls 4433
            ld a, d		; Hyp.cls 4434
            sbc a, 0		; Hyp.cls 4435
            ld d, a		; Hyp.cls 4436
            ld (asm_1_3930_n_fl_aleft), de		; Hyp.cls 4437
            push bc		; Hyp.cls 4438
            ld hl, (asm_1_3930_n_fl_arec)		; Hyp.cls 4439
            call asm_1_3930_n_fl_arc_pg          ; HL = the record in slot 6 [4440]
            ld a, (asm_1_3930_n_fl_aoff)		; Hyp.cls 4441
            add a, l		; Hyp.cls 4442
            ld l, a                 ; (+ 0-127: no carry out of the record's 128) [4443]
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4444
            pop bc		; Hyp.cls 4445
            ld a, c                 ; the offset on: 128 = the next record [4446]
            add a, b		; Hyp.cls 4447
            ld c, b		; Hyp.cls 4448
            ld b, 0		; Hyp.cls 4449
            push bc		; Hyp.cls 4450
            ldir		; Hyp.cls 4451
            pop bc		; Hyp.cls 4452
            ex de, hl               ; HL = buf past the bytes (the caller pads from there) [4453]
            cp 128		; Hyp.cls 4454
            jr c, asm_1_3930_n_fl_rr_off		; Hyp.cls 4455
            push hl		; Hyp.cls 4456
            ld hl, (asm_1_3930_n_fl_arec)		; Hyp.cls 4457
            inc hl		; Hyp.cls 4458
            ld (asm_1_3930_n_fl_arec), hl		; Hyp.cls 4459
            pop hl		; Hyp.cls 4460
            xor a		; Hyp.cls 4461
asm_1_3930_n_fl_rr_off:		; Hyp.cls 4462
            ld (asm_1_3930_n_fl_aoff), a		; Hyp.cls 4463
            call asm_1_3930_n_fl_arc_off		; Hyp.cls 4464
            ld a, 128		; Hyp.cls 4465
            ld (asm_1_3930_n_fl_n), a            ; (128 again for the next) [4466]
            ld a, c		; Hyp.cls 4467
            or a		; Hyp.cls 4468
            ret		; Hyp.cls 4469
asm_1_3930_n_fl_rr_none:		; Hyp.cls 4470
            ld a, 128		; Hyp.cls 4471
            ld (asm_1_3930_n_fl_n), a		; Hyp.cls 4472
            xor a		; Hyp.cls 4473
            ret		; Hyp.cls 4474
    ENDIF		; Hyp.cls 4475
asm_1_3930_n_fl_exit:		; Hyp.cls 5967
			ret			; end of #asm

asm_1_5979_n:		; #asm, Hyp.cls line 5979 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 5980
            ld sp, (ntc_csp)		; Hyp.cls 5981
            ld bc, (var_hyp_hps)          ; (the buffers: the hypervisor's page) [5982]
    IFDEF NTC_MSXDOS		; Hyp.cls 5983
            call msx_win		; Hyp.cls 5984
    ELSE		; Hyp.cls 5985
            out (c), c		; Hyp.cls 5986
    ENDIF		; Hyp.cls 5987
            ld a, (var_hyp_fileshut_slot)		; Hyp.cls 5988
            ld b, a		; Hyp.cls 5989
            ld a, (var_hyp_fin)		; Hyp.cls 5990
            cp b		; Hyp.cls 5991
            jr nz, asm_1_5979_n_fs_out		; Hyp.cls 5992
            xor a		; Hyp.cls 5993
            ld (var_hyp_fin), a		; Hyp.cls 5994
    IFDEF NTC_MSXDOS		; Hyp.cls 5995
            push bc		; Hyp.cls 5996
            call sd_shut_in         ; (the SD card's file, when it is one) [5997]
            pop bc		; Hyp.cls 5998
    ELSE		; Hyp.cls 5999
            push bc		; Hyp.cls 6000
            call #BC7A              ; CAS IN CLOSE [6001]
            di		; Hyp.cls 6002
            pop bc		; Hyp.cls 6003
    ENDIF		; Hyp.cls 6004
asm_1_5979_n_fs_out:		; Hyp.cls 6005
            ld a, (var_hyp_fout)		; Hyp.cls 6006
            cp b		; Hyp.cls 6007
            jr nz, asm_1_5979_n_fs_done		; Hyp.cls 6008
            xor a		; Hyp.cls 6009
            ld (var_hyp_fout), a		; Hyp.cls 6010
    IFDEF NTC_MSXDOS		; Hyp.cls 6011
            call sd_shut_out		; Hyp.cls 6012
    ELSE		; Hyp.cls 6013
            call #BC8F              ; CAS OUT CLOSE [6014]
            di		; Hyp.cls 6015
    ENDIF		; Hyp.cls 6016
asm_1_5979_n_fs_done:		; Hyp.cls 6017
            ld bc, (ntc_rampt)		; Hyp.cls 6018
    IFDEF NTC_MSXDOS		; Hyp.cls 6019
            call msx_win		; Hyp.cls 6020
    ELSE		; Hyp.cls 6021
            out (c), c		; Hyp.cls 6022
    ENDIF		; Hyp.cls 6023
            ld sp, (var_hyp_hsp)		; Hyp.cls 6024
			ret			; end of #asm

fn_hyp_usesvc:		; sub usesvc (asm keyword), Hyp.cls line 6050
            ld hl, (ntc_rampt)		; Hyp.cls 6051
            ld (var_hyp_svp), hl		; Hyp.cls 6052
			ret			; end of #asm

asm_1_6069_n:		; #asm, Hyp.cls line 6069 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 6070
            ld sp, (ntc_csp)		; Hyp.cls 6071
            ld (asm_1_6069_n_sv_ix), ix		; Hyp.cls 6072
            ld (asm_1_6069_n_sv_iy), iy		; Hyp.cls 6073
            di		; Hyp.cls 6074
            ld a, (var_hyp_svc_t)		; Hyp.cls 6075
            or a		; Hyp.cls 6076
            jr z, asm_1_6069_n_sv_inst		; Hyp.cls 6077
            ld bc, (var_hyp_svp)		; Hyp.cls 6078
    IFDEF NTC_MSXDOS		; Hyp.cls 6079
            call msx_win		; Hyp.cls 6080
    ELSE		; Hyp.cls 6081
            out (c), c		; Hyp.cls 6082
    ENDIF		; Hyp.cls 6083
            call asm_1_6069_n_sv_go              ; (in the service page) A = the answer [6084]
asm_1_6069_n_sv_back:		; Hyp.cls 6085
            di		; Hyp.cls 6086
            ld l, a		; Hyp.cls 6087
            ld h, 0		; Hyp.cls 6088
            ld (var_hyp_svc_svc), hl		; Hyp.cls 6089
            ld bc, (ntc_rampt)      ; the page that was in the window back [6090]
    IFDEF NTC_MSXDOS		; Hyp.cls 6091
            call msx_win		; Hyp.cls 6092
    ELSE		; Hyp.cls 6093
            out (c), c		; Hyp.cls 6094
    ENDIF		; Hyp.cls 6095
            ld ix, (asm_1_6069_n_sv_ix)		; Hyp.cls 6096
            ld iy, (asm_1_6069_n_sv_iy)		; Hyp.cls 6097
            ld sp, (var_hyp_hsp)		; Hyp.cls 6098
            jp asm_1_6069_n_sv_exit		; Hyp.cls 6099
asm_1_6069_n_sv_inst:		; Hyp.cls 6100
            ld hl, #6000		; Hyp.cls 6101
asm_1_6069_n_sv_in_lp:		; Hyp.cls 6102
            push hl		; Hyp.cls 6103
            ld bc, #7FC0            ; main RAM's own [6104]
    IFDEF NTC_MSXDOS		; Hyp.cls 6105
            call msx_win		; Hyp.cls 6106
    ELSE		; Hyp.cls 6107
            out (c), c		; Hyp.cls 6108
    ENDIF		; Hyp.cls 6109
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6110
            ld bc, 128		; Hyp.cls 6111
            ldir		; Hyp.cls 6112
            ld bc, (var_hyp_svp)		; Hyp.cls 6113
    IFDEF NTC_MSXDOS		; Hyp.cls 6114
            call msx_win		; Hyp.cls 6115
    ELSE		; Hyp.cls 6116
            out (c), c		; Hyp.cls 6117
    ENDIF		; Hyp.cls 6118
            pop de		; Hyp.cls 6119
            push de		; Hyp.cls 6120
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6121
            ld bc, 128		; Hyp.cls 6122
            ldir		; Hyp.cls 6123
            pop hl		; Hyp.cls 6124
            ld bc, 128		; Hyp.cls 6125
            add hl, bc		; Hyp.cls 6126
            ld de, asm_1_6069_n_sv_end		; Hyp.cls 6127
            or a		; Hyp.cls 6128
            sbc hl, de		; Hyp.cls 6129
            add hl, de		; Hyp.cls 6130
            jr c, asm_1_6069_n_sv_in_lp		; Hyp.cls 6131
            xor a		; Hyp.cls 6132
            jr asm_1_6069_n_sv_back		; Hyp.cls 6133
asm_1_6069_n_sv_ix:      dw 0		; Hyp.cls 6134
asm_1_6069_n_sv_iy:      dw 0		; Hyp.cls 6135
; sv_dx - A bytes (1-128) from HL to DE through buf: IX = HL's RAM setting, IY = DE's (0: none -
; main RAM outside the window); the service page back in the window after. HL, DE on past them
asm_1_6069_n_sv_dx:		; Hyp.cls 6138
            ld (asm_1_6069_n_sv_dxn), a		; Hyp.cls 6139
            push de		; Hyp.cls 6140
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6141
            push ix		; Hyp.cls 6142
            pop bc		; Hyp.cls 6143
            inc b		; Hyp.cls 6144
            dec b		; Hyp.cls 6145
            jr z, asm_1_6069_n_sv_dx1		; Hyp.cls 6146
    IFDEF NTC_MSXDOS		; Hyp.cls 6147
            call msx_win		; Hyp.cls 6148
    ELSE		; Hyp.cls 6149
            out (c), c		; Hyp.cls 6150
    ENDIF		; Hyp.cls 6151
asm_1_6069_n_sv_dx1:		; Hyp.cls 6152
            ld c, a		; Hyp.cls 6153
            ld b, 0		; Hyp.cls 6154
            ldir		; Hyp.cls 6155
            pop de		; Hyp.cls 6156
            push hl		; Hyp.cls 6157
            push iy		; Hyp.cls 6158
            pop bc		; Hyp.cls 6159
            inc b		; Hyp.cls 6160
            dec b		; Hyp.cls 6161
            jr z, asm_1_6069_n_sv_dx2		; Hyp.cls 6162
    IFDEF NTC_MSXDOS		; Hyp.cls 6163
            call msx_win		; Hyp.cls 6164
    ELSE		; Hyp.cls 6165
            out (c), c		; Hyp.cls 6166
    ENDIF		; Hyp.cls 6167
asm_1_6069_n_sv_dx2:		; Hyp.cls 6168
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6169
            ld a, (asm_1_6069_n_sv_dxn)		; Hyp.cls 6170
            ld c, a		; Hyp.cls 6171
            ld b, 0		; Hyp.cls 6172
            ldir		; Hyp.cls 6173
            pop hl		; Hyp.cls 6174
            ld bc, (var_hyp_svp)		; Hyp.cls 6175
    IFDEF NTC_MSXDOS		; Hyp.cls 6176
            call msx_win		; Hyp.cls 6177
    ELSE		; Hyp.cls 6178
            out (c), c		; Hyp.cls 6179
    ENDIF		; Hyp.cls 6180
            ret		; Hyp.cls 6181
asm_1_6069_n_sv_dxn:     db 0		; Hyp.cls 6182
asm_1_6069_n_sv_exit:		; Hyp.cls 9240
			ret			; end of #asm

asm_1_9252_n:		; #asm, Hyp.cls line 9252 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 9253
            ld sp, (ntc_csp)		; Hyp.cls 9254
            ld (asm_1_9252_n_dv_ix), ix		; Hyp.cls 9255
            ld (asm_1_9252_n_dv_iy), iy		; Hyp.cls 9256
            ld hl, 0		; Hyp.cls 9257
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9258
            ld hl, (var_hyp_drive_letter)		; Hyp.cls 9259
            ld (var_hyp_hdr), hl		; Hyp.cls 9260
            IF NTC_ROMLIB = 0		; Hyp.cls 9261
            ld a, (var_hyp_drs + 1)		; Hyp.cls 9262
            or a		; Hyp.cls 9263
            jr z, asm_1_9252_n_dv_rsx		; Hyp.cls 9264
            ld (asm_1_9252_n_dv_blk + 2), hl		; Hyp.cls 9265
            di		; Hyp.cls 9266
            ld bc, (var_hyp_drs)		; Hyp.cls 9267
    IFDEF NTC_MSXDOS		; Hyp.cls 9268
            call msx_win		; Hyp.cls 9269
    ELSE		; Hyp.cls 9270
            out (c), c		; Hyp.cls 9271
    ENDIF		; Hyp.cls 9272
            ld ix, asm_1_9252_n_dv_blk		; Hyp.cls 9273
            call #4000		; Hyp.cls 9274
            ld bc, (ntc_rampt)		; Hyp.cls 9275
    IFDEF NTC_MSXDOS		; Hyp.cls 9276
            call msx_win		; Hyp.cls 9277
    ELSE		; Hyp.cls 9278
            out (c), c		; Hyp.cls 9279
    ENDIF		; Hyp.cls 9280
            jr nc, asm_1_9252_n_dv_rsx		; Hyp.cls 9281
            ld hl, -1		; Hyp.cls 9282
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9283
            jr asm_1_9252_n_dv_done		; Hyp.cls 9284
asm_1_9252_n_dv_blk:     dw 114, 0, 0, 0, 0, 0, 0		; Hyp.cls 9285
            ENDIF		; Hyp.cls 9286
asm_1_9252_n_dv_rsx:		; Hyp.cls 9287
    IFDEF NTC_MSXDOS		; Hyp.cls 9288
            jr asm_1_9252_n_dv_done              ; zxn: no ROM commands (KL FIND COMMAND): False [9289]
    ENDIF		; Hyp.cls 9290
            ld a, (var_hyp_drive_letter)		; Hyp.cls 9291
            or #80                  ; a one letter command name: its last letter + #80 [9292]
            ld (asm_1_9252_n_dv_nm), a		; Hyp.cls 9293
            ld hl, asm_1_9252_n_dv_nm		; Hyp.cls 9294
            call #BCD4              ; KL FIND COMMAND: carry = found, C = its ROM, HL = its address [9295]
            di		; Hyp.cls 9296
            jr nc, asm_1_9252_n_dv_done		; Hyp.cls 9297
            xor a                   ; no parameters [9298]
            call #001B              ; KL FAR PCALL [9299]
            di		; Hyp.cls 9300
            ld hl, -1		; Hyp.cls 9301
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9302
            jr asm_1_9252_n_dv_done		; Hyp.cls 9303
asm_1_9252_n_dv_nm:      db 0		; Hyp.cls 9304
asm_1_9252_n_dv_ix:      dw 0		; Hyp.cls 9305
asm_1_9252_n_dv_iy:      dw 0		; Hyp.cls 9306
asm_1_9252_n_dv_done:		; Hyp.cls 9307
            ld ix, (asm_1_9252_n_dv_ix)		; Hyp.cls 9308
            ld iy, (asm_1_9252_n_dv_iy)		; Hyp.cls 9309
            ld sp, (var_hyp_hsp)		; Hyp.cls 9310
			ret			; end of #asm

fn_hot_row:		; function row (asm keyword), Hot.cls line 91
            pop hl                  ; r [92]
            ld e, (hl)		; Hot.cls 93
            in a, (#AA)		; Hot.cls 94
            and #F0		; Hot.cls 95
            or e		; Hot.cls 96
            out (#AA), a		; Hot.cls 97
            in a, (#A9)		; Hot.cls 98
            pop hl                  ; the result [99]
            ld (hl), a		; Hot.cls 100
            inc hl		; Hot.cls 101
            ld (hl), 0		; Hot.cls 102
			ret			; end of #asm

asm_5_29_n:		; #asm, V9.cls line 29 (normal)
            ld (var_v9_vsp), sp		; V9.cls 30
            ld sp, (ntc_csp)		; V9.cls 31
            ld hl, 0		; V9.cls 32
            ld a, #15		; V9.cls 33
            call asm_5_29_n_v9_pr1		; V9.cls 34
            jr nz, asm_5_29_n_v9pb_no		; V9.cls 35
            ld a, #2A		; V9.cls 36
            call asm_5_29_n_v9_pr1		; V9.cls 37
            jr nz, asm_5_29_n_v9pb_no		; V9.cls 38
            dec hl                  ; True [39]
asm_5_29_n_v9pb_no:		; V9.cls 40
            ld (var_v9_probe_probe), hl		; V9.cls 41
            xor a                   ; the backdrop 0 again [42]
            ld e, 15		; V9.cls 43
            call v9_reg		; V9.cls 44
            ld sp, (var_v9_vsp)		; V9.cls 45
            jr asm_5_29_n_v9pb_end		; V9.cls 46
asm_5_29_n_v9_pr1:                             ; A to R#15 and read back: Z when it is the same [47]
            ld d, a		; V9.cls 48
            ld e, 15		; V9.cls 49
            call v9_reg		; V9.cls 50
            ld bc, #FF64		; V9.cls 51
            ld a, 15		; V9.cls 52
            out (c), a		; V9.cls 53
            dec c		; V9.cls 54
            in a, (c)		; V9.cls 55
            cp d		; V9.cls 56
            ret		; V9.cls 57
asm_5_29_n_v9pb_end:		; V9.cls 58
			ret			; end of #asm

asm_5_67_n:		; #asm, V9.cls line 67 (normal)
            ld (var_v9_vsp), sp		; V9.cls 68
            ld sp, (ntc_csp)		; V9.cls 69
            ld a, (var_v9_init_pal)		; V9.cls 70
            call v9_init		; V9.cls 71
    IFDEF NTC_MSXDOS		; V9.cls 72
            ld a, 32                ; the main ROM's font (CGTABL), a character at a time [73]
asm_5_67_n_v9in_ch:		; V9.cls 74
            push af		; V9.cls 75
            ld l, a		; V9.cls 76
            ld h, 0		; V9.cls 77
            add hl, hl		; V9.cls 78
            add hl, hl		; V9.cls 79
            add hl, hl		; V9.cls 80
            ex de, hl               ; DE = the character * 8 [81]
            ld a, (#FCC1)		; V9.cls 82
            ld hl, 4		; V9.cls 83
            push de		; V9.cls 84
            push af		; V9.cls 85
            call #000C              ; RDSLT: CGTABL's low byte [86]
            ld e, a		; V9.cls 87
            pop af		; V9.cls 88
            push de		; V9.cls 89
            inc hl		; V9.cls 90
            call #000C              ; its high byte [91]
            pop de		; V9.cls 92
            ld d, a		; V9.cls 93
            pop hl		; V9.cls 94
            add hl, de              ; the character's 8 bytes there [95]
            ld de, asm_5_67_n_v9_gb		; V9.cls 96
            ld b, 8		; V9.cls 97
asm_5_67_n_v9in_b:		; V9.cls 98
            push bc		; V9.cls 99
            push de		; V9.cls 100
            ld a, (#FCC1)		; V9.cls 101
            push hl		; V9.cls 102
            call #000C              ; RDSLT [103]
            pop hl		; V9.cls 104
            pop de		; V9.cls 105
            pop bc		; V9.cls 106
            ld (de), a		; V9.cls 107
            inc de		; V9.cls 108
            inc hl		; V9.cls 109
            djnz asm_5_67_n_v9in_b		; V9.cls 110
            di		; V9.cls 111
            pop af		; V9.cls 112
            push af		; V9.cls 113
            ld hl, asm_5_67_n_v9_gb		; V9.cls 114
            call asm_5_67_n_v9_glyph		; V9.cls 115
            pop af		; V9.cls 116
            inc a		; V9.cls 117
            cp 128		; V9.cls 118
            jr nz, asm_5_67_n_v9in_ch		; V9.cls 119
    ELSE		; V9.cls 120
            ld bc, #7FC0            ; main RAM's own #4000-#7FFF: v9_f6 (window data) [121]
            out (c), c		; V9.cls 122
            ld a, 32		; V9.cls 123
            ld hl, v9_f6		; V9.cls 124
asm_5_67_n_v9in_ch:		; V9.cls 125
            push af		; V9.cls 126
            push hl		; V9.cls 127
            call asm_5_67_n_v9_glyph		; V9.cls 128
            pop hl		; V9.cls 129
            ld de, 8		; V9.cls 130
            add hl, de		; V9.cls 131
            pop af		; V9.cls 132
            inc a		; V9.cls 133
            cp 127		; V9.cls 134
            jr nz, asm_5_67_n_v9in_ch		; V9.cls 135
            ld bc, (ntc_rampt)      ; the window's page back [136]
            out (c), c		; V9.cls 137
    ENDIF		; V9.cls 138
            call v9_wait		; V9.cls 139
            ld a, #C2               ; R#8: the picture on (sprites off, 512K) [140]
            ld e, 8		; V9.cls 141
            call v9_reg		; V9.cls 142
            ld a, 1		; V9.cls 143
            ld (v9_on), a		; V9.cls 144
            ld sp, (var_v9_vsp)		; V9.cls 145
            jp asm_5_67_n_v9_end		; V9.cls 146

; ---- the routines (Hyp's Con, Say, Scr, Inks; real stack)
@v9_on:     db 0                    ; 1: the V9990 is the console [149]
@v9_tr:     db 0                    ; the ring's row at the screen's top (the CPC's Con) [150]
asm_5_67_n_v9_x0:      dw 16                   ; the left margin, pixels (v9_cols) [151]
asm_5_67_n_v9_gb:      ds 8                    ; (Init on the MSX: a character's 8 bytes) [152]
asm_5_67_n_v9_gx:      db 0                    ; v9_glyph: its byte in the font's line, the font's line [153]
asm_5_67_n_v9_gy:      db 0		; V9.cls 154
asm_5_67_n_v9_cb:      ds 21                   ; a block command's R#32-R#52 [155]
asm_5_67_n_v9_rs:      db 6, #95, 8, #42, 9, 0, 13, 0, 15, 0, 16, 0, 17, 0, 18, #40, 19, 0, 20, 0		; V9.cls 156
            db 21, 0, 22, 0, 23, 0, 24, 0, 25, 0, 26, 0, 27, 0, 28, 0, #FF		; V9.cls 157
; v9_reg - E = a register, A = its value. HL, DE kept
@v9_reg:		; V9.cls 159
            ld bc, #FF64		; V9.cls 160
            out (c), e		; V9.cls 161
            dec c		; V9.cls 162
            out (c), a		; V9.cls 163
            ret		; V9.cls 164
; v9_wait - until the command running has ended (P#5 bit 0: CE)
@v9_wait:		; V9.cls 166
            ld bc, #FF65		; V9.cls 167
asm_5_67_n_v9wt_lp:		; V9.cls 168
            in a, (c)		; V9.cls 169
            rra		; V9.cls 170
            jr c, asm_5_67_n_v9wt_lp		; V9.cls 171
            ret		; V9.cls 172
; v9_cmd - v9_cb to R#32-R#52 (the last: the command), once the one before has ended
asm_5_67_n_v9_cmd:		; V9.cls 174
            call v9_wait		; V9.cls 175
            ld bc, #FF64		; V9.cls 176
            ld a, 32		; V9.cls 177
            out (c), a		; V9.cls 178
            dec c		; V9.cls 179
            ld hl, asm_5_67_n_v9_cb		; V9.cls 180
            ld e, 21		; V9.cls 181
asm_5_67_n_v9cm_lp:		; V9.cls 182
            ld a, (hl)		; V9.cls 183
            out (c), a		; V9.cls 184
            inc hl		; V9.cls 185
            dec e		; V9.cls 186
            jr nz, asm_5_67_n_v9cm_lp		; V9.cls 187
            ret		; V9.cls 188
; v9_init - A = 1 PAL, 0 NTSC: the chip reset, B3, the palette, lines 0-511 cleared (the picture off)
@v9_init:		; V9.cls 190
            and 1		; V9.cls 191
            rlca		; V9.cls 192
            rlca		; V9.cls 193
            rlca		; V9.cls 194
            push af                 ; R#7: bit 3 PAL [195]
            ld bc, #FF67		; V9.cls 196
            ld a, 2                 ; P#7: reset, then on (XTAL1) [197]
            out (c), a		; V9.cls 198
            xor a		; V9.cls 199
            out (c), a		; V9.cls 200
            ld hl, asm_5_67_n_v9_rs		; V9.cls 201
asm_5_67_n_v9i_lp:		; V9.cls 202
            ld e, (hl)		; V9.cls 203
            inc hl		; V9.cls 204
            ld a, e		; V9.cls 205
            cp #FF		; V9.cls 206
            jr z, asm_5_67_n_v9i_rd		; V9.cls 207
            ld a, (hl)		; V9.cls 208
            inc hl		; V9.cls 209
            call v9_reg		; V9.cls 210
            jr asm_5_67_n_v9i_lp		; V9.cls 211
asm_5_67_n_v9i_rd:		; V9.cls 212
            pop af		; V9.cls 213
            ld e, 7		; V9.cls 214
            call v9_reg		; V9.cls 215
            ld de, 1 * 256 + 24     ; blue paper, bright yellow pen (the CPC's) [216]
            call v9_pal		; V9.cls 217
            ld a, 80		; V9.cls 218
            call v9_cols		; V9.cls 219
            xor a		; V9.cls 220
            ld (v9_tr), a		; V9.cls 221
            call v9_top		; V9.cls 222
            ld hl, 0		; V9.cls 223
            ld de, 512		; V9.cls 224
            jp asm_5_67_n_v9_box0		; V9.cls 225
; v9_glyph - A = a character (32-127), HL = its 8 bytes (the left 6 pixels: bits 7-2): into the
; font's lines (256 + its line of 64 * 8), its 6 pixels 3 bytes (palette 1 the pen, 0 the paper)
asm_5_67_n_v9_glyph:		; V9.cls 228
            sub 32		; V9.cls 229
            ld c, a		; V9.cls 230
            and 63		; V9.cls 231
            ld b, a		; V9.cls 232
            add a, a		; V9.cls 233
            add a, b		; V9.cls 234
            ld (asm_5_67_n_v9_gx), a           ; its byte: (character and 63) * 3 [235]
            ld a, c		; V9.cls 236
            and 64		; V9.cls 237
            rrca		; V9.cls 238
            rrca		; V9.cls 239
            rrca		; V9.cls 240
            ld (asm_5_67_n_v9_gy), a           ; its line: 0 or 8 (+ 256) [241]
            ex de, hl		; V9.cls 242
            ld a, 0		; V9.cls 243
asm_5_67_n_v9g_lp:		; V9.cls 244
            push af		; V9.cls 245
            ld hl, asm_5_67_n_v9_gy		; V9.cls 246
            add a, (hl)		; V9.cls 247
            ld h, a		; V9.cls 248
            ld a, (asm_5_67_n_v9_gx)		; V9.cls 249
            ld l, a		; V9.cls 250
            ld bc, #FF64		; V9.cls 251
            xor a		; V9.cls 252
            out (c), a              ; R#0 on: the address to write at (+ #10000: line 256 on) [253]
            dec c		; V9.cls 254
            out (c), l		; V9.cls 255
            out (c), h		; V9.cls 256
            ld a, 1		; V9.cls 257
            out (c), a		; V9.cls 258
            ld a, (de)		; V9.cls 259
            inc de		; V9.cls 260
            ld h, a		; V9.cls 261
            ld bc, #FF60		; V9.cls 262
            ld l, 3		; V9.cls 263
asm_5_67_n_v9g_b:		; V9.cls 264
            xor a		; V9.cls 265
            rlc h		; V9.cls 266
            jr nc, asm_5_67_n_v9g_b1		; V9.cls 267
            ld a, #10		; V9.cls 268
asm_5_67_n_v9g_b1:		; V9.cls 269
            rlc h		; V9.cls 270
            jr nc, asm_5_67_n_v9g_b2		; V9.cls 271
            or #01		; V9.cls 272
asm_5_67_n_v9g_b2:		; V9.cls 273
            out (c), a		; V9.cls 274
            dec l		; V9.cls 275
            jr nz, asm_5_67_n_v9g_b		; V9.cls 276
            pop af		; V9.cls 277
            inc a		; V9.cls 278
            cp 8		; V9.cls 279
            jr nz, asm_5_67_n_v9g_lp		; V9.cls 280
            ret		; V9.cls 281
; v9_cell - A = a character, H = the ring's row, L = its column: copied from the font (LMMM)
@v9_cell:		; V9.cls 283
            sub 32		; V9.cls 284
            cp 96		; V9.cls 285
            jr c, asm_5_67_n_v9c_ok		; V9.cls 286
            ld a, '?' - 32		; V9.cls 287
asm_5_67_n_v9c_ok:		; V9.cls 288
            ld c, a		; V9.cls 289
            push hl		; V9.cls 290
            and 63		; V9.cls 291
            ld e, a		; V9.cls 292
            ld d, 0		; V9.cls 293
            ld h, d		; V9.cls 294
            ld l, e		; V9.cls 295
            add hl, hl		; V9.cls 296
            add hl, de		; V9.cls 297
            add hl, hl		; V9.cls 298
            ld (asm_5_67_n_v9_cb), hl          ; SX = (character and 63) * 6 [299]
            ld a, c		; V9.cls 300
            and 64		; V9.cls 301
            rrca		; V9.cls 302
            rrca		; V9.cls 303
            rrca		; V9.cls 304
            ld l, a		; V9.cls 305
            ld h, 1		; V9.cls 306
            ld (asm_5_67_n_v9_cb + 2), hl      ; SY = 256 + 0 / 8 [307]
            pop hl		; V9.cls 308
            call asm_5_67_n_v9_dxy             ; DX, DY: the cell [309]
            ld hl, 6		; V9.cls 310
            ld (asm_5_67_n_v9_cb + 8), hl      ; NX [311]
            ld l, 8		; V9.cls 312
            ld (asm_5_67_n_v9_cb + 10), hl     ; NY [313]
            ld hl, #0C00            ; ARG 0, LOP: WC = SC [314]
            ld (asm_5_67_n_v9_cb + 12), hl		; V9.cls 315
            ld hl, #FFFF		; V9.cls 316
            ld (asm_5_67_n_v9_cb + 14), hl     ; the write mask [317]
            ld a, #40               ; LMMM [318]
            ld (asm_5_67_n_v9_cb + 20), a		; V9.cls 319
            jp asm_5_67_n_v9_cmd		; V9.cls 320
; v9_dxy - H = ring row, L = column: DX = the margin + L * 6, DY = H * 8
asm_5_67_n_v9_dxy:		; V9.cls 322
            ld a, h		; V9.cls 323
            add a, a		; V9.cls 324
            add a, a		; V9.cls 325
            add a, a		; V9.cls 326
            ld (asm_5_67_n_v9_cb + 6), a		; V9.cls 327
            xor a		; V9.cls 328
            ld (asm_5_67_n_v9_cb + 7), a		; V9.cls 329
            ld e, l		; V9.cls 330
            ld d, 0		; V9.cls 331
            ld h, d		; V9.cls 332
            ld l, e		; V9.cls 333
            add hl, hl		; V9.cls 334
            add hl, de		; V9.cls 335
            add hl, hl		; V9.cls 336
            ld de, (asm_5_67_n_v9_x0)		; V9.cls 337
            add hl, de		; V9.cls 338
            ld (asm_5_67_n_v9_cb + 4), hl		; V9.cls 339
            ret		; V9.cls 340
; v9_xcur - H = ring row, L = column: the cell's last line XORed (palette 0 <-> 1: the cursor)
@v9_xcur:		; V9.cls 342
            call asm_5_67_n_v9_dxy		; V9.cls 343
            ld a, (asm_5_67_n_v9_cb + 6)		; V9.cls 344
            add a, 7		; V9.cls 345
            ld (asm_5_67_n_v9_cb + 6), a		; V9.cls 346
            ld hl, 6		; V9.cls 347
            ld (asm_5_67_n_v9_cb + 8), hl		; V9.cls 348
            ld l, 1		; V9.cls 349
            ld (asm_5_67_n_v9_cb + 10), hl		; V9.cls 350
            ld hl, #0600            ; ARG 0, LOP: WC = SC XOR DC [351]
            ld (asm_5_67_n_v9_cb + 12), hl		; V9.cls 352
            ld a, #11		; V9.cls 353
            jr asm_5_67_n_v9_lmmv		; V9.cls 354
; v9_clrow - A = a ring row: its 8 lines the paper, the whole width
@v9_clrow:		; V9.cls 356
            add a, a		; V9.cls 357
            add a, a		; V9.cls 358
            add a, a		; V9.cls 359
            ld l, a		; V9.cls 360
            ld h, 0		; V9.cls 361
            ld de, 8		; V9.cls 362
; v9_box0 - HL = the first line, DE = lines: the paper, the whole width (512)
asm_5_67_n_v9_box0:		; V9.cls 364
            ld (asm_5_67_n_v9_cb + 6), hl		; V9.cls 365
            ld (asm_5_67_n_v9_cb + 10), de		; V9.cls 366
            ld hl, 0		; V9.cls 367
            ld (asm_5_67_n_v9_cb + 4), hl		; V9.cls 368
            ld hl, 512		; V9.cls 369
            ld (asm_5_67_n_v9_cb + 8), hl		; V9.cls 370
            ld hl, #0C00		; V9.cls 371
            ld (asm_5_67_n_v9_cb + 12), hl		; V9.cls 372
            xor a		; V9.cls 373
; v9_lmmv - A = FC's byte (the colour in both pixels): LMMV with the rest of v9_cb as set
asm_5_67_n_v9_lmmv:		; V9.cls 375
            ld (asm_5_67_n_v9_cb + 16), a		; V9.cls 376
            ld (asm_5_67_n_v9_cb + 17), a		; V9.cls 377
            ld hl, #FFFF		; V9.cls 378
            ld (asm_5_67_n_v9_cb + 14), hl		; V9.cls 379
            ld a, #20               ; LMMV [380]
            ld (asm_5_67_n_v9_cb + 20), a		; V9.cls 381
            jp asm_5_67_n_v9_cmd		; V9.cls 382
; v9_clrall - the ring (lines 0-255) the paper
@v9_clrall:		; V9.cls 384
            ld hl, 0		; V9.cls 385
            ld de, 256		; V9.cls 386
            jr asm_5_67_n_v9_box0		; V9.cls 387
; v9_top - A = the ring row at the screen's top: SCAY = A * 8 (R#17, then R#18: rolled at 256)
@v9_top:		; V9.cls 389
            and 31		; V9.cls 390
            add a, a		; V9.cls 391
            add a, a		; V9.cls 392
            add a, a		; V9.cls 393
            ld e, 17		; V9.cls 394
            call v9_reg		; V9.cls 395
            ld a, #40		; V9.cls 396
            ld e, 18		; V9.cls 397
            jp v9_reg		; V9.cls 398
; v9_cols - A = the screen's columns: the left margin (512 - A * 6) / 2
@v9_cols:		; V9.cls 400
            ld e, a		; V9.cls 401
            ld d, 0		; V9.cls 402
            ld h, d		; V9.cls 403
            ld l, e		; V9.cls 404
            add hl, hl		; V9.cls 405
            add hl, de		; V9.cls 406
            ex de, hl		; V9.cls 407
            ld hl, 256		; V9.cls 408
            or a		; V9.cls 409
            sbc hl, de		; V9.cls 410
            jr nc, asm_5_67_n_v9co_ok		; V9.cls 411
            ld hl, 0		; V9.cls 412
asm_5_67_n_v9co_ok:		; V9.cls 413
            ld (asm_5_67_n_v9_x0), hl		; V9.cls 414
            ret		; V9.cls 415
; v9_pal - D = the paper, E = the pen: CPC firmware colours (0-26: 9 * green + 3 * red + blue,
; each 0-2) into palette 0 and 1
@v9_pal:		; V9.cls 418
            push de		; V9.cls 419
            xor a		; V9.cls 420
            ld e, 14		; V9.cls 421
            call v9_reg             ; R#14: palette 0, its red first [422]
            pop de		; V9.cls 423
            push de		; V9.cls 424
            ld a, d		; V9.cls 425
            call asm_5_67_n_v9_rgb		; V9.cls 426
            pop de		; V9.cls 427
            ld a, e		; V9.cls 428
asm_5_67_n_v9_rgb:                             ; A = a firmware colour: its red, green, blue to P#1 [429]
            ld d, 0		; V9.cls 430
asm_5_67_n_v9rg_9:		; V9.cls 431
            cp 9		; V9.cls 432
            jr c, asm_5_67_n_v9rg_3		; V9.cls 433
            sub 9		; V9.cls 434
            inc d                   ; D = green [435]
            jr asm_5_67_n_v9rg_9		; V9.cls 436
asm_5_67_n_v9rg_3:		; V9.cls 437
            ld e, 0		; V9.cls 438
asm_5_67_n_v9rg_3l:		; V9.cls 439
            cp 3		; V9.cls 440
            jr c, asm_5_67_n_v9rg_b		; V9.cls 441
            sub 3		; V9.cls 442
            inc e                   ; E = red, A = blue [443]
            jr asm_5_67_n_v9rg_3l		; V9.cls 444
asm_5_67_n_v9rg_b:		; V9.cls 445
            ld bc, #FF61		; V9.cls 446
            push af		; V9.cls 447
            ld a, e		; V9.cls 448
            call asm_5_67_n_v9_lvl		; V9.cls 449
            out (c), a		; V9.cls 450
            ld a, d		; V9.cls 451
            call asm_5_67_n_v9_lvl		; V9.cls 452
            out (c), a		; V9.cls 453
            pop af		; V9.cls 454
            call asm_5_67_n_v9_lvl		; V9.cls 455
            out (c), a		; V9.cls 456
            ret		; V9.cls 457
asm_5_67_n_v9_lvl:                             ; 0, 1, 2 -> 0, 15, 31 (5 bits) [458]
            or a		; V9.cls 459
            ret z		; V9.cls 460
            dec a		; V9.cls 461
            ld a, 15		; V9.cls 462
            ret z		; V9.cls 463
            ld a, 31		; V9.cls 464
            ret		; V9.cls 465
; v9_off - the picture off (R#8: DISP 0 - the backdrop only)
@v9_off:		; V9.cls 467
            call v9_wait		; V9.cls 468
            ld a, #42		; V9.cls 469
            ld e, 8		; V9.cls 470
            jp v9_reg		; V9.cls 471
asm_5_67_n_v9_end:		; V9.cls 472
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

fn_memory_pagetype:		; function pagetype (asm keyword), Memory.cls line 110
            pop hl		; Memory.cls 111
            ld e, (hl)		; Memory.cls 112
            inc hl		; Memory.cls 113
            ld d, (hl)		; Memory.cls 114
            ld (mem_a1), de		; Memory.cls 115
            pop hl		; Memory.cls 116
            ld (mem_res), hl		; Memory.cls 117
            ld hl, mem_pagetype		; Memory.cls 118
            jp mem_go		; Memory.cls 119
			ret			; end of #asm

fn_memory_tableend:		; function tableend (asm keyword), Memory.cls line 146
            pop hl		; Memory.cls 147
            ld (mem_res), hl		; Memory.cls 148
            ld hl, mem_tableend		; Memory.cls 149
            jp mem_go		; Memory.cls 150
			ret			; end of #asm

fn_memory_top:		; function top (asm keyword), Memory.cls line 176
            pop hl		; Memory.cls 177
            ld (mem_res), hl		; Memory.cls 178
            ld hl, mem_top		; Memory.cls 179
            jp mem_go		; Memory.cls 180
			ret			; end of #asm

fn_memory_map:		; function map (asm keyword), Memory.cls line 196
            pop hl		; Memory.cls 197
            ld e, (hl)		; Memory.cls 198
            inc hl		; Memory.cls 199
            ld d, (hl)		; Memory.cls 200
            ld (mem_a1), de		; Memory.cls 201
            pop hl		; Memory.cls 202
            ld e, (hl)		; Memory.cls 203
            inc hl		; Memory.cls 204
            ld d, (hl)		; Memory.cls 205
            ld (mem_a2), de		; Memory.cls 206
            pop hl		; Memory.cls 207
            ld (mem_res), hl		; Memory.cls 208
            ld hl, mem_map		; Memory.cls 209
            jp mem_go0		; Memory.cls 210
			ret			; end of #asm

fn_memory_allocpage:		; function allocpage (asm keyword), Memory.cls line 219
            pop hl		; Memory.cls 220
            ld e, (hl)		; Memory.cls 221
            inc hl		; Memory.cls 222
            ld d, (hl)		; Memory.cls 223
            ld (mem_a1), de		; Memory.cls 224
            pop hl		; Memory.cls 225
            ld (mem_res), hl		; Memory.cls 226
            ld hl, mem_allocpage		; Memory.cls 227
            jp mem_go		; Memory.cls 228
			ret			; end of #asm

fn_memory_freepage:		; function freepage (asm keyword), Memory.cls line 235
            pop hl		; Memory.cls 236
            ld e, (hl)		; Memory.cls 237
            inc hl		; Memory.cls 238
            ld d, (hl)		; Memory.cls 239
            ld (mem_a1), de		; Memory.cls 240
            pop hl		; Memory.cls 241
            ld (mem_res), hl		; Memory.cls 242
            ld hl, mem_freepage		; Memory.cls 243
            jp mem_go		; Memory.cls 244
			ret			; end of #asm

fn_memory_selectpage:		; function selectpage (asm keyword), Memory.cls line 250
            pop hl		; Memory.cls 251
            ld e, (hl)		; Memory.cls 252
            inc hl		; Memory.cls 253
            ld d, (hl)		; Memory.cls 254
            ld (mem_a1), de		; Memory.cls 255
            pop hl		; Memory.cls 256
            ld (mem_res), hl		; Memory.cls 257
            ld hl, mem_selpage		; Memory.cls 258
            jp mem_go		; Memory.cls 259
			ret			; end of #asm

fn_memory_readbyte:		; function readbyte (asm keyword), Memory.cls line 340
            pop hl		; Memory.cls 341
            ld (mem_a1), hl		; Memory.cls 342
            pop hl		; Memory.cls 343
            ld (mem_res), hl		; Memory.cls 344
            ld hl, mem_readbyte		; Memory.cls 345
            jp mem_go		; Memory.cls 346
			ret			; end of #asm

fn_memory_readword:		; function readword (asm keyword), Memory.cls line 351
            pop hl		; Memory.cls 352
            ld (mem_a1), hl		; Memory.cls 353
            pop hl		; Memory.cls 354
            ld (mem_res), hl		; Memory.cls 355
            ld hl, mem_readword		; Memory.cls 356
            jp mem_go		; Memory.cls 357
			ret			; end of #asm

fn_memory_writebyte:		; sub writebyte (asm keyword), Memory.cls line 362
            pop hl		; Memory.cls 363
            ld (mem_a1), hl		; Memory.cls 364
            pop hl		; Memory.cls 365
            ld e, (hl)		; Memory.cls 366
            inc hl		; Memory.cls 367
            ld d, (hl)		; Memory.cls 368
            ld (mem_a2), de		; Memory.cls 369
            ld hl, mem_writebyte		; Memory.cls 370
            jp mem_go0		; Memory.cls 371
			ret			; end of #asm

fn_memory_writeword:		; sub writeword (asm keyword), Memory.cls line 376
            pop hl		; Memory.cls 377
            ld (mem_a1), hl		; Memory.cls 378
            pop hl		; Memory.cls 379
            ld e, (hl)		; Memory.cls 380
            inc hl		; Memory.cls 381
            ld d, (hl)		; Memory.cls 382
            ld (mem_a2), de		; Memory.cls 383
            ld hl, mem_writeword		; Memory.cls 384
            jp mem_go0		; Memory.cls 385
			ret			; end of #asm

fn_memory_copy:		; function copy (asm keyword), Memory.cls line 393
            pop hl		; Memory.cls 394
            ld (mem_a1), hl		; Memory.cls 395
            pop hl		; Memory.cls 396
            ld (mem_a2), hl		; Memory.cls 397
            pop hl		; Memory.cls 398
            ld e, (hl)		; Memory.cls 399
            inc hl		; Memory.cls 400
            ld d, (hl)		; Memory.cls 401
            ld (mem_a3), de		; Memory.cls 402
            pop hl		; Memory.cls 403
            ld (mem_res), hl		; Memory.cls 404
            ld hl, mem_copy		; Memory.cls 405
            jp mem_go		; Memory.cls 406
			ret			; end of #asm

fn_memory_banks:		; function banks (asm keyword), Memory.cls line 415
            pop hl		; Memory.cls 416
            ld (mem_res), hl		; Memory.cls 417
            ld hl, mem_bankcount		; Memory.cls 418
            jp mem_go		; Memory.cls 419
			ret			; end of #asm

fn_memory_allocbank:		; function allocbank (asm keyword), Memory.cls line 425
            pop hl		; Memory.cls 426
            ld (mem_res), hl		; Memory.cls 427
            ld hl, mem_allocbank		; Memory.cls 428
            jp mem_go		; Memory.cls 429
			ret			; end of #asm


ntc_rg50_e:
			IF ($ < 32768) && (ntc_rg51_e - ntc_rg51 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg51:
; ============================================================
; Variables
; ============================================================

ntc_rg51_e:
			IF ($ < 32768) && (ntc_rg52_e - ntc_rg52 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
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
ntc_rg53:
for1_l:			dw 0
ntc_rg53_e:
			IF ($ < 32768) && (ntc_rg54_e - ntc_rg54 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg54:
			db 72			; capacity
var_tl:			ds 73
ntc_rg54_e:
			IF ($ < 32768) && (ntc_rg55_e - ntc_rg55 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg55:
var_v9_probe_probe:			dw 0
ntc_rg55_e:
			IF ($ < 32768) && (ntc_rg56_e - ntc_rg56 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg56:
var_k:			dw 0
ntc_rg56_e:
			IF ($ < 32768) && (ntc_rg57_e - ntc_rg57 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg57:
var_ns:			dw 0
ntc_rg57_e:
			IF ($ < 32768) && (ntc_rg58_e - ntc_rg58 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg58:
var_hp:			dw 0
ntc_rg58_e:
			IF ($ < 32768) && (ntc_rg59_e - ntc_rg59 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg59:
var_memory_selectpage_selectpage:			dw 0
ntc_rg59_e:
			IF ($ < 32768) && (ntc_rg60_e - ntc_rg60 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg60:
var_front:			dw 0
ntc_rg60_e:
			IF ($ < 32768) && (ntc_rg61_e - ntc_rg61 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg61:
var_dp:			dw 0
ntc_rg61_e:
			IF ($ < 32768) && (ntc_rg62_e - ntc_rg62 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg62:
var_bz:			dw 0
ntc_rg62_e:
			IF ($ < 32768) && (ntc_rg63_e - ntc_rg63 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg63:
var_hyp_filecall_filecall:			dw 0
ntc_rg63_e:
			IF ($ < 32768) && (ntc_rg64_e - ntc_rg64 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg64:
var_hyp_svc_svc:			dw 0
ntc_rg64_e:
			IF ($ < 32768) && (ntc_rg65_e - ntc_rg65 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg65:
for7_l:			dw 0
ntc_rg65_e:
			IF ($ < 32768) && (ntc_rg66_e - ntc_rg66 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg66:
var_memory_allocbank_allocbank:			dw 0
ntc_rg66_e:
			IF ($ < 32768) && (ntc_rg67_e - ntc_rg67 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg67:
var_memory_bankpage_bankpage:			dw 0
ntc_rg67_e:
			IF ($ < 32768) && (ntc_rg68_e - ntc_rg68 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg68:
var_hyp_setting_setting:			dw 0
ntc_rg68_e:
			IF ($ < 32768) && (ntc_rg69_e - ntc_rg69 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg69:
var_kwp:			dw 0
ntc_rg69_e:
			IF ($ < 32768) && (ntc_rg70_e - ntc_rg70 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg70:
			db 72			; capacity
var_a:			ds 73
ntc_rg70_e:
			IF ($ < 32768) && (ntc_rg71_e - ntc_rg71 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg71:
var_bd:			dw 0
ntc_rg71_e:
			IF ($ < 32768) && (ntc_rg72_e - ntc_rg72 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg72:
var_mz:			dw 0
ntc_rg72_e:
			IF ($ < 32768) && (ntc_rg73_e - ntc_rg73 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg73:
var_nz:			dw 0
ntc_rg73_e:
			IF ($ < 32768) && (ntc_rg74_e - ntc_rg74 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg74:
var_probediscs_probediscs:			dw 0
ntc_rg74_e:
			IF ($ < 32768) && (ntc_rg75_e - ntc_rg75 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg75:
var_hyp_drive_drive:			dw 0
ntc_rg75_e:
			IF ($ < 32768) && (ntc_rg76_e - ntc_rg76 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg76:
			db 16			; capacity
var_dn:			ds 17
ntc_rg76_e:
			IF ($ < 32768) && (ntc_rg77_e - ntc_rg77 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg77:
var_stamp:			dw 0
ntc_rg77_e:
			IF ($ < 32768) && (ntc_rg78_e - ntc_rg78 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg78:
var_bankstamp_bankstamp:			dw 0
ntc_rg78_e:
			IF ($ < 32768) && (ntc_rg79_e - ntc_rg79 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg79:
var_far_far:			dw 0, 0
ntc_rg79_e:
			IF ($ < 32768) && (ntc_rg80_e - ntc_rg80 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg80:
var_kra:			dw 0
ntc_rg80_e:
			IF ($ < 32768) && (ntc_rg81_e - ntc_rg81 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg81:
var_hyp_run_run:			dw 0
ntc_rg81_e:
			IF ($ < 32768) && (ntc_rg82_e - ntc_rg82 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg82:
var_hyp_count_count:			dw 0
ntc_rg82_e:
			IF ($ < 32768) && (ntc_rg83_e - ntc_rg83 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg83:
var_hyp_fn_fn:			dw 0
ntc_rg83_e:
			IF ($ < 32768) && (ntc_rg84_e - ntc_rg84 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg84:
p_serve_rs:			dw 0
ntc_rg84_e:
			IF ($ < 32768) && (ntc_rg85_e - ntc_rg85 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg85:
var_serve_t:			dw 0
ntc_rg85_e:
			IF ($ < 32768) && (ntc_rg86_e - ntc_rg86 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg86:
var_serve_c:			dw 0
ntc_rg86_e:
			IF ($ < 32768) && (ntc_rg87_e - ntc_rg87 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg87:
var_serve___sel21:			dw 0
ntc_rg87_e:
			IF ($ < 32768) && (ntc_rg88_e - ntc_rg88 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg88:
var_cw:			dw 0
ntc_rg88_e:
			IF ($ < 32768) && (ntc_rg89_e - ntc_rg89 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg89:
var_hyp_arg_arg:			dw 0
ntc_rg89_e:
			IF ($ < 32768) && (ntc_rg90_e - ntc_rg90 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg90:
var_ca:			dw 0
ntc_rg90_e:
			IF ($ < 32768) && (ntc_rg91_e - ntc_rg91 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg91:
var_hot_take_take:			dw 0
ntc_rg91_e:
			IF ($ < 32768) && (ntc_rg92_e - ntc_rg92 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg92:
var_hot_control_control:			dw 0
ntc_rg92_e:
			IF ($ < 32768) && (ntc_rg93_e - ntc_rg93 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg93:
var_hot_held_held:			dw 0
ntc_rg93_e:
			IF ($ < 32768) && (ntc_rg94_e - ntc_rg94 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg94:
var_nearp_nearp:			dw 0, 0
ntc_rg94_e:
			IF ($ < 32768) && (ntc_rg95_e - ntc_rg95 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg95:
var_memory_copy_copy:			dw 0
ntc_rg95_e:
			IF ($ < 32768) && (ntc_rg96_e - ntc_rg96 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg96:
var_hyp_scr_scr:			dw 0
ntc_rg96_e:
			IF ($ < 32768) && (ntc_rg97_e - ntc_rg97 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg97:
var_ramdisc_ramdisc:			dw 0
ntc_rg97_e:
			IF ($ < 32768) && (ntc_rg98_e - ntc_rg98 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg98:
var_storesize_storesize:			dw 0
ntc_rg98_e:
			IF ($ < 32768) && (ntc_rg99_e - ntc_rg99 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg99:
var_hyp_farptr_farptr:			dw 0, 0
ntc_rg99_e:
			IF ($ < 32768) && (ntc_rg100_e - ntc_rg100 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg100:
			db 60			; capacity
var_en:			ds 61
ntc_rg100_e:
			IF ($ < 32768) && (ntc_rg101_e - ntc_rg101 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg101:
			db 72			; capacity
var_memory_map_map:			ds 73
ntc_rg101_e:
			IF ($ < 32768) && (ntc_rg102_e - ntc_rg102 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg102:
var_hyp_shiftdown_shiftdown:			dw 0
ntc_rg102_e:
			IF ($ < 32768) && (ntc_rg103_e - ntc_rg103 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg103:
var_hyp_fileowns_fileowns:			dw 0
ntc_rg103_e:
			IF ($ < 32768) && (ntc_rg104_e - ntc_rg104 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg104:
var_hyp_t300_t300:			dw 0
ntc_rg104_e:
			IF ($ < 32768) && (ntc_rg105_e - ntc_rg105 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg105:
var_ksp:			dw 0
ntc_rg105_e:
			IF ($ < 32768) && (ntc_rg106_e - ntc_rg106 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg106:
p_kdin_rs:			dw 0
ntc_rg106_e:
			IF ($ < 32768) && (ntc_rg107_e - ntc_rg107 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg107:
var_kdin_p:			dw 0, 0		; parameters, one block
ntc_rg107_e:
			IF ($ < 32768) && (ntc_rg108_e - ntc_rg108 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg108:
p_kdout_rs:			dw 0
ntc_rg108_e:
			IF ($ < 32768) && (ntc_rg109_e - ntc_rg109 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg109:
var_kdout_p:			dw 0, 0		; parameters, one block
ntc_rg109_e:
			IF ($ < 32768) && (ntc_rg110_e - ntc_rg110 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg110:
p_kshow_rs:			dw 0
ntc_rg110_e:
			IF ($ < 32768) && (ntc_rg111_e - ntc_rg111 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg111:
var_kshow_n:			dw 0
ntc_rg111_e:
			IF ($ < 32768) && (ntc_rg112_e - ntc_rg112 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg112:
var_kshow_t:			dw 0
ntc_rg112_e:
			IF ($ < 32768) && (ntc_rg113_e - ntc_rg113 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg113:
p_quit_rs:			dw 0
ntc_rg113_e:
			IF ($ < 32768) && (ntc_rg114_e - ntc_rg114 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg114:
var_quit_n:			dw 0
ntc_rg114_e:
			IF ($ < 32768) && (ntc_rg115_e - ntc_rg115 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg115:
p_owncall_rs:			dw 0
ntc_rg115_e:
			IF ($ < 32768) && (ntc_rg116_e - ntc_rg116 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg116:
var_owncall_t:			dw 0
ntc_rg116_e:
			IF ($ < 32768) && (ntc_rg117_e - ntc_rg117 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg117:
var_owncall_f:			dw 0
ntc_rg117_e:
			IF ($ < 32768) && (ntc_rg118_e - ntc_rg118 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg118:
var_owncall_e:			dw 0
ntc_rg118_e:
			IF ($ < 32768) && (ntc_rg119_e - ntc_rg119 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg119:
var_owncall_j:			dw 0
ntc_rg119_e:
			IF ($ < 32768) && (ntc_rg120_e - ntc_rg120 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg120:
var_owncall_o:			dw 0
ntc_rg120_e:
			IF ($ < 32768) && (ntc_rg121_e - ntc_rg121 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg121:
var_owncall___sel43:			dw 0
ntc_rg121_e:
			IF ($ < 32768) && (ntc_rg122_e - ntc_rg122 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg122:
for46_l:			dw 0
ntc_rg122_e:
			IF ($ < 32768) && (ntc_rg123_e - ntc_rg123 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg123:
var_hyp_info_info:			dw 0
ntc_rg123_e:
			IF ($ < 32768) && (ntc_rg124_e - ntc_rg124 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg124:
var_memory_readword_readword:			dw 0
ntc_rg124_e:
			IF ($ < 32768) && (ntc_rg125_e - ntc_rg125 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg125:
p_ramdisc_rs:			dw 0
ntc_rg125_e:
			IF ($ < 32768) && (ntc_rg126_e - ntc_rg126 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg126:
var_ramdisc_t:			dw 0, 0		; parameters, one block
ntc_rg126_e:
			IF ($ < 32768) && (ntc_rg127_e - ntc_rg127 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg127:
var_ramdisc_g:			dw 0
ntc_rg127_e:
			IF ($ < 32768) && (ntc_rg128_e - ntc_rg128 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg128:
var_ramdisc_o:			dw 0
ntc_rg128_e:
			IF ($ < 32768) && (ntc_rg129_e - ntc_rg129 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg129:
var_ramdisc_f:			dw 0, 0
ntc_rg129_e:
			IF ($ < 32768) && (ntc_rg130_e - ntc_rg130 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg130:
p_storesize_rs:			dw 0
ntc_rg130_e:
			IF ($ < 32768) && (ntc_rg131_e - ntc_rg131 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg131:
var_storesize_t:			dw 0, 0		; parameters, one block
ntc_rg131_e:
			IF ($ < 32768) && (ntc_rg132_e - ntc_rg132 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg132:
var_storesize_n:			dw 0
ntc_rg132_e:
			IF ($ < 32768) && (ntc_rg133_e - ntc_rg133 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg133:
var_storesize_j:			dw 0
ntc_rg133_e:
			IF ($ < 32768) && (ntc_rg134_e - ntc_rg134 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg134:
var_storesize_g:			dw 0
ntc_rg134_e:
			IF ($ < 32768) && (ntc_rg135_e - ntc_rg135 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg135:
var_memory_freepage_freepage:			dw 0
ntc_rg135_e:
			IF ($ < 32768) && (ntc_rg136_e - ntc_rg136 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg136:
p_probediscs_rs:			dw 0
ntc_rg136_e:
			IF ($ < 32768) && (ntc_rg137_e - ntc_rg137 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg137:
var_probediscs_p:			dw 0
ntc_rg137_e:
			IF ($ < 32768) && (ntc_rg138_e - ntc_rg138 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg138:
var_probediscs_su:			dw 0
ntc_rg138_e:
			IF ($ < 32768) && (ntc_rg139_e - ntc_rg139 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg139:
var_probediscs_j:			dw 0
ntc_rg139_e:
			IF ($ < 32768) && (ntc_rg140_e - ntc_rg140 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg140:
var_probediscs_a:			dw 0
ntc_rg140_e:
			IF ($ < 32768) && (ntc_rg141_e - ntc_rg141 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg141:
var_probediscs_pg:			dw 0
ntc_rg141_e:
			IF ($ < 32768) && (ntc_rg142_e - ntc_rg142 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg142:
var_probediscs_r:			dw 0
ntc_rg142_e:
			IF ($ < 32768) && (ntc_rg143_e - ntc_rg143 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg143:
for60_l:			dw 0
ntc_rg143_e:
			IF ($ < 32768) && (ntc_rg144_e - ntc_rg144 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg144:
var_memory_pagetype_pagetype:			dw 0
ntc_rg144_e:
			IF ($ < 32768) && (ntc_rg145_e - ntc_rg145 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg145:
var_hyp_claimpage_claimpage:			dw 0
ntc_rg145_e:
			IF ($ < 32768) && (ntc_rg146_e - ntc_rg146 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg146:
p_nearp_rs:			dw 0
ntc_rg146_e:
			IF ($ < 32768) && (ntc_rg147_e - ntc_rg147 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg147:
var_nearp_p:			dw 0
ntc_rg147_e:
			IF ($ < 32768) && (ntc_rg148_e - ntc_rg148 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg148:
p_far_rs:			dw 0
ntc_rg148_e:
			IF ($ < 32768) && (ntc_rg149_e - ntc_rg149 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg149:
var_far_t:			dw 0, 0		; parameters, one block
ntc_rg149_e:
			IF ($ < 32768) && (ntc_rg150_e - ntc_rg150 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg150:
p_install_rs:			dw 0
ntc_rg150_e:
			IF ($ < 32768) && (ntc_rg151_e - ntc_rg151 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg151:
var_install_t:			dw 0
ntc_rg151_e:
			IF ($ < 32768) && (ntc_rg152_e - ntc_rg152 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg152:
var_install_p:			dw 0
ntc_rg152_e:
			IF ($ < 32768) && (ntc_rg153_e - ntc_rg153 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg153:
var_install_n:			dw 0
ntc_rg153_e:
			IF ($ < 32768) && (ntc_rg154_e - ntc_rg154 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg154:
var_hyp_seg_seg:			dw 0
ntc_rg154_e:
			IF ($ < 32768) && (ntc_rg155_e - ntc_rg155 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg155:
p_slotkeep_rs:			dw 0
ntc_rg155_e:
			IF ($ < 32768) && (ntc_rg156_e - ntc_rg156 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg156:
var_slotkeep_t:			dw 0
ntc_rg156_e:
			IF ($ < 32768) && (ntc_rg157_e - ntc_rg157 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg157:
var_slotkeep_n:			dw 0
ntc_rg157_e:
			IF ($ < 32768) && (ntc_rg158_e - ntc_rg158 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg158:
var_memory_readbyte_readbyte:			dw 0
ntc_rg158_e:
			IF ($ < 32768) && (ntc_rg159_e - ntc_rg159 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg159:
p_slotback_rs:			dw 0
ntc_rg159_e:
			IF ($ < 32768) && (ntc_rg160_e - ntc_rg160 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg160:
var_slotback_t:			dw 0
ntc_rg160_e:
			IF ($ < 32768) && (ntc_rg161_e - ntc_rg161 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg161:
var_slotback_n:			dw 0
ntc_rg161_e:
			IF ($ < 32768) && (ntc_rg162_e - ntc_rg162 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg162:
var_slotback_p:			dw 0
ntc_rg162_e:
			IF ($ < 32768) && (ntc_rg163_e - ntc_rg163 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg163:
p_bankstamp_rs:			dw 0
ntc_rg163_e:
			IF ($ < 32768) && (ntc_rg164_e - ntc_rg164 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg164:
var_bankstamp_p:			dw 0
ntc_rg164_e:
			IF ($ < 32768) && (ntc_rg165_e - ntc_rg165 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg165:
var_bankstamp_n:			dw 0
ntc_rg165_e:
			IF ($ < 32768) && (ntc_rg166_e - ntc_rg166 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg166:
var_bankstamp_i:			dw 0
ntc_rg166_e:
			IF ($ < 32768) && (ntc_rg167_e - ntc_rg167 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg167:
var_bankstamp_s:			dw 0
ntc_rg167_e:
			IF ($ < 32768) && (ntc_rg168_e - ntc_rg168 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg168:
for74_l:			dw 0
ntc_rg168_e:
			IF ($ < 32768) && (ntc_rg169_e - ntc_rg169 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg169:
for75_l:			dw 0
ntc_rg169_e:
			IF ($ < 32768) && (ntc_rg170_e - ntc_rg170 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg170:
p_launch_rs:			dw 0
ntc_rg170_e:
			IF ($ < 32768) && (ntc_rg171_e - ntc_rg171 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg171:
var_launch_s:			dw 0
ntc_rg171_e:
			IF ($ < 32768) && (ntc_rg172_e - ntc_rg172 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg172:
var_hyp_hps:			dw 0
ntc_rg172_e:
			IF ($ < 32768) && (ntc_rg173_e - ntc_rg173 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg173:
p_hyp_usedriver_rs:			dw 0
ntc_rg173_e:
			IF ($ < 32768) && (ntc_rg174_e - ntc_rg174 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg174:
var_hyp_usedriver_b:			dw 0
ntc_rg174_e:
			IF ($ < 32768) && (ntc_rg175_e - ntc_rg175 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg175:
var_hyp_dxb:			dw 0
ntc_rg175_e:
			IF ($ < 32768) && (ntc_rg176_e - ntc_rg176 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg176:
var_hyp_drs:			dw 0
ntc_rg176_e:
			IF ($ < 32768) && (ntc_rg177_e - ntc_rg177 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg177:
p_hyp_claimpage_rs:			dw 0
ntc_rg177_e:
			IF ($ < 32768) && (ntc_rg178_e - ntc_rg178 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg178:
var_hyp_claimpage_page:			dw 0
ntc_rg178_e:
			IF ($ < 32768) && (ntc_rg179_e - ntc_rg179 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg179:
p_hyp_shiftdown_rs:			dw 0
ntc_rg179_e:
			IF ($ < 32768) && (ntc_rg180_e - ntc_rg180 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg180:
var_hyp_hsp:			dw 0
ntc_rg180_e:
			IF ($ < 32768) && (ntc_rg181_e - ntc_rg181 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg181:
p_hyp_con_rs:			dw 0
ntc_rg181_e:
			IF ($ < 32768) && (ntc_rg182_e - ntc_rg182 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg182:
var_hyp_con_pg:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg182_e:
			IF ($ < 32768) && (ntc_rg183_e - ntc_rg183 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg183:
var_hyp_ccu:			dw 0
ntc_rg183_e:
			IF ($ < 32768) && (ntc_rg184_e - ntc_rg184 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg184:
var_hyp_nta:			dw 0
ntc_rg184_e:
			IF ($ < 32768) && (ntc_rg185_e - ntc_rg185 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg185:
var_hyp_ntb:			dw 0
ntc_rg185_e:
			IF ($ < 32768) && (ntc_rg186_e - ntc_rg186 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg186:
var_hyp_sco:			dw 0
ntc_rg186_e:
			IF ($ < 32768) && (ntc_rg187_e - ntc_rg187 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg187:
var_hyp_scc:			dw 0
ntc_rg187_e:
			IF ($ < 32768) && (ntc_rg188_e - ntc_rg188 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg188:
var_hyp_pon:			dw 0
ntc_rg188_e:
			IF ($ < 32768) && (ntc_rg189_e - ntc_rg189 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg189:
var_hyp_ntu:			dw 0
ntc_rg189_e:
			IF ($ < 32768) && (ntc_rg190_e - ntc_rg190 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg190:
p_hyp_say_rs:			dw 0
ntc_rg190_e:
			IF ($ < 32768) && (ntc_rg191_e - ntc_rg191 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg191:
var_hyp_say_p:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg191_e:
			IF ($ < 32768) && (ntc_rg192_e - ntc_rg192 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg192:
p_hyp_scr_rs:			dw 0
ntc_rg192_e:
			IF ($ < 32768) && (ntc_rg193_e - ntc_rg193 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg193:
var_hyp_scr_m:			dw 0, 0		; parameters, one block
ntc_rg193_e:
			IF ($ < 32768) && (ntc_rg194_e - ntc_rg194 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg194:
var_hyp_scw:			dw 0
ntc_rg194_e:
			IF ($ < 32768) && (ntc_rg195_e - ntc_rg195 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg195:
p_hyp_inks_rs:			dw 0
ntc_rg195_e:
			IF ($ < 32768) && (ntc_rg196_e - ntc_rg196 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg196:
var_hyp_inks_p:			dw 0, 0, 0		; parameters, one block
ntc_rg196_e:
			IF ($ < 32768) && (ntc_rg197_e - ntc_rg197 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg197:
p_hyp_keyrep_rs:			dw 0
ntc_rg197_e:
			IF ($ < 32768) && (ntc_rg198_e - ntc_rg198 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg198:
var_hyp_keyrep_f:			dw 0
ntc_rg198_e:
			IF ($ < 32768) && (ntc_rg199_e - ntc_rg199 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg199:
p_hyp_reply_rs:			dw 0
ntc_rg199_e:
			IF ($ < 32768) && (ntc_rg200_e - ntc_rg200 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg200:
var_hyp_reply_a:			dw 0, 0		; parameters, one block
ntc_rg200_e:
			IF ($ < 32768) && (ntc_rg201_e - ntc_rg201 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg201:
var_hyp_ra:			dw 0
ntc_rg201_e:
			IF ($ < 32768) && (ntc_rg202_e - ntc_rg202 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg202:
var_hyp_rhl:			dw 0
ntc_rg202_e:
			IF ($ < 32768) && (ntc_rg203_e - ntc_rg203 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg203:
p_hyp_fn_rs:			dw 0
ntc_rg203_e:
			IF ($ < 32768) && (ntc_rg204_e - ntc_rg204 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg204:
var_hyp_rfn:			dw 0
ntc_rg204_e:
			IF ($ < 32768) && (ntc_rg205_e - ntc_rg205 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg205:
p_hyp_arg_rs:			dw 0
ntc_rg205_e:
			IF ($ < 32768) && (ntc_rg206_e - ntc_rg206 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg206:
var_hyp_rde:			dw 0
ntc_rg206_e:
			IF ($ < 32768) && (ntc_rg207_e - ntc_rg207 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg207:
p_hyp_count_rs:			dw 0
ntc_rg207_e:
			IF ($ < 32768) && (ntc_rg208_e - ntc_rg208 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg208:
var_hyp_rcnt:			dw 0
ntc_rg208_e:
			IF ($ < 32768) && (ntc_rg209_e - ntc_rg209 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg209:
p_hyp_run_rs:			dw 0
ntc_rg209_e:
			IF ($ < 32768) && (ntc_rg210_e - ntc_rg210 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg210:
var_hyp_run_setting:			dw 0
ntc_rg210_e:
			IF ($ < 32768) && (ntc_rg211_e - ntc_rg211 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg211:
var_hyp_sps:			dw 0
ntc_rg211_e:
			IF ($ < 32768) && (ntc_rg212_e - ntc_rg212 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg212:
var_hyp_rrom:			dw 0
ntc_rg212_e:
			IF ($ < 32768) && (ntc_rg213_e - ntc_rg213 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg213:
var_hyp_slc:			dw 0
ntc_rg213_e:
			IF ($ < 32768) && (ntc_rg214_e - ntc_rg214 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg214:
var_hyp_rclr:			dw 0
ntc_rg214_e:
			IF ($ < 32768) && (ntc_rg215_e - ntc_rg215 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg215:
p_hyp_t300_rs:			dw 0
ntc_rg215_e:
			IF ($ < 32768) && (ntc_rg216_e - ntc_rg216 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg216:
p_hyp_vdu_rs:			dw 0
ntc_rg216_e:
			IF ($ < 32768) && (ntc_rg217_e - ntc_rg217 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg217:
var_hyp_vdu_on:			dw 0
ntc_rg217_e:
			IF ($ < 32768) && (ntc_rg218_e - ntc_rg218 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg218:
p_hyp_filecall_rs:			dw 0
ntc_rg218_e:
			IF ($ < 32768) && (ntc_rg219_e - ntc_rg219 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg219:
var_hyp_filecall_f:			dw 0, 0, 0, 0, 0, 0, 0		; parameters, one block
ntc_rg219_e:
			IF ($ < 32768) && (ntc_rg220_e - ntc_rg220 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg220:
var_hyp_hdr:			dw 0
ntc_rg220_e:
			IF ($ < 32768) && (ntc_rg221_e - ntc_rg221 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg221:
var_hyp_fin:			dw 0
ntc_rg221_e:
			IF ($ < 32768) && (ntc_rg222_e - ntc_rg222 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg222:
var_hyp_fout:			dw 0
ntc_rg222_e:
			IF ($ < 32768) && (ntc_rg223_e - ntc_rg223 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg223:
p_hyp_fileowns_rs:			dw 0
ntc_rg223_e:
			IF ($ < 32768) && (ntc_rg224_e - ntc_rg224 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg224:
var_hyp_fileowns_slot:			dw 0
ntc_rg224_e:
			IF ($ < 32768) && (ntc_rg225_e - ntc_rg225 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg225:
p_hyp_fileshut_rs:			dw 0
ntc_rg225_e:
			IF ($ < 32768) && (ntc_rg226_e - ntc_rg226 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg226:
var_hyp_fileshut_slot:			dw 0
ntc_rg226_e:
			IF ($ < 32768) && (ntc_rg227_e - ntc_rg227 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg227:
var_hyp_svp:			dw 0
ntc_rg227_e:
			IF ($ < 32768) && (ntc_rg228_e - ntc_rg228 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg228:
p_hyp_svcvars_rs:			dw 0
ntc_rg228_e:
			IF ($ < 32768) && (ntc_rg229_e - ntc_rg229 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg229:
var_hyp_svcvars_vst:			dw 0, 0, 0, 0, 0		; parameters, one block
ntc_rg229_e:
			IF ($ < 32768) && (ntc_rg230_e - ntc_rg230 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg230:
var_hyp_svst:			dw 0
ntc_rg230_e:
			IF ($ < 32768) && (ntc_rg231_e - ntc_rg231 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg231:
var_hyp_svsg:			dw 0
ntc_rg231_e:
			IF ($ < 32768) && (ntc_rg232_e - ntc_rg232 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg232:
var_hyp_svns:			dw 0
ntc_rg232_e:
			IF ($ < 32768) && (ntc_rg233_e - ntc_rg233 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg233:
var_hyp_svfr:			dw 0
ntc_rg233_e:
			IF ($ < 32768) && (ntc_rg234_e - ntc_rg234 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg234:
var_hyp_svdp:			dw 0
ntc_rg234_e:
			IF ($ < 32768) && (ntc_rg235_e - ntc_rg235 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg235:
p_hyp_bootdrive_rs:			dw 0
ntc_rg235_e:
			IF ($ < 32768) && (ntc_rg236_e - ntc_rg236 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg236:
var_hyp_bootdrive_d:			dw 0, 0		; parameters, one block
ntc_rg236_e:
			IF ($ < 32768) && (ntc_rg237_e - ntc_rg237 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg237:
var_hyp_svbd:			dw 0
ntc_rg237_e:
			IF ($ < 32768) && (ntc_rg238_e - ntc_rg238 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg238:
var_hyp_svdv:			dw 0
ntc_rg238_e:
			IF ($ < 32768) && (ntc_rg239_e - ntc_rg239 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg239:
p_hyp_svc_rs:			dw 0
ntc_rg239_e:
			IF ($ < 32768) && (ntc_rg240_e - ntc_rg240 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg240:
var_hyp_svc_t:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg240_e:
			IF ($ < 32768) && (ntc_rg241_e - ntc_rg241 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg241:
var_hyp_pox:			dw 0
ntc_rg241_e:
			IF ($ < 32768) && (ntc_rg242_e - ntc_rg242 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg242:
var_hyp_poy:			dw 0
ntc_rg242_e:
			IF ($ < 32768) && (ntc_rg243_e - ntc_rg243 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg243:
p_hyp_drive_rs:			dw 0
ntc_rg243_e:
			IF ($ < 32768) && (ntc_rg244_e - ntc_rg244 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg244:
var_hyp_drive_letter:			dw 0
ntc_rg244_e:
			IF ($ < 32768) && (ntc_rg245_e - ntc_rg245 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg245:
p_hot_speed_rs:			dw 0
ntc_rg245_e:
			IF ($ < 32768) && (ntc_rg246_e - ntc_rg246 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg246:
var_hot_speed_f:			dw 0
ntc_rg246_e:
			IF ($ < 32768) && (ntc_rg247_e - ntc_rg247 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg247:
var_hot_dbl:			dw 0
ntc_rg247_e:
			IF ($ < 32768) && (ntc_rg248_e - ntc_rg248 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg248:
p_hot_slots_rs:			dw 0
ntc_rg248_e:
			IF ($ < 32768) && (ntc_rg249_e - ntc_rg249 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg249:
var_hot_slots_n:			dw 0
ntc_rg249_e:
			IF ($ < 32768) && (ntc_rg250_e - ntc_rg250 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg250:
var_hot_ns:			dw 0
ntc_rg250_e:
			IF ($ < 32768) && (ntc_rg251_e - ntc_rg251 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg251:
p_hot_tick_rs:			dw 0
ntc_rg251_e:
			IF ($ < 32768) && (ntc_rg252_e - ntc_rg252 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg252:
var_hot_tick_k:			dw 0
ntc_rg252_e:
			IF ($ < 32768) && (ntc_rg253_e - ntc_rg253 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg253:
var_hot_tick_i:			dw 0
ntc_rg253_e:
			IF ($ < 32768) && (ntc_rg254_e - ntc_rg254 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg254:
var_hot_tick_j:			dw 0
ntc_rg254_e:
			IF ($ < 32768) && (ntc_rg255_e - ntc_rg255 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg255:
var_hot_ctl:			dw 0
ntc_rg255_e:
			IF ($ < 32768) && (ntc_rg256_e - ntc_rg256 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg256:
var_hot_row_row:			dw 0
ntc_rg256_e:
			IF ($ < 32768) && (ntc_rg257_e - ntc_rg257 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg257:
var_hot_last:			dw 0
ntc_rg257_e:
			IF ($ < 32768) && (ntc_rg258_e - ntc_rg258 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg258:
var_hot_one:			dw 0
ntc_rg258_e:
			IF ($ < 32768) && (ntc_rg259_e - ntc_rg259 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg259:
var_hot_pend:			dw 0
ntc_rg259_e:
			IF ($ < 32768) && (ntc_rg260_e - ntc_rg260 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg260:
var_hot_age:			dw 0
ntc_rg260_e:
			IF ($ < 32768) && (ntc_rg261_e - ntc_rg261 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg261:
p_hot_take_rs:			dw 0
ntc_rg261_e:
			IF ($ < 32768) && (ntc_rg262_e - ntc_rg262 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg262:
p_hot_control_rs:			dw 0
ntc_rg262_e:
			IF ($ < 32768) && (ntc_rg263_e - ntc_rg263 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg263:
p_hot_held_rs:			dw 0
ntc_rg263_e:
			IF ($ < 32768) && (ntc_rg264_e - ntc_rg264 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg264:
p_v9_probe_rs:			dw 0
ntc_rg264_e:
			IF ($ < 32768) && (ntc_rg265_e - ntc_rg265 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg265:
var_v9_vsp:			dw 0
ntc_rg265_e:
			IF ($ < 32768) && (ntc_rg266_e - ntc_rg266 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg266:
p_v9_init_rs:			dw 0
ntc_rg266_e:
			IF ($ < 32768) && (ntc_rg267_e - ntc_rg267 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg267:
var_v9_init_pal:			dw 0
ntc_rg267_e:
			IF ($ < 32768) && (ntc_rg268_e - ntc_rg268 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg268:
p_memory_bankpage_rs:			dw 0
ntc_rg268_e:
			IF ($ < 32768) && (ntc_rg269_e - ntc_rg269 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg269:
var_memory_bankpage_bank:			dw 0, 0		; parameters, one block
ntc_rg269_e:
			IF ($ < 32768) && (ntc_rg270_e - ntc_rg270 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg270:
tmp0:			dw 0
ntc_rg270_e:
			IF ($ < 32768) && (ntc_rg271_e - ntc_rg271 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg271:
tmp1:			dw 0
ntc_rg271_e:
			IF ($ < 32768) && (ntc_rg272_e - ntc_rg272 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg272:
tmp2:			dw 0
ntc_rg272_e:
			IF ($ < 32768) && (ntc_rg273_e - ntc_rg273 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg273:
tmp3:			dw 0
ntc_rg273_e:
			IF ($ < 32768) && (ntc_rg274_e - ntc_rg274 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg274:
tmp4:			dw 0
ntc_rg274_e:
			IF ($ < 32768) && (ntc_rg275_e - ntc_rg275 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg275:
tmp5:			dw 0
ntc_rg275_e:
			IF ($ < 32768) && (ntc_rg276_e - ntc_rg276 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg276:
tmp6:			dw 0
ntc_rg276_e:
			IF ($ < 32768) && (ntc_rg277_e - ntc_rg277 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg277:
tmp7:			dw 0
ntc_rg277_e:
			IF ($ < 32768) && (ntc_rg278_e - ntc_rg278 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg278:
			db 72			; capacity
stmp0:			ds 73
ntc_rg278_e:
			IF ($ < 32768) && (ntc_rg279_e - ntc_rg279 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg279:
			db 72			; capacity
stmp1:			ds 73
ntc_rg279_e:
			IF ($ < 32768) && (ntc_rg280_e - ntc_rg280 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg280:
ltmp0:			dw 0, 0
ntc_rg280_e:
			IF ($ < 32768) && (ntc_rg281_e - ntc_rg281 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg281:
ltmp1:			dw 0, 0
ntc_rg281_e:
			IF ($ < 32768) && (ntc_rg282_e - ntc_rg282 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg282:
ltmp2:			dw 0, 0

; numbers passed by address (read only)
ntc_rg282_e:
			IF ($ < 32768) && (ntc_rg283_e - ntc_rg283 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg283:
lit_1:			dw 1
ntc_rg283_e:
			IF ($ < 32768) && (ntc_rg284_e - ntc_rg284 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg284:
lit_0:			dw 0
ntc_rg284_e:
			IF ($ < 32768) && (ntc_rg285_e - ntc_rg285 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg285:
lit_85:			dw 85
ntc_rg285_e:
			IF ($ < 32768) && (ntc_rg286_e - ntc_rg286 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg286:
vp_arr_st:			dw arr_st
ntc_rg286_e:
			IF ($ < 32768) && (ntc_rg287_e - ntc_rg287 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg287:
vp_arr_sg:			dw arr_sg
ntc_rg287_e:
			IF ($ < 32768) && (ntc_rg288_e - ntc_rg288 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg288:
vp_var_ns:			dw var_ns
ntc_rg288_e:
			IF ($ < 32768) && (ntc_rg289_e - ntc_rg289 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg289:
vp_var_front:			dw var_front
ntc_rg289_e:
			IF ($ < 32768) && (ntc_rg290_e - ntc_rg290 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg290:
vp_var_dp:			dw var_dp
ntc_rg290_e:
			IF ($ < 32768) && (ntc_rg291_e - ntc_rg291 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg291:
vp_arr_rb:			dw arr_rb
ntc_rg291_e:
			IF ($ < 32768) && (ntc_rg292_e - ntc_rg292 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg292:
lit_99:			dw 99
ntc_rg292_e:
			IF ($ < 32768) && (ntc_rg293_e - ntc_rg293 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg293:
lit_255:			dw 255
ntc_rg293_e:
			IF ($ < 32768) && (ntc_rg294_e - ntc_rg294 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg294:
vp_var_dn:			dw var_dn
ntc_rg294_e:
			IF ($ < 32768) && (ntc_rg295_e - ntc_rg295 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg295:
lit_100:			dw 100
ntc_rg295_e:
			IF ($ < 32768) && (ntc_rg296_e - ntc_rg296 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg296:
lit_103:			dw 103
ntc_rg296_e:
			IF ($ < 32768) && (ntc_rg297_e - ntc_rg297 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg297:
lit_m4864:			dw -4864
ntc_rg297_e:
			IF ($ < 32768) && (ntc_rg298_e - ntc_rg298 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg298:
lit_256:			dw 256
ntc_rg298_e:
			IF ($ < 32768) && (ntc_rg299_e - ntc_rg299 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg299:
lit_102:			dw 102
ntc_rg299_e:
			IF ($ < 32768) && (ntc_rg300_e - ntc_rg300 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg300:
lit_128:			dw 128
ntc_rg300_e:
			IF ($ < 32768) && (ntc_rg301_e - ntc_rg301 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg301:
lit_m1:			dw -1
ntc_rg301_e:
			IF ($ < 32768) && (ntc_rg302_e - ntc_rg302 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg302:
lit_m2431:			dw -2431
ntc_rg302_e:
			IF ($ < 32768) && (ntc_rg303_e - ntc_rg303 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg303:
vp_arr_kd:			dw arr_kd
ntc_rg303_e:
			IF ($ < 32768) && (ntc_rg304_e - ntc_rg304 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg304:
lit_32:			dw 32
ntc_rg304_e:
			IF ($ < 32768) && (ntc_rg305_e - ntc_rg305 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg305:
vp_var_en:			dw var_en
ntc_rg305_e:
			IF ($ < 32768) && (ntc_rg306_e - ntc_rg306 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg306:
vp_arr_dv:			dw arr_dv
ntc_rg306_e:
			IF ($ < 32768) && (ntc_rg307_e - ntc_rg307 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg307:
lit_m2560:			dw -2560
ntc_rg307_e:
			IF ($ < 32768) && (ntc_rg308_e - ntc_rg308 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg308:
lit_2:			dw 2
ntc_rg308_e:
			IF ($ < 32768) && (ntc_rg309_e - ntc_rg309 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg309:
lit_7:			dw 7
ntc_rg309_e:
			IF ($ < 32768) && (ntc_rg310_e - ntc_rg310 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg310:
lit_8:			dw 8
ntc_rg310_e:
			IF ($ < 32768) && (ntc_rg311_e - ntc_rg311 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg311:
lit_34:			dw 34
ntc_rg311_e:
			IF ($ < 32768) && (ntc_rg312_e - ntc_rg312 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg312:
lit_110:			dw 110
ntc_rg312_e:
			IF ($ < 32768) && (ntc_rg313_e - ntc_rg313 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg313:
lit_116:			dw 116
ntc_rg313_e:
			IF ($ < 32768) && (ntc_rg314_e - ntc_rg314 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg314:
llit_65536:			dw 0, 1
ntc_rg314_e:
			IF ($ < 32768) && (ntc_rg315_e - ntc_rg315 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg315:
lit_3:			dw 3
ntc_rg315_e:
			IF ($ < 32768) && (ntc_rg316_e - ntc_rg316 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg316:
lit_m4352:			dw -4352
ntc_rg316_e:
			IF ($ < 32768) && (ntc_rg317_e - ntc_rg317 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg317:
lit_4096:			dw 4096
ntc_rg317_e:
			IF ($ < 32768) && (ntc_rg318_e - ntc_rg318 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg318:
lit_m3328:			dw -3328
ntc_rg318_e:
			IF ($ < 32768) && (ntc_rg319_e - ntc_rg319 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg319:
lit_768:			dw 768
ntc_rg319_e:
			IF ($ < 32768) && (ntc_rg320_e - ntc_rg320 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg320:
lit_5:			dw 5
ntc_rg320_e:
			IF ($ < 32768) && (ntc_rg321_e - ntc_rg321 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg321:
lit_6:			dw 6
ntc_rg321_e:
			IF ($ < 32768) && (ntc_rg322_e - ntc_rg322 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg322:
lit_m48:			dw -48
ntc_rg322_e:
			IF ($ < 32768) && (ntc_rg323_e - ntc_rg323 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg323:
lit_m2432:			dw -2432
ntc_rg323_e:
			IF ($ < 32768) && (ntc_rg324_e - ntc_rg324 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg324:
lit_m2427:			dw -2427
ntc_rg324_e:
			IF ($ < 32768) && (ntc_rg325_e - ntc_rg325 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg325:
lit_m3332:			dw -3332
ntc_rg325_e:
			IF ($ < 32768) && (ntc_rg326_e - ntc_rg326 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg326:
lit_4:			dw 4
ntc_rg326_e:
			IF ($ < 32768) && (ntc_rg327_e - ntc_rg327 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg327:
lit_m3330:			dw -3330
ntc_rg327_e:
			IF ($ < 32768) && (ntc_rg328_e - ntc_rg328 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg328:
lit_m2:			dw -2
ntc_rg328_e:
			IF ($ < 32768) && (ntc_rg329_e - ntc_rg329 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg329:
vp_arr_cybsys_b:			dw arr_cybsys_b
ntc_rg329_e:
			IF ($ < 32768) && (ntc_rg330_e - ntc_rg330 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg330:
lit_131:			dw 131
ntc_rg330_e:
			IF ($ < 32768) && (ntc_rg331_e - ntc_rg331 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg331:
vp_arr_cybsys_rn:			dw arr_cybsys_rn
ntc_rg331_e:
			IF ($ < 32768) && (ntc_rg332_e - ntc_rg332 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg332:
lit_35:			dw 35
ntc_rg332_e:
			IF ($ < 32768) && (ntc_rg333_e - ntc_rg333 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg333:
lit_36:			dw 36
ntc_rg333_e:
			IF ($ < 32768) && (ntc_rg334_e - ntc_rg334 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg334:
lit_20:			dw 20
ntc_rg334_e:
			IF ($ < 32768) && (ntc_rg335_e - ntc_rg335 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg335:
lit_41:			dw 41
ntc_rg335_e:
			IF ($ < 32768) && (ntc_rg336_e - ntc_rg336 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg336:
llit_256:			dw 256, 0
ntc_rg336_e:
			IF ($ < 32768) && (ntc_rg337_e - ntc_rg337 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg337:
lit_16:			dw 16
ntc_rg337_e:
			IF ($ < 32768) && (ntc_rg338_e - ntc_rg338 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg338:
lit_17:			dw 17
ntc_rg338_e:
			IF ($ < 32768) && (ntc_rg339_e - ntc_rg339 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg339:
lit_18:			dw 18
ntc_rg339_e:
			IF ($ < 32768) && (ntc_rg340_e - ntc_rg340 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg340:
lit_19:			dw 19
ntc_rg340_e:
			IF ($ < 32768) && (ntc_rg341_e - ntc_rg341 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg341:
lit_28:			dw 28
ntc_rg341_e:
			IF ($ < 32768) && (ntc_rg342_e - ntc_rg342 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg342:
lit_29:			dw 29
ntc_rg342_e:
			IF ($ < 32768) && (ntc_rg343_e - ntc_rg343 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg343:
lit_30:			dw 30
ntc_rg343_e:
			IF ($ < 32768) && (ntc_rg344_e - ntc_rg344 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg344:
lit_31:			dw 31
ntc_rg344_e:
			IF ($ < 32768) && (ntc_rg345_e - ntc_rg345 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg345:
lit_33:			dw 33
ntc_rg345_e:
			IF ($ < 32768) && (ntc_rg346_e - ntc_rg346 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg346:
vp_arr_cybsys_pm:			dw arr_cybsys_pm

ntc_rg346_e:
			IF ($ < 32768) && (ntc_rg347_e - ntc_rg347 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg347:
; ============================================================
; Strings
; ============================================================

ntc_rg347_e:
			IF ($ < 32768) && (ntc_rg348_e - ntc_rg348 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg348:
str0:			db "NOV9990", 0
ntc_rg348_e:
			IF ($ < 32768) && (ntc_rg349_e - ntc_rg349 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg349:
str1:			db "CyborgOS needs 320K", 0
ntc_rg349_e:
			IF ($ < 32768) && (ntc_rg350_e - ntc_rg350 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg350:
str2:			db "Press a key", 0
ntc_rg350_e:
			IF ($ < 32768) && (ntc_rg351_e - ntc_rg351 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg351:
str3:			db 0
ntc_rg351_e:
			IF ($ < 32768) && (ntc_rg352_e - ntc_rg352 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg352:
str4:			db " KEYREP ", 0
ntc_rg352_e:
			IF ($ < 32768) && (ntc_rg353_e - ntc_rg353 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg353:
str5:			db "KERNEL.CYB", 0
ntc_rg353_e:
			IF ($ < 32768) && (ntc_rg354_e - ntc_rg354 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg354:
str6:			db "CyborgOS: no KERNEL.CYB", 0
ntc_rg354_e:
			IF ($ < 32768) && (ntc_rg355_e - ntc_rg355 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg355:
str7:			db "CyborgOS: the kernel ended", 0
ntc_rg355_e:
			IF ($ < 32768) && (ntc_rg356_e - ntc_rg356 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg356:
str8:			db "CyborgOS ended, ", 0
ntc_rg356_e:
			IF ($ < 32768) && (ntc_rg357_e - ntc_rg357 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg357:
str9:			db " programs ran", 0
ntc_rg357_e:
			IF ($ < 32768) && (ntc_rg358_e - ntc_rg358 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg358:
str10:			db "esxDOS", 0
ntc_rg358_e:
			IF ($ < 32768) && (ntc_rg359_e - ntc_rg359 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg359:
str11:			db "UniDOS", 0

ntc_rg359_e:
			IF ($ < 32768) && (ntc_rg360_e - ntc_rg360 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg360:
; ============================================================
; Keyword library (used)
; ============================================================

ntc_rg360_e:
			IF ($ < 32768) && (ntc_rg361_e - ntc_rg361 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg361:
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

ntc_rg361_e:
			IF ($ < 32768) && (ntc_rg362_e - ntc_rg362 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg362:
;## ntc_d_gnlo @data
ntc_gnlo:		db 0			; ntc_getn: low byte

ntc_rg362_e:
			IF ($ < 32768) && (ntc_rg363_e - ntc_rg363 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg363:
;## ntc_d_nmode @data
ntc_nmode:		db 0			; 1 = running in normal mode (waits let interrupts in)

ntc_rg363_e:
			IF ($ < 32768) && (ntc_rg364_e - ntc_rg364 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg364:
;## ntc_d_div @data
ntc_mode:		db 0			; div mode 0=quotient 1=remainder
ntc_sgnq:		db 0			; quotient sign (bit 7)
ntc_sgnr:		db 0			; remainder sign (bit 7)

ntc_rg364_e:
			IF ($ < 32768) && (ntc_rg365_e - ntc_rg365 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg365:
;## ntc_d_lead @data
ntc_lead:		db 0			; printint: digit seen

ntc_rg365_e:
			IF ($ < 32768) && (ntc_rg366_e - ntc_rg366 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg366:
;## ntc_d_sptr @data
ntc_sptr:		dw 0			; printbuf: text pointer

ntc_rg366_e:
			IF ($ < 32768) && (ntc_rg367_e - ntc_rg367 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg367:
;## ntc_d_iptr @data
ntc_iptr:		dw 0			; gets: buffer pointer
ntc_ilink:		dw 0			; gets: where to go when done

ntc_rg367_e:
			IF ($ < 32768) && (ntc_rg368_e - ntc_rg368 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg368:
;## ntc_d_ivar @data
ntc_ivar:		dw 0			; inputint / inkey: dest var

ntc_rg368_e:
			IF ($ < 32768) && (ntc_rg369_e - ntc_rg369 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg369:
;## ntc_d_aptr @data
ntc_aptr:		dw 0			; atoi: text pointer

ntc_rg369_e:
			IF ($ < 32768) && (ntc_rg370_e - ntc_rg370 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg370:
;## ntc_d_hook @data
ntc_hookon:		db 0			; 1 = the Interrupt hook may run (set, and not running now)
ntc_hookset:	db 0			; 1 = an Interrupt hook is set
ntc_hookpend:	db 0			; 1 = an interrupt came, the hook runs at the next safe point
ntc_hook:		dw 0			; the hook Sub's call stub

ntc_rg370_e:
			IF ($ < 32768) && (ntc_rg371_e - ntc_rg371 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg371:
;## ntc_d_hostix @data
ntc_hostix:		dw 0			; host platforms: IX kept over a firmware / BDOS call

ntc_rg371_e:
			IF ($ < 32768) && (ntc_rg372_e - ntc_rg372 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg372:
;## ntc_d_rampt @data
ntc_rampt:		dw #7FC0		; the gate array's RAM setting now (B = port, C = value): the
								; Memory class keeps it, Graphics puts it back after drawing

ntc_rg372_e:
			IF ($ < 32768) && (ntc_rg373_e - ntc_rg373 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg373:
;## ntc_d_numbuf @data
ntc_numbuf:		ds 14			; printint / long print: digits (+ spaces for Option VBPrint)

ntc_rg373_e:
			IF ($ < 32768) && (ntc_rg374_e - ntc_rg374 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg374:
;## ntc_d_inbuf @data
				db 40			; ntc_inbuf's capacity (as every string variable has)
ntc_inbuf:		ds 41			; inputint: typed text

ntc_rg374_e:
			IF ($ < 32768) && (ntc_rg375_e - ntc_rg375 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg375:
;## kw_stop ntc_data ntc_plat_exit @shared
kw_stop:
			ld ix, ntc_stop_back
			jp ntc_plat_exit
ntc_stop_back:
			ld sp, (ntc_csp)
			ei
			ret

ntc_rg375_e:
			IF ($ < 32768) && (ntc_rg376_e - ntc_rg376 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg376:
;## kw_waitkey ntc_data ntc_plat_key
; kw_waitkey - wait for a key (Option PressAnyKeyOnEnd, before kw_stop)
kw_waitkey:
			ld ix, ntc_next
			jp ntc_plat_getkey

ntc_rg376_e:
			IF ($ < 32768) && (ntc_rg377_e - ntc_rg377 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg377:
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

ntc_rg377_e:
			IF ($ < 32768) && (ntc_rg378_e - ntc_rg378 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg378:
;## kw_goto_iffalse (normal mode copy)
;kw_goto_iffalse, <label>  - branch if NZ (false)
kw_goto_iffalse_n:
			pop hl
			jp z, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg378_e:
			IF ($ < 32768) && (ntc_rg379_e - ntc_rg379 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg379:
;## kw_goto_iftrue (normal mode copy)
;kw_goto_iftrue, <label>  - branch if Z (true)
kw_goto_iftrue_n:
			pop hl
			jp nz, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg379_e:
			IF ($ < 32768) && (ntc_rg380_e - ntc_rg380 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg380:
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

ntc_rg380_e:
			IF ($ < 32768) && (ntc_rg381_e - ntc_rg381 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg381:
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

ntc_rg381_e:
			IF ($ < 32768) && (ntc_rg382_e - ntc_rg382 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg382:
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

ntc_rg382_e:
			IF ($ < 32768) && (ntc_rg383_e - ntc_rg383 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg383:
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

ntc_rg383_e:
			IF ($ < 32768) && (ntc_rg384_e - ntc_rg384 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg384:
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

ntc_rg384_e:
			IF ($ < 32768) && (ntc_rg385_e - ntc_rg385 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg385:
;## kw_ltov
;kw_ltov, <literal>, <destvar>
kw_ltov:
			pop de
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
ntc_rg386:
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

ntc_rg386_e:
			IF ($ < 32768) && (ntc_rg387_e - ntc_rg387 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg387:
;## kw_ztov
;kw_ztov, <destvar>
kw_ztov:
			xor a
			pop hl
			ld (hl), a
			inc hl
			ld (hl), a
			ret

ntc_rg387_e:
			IF ($ < 32768) && (ntc_rg388_e - ntc_rg388 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg388:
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

ntc_rg388_e:
			IF ($ < 32768) && (ntc_rg389_e - ntc_rg389 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg389:
;## kw_inc
;kw_inc, <var>
kw_inc:
			pop hl
			inc (hl)
			ret nz
			inc hl
			inc (hl)
			ret

ntc_rg389_e:
			IF ($ < 32768) && (ntc_rg390_e - ntc_rg390 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg390:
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

ntc_rg390_e:
			IF ($ < 32768) && (ntc_rg391_e - ntc_rg391 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg391:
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

ntc_rg391_e:
			IF ($ < 32768) && (ntc_rg392_e - ntc_rg392 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg392:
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

ntc_rg392_e:
			IF ($ < 32768) && (ntc_rg393_e - ntc_rg393 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg393:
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

ntc_rg393_e:
			IF ($ < 32768) && (ntc_rg394_e - ntc_rg394 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg394:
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

ntc_rg394_e:
			IF ($ < 32768) && (ntc_rg395_e - ntc_rg395 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg395:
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

ntc_rg395_e:
			IF ($ < 32768) && (ntc_rg396_e - ntc_rg396 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg396:
;## kw_mulvl ntc_mul
;kw_mulvl, <var>, <literal>, <destvar>
kw_mulvl:
			pop hl
			ld c, (hl)
			inc hl
			ld b, (hl)
			pop de
			jp ntc_mul

ntc_rg396_e:
			IF ($ < 32768) && (ntc_rg397_e - ntc_rg397 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg397:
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

ntc_rg397_e:
			IF ($ < 32768) && (ntc_rg398_e - ntc_rg398 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg398:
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

ntc_rg398_e:
			IF ($ < 32768) && (ntc_rg399_e - ntc_rg399 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg399:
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

ntc_rg399_e:
			IF ($ < 32768) && (ntc_rg400_e - ntc_rg400 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg400:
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

ntc_rg400_e:
			IF ($ < 32768) && (ntc_rg401_e - ntc_rg401 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg401:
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

ntc_rg401_e:
			IF ($ < 32768) && (ntc_rg402_e - ntc_rg402 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg402:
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

ntc_rg402_e:
			IF ($ < 32768) && (ntc_rg403_e - ntc_rg403 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg403:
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

ntc_rg403_e:
			IF ($ < 32768) && (ntc_rg404_e - ntc_rg404 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg404:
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

ntc_rg404_e:
			IF ($ < 32768) && (ntc_rg405_e - ntc_rg405 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg405:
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

ntc_rg405_e:
			IF ($ < 32768) && (ntc_rg406_e - ntc_rg406 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg406:
;## kw_scpltvl ntc_cmp
;kw_scpltvl, <var>, <literal>
kw_scpltvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_slt

ntc_rg406_e:
			IF ($ < 32768) && (ntc_rg407_e - ntc_rg407 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg407:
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

ntc_rg407_e:
			IF ($ < 32768) && (ntc_rg408_e - ntc_rg408 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg408:
;## kw_scplevl ntc_cmp
kw_scplevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sle

ntc_rg408_e:
			IF ($ < 32768) && (ntc_rg409_e - ntc_rg409 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg409:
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

ntc_rg409_e:
			IF ($ < 32768) && (ntc_rg410_e - ntc_rg410 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg410:
;## kw_scpgtvl ntc_cmp
kw_scpgtvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sgt

ntc_rg410_e:
			IF ($ < 32768) && (ntc_rg411_e - ntc_rg411 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg411:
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

ntc_rg411_e:
			IF ($ < 32768) && (ntc_rg412_e - ntc_rg412 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg412:
;## kw_scpgevl ntc_cmp
kw_scpgevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sge

ntc_rg412_e:
			IF ($ < 32768) && (ntc_rg413_e - ntc_rg413 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg413:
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

ntc_rg413_e:
			IF ($ < 32768) && (ntc_rg414_e - ntc_rg414 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg414:
;## kw_cpeqvl ntc_cmp
kw_cpeqvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_eq

ntc_rg414_e:
			IF ($ < 32768) && (ntc_rg415_e - ntc_rg415 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg415:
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

ntc_rg415_e:
			IF ($ < 32768) && (ntc_rg416_e - ntc_rg416 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg416:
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

ntc_rg416_e:
			IF ($ < 32768) && (ntc_rg417_e - ntc_rg417 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg417:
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

ntc_rg417_e:
			IF ($ < 32768) && (ntc_rg418_e - ntc_rg418 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg418:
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

ntc_rg418_e:
			IF ($ < 32768) && (ntc_rg419_e - ntc_rg419 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg419:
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

ntc_rg419_e:
			IF ($ < 32768) && (ntc_rg420_e - ntc_rg420 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg420:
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

ntc_rg420_e:
			IF ($ < 32768) && (ntc_rg421_e - ntc_rg421 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg421:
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

ntc_rg421_e:
			IF ($ < 32768) && (ntc_rg422_e - ntc_rg422 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg422:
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

ntc_rg422_e:
			IF ($ < 32768) && (ntc_rg423_e - ntc_rg423 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg423:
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

ntc_rg423_e:
			IF ($ < 32768) && (ntc_rg424_e - ntc_rg424 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg424:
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

ntc_rg424_e:
			IF ($ < 32768) && (ntc_rg425_e - ntc_rg425 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg425:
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

ntc_rg425_e:
			IF ($ < 32768) && (ntc_rg426_e - ntc_rg426 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg426:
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

ntc_rg426_e:
			IF ($ < 32768) && (ntc_rg427_e - ntc_rg427 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg427:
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

ntc_rg427_e:
			IF ($ < 32768) && (ntc_rg428_e - ntc_rg428 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg428:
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

ntc_rg428_e:
			IF ($ < 32768) && (ntc_rg429_e - ntc_rg429 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg429:
;## kw_printstrvar ntc_printbuf
;kw_printstrvar, <straddr>
kw_printstrvar:
			pop hl
			ld (ntc_sptr), hl
			jp ntc_printbuf

ntc_rg429_e:
			IF ($ < 32768) && (ntc_rg430_e - ntc_rg430 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg430:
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

ntc_rg430_e:
			IF ($ < 32768) && (ntc_rg431_e - ntc_rg431 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg431:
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

ntc_rg431_e:
			IF ($ < 32768) && (ntc_rg432_e - ntc_rg432 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg432:
;## kw_printnl0 ntc_data ntc_plat_screen
;kw_printnl0  - new line unless the cursor is at the start of a line
kw_printnl0:
			ld a, (ntc_curx)
			or a
			ret z
			ld ix, ntc_next
			jp ntc_plat_newline

ntc_rg432_e:
			IF ($ < 32768) && (ntc_rg433_e - ntc_rg433 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg433:
;## kw_printnl ntc_data ntc_plat_screen
;kw_printnl
kw_printnl:
			ld ix, ntc_next
			jp ntc_plat_newline

ntc_rg433_e:
			IF ($ < 32768) && (ntc_rg434_e - ntc_rg434 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg434:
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

ntc_rg434_e:
			IF ($ < 32768) && (ntc_rg435_e - ntc_rg435 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg435:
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

ntc_rg435_e:
			IF ($ < 32768) && (ntc_rg436_e - ntc_rg436 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg436:
;## kw_model ntc_data ntc_plat_screen
;kw_model, <literal>  - 0, 1 or 2, clears the screen
kw_model:
			pop hl
			ld a, l
			ld ix, ntc_next
			jp ntc_plat_mode

ntc_rg436_e:
			IF ($ < 32768) && (ntc_rg437_e - ntc_rg437 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg437:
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

ntc_rg437_e:
			IF ($ < 32768) && (ntc_rg438_e - ntc_rg438 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg438:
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

ntc_rg438_e:
			IF ($ < 32768) && (ntc_rg439_e - ntc_rg439 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg439:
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

ntc_rg439_e:
			IF ($ < 32768) && (ntc_rg440_e - ntc_rg440 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg440:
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

ntc_rg440_e:
			IF ($ < 32768) && (ntc_rg441_e - ntc_rg441 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg441:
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

ntc_rg441_e:
			IF ($ < 32768) && (ntc_rg442_e - ntc_rg442 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg442:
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

ntc_rg442_e:
			IF ($ < 32768) && (ntc_rg443_e - ntc_rg443 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg443:
;## kw_strval ntc_atoi
;kw_strval, <src>, <destvar>  - Val(src): decimal or &H hex
kw_strval:
			pop hl
			pop de
			ld (ntc_ivar), de
			jp ntc_atoi_hl

ntc_rg443_e:
			IF ($ < 32768) && (ntc_rg444_e - ntc_rg444 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg444:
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

ntc_rg444_e:
			IF ($ < 32768) && (ntc_rg445_e - ntc_rg445 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg445:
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

ntc_rg445_e:
			IF ($ < 32768) && (ntc_rg446_e - ntc_rg446 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg446:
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

ntc_rg446_e:
			IF ($ < 32768) && (ntc_rg447_e - ntc_rg447 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg447:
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

ntc_rg447_e:
			IF ($ < 32768) && (ntc_rg448_e - ntc_rg448 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg448:
;## ntc_buf2k
; ntc_buf - a buffer shared by the classes that need one: FileSystem's
; CAS IN / OUT OPEN buffer (CPC firmware: 2K) and Memory.Copy's page to page
; copy (that much at a time). NTC_BUFSIZE (Option Buffer): 2048 unless set
ntc_buf:		ds NTC_BUFSIZE

ntc_rg448_e:
			IF ($ < 32768) && (ntc_rg449_e - ntc_rg449 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg449:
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

ntc_rg449_e:
			IF ($ < 32768) && (ntc_rg450_e - ntc_rg450 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg450:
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

ntc_rg450_e:
			IF ($ < 32768) && (ntc_rg451_e - ntc_rg451 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg451:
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

ntc_rg451_e:
			IF ($ < 32768) && (ntc_rg452_e - ntc_rg452 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg452:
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

ntc_rg452_e:
			IF ($ < 32768) && (ntc_rg453_e - ntc_rg453 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg453:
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

ntc_rg453_e:
			IF ($ < 32768) && (ntc_rg454_e - ntc_rg454 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg454:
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

ntc_rg454_e:
			IF ($ < 32768) && (ntc_rg455_e - ntc_rg455 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg455:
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

ntc_rg455_e:
			IF ($ < 32768) && (ntc_rg456_e - ntc_rg456 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg456:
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

ntc_rg456_e:
			IF ($ < 32768) && (ntc_rg457_e - ntc_rg457 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg457:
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

ntc_rg457_e:
			IF ($ < 32768) && (ntc_rg458_e - ntc_rg458 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg458:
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

ntc_rg458_e:
			IF ($ < 32768) && (ntc_rg459_e - ntc_rg459 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg459:
;## ntc_msx_data @shared
NTC_MSXIRQ	equ #C000		; the interrupt stub (page 3: what the BIOS can call)
ntc_irqv:		dw 0			; interrupt classes' counting (ntc_isl_tick), 0 = none
ntc_msxhk:		ds 5			; H.TIMI's 5 bytes as they were
ntc_msxiq:		db 0			; 1 = H.TIMI is normal mode's

ntc_rg459_e:
			IF ($ < 32768) && (ntc_rg460_e - ntc_rg460 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg460:
;## ntc_plat_irq ntc_msx_data ntc_plat_data ntc_data @shared
; ------------------------------------------------------------
; ntc_plat_irqon - normal mode's handler on H.TIMI (#FD9F: the BIOS calls it
; at every frame interrupt, its registers saved): an Interrupt hook is marked
; to run at the next safe point, the interrupt classes are counted (C = 1:
; every interrupt is a frame's). The BIOS is in page 0 then (MSX-DOS's #0038
; calls it there), so the handler runs from a copy in page 3 (NTC_MSXIRQ);
; the program's own code below #4000 isn't there while it runs.
; ------------------------------------------------------------
ntc_plat_irqon:
			ld hl, ntc_msx_irq
			ld de, NTC_MSXIRQ
			ld bc, ntc_msx_irqe - ntc_msx_irq
			ldir
			ld hl, ntc_hookon			; its addresses (the hook's flags, the classes' counter)
			ld (NTC_MSXIRQ + ntc_mi_on - ntc_msx_irq + 1), hl
			ld hl, ntc_hookpend
			ld (NTC_MSXIRQ + ntc_mi_pend - ntc_msx_irq + 1), hl
			ld hl, ntc_irqv
			ld (NTC_MSXIRQ + ntc_mi_v - ntc_msx_irq + 1), hl
			ld hl, #FD9F
			ld de, ntc_msxhk
			ld bc, 5
			ldir
			ld a, #C3				; jp NTC_MSXIRQ, ret, ret
			ld (#FD9F), a
			ld hl, NTC_MSXIRQ
			ld (#FDA0), hl
			ld a, #C9
			ld (#FDA2), a
			ld (#FDA3), a
			ld a, 1
			ld (ntc_msxiq), a
			jp (ix)
; the stub (copied to NTC_MSXIRQ): its three addresses patched in by irqon. The
; interrupt classes' counter (ntc_isl_tick) must not be in page 0 either: it is
; the library's, past the program's start - a program bigger than 16K has it
; above #4000 (CyborgOS); a small one keeps its interrupt classes off (none)
ntc_msx_irq:
ntc_mi_on:
			ld a, (0)				; ntc_hookon
			or a
			jr z, ntc_mi_nohook
ntc_mi_pend:
			ld (0), a				; ntc_hookpend
ntc_mi_nohook:
ntc_mi_v:
			ld hl, (0)				; ntc_irqv
			ld a, h
			or l
			ret z
			ld c, 1
			jp (hl)
ntc_msx_irqe:

ntc_rg460_e:
			IF ($ < 32768) && (ntc_rg461_e - ntc_rg461 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg461:
;## ntc_plat_exit ntc_msx_data ntc_plat_data @shared
; ------------------------------------------------------------
; ntc_plat_exit - End: H.TIMI back as it was, then back to MSX-DOS
; ------------------------------------------------------------
ntc_plat_exit:
			di
			ld a, (ntc_msxiq)
			cp 1
			jr nz, ntc_mx_done
			ld hl, ntc_msxhk
			ld de, #FD9F
			ld bc, 5
			ldir
			xor a
			ld (ntc_msxiq), a
ntc_mx_done:
			ei
			jp 0

ntc_rg461_e:
			IF ($ < 32768) && (ntc_rg462_e - ntc_rg462 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg462:
;## ntc_plat_memtop ntc_plat_data
; ntc_plat_memtop - HL = the first byte the Memory class's Small heap must not
; use: the real stack's 512 bytes under #C000. Called with call / ret
ntc_plat_memtop:
			ld hl, #C000 - 512
			ret

ntc_rg462_e:
			IF ($ < 32768) && (ntc_rg463_e - ntc_rg463 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg463:
;## ntc_plat_rmr ntc_plat_data
; ntc_plat_rmr - no CPC gate array: the Memory class's CallBank asks for its ROM / mode
; byte; 0 (CallBank's own switch is the CPC's: not for MSX programs). Keeps BC, DE, HL
ntc_plat_rmr:
			xor a
			ret

; ============================================================
; NTC Platform - CP/M 2.2 / 3 (any Z80 CP/M machine)
; (c) 2026 Cyborg Unicorn Pty Ltd - MIT License
; ============================================================
; A .COM program at #0100. Console through BDOS function 6
; (direct console I/O: no ^C / ^S checks, no echo). The
; program has its own real stack (CP/M's CCP stack is small)
; and ends with a warm boot (jp 0).
;
; BDOS needs a real stack: SP is the thread, so each call goes
; through ntc_bdos, which switches SP to ntc_csp, lets
; interrupts in (many BIOSes scan keys on interrupts), calls
; address 5 and switches back. The thread never sees call/push.
;
; Without Option Terminal the console is a stream: no cursor
; positioning, Cls prints a new line, Locate does nothing.
; Option Terminal VT52 (Amstrad CP/M on the CPC and PCW, many
; others) or ANSI (most emulators and modern terminals) gives Cls
; and Locate with the terminal's codes (NTC_TERM, set by the
; compiler: 0 none, 1 VT52, 2 ANSI). Mode does nothing. 80
; columns are counted for Tab; the terminal does its own wrapping.
; ============================================================
; ============================================================

ntc_rg463_e:
			IF ($ < 32768) && (ntc_rg464_e - ntc_rg464 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg464:
;## ntc_plat_data
ntc_curx:		db 0			; column (0 based) - counted for Tab
ntc_cury:		db 0			; not used (a stream has no rows)
ntc_scols:		db 80			; columns
ntc_bdosa:		db 0			; ntc_bdos: A on return
ntc_smode:		db 2			; screen mode (Graphics on an Amstrad CPC: CP/M's console is mode 2)
ntc_cpmtop:		dw #FFFF		; the heap's top if lower than the BDOS (Graphics on CP/M Plus: GFH_AT)
									; the arrays after them (ntc_bssfrom)

ntc_rg464_e:
			IF ($ < 32768) && (ntc_rg465_e - ntc_rg465 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg465:
;## ntc_plat_bdos ntc_plat_data ntc_data @shared
; ------------------------------------------------------------
; ntc_bdos - C = BDOS function, DE = argument. A (also in ntc_bdosa)
; and HL come back. IX is kept. Interrupts are on during the call.
; ------------------------------------------------------------
ntc_bdos:
			ld (ntc_hostix), ix
			ld (ntc_ip), sp
			ld sp, (ntc_csp)
			ei
			call 5
			di
			ld sp, (ntc_ip)
			ld (ntc_bdosa), a
			ld ix, (ntc_hostix)
			jp (ix)

ntc_rg465_e:
			IF ($ < 32768) && (ntc_rg466_e - ntc_rg466 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg466:
;## ntc_plat_screen ntc_plat_bdos ntc_plat_data ntc_data
; ntc_plat_putc - A = character: BDOS 6, count the column
ntc_plat_putc:
			ld e, a
			ld c, 6
			ld (ntc_pclink), ix
			ld ix, ntc_pc_back
			jp ntc_bdos
ntc_pc_back:
			ld ix, (ntc_pclink)
			ld a, (ntc_scols)
			ld b, a
			ld a, (ntc_curx)
			inc a
			cp b
			jr c, ntc_pc_col
			xor a					; the terminal wrapped
ntc_pc_col:
			ld (ntc_curx), a
			jp (ix)

; ntc_plat_newline - CR LF
ntc_plat_newline:
			ld (ntc_pclink), ix
			ld e, 13
			ld c, 6
			ld ix, ntc_nl_lf
			jp ntc_bdos
ntc_nl_lf:
			ld e, 10
			ld c, 6
			ld ix, ntc_nl_done
			jp ntc_bdos
ntc_nl_done:
			xor a
			ld (ntc_curx), a
			ld ix, (ntc_pclink)
			jp (ix)

ntc_pclink:		dw 0

ntc_rg466_e:
			IF ($ < 32768) && (ntc_rg467_e - ntc_rg467 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg467:
;## ntc_plat_mode @unit ntc_plat_screen ntc_plat_bdos ntc_plat_data ntc_data
; ntc_plat_mode - nothing on a terminal
ntc_plat_mode:
			jp (ix)

ntc_rg467_e:
			IF ($ < 32768) && (ntc_rg468_e - ntc_rg468 + $ > 16384)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #4000-#7FFF: round it
			ENDIF
ntc_rg468:
;## ntc_plat_key ntc_plat_bdos ntc_data
; ntc_plat_scankey - A = key or 0 (BDOS 6, E = #FF)
ntc_plat_scankey:
			ld e, #FF
			ld c, 6
			jp ntc_bdos

; ntc_plat_getkey - wait for a key (BDOS 6 until there is one)
ntc_plat_getkey:
			ld (ntc_gklink), ix
ntc_gk_poll:
			ld e, #FF
			ld c, 6
			ld ix, ntc_gk_back
			jp ntc_bdos
ntc_gk_back:
			or a
			jr z, ntc_gk_poll
			ld ix, (ntc_gklink)
			jp (ix)
ntc_gklink:		dw 0


ntc_rg468_e:
ntc_end:				; the end of the program (and of its file)
var_kdin_n		equ var_kdin_p + 2
var_kdout_n		equ var_kdout_p + 2
var_ramdisc_p		equ var_ramdisc_t + 2
var_storesize_kb		equ var_storesize_t + 2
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
ntc_cpmstack	equ ntc_end + 256	; the program's real stack: the 256 bytes after the program's file (not in it),
			IF $ < #4000	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= #8000, "the window data (; @window) must fit in the window"
			ENDIF
ntc_fileend:			; the file ends here (the window data in it)
			DISPLAY "NTC memory: program ", /H, ntc_start, "-", /H, ntc_end - 1, " (the file: to ", /H, ntc_fileend - 1, ")", " arrays ", /H, ntc_bss, "-", /H, ntc_free - 1, " stack #C000 down (the platform's)"
			DISPLAY "NTC memory: Reserved #4000-#7FFF"
			DISPLAY "NTC memory: Paged #4000-#7FFF from bank 1 - Reserved too: nothing under it"
; arrays: after the program, not in its file - kw_bssinit checks they fit and clears them
ntc_bssfrom	equ ntc_end
			IF (ntc_bssfrom < 32768) && (ntc_bssfrom + ntc_bss_size > 16384)	; fwdref-ok
ntc_bss		equ 32768		; after Option Memory Reserved #4000-#7FFF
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
; Option Memory Paged: the arrays (data) must stay out of these
			ASSERT (ntc_free <= ntc_bss) || (ntc_free <= 16384) || (ntc_bss >= 32768), "the arrays reach into Option Memory Paged #4000-#7FFF (Main.bas line 26)"