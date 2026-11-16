; the window data (; @window ... ; @endwindow in #asm): put in the window hole by its guard
			MACRO ntc_windata
; (the hypervisor's page from #5300 - #4000 the disc buffers, #5000 the font: Install copies
; these into each bank from there, FileCall 99 put them there at the start. zxn: the SD card's
; code from #4000 - no disc buffers, no font there)
    IFDEF NTC_MSXDOS		; Hyp.cls 2314
; ---- MSX: the files through MSX-DOS 2's (Nextor's) handle calls (BDOS #43 open, #44 create, #45
; close, #48 read, #49 write, #4A seek, #4D delete, #4E rename, #40 / #41 the search, #1B the free
; space, #19 the current drive). Here in the hypervisor's page (window data from #4000) - called
; with the page in the window, by the hooks in FileCall's code (the names it needs come as g_*
; from that block; this is Info's block, so no {name} here). Every drive letter A-H is a path
; ("A:" ...: the DOS's drives; CD, CV set a folder - "A:GAMES/"), so the hooks take every call
; (the boot archive's code, the Next's, finds nothing). MSX-DOS 2 takes its parameters in any
; page (the window's segment is PUT_P1's: it knows); its calls may turn interrupts on - di after.
; Paths: "/" goes to the DOS as "\".
fn_hyp_info_sd_fi:      db 0                    ; the file being read: its handle + 1 (0: none) [2324]
fn_hyp_info_sd_fo:      db 0                    ; the file being written: its handle + 1 [2325]
fn_hyp_info_sd_hn:      db 0                    ; (spare) [2326]
fn_hyp_info_sd_par:     dw 0                    ; FileCall's parameters: f, fcb, slot, setting, dma, drive, buf (sd_h_init) [2327]
fn_hyp_info_sd_pfin:    dw 0                    ; fin's address, fout's (the slot reading / writing a file) [2328]
fn_hyp_info_sd_pfout:   dw 0		; Hyp.cls 2329
; sd_bufix - IX = buf (FileCall's); sd_fcbhl - HL = fcb
fn_hyp_info_sd_bufix:		; Hyp.cls 2331
            ld hl, (g_fl_bufa)      ; (not sd_par + 12: an open can come before sd_h_init) [2332]
            ld e, (hl)		; Hyp.cls 2333
            inc hl		; Hyp.cls 2334
            ld d, (hl)		; Hyp.cls 2335
            push de		; Hyp.cls 2336
            pop ix		; Hyp.cls 2337
            ret		; Hyp.cls 2338
fn_hyp_info_sd_fcbhl:		; Hyp.cls 2339
            ld hl, (fn_hyp_info_sd_par)		; Hyp.cls 2340
            inc hl		; Hyp.cls 2341
            inc hl		; Hyp.cls 2342
            ld a, (hl)		; Hyp.cls 2343
            inc hl		; Hyp.cls 2344
            ld h, (hl)		; Hyp.cls 2345
            ld l, a		; Hyp.cls 2346
            ret		; Hyp.cls 2347
fn_hyp_info_sd_dirs:    db 0                    ; sd_cache: 1 folders too [2348]
fn_hyp_info_sd_nm:      ds 64                   ; a name: the path and NAME.EXT, ASCIIZ [2349]
fn_hyp_info_sd_nm2:     ds 64                   ; (rename: the new one) [2350]
fn_hyp_info_sd_fib:     ds 64                   ; a file info block (the search's) [2351]
; sd_dos - the DOS's call C (its registers as it wants): A = 0 done (no carry), else its error
; (carry). B, DE, HL back as it gives them; interrupts off again
fn_hyp_info_sd_dos:		; Hyp.cls 2354
            push ix		; Hyp.cls 2355
            push iy		; Hyp.cls 2356
            call 5		; Hyp.cls 2357
            pop iy		; Hyp.cls 2358
            pop ix		; Hyp.cls 2359
            di		; Hyp.cls 2360
            or a		; Hyp.cls 2361
            ret z		; Hyp.cls 2362
            scf		; Hyp.cls 2363
            ret		; Hyp.cls 2364
; sd_hclose - the handle A + 1 (0: none) closed
fn_hyp_info_sd_hclose:		; Hyp.cls 2366
            or a		; Hyp.cls 2367
            ret z		; Hyp.cls 2368
            dec a		; Hyp.cls 2369
            ld b, a		; Hyp.cls 2370
            ld c, #45               ; _CLOSE [2371]
            jr fn_hyp_info_sd_dos		; Hyp.cls 2372
; sd_name - fl_name_s (the length, the characters) to sd_nm, ASCIIZ (the page in the window).
; sd_namehl: HL = such a name, DE = where; sd_nmz: the end
fn_hyp_info_sd_name:		; Hyp.cls 2375
            ld hl, g_fl_name_s		; Hyp.cls 2376
fn_hyp_info_sd_name1:		; Hyp.cls 2377
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2378
fn_hyp_info_sd_namehl:		; Hyp.cls 2379
            ld b, (hl)		; Hyp.cls 2380
            inc hl		; Hyp.cls 2381
            inc b		; Hyp.cls 2382
            dec b		; Hyp.cls 2383
            jr z, fn_hyp_info_sd_nmz		; Hyp.cls 2384
fn_hyp_info_sd_nmcp:		; Hyp.cls 2385
            ld a, (hl)		; Hyp.cls 2386
            cp '/'		; Hyp.cls 2387
            jr nz, fn_hyp_info_sd_nmcp1		; Hyp.cls 2388
            ld a, #5C               ; ("/" to the DOS as "\") [2389]
fn_hyp_info_sd_nmcp1:		; Hyp.cls 2390
            ld (de), a		; Hyp.cls 2391
            inc hl		; Hyp.cls 2392
            inc de		; Hyp.cls 2393
            djnz fn_hyp_info_sd_nmcp		; Hyp.cls 2394
fn_hyp_info_sd_nmz:		; Hyp.cls 2395
            xor a		; Hyp.cls 2396
            ld (de), a		; Hyp.cls 2397
            ret		; Hyp.cls 2398
; sd_folder - a path (length, characters at HL) to sd_nm as the DOS wants a folder: no "\" at
; the end ("A:GAMES/" -> "A:GAMES"; "A:" as it is: the drive's current folder). DE at its 0
fn_hyp_info_sd_folder:		; Hyp.cls 2401
            call fn_hyp_info_sd_name1		; Hyp.cls 2402
            dec de		; Hyp.cls 2403
            ld a, (de)		; Hyp.cls 2404
            cp #5C		; Hyp.cls 2405
            jr nz, fn_hyp_info_sd_fo_e		; Hyp.cls 2406
            dec de		; Hyp.cls 2407
            ld a, (de)		; Hyp.cls 2408
            inc de		; Hyp.cls 2409
            cp ':'		; Hyp.cls 2410
            jr z, fn_hyp_info_sd_fo_e           ; ("A:\": the top, kept) [2411]
            xor a		; Hyp.cls 2412
            ld (de), a		; Hyp.cls 2413
            ret		; Hyp.cls 2414
fn_hyp_info_sd_fo_e:		; Hyp.cls 2415
            inc de		; Hyp.cls 2416
            ret		; Hyp.cls 2417
; ---- fl_inopen: a path's file opened (carry: done), else the archive's open (none on the MSX)
@sd_h_inopen:		; Hyp.cls 2419
            ld a, (g_fl_sdf)		; Hyp.cls 2420
            or a		; Hyp.cls 2421
            jp z, g_fl_inopen_a		; Hyp.cls 2422
            call fn_hyp_info_sd_name		; Hyp.cls 2423
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2424
            ld a, 1                 ; no writing [2425]
            ld c, #43               ; _OPEN: B = the handle [2426]
            call fn_hyp_info_sd_dos		; Hyp.cls 2427
            jr c, fn_hyp_info_sd_io_no		; Hyp.cls 2428
            ld a, b		; Hyp.cls 2429
            inc a		; Hyp.cls 2430
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 2431
            call fn_hyp_info_sd_hdr             ; its AMSDOS header, if it has one, read past [2432]
            jr nz, fn_hyp_info_sd_io_rw		; Hyp.cls 2433
            scf		; Hyp.cls 2434
            ret		; Hyp.cls 2435
fn_hyp_info_sd_io_rw:                           ; (none: the start again - _SEEK to 0) [2436]
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2437
            dec a		; Hyp.cls 2438
            ld b, a		; Hyp.cls 2439
            xor a		; Hyp.cls 2440
            ld de, 0		; Hyp.cls 2441
            ld hl, 0		; Hyp.cls 2442
            ld c, #4A		; Hyp.cls 2443
            call fn_hyp_info_sd_dos		; Hyp.cls 2444
            scf		; Hyp.cls 2445
            ret		; Hyp.cls 2446
fn_hyp_info_sd_io_no:		; Hyp.cls 2447
            or a		; Hyp.cls 2448
            ret		; Hyp.cls 2449
; sd_hdr - the first record of the file just opened read into buf: Z when it is an AMSDOS header
; (the CPC's .CYB, a .BIN), which is then not part of the file - as AMSDOS's CAS IN OPEN leaves it
; out on the CPC, so a program reads "what CP/M sees" and Z: gets the program alone; NZ: a file
; without one - the caller reads from its start again
fn_hyp_info_sd_hdr:		; Hyp.cls 2454
            ld a, 128		; Hyp.cls 2455
            ld (g_fl_n), a		; Hyp.cls 2456
            ld hl, 0		; Hyp.cls 2457
            ld (g_fl_cnt), hl		; Hyp.cls 2458
            ld ix, (g_fl_bufa)      ; the record into sd_hb: the open has no buffer of the [2459]
            ld l, (ix + 0)          ; caller's (the hypervisor's own opens give none) [2460]
            ld h, (ix + 1)		; Hyp.cls 2461
            push hl		; Hyp.cls 2462
            ld hl, fn_hyp_info_sd_hb		; Hyp.cls 2463
            ld (ix + 0), l		; Hyp.cls 2464
            ld (ix + 1), h		; Hyp.cls 2465
            call g_fl_rdrec         ; (either driver: the one just opened) [2466]
            ld ix, (g_fl_bufa)		; Hyp.cls 2467
            pop hl		; Hyp.cls 2468
            ld (ix + 0), l		; Hyp.cls 2469
            ld (ix + 1), h		; Hyp.cls 2470
            jr z, fn_hyp_info_sd_hdr_no		; Hyp.cls 2471
            ld hl, fn_hyp_info_sd_hb + 128		; Hyp.cls 2472
            jp sd_amsh		; Hyp.cls 2473
fn_hyp_info_sd_hdr_no:		; Hyp.cls 2474
            inc a                   ; NZ [2475]
            ret		; Hyp.cls 2476
fn_hyp_info_sd_hb:      ds 128		; Hyp.cls 2477
; sd_h_ahdr - the archive's open: the header read past (the open's state back if there is none)
@sd_h_ahdr:		; Hyp.cls 2479
            ld hl, (g_fl_arec)		; Hyp.cls 2480
            push hl		; Hyp.cls 2481
            ld hl, (g_fl_aleft)		; Hyp.cls 2482
            push hl		; Hyp.cls 2483
            call fn_hyp_info_sd_hdr		; Hyp.cls 2484
            pop hl		; Hyp.cls 2485
            jr z, fn_hyp_info_sd_ah_yes		; Hyp.cls 2486
            ld (g_fl_aleft), hl		; Hyp.cls 2487
            pop hl		; Hyp.cls 2488
            ld (g_fl_arec), hl		; Hyp.cls 2489
            xor a		; Hyp.cls 2490
            ld (g_fl_aoff), a		; Hyp.cls 2491
            ret		; Hyp.cls 2492
fn_hyp_info_sd_ah_yes:		; Hyp.cls 2493
            pop hl		; Hyp.cls 2494
            ret		; Hyp.cls 2495
; ---- fl_rdrec: fl_n bytes (128 at most) into buf: A = how many (Z none), HL past them
@sd_h_rdrec:		; Hyp.cls 2497
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2498
            or a		; Hyp.cls 2499
            jp z, g_fl_rdrec_a		; Hyp.cls 2500
            dec a		; Hyp.cls 2501
            ld b, a		; Hyp.cls 2502
            call fn_hyp_info_sd_bufix		; Hyp.cls 2503
            push ix		; Hyp.cls 2504
            pop de		; Hyp.cls 2505
            push de		; Hyp.cls 2506
            ld a, (g_fl_n)		; Hyp.cls 2507
            ld l, a		; Hyp.cls 2508
            ld h, 0		; Hyp.cls 2509
            ld c, #48               ; _READ: HL = bytes read (the end of the file: an error, none) [2510]
            call fn_hyp_info_sd_dos		; Hyp.cls 2511
            jr nc, fn_hyp_info_sd_rr_ok		; Hyp.cls 2512
            ld hl, 0		; Hyp.cls 2513
fn_hyp_info_sd_rr_ok:		; Hyp.cls 2514
            ex de, hl		; Hyp.cls 2515
            pop hl		; Hyp.cls 2516
            add hl, de		; Hyp.cls 2517
            ld a, e		; Hyp.cls 2518
            or a		; Hyp.cls 2519
            ret		; Hyp.cls 2520
; ---- fl_inclose
@sd_h_inclose:		; Hyp.cls 2522
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2523
            or a		; Hyp.cls 2524
            jp z, g_fl_inclose_a		; Hyp.cls 2525
            call fn_hyp_info_sd_hclose		; Hyp.cls 2526
            xor a		; Hyp.cls 2527
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 2528
            ld hl, (fn_hyp_info_sd_pfin)		; Hyp.cls 2529
            ld (hl), a		; Hyp.cls 2530
            ret		; Hyp.cls 2531
; ---- 22: make - a new file to write (fout), where the name has a path (else 255: the archive)
@sd_h_make:		; Hyp.cls 2533
            ld hl, (fn_hyp_info_sd_pfout)		; Hyp.cls 2534
            ld a, (hl)		; Hyp.cls 2535
            or a		; Hyp.cls 2536
            jp nz, g_fp_done		; Hyp.cls 2537
            call g_fl_name		; Hyp.cls 2538
            ld a, (g_fl_sdf)		; Hyp.cls 2539
            or a		; Hyp.cls 2540
            jp z, g_fp_done		; Hyp.cls 2541
            call fn_hyp_info_sd_name		; Hyp.cls 2542
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2543
            xor a                   ; (reading and writing) [2544]
            ld b, a                 ; (no attributes; one there already: made anew) [2545]
            ld c, #44               ; _CREATE: B = the handle [2546]
            call fn_hyp_info_sd_dos		; Hyp.cls 2547
            jp c, g_fp_done		; Hyp.cls 2548
            ld a, b		; Hyp.cls 2549
            inc a		; Hyp.cls 2550
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 2551
            ld a, (g_fl_slot)		; Hyp.cls 2552
            ld hl, (fn_hyp_info_sd_pfout)		; Hyp.cls 2553
            ld (hl), a		; Hyp.cls 2554
            call fn_hyp_info_sd_fcbhl		; Hyp.cls 2555
            ld (g_fl_outfcb), hl		; Hyp.cls 2556
            ld a, 1		; Hyp.cls 2557
            ld (g_fl_outfcb + 2), a		; Hyp.cls 2558
            ld hl, 0		; Hyp.cls 2559
            ld (g_fl_outrec), hl		; Hyp.cls 2560
            jp g_fl_ok		; Hyp.cls 2561
; ---- 21 / 34: the record in buf written
@sd_h_write:		; Hyp.cls 2563
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 2564
            or a		; Hyp.cls 2565
            jp z, g_fp_done		; Hyp.cls 2566
            dec a		; Hyp.cls 2567
            ld b, a		; Hyp.cls 2568
            call fn_hyp_info_sd_bufix		; Hyp.cls 2569
            push ix		; Hyp.cls 2570
            pop de		; Hyp.cls 2571
            ld hl, 128		; Hyp.cls 2572
            ld c, #49               ; _WRITE: HL = bytes written [2573]
            call fn_hyp_info_sd_dos		; Hyp.cls 2574
            jp c, g_fp_done		; Hyp.cls 2575
            ld a, l		; Hyp.cls 2576
            cp 128		; Hyp.cls 2577
            jp nz, g_fp_done        ; (fewer: the disc is full) [2578]
            ld hl, (g_fl_outrec)		; Hyp.cls 2579
            inc hl		; Hyp.cls 2580
            ld (g_fl_outrec), hl		; Hyp.cls 2581
            jp g_fl_ok		; Hyp.cls 2582
; ---- 16: close - the file being written
@sd_h_clout:		; Hyp.cls 2584
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 2585
            call fn_hyp_info_sd_hclose		; Hyp.cls 2586
            xor a		; Hyp.cls 2587
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 2588
            jp g_fl_ok		; Hyp.cls 2589
; ---- 19: delete (a folder too: _DELETE takes an empty one)
@sd_h_del:		; Hyp.cls 2591
            ld a, (g_fl_sdf)		; Hyp.cls 2592
            or a		; Hyp.cls 2593
            jp z, g_fp_done		; Hyp.cls 2594
            call fn_hyp_info_sd_name		; Hyp.cls 2595
            call fn_hyp_info_sd_unread          ; (open to read still, as CP/M leaves it: closed first) [2596]
            xor a		; Hyp.cls 2597
            ld (g_fl_yes), a		; Hyp.cls 2598
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2599
            ld c, #4D               ; _DELETE [2600]
            call fn_hyp_info_sd_dos		; Hyp.cls 2601
            jp c, g_fp_done		; Hyp.cls 2602
            jp g_fl_ok		; Hyp.cls 2603
; ---- 23: rename - fl_name_s the old name, fl_new_s the new (the DOS wants the new name alone:
; past its last ":" or "\")
@sd_h_ren:		; Hyp.cls 2606
            ld a, (g_fl_sdf)		; Hyp.cls 2607
            or a		; Hyp.cls 2608
            jp z, g_fp_done		; Hyp.cls 2609
            call fn_hyp_info_sd_name		; Hyp.cls 2610
            call fn_hyp_info_sd_unread		; Hyp.cls 2611
            ld hl, g_fl_new_s		; Hyp.cls 2612
            ld de, fn_hyp_info_sd_nm2		; Hyp.cls 2613
            call fn_hyp_info_sd_namehl		; Hyp.cls 2614
            ld hl, fn_hyp_info_sd_nm2		; Hyp.cls 2615
            ld de, fn_hyp_info_sd_nm2		; Hyp.cls 2616
fn_hyp_info_sd_rn_lp:		; Hyp.cls 2617
            ld a, (hl)		; Hyp.cls 2618
            or a		; Hyp.cls 2619
            jr z, fn_hyp_info_sd_rn_go		; Hyp.cls 2620
            inc hl		; Hyp.cls 2621
            cp ':'		; Hyp.cls 2622
            jr z, fn_hyp_info_sd_rn_cut		; Hyp.cls 2623
            cp #5C		; Hyp.cls 2624
            jr nz, fn_hyp_info_sd_rn_lp		; Hyp.cls 2625
fn_hyp_info_sd_rn_cut:		; Hyp.cls 2626
            ld e, l		; Hyp.cls 2627
            ld d, h		; Hyp.cls 2628
            jr fn_hyp_info_sd_rn_lp		; Hyp.cls 2629
fn_hyp_info_sd_rn_go:		; Hyp.cls 2630
            ex de, hl               ; HL = the new name alone [2631]
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2632
            ld c, #4E               ; _RENAME [2633]
            call fn_hyp_info_sd_dos		; Hyp.cls 2634
            jp c, g_fp_done		; Hyp.cls 2635
            jp g_fl_ok		; Hyp.cls 2636
; ---- 17: the folder's files into the search's cache (#6000): the path's (the SD card), else
; the archive's. DE: past the path at fl_name_s + 1
@sd_h_srch1:		; Hyp.cls 2639
            ld a, (g_fl_sdf)		; Hyp.cls 2640
            or a		; Hyp.cls 2641
            jr nz, fn_hyp_info_sd_s1_sd		; Hyp.cls 2642
            call g_fl_arc_dir		; Hyp.cls 2643
            jp g_fl_srch		; Hyp.cls 2644
fn_hyp_info_sd_s1_sd:		; Hyp.cls 2645
            ld hl, -(g_fl_name_s + 1)		; Hyp.cls 2646
            add hl, de		; Hyp.cls 2647
            ld a, l		; Hyp.cls 2648
            ld (g_fl_name_s), a		; Hyp.cls 2649
            ld hl, g_fl_name_s		; Hyp.cls 2650
            xor a		; Hyp.cls 2651
            call fn_hyp_info_sd_cache		; Hyp.cls 2652
            jp g_fl_srch		; Hyp.cls 2653
; sd_cache - the folder whose path is at HL (length, characters) into the cache: A = 1 folders
; too (DIR), 0 files only (CP/M's search). An entry (64 bytes): 1, the name (8 + 3), kind (1 a
; folder), the attributes, the length as a word (#FFFF: 64K or more), the size (4), time, date
; (MS-DOS's words). fl_cn how many (FL_CMAX at most). A = 0 done, else the DOS's error
fn_hyp_info_sd_cache:		; Hyp.cls 2658
            ld (fn_hyp_info_sd_dirs), a		; Hyp.cls 2659
            call fn_hyp_info_sd_folder          ; (DE at its 0) [2660]
            dec de		; Hyp.cls 2661
            ld a, (de)		; Hyp.cls 2662
            inc de		; Hyp.cls 2663
            cp ':'		; Hyp.cls 2664
            jr z, fn_hyp_info_sd_ca_pat		; Hyp.cls 2665
            cp #5C		; Hyp.cls 2666
            jr z, fn_hyp_info_sd_ca_pat		; Hyp.cls 2667
            ld a, #5C		; Hyp.cls 2668
            ld (de), a		; Hyp.cls 2669
            inc de		; Hyp.cls 2670
fn_hyp_info_sd_ca_pat:		; Hyp.cls 2671
            ld hl, fn_hyp_info_sd_all		; Hyp.cls 2672
            ld bc, 4		; Hyp.cls 2673
            ldir                    ; "*.*", 0 [2674]
            xor a		; Hyp.cls 2675
            ld (g_fl_cn), a		; Hyp.cls 2676
            ld hl, #6000		; Hyp.cls 2677
            ld (g_fl_at), hl		; Hyp.cls 2678
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2679
            ld a, (fn_hyp_info_sd_dirs)		; Hyp.cls 2680
            or a		; Hyp.cls 2681
            ld b, 0		; Hyp.cls 2682
            jr z, fn_hyp_info_sd_ca_b		; Hyp.cls 2683
            ld b, #10               ; (folders too) [2684]
fn_hyp_info_sd_ca_b:		; Hyp.cls 2685
            ld ix, fn_hyp_info_sd_fib		; Hyp.cls 2686
            ld c, #40               ; _FFIRST [2687]
            call fn_hyp_info_sd_dos		; Hyp.cls 2688
            jr nc, fn_hyp_info_sd_ca_one		; Hyp.cls 2689
            cp #D7                  ; .NOFIL: an empty folder [2690]
            ret nz		; Hyp.cls 2691
            xor a		; Hyp.cls 2692
            ret		; Hyp.cls 2693
fn_hyp_info_sd_ca_lp:		; Hyp.cls 2694
            ld ix, fn_hyp_info_sd_fib		; Hyp.cls 2695
            ld c, #41               ; _FNEXT [2696]
            call fn_hyp_info_sd_dos		; Hyp.cls 2697
            jr c, fn_hyp_info_sd_ca_end		; Hyp.cls 2698
fn_hyp_info_sd_ca_one:		; Hyp.cls 2699
            ld a, (fn_hyp_info_sd_fib + 1)		; Hyp.cls 2700
            cp '.'		; Hyp.cls 2701
            jr z, fn_hyp_info_sd_ca_lp          ; (".", "..": not entries) [2702]
            ld a, (g_fl_cn)		; Hyp.cls 2703
            cp g_FL_CMAX		; Hyp.cls 2704
            jr nc, fn_hyp_info_sd_ca_end		; Hyp.cls 2705
            ld hl, (g_fl_at)		; Hyp.cls 2706
            ld (hl), 1		; Hyp.cls 2707
            inc hl		; Hyp.cls 2708
            ex de, hl		; Hyp.cls 2709
            ld hl, fn_hyp_info_sd_fib + 1		; Hyp.cls 2710
            call fn_hyp_info_sd_n11             ; the name, DE on past it [2711]
            ld a, (fn_hyp_info_sd_fib + 14)		; Hyp.cls 2712
            bit 4, a		; Hyp.cls 2713
            ld a, 0		; Hyp.cls 2714
            jr z, fn_hyp_info_sd_ca_k		; Hyp.cls 2715
            inc a		; Hyp.cls 2716
fn_hyp_info_sd_ca_k:		; Hyp.cls 2717
            ld (de), a              ; kind [2718]
            inc de		; Hyp.cls 2719
            ld a, (fn_hyp_info_sd_fib + 14)		; Hyp.cls 2720
            ld (de), a              ; the attributes [2721]
            inc de		; Hyp.cls 2722
            ld hl, (fn_hyp_info_sd_fib + 21)    ; the size's low word (#FFFF when more) [2723]
            ld a, (fn_hyp_info_sd_fib + 23)		; Hyp.cls 2724
            ld c, a		; Hyp.cls 2725
            ld a, (fn_hyp_info_sd_fib + 24)		; Hyp.cls 2726
            or c		; Hyp.cls 2727
            jr z, fn_hyp_info_sd_ca_sz		; Hyp.cls 2728
            ld hl, #FFFF		; Hyp.cls 2729
fn_hyp_info_sd_ca_sz:		; Hyp.cls 2730
            ex de, hl		; Hyp.cls 2731
            ld (hl), e		; Hyp.cls 2732
            inc hl		; Hyp.cls 2733
            ld (hl), d		; Hyp.cls 2734
            inc hl		; Hyp.cls 2735
            ex de, hl		; Hyp.cls 2736
            ld hl, fn_hyp_info_sd_fib + 21		; Hyp.cls 2737
            ld bc, 4		; Hyp.cls 2738
            ldir                    ; the size [2739]
            ld hl, fn_hyp_info_sd_fib + 15		; Hyp.cls 2740
            ld bc, 4		; Hyp.cls 2741
            ldir                    ; time, date [2742]
            ld hl, (g_fl_at)		; Hyp.cls 2743
            ld bc, 64		; Hyp.cls 2744
            add hl, bc		; Hyp.cls 2745
            ld (g_fl_at), hl		; Hyp.cls 2746
            ld hl, g_fl_cn		; Hyp.cls 2747
            inc (hl)		; Hyp.cls 2748
            jp fn_hyp_info_sd_ca_lp		; Hyp.cls 2749
fn_hyp_info_sd_ca_end:		; Hyp.cls 2750
            xor a		; Hyp.cls 2751
            ret		; Hyp.cls 2752
fn_hyp_info_sd_all:     db "*.*", 0		; Hyp.cls 2753
; sd_unread - the file fl_name_s names closed if it is the one being read (fl_inname): CP/M
; needs no close after reading, so a program deletes or renames it still open - esxDOS says
; access denied to that
fn_hyp_info_sd_unread:		; Hyp.cls 2757
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 2758
            or a		; Hyp.cls 2759
            ret z		; Hyp.cls 2760
            ld hl, g_fl_name_s		; Hyp.cls 2761
            ld de, g_fl_inname		; Hyp.cls 2762
            ld a, (de)		; Hyp.cls 2763
            cp (hl)		; Hyp.cls 2764
            ret nz		; Hyp.cls 2765
            ld b, a		; Hyp.cls 2766
            inc b		; Hyp.cls 2767
fn_hyp_info_sd_ur_cmp:		; Hyp.cls 2768
            ld a, (de)		; Hyp.cls 2769
            cp (hl)		; Hyp.cls 2770
            ret nz		; Hyp.cls 2771
            inc hl		; Hyp.cls 2772
            inc de		; Hyp.cls 2773
            djnz fn_hyp_info_sd_ur_cmp		; Hyp.cls 2774
            jp sd_h_inclose		; Hyp.cls 2775
; sd_amsh - A = the bytes fl_rdrec read (not 0), HL past them: Z when that record is an AMSDOS
; header (a file's first: fl_cnt = 0, 128 read, the checksum at 67 the sum of bytes 0-66, not 0); else NZ
; with A as it was. BC, DE, HL used
@sd_amsh:		; Hyp.cls 2779
            cp 128		; Hyp.cls 2780
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2781
            push hl		; Hyp.cls 2782
            ld hl, g_fl_cnt		; Hyp.cls 2783
            ld a, (hl)		; Hyp.cls 2784
            inc hl		; Hyp.cls 2785
            or (hl)		; Hyp.cls 2786
            pop hl		; Hyp.cls 2787
            jr nz, fn_hyp_info_sd_am_no         ; (not the first record) [2788]
            ld de, -128		; Hyp.cls 2789
            add hl, de              ; the record [2790]
            ld bc, 67		; Hyp.cls 2791
            ld de, 0		; Hyp.cls 2792
fn_hyp_info_sd_am_lp:		; Hyp.cls 2793
            ld a, (hl)		; Hyp.cls 2794
            add a, e		; Hyp.cls 2795
            ld e, a		; Hyp.cls 2796
            jr nc, fn_hyp_info_sd_am_c		; Hyp.cls 2797
            inc d		; Hyp.cls 2798
fn_hyp_info_sd_am_c:		; Hyp.cls 2799
            inc hl		; Hyp.cls 2800
            dec c		; Hyp.cls 2801
            jr nz, fn_hyp_info_sd_am_lp		; Hyp.cls 2802
            ld a, d		; Hyp.cls 2803
            or e		; Hyp.cls 2804
            jr z, fn_hyp_info_sd_am_no          ; (0: no header) [2805]
            ld a, (hl)		; Hyp.cls 2806
            cp e		; Hyp.cls 2807
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2808
            inc hl		; Hyp.cls 2809
            ld a, (hl)		; Hyp.cls 2810
            cp d		; Hyp.cls 2811
            jr nz, fn_hyp_info_sd_am_no		; Hyp.cls 2812
            xor a                   ; Z: a header [2813]
            ret		; Hyp.cls 2814
fn_hyp_info_sd_am_no:		; Hyp.cls 2815
            ld a, 1		; Hyp.cls 2816
            or a                    ; NZ [2817]
            ret		; Hyp.cls 2818
; sd_zcopy - the string at HL (to its 0) to DE
fn_hyp_info_sd_zcopy:		; Hyp.cls 2820
            ld a, (hl)		; Hyp.cls 2821
            ld (de), a		; Hyp.cls 2822
            inc hl		; Hyp.cls 2823
            inc de		; Hyp.cls 2824
            or a		; Hyp.cls 2825
            jr nz, fn_hyp_info_sd_zcopy		; Hyp.cls 2826
            ret		; Hyp.cls 2827
; sd_zend - HL past the 0 ending the string at HL
fn_hyp_info_sd_zend:		; Hyp.cls 2829
            ld a, (hl)		; Hyp.cls 2830
            inc hl		; Hyp.cls 2831
            or a		; Hyp.cls 2832
            jr nz, fn_hyp_info_sd_zend		; Hyp.cls 2833
            ret		; Hyp.cls 2834
; sd_n11 - the name at HL (NAME.EXT, ASCIIZ) as 8 + 3 at DE (spaces), DE on past it
fn_hyp_info_sd_n11:		; Hyp.cls 2836
            push de		; Hyp.cls 2837
            ld b, 11		; Hyp.cls 2838
            ld a, ' '		; Hyp.cls 2839
fn_hyp_info_sd_n1_sp:		; Hyp.cls 2840
            ld (de), a		; Hyp.cls 2841
            inc de		; Hyp.cls 2842
            djnz fn_hyp_info_sd_n1_sp		; Hyp.cls 2843
            pop de		; Hyp.cls 2844
            push de		; Hyp.cls 2845
            ld b, 8		; Hyp.cls 2846
fn_hyp_info_sd_n1_nm:		; Hyp.cls 2847
            ld a, (hl)		; Hyp.cls 2848
            or a		; Hyp.cls 2849
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2850
            cp '.'		; Hyp.cls 2851
            jr z, fn_hyp_info_sd_n1_dot		; Hyp.cls 2852
            ld (de), a		; Hyp.cls 2853
            inc hl		; Hyp.cls 2854
            inc de		; Hyp.cls 2855
            djnz fn_hyp_info_sd_n1_nm		; Hyp.cls 2856
fn_hyp_info_sd_n1_sk:                           ; (past 8: on to the dot) [2857]
            ld a, (hl)		; Hyp.cls 2858
            or a		; Hyp.cls 2859
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2860
            inc hl		; Hyp.cls 2861
            cp '.'		; Hyp.cls 2862
            jr nz, fn_hyp_info_sd_n1_sk		; Hyp.cls 2863
            dec hl		; Hyp.cls 2864
fn_hyp_info_sd_n1_dot:		; Hyp.cls 2865
            inc hl                  ; past the dot [2866]
            pop de		; Hyp.cls 2867
            push de		; Hyp.cls 2868
            ex de, hl		; Hyp.cls 2869
            ld bc, 8		; Hyp.cls 2870
            add hl, bc		; Hyp.cls 2871
            ex de, hl		; Hyp.cls 2872
            ld b, 3		; Hyp.cls 2873
fn_hyp_info_sd_n1_ex:		; Hyp.cls 2874
            ld a, (hl)		; Hyp.cls 2875
            or a		; Hyp.cls 2876
            jr z, fn_hyp_info_sd_n1_end		; Hyp.cls 2877
            ld (de), a		; Hyp.cls 2878
            inc hl		; Hyp.cls 2879
            inc de		; Hyp.cls 2880
            djnz fn_hyp_info_sd_n1_ex		; Hyp.cls 2881
fn_hyp_info_sd_n1_end:		; Hyp.cls 2882
            pop de		; Hyp.cls 2883
            ld hl, 11		; Hyp.cls 2884
            add hl, de		; Hyp.cls 2885
            ex de, hl		; Hyp.cls 2886
            ret		; Hyp.cls 2887
; ---- BDOS 30 (fl_unicall): the block in FL_UB, its op 0-8 at FL_UB
;   0 here: 0;  1 the letter's path (fl_uc_get);  2 the letter's path set (a folder of the SD card:
;   F_OPENDIR tries it);  3 the devices: the SD card's drive letter;  4 a device: folders, its free K
;   (F_GETFREE);  5 the folder's entry Word(2) (the cache, filled at entry 0);  6 a folder made
;   (F_MKDIR);  7 no header (255);  8 the next delete may take a folder
@sd_h_uc:		; Hyp.cls 2893
            ld a, (g_FL_UB)		; Hyp.cls 2894
            or a		; Hyp.cls 2895
            jp z, g_fl_ok		; Hyp.cls 2896
            dec a		; Hyp.cls 2897
            jp z, g_fl_uc_get		; Hyp.cls 2898
            dec a		; Hyp.cls 2899
            jp z, fn_hyp_info_sd_uc_set		; Hyp.cls 2900
            dec a		; Hyp.cls 2901
            jr z, fn_hyp_info_sd_uc_dev		; Hyp.cls 2902
            dec a		; Hyp.cls 2903
            jr z, fn_hyp_info_sd_uc_inf		; Hyp.cls 2904
            dec a		; Hyp.cls 2905
            jp z, fn_hyp_info_sd_uc_dir		; Hyp.cls 2906
            dec a		; Hyp.cls 2907
            jr z, fn_hyp_info_sd_uc_md		; Hyp.cls 2908
            dec a		; Hyp.cls 2909
            jp z, g_fp_done		; Hyp.cls 2910
            ld a, 1		; Hyp.cls 2911
            ld (g_fl_yes), a		; Hyp.cls 2912
            jp g_fl_ok		; Hyp.cls 2913
fn_hyp_info_sd_uc_dev:		; Hyp.cls 2914
            ld a, (fn_hyp_info_sd_drv)		; Hyp.cls 2915
            or #80		; Hyp.cls 2916
            ld (g_FL_UB + 2), a		; Hyp.cls 2917
            ld a, 255		; Hyp.cls 2918
            ld (g_FL_UB + 3), a		; Hyp.cls 2919
            xor a		; Hyp.cls 2920
            ld b, 66		; Hyp.cls 2921
            jp g_fl_uc_back		; Hyp.cls 2922
fn_hyp_info_sd_uc_inf:		; Hyp.cls 2923
            ld a, 3                 ; there (bit 0), folders (bit 1) [2924]
            ld (g_FL_UB + 8), a		; Hyp.cls 2925
            ld e, 0                 ; _ALLOC (the current drive): HL free clusters, A sectors a [2926]
            ld c, #1B               ; cluster: BCDE = HL * A 512 byte sectors [2927]
            call 5		; Hyp.cls 2928
            di		; Hyp.cls 2929
            ld c, a		; Hyp.cls 2930
            ex de, hl		; Hyp.cls 2931
            ld hl, 0		; Hyp.cls 2932
            ld b, 0		; Hyp.cls 2933
fn_hyp_info_sd_ui_mul:		; Hyp.cls 2934
            ld a, c		; Hyp.cls 2935
            or a		; Hyp.cls 2936
            jr z, fn_hyp_info_sd_ui_md		; Hyp.cls 2937
            add hl, de		; Hyp.cls 2938
            jr nc, fn_hyp_info_sd_ui_nc		; Hyp.cls 2939
            inc b		; Hyp.cls 2940
fn_hyp_info_sd_ui_nc:		; Hyp.cls 2941
            dec c		; Hyp.cls 2942
            jr fn_hyp_info_sd_ui_mul		; Hyp.cls 2943
fn_hyp_info_sd_ui_md:		; Hyp.cls 2944
            ld c, b		; Hyp.cls 2945
            ld b, 0		; Hyp.cls 2946
            ex de, hl               ; BCDE [2947]
            srl b                   ; K: halved [2948]
            rr c		; Hyp.cls 2949
            rr d		; Hyp.cls 2950
            rr e		; Hyp.cls 2951
            ld hl, g_FL_UB + 10		; Hyp.cls 2952
            ld (hl), e		; Hyp.cls 2953
            inc hl		; Hyp.cls 2954
            ld (hl), d		; Hyp.cls 2955
            inc hl		; Hyp.cls 2956
            ld (hl), c		; Hyp.cls 2957
            inc hl		; Hyp.cls 2958
            ld (hl), b		; Hyp.cls 2959
            inc hl		; Hyp.cls 2960
            ld b, 4		; Hyp.cls 2961
fn_hyp_info_sd_ui_z:		; Hyp.cls 2962
            ld (hl), 0              ; (all K: not known) [2963]
            inc hl		; Hyp.cls 2964
            djnz fn_hyp_info_sd_ui_z		; Hyp.cls 2965
            ex de, hl		; Hyp.cls 2966
            ld hl, fn_hyp_info_sd_desc		; Hyp.cls 2967
            ld bc, 8		; Hyp.cls 2968
            ldir		; Hyp.cls 2969
            xor a		; Hyp.cls 2970
            ld b, 72		; Hyp.cls 2971
            jp g_fl_uc_back		; Hyp.cls 2972
fn_hyp_info_sd_desc:    db "MSX-DO", "S" + #80, 255		; Hyp.cls 2973
fn_hyp_info_sd_uc_md:		; Hyp.cls 2974
            ld hl, g_FL_UB + 2		; Hyp.cls 2975
            call fn_hyp_info_sd_folder		; Hyp.cls 2976
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 2977
            xor a		; Hyp.cls 2978
            ld b, #10               ; _CREATE with the folder's attribute: a folder made [2979]
            ld c, #44		; Hyp.cls 2980
            call fn_hyp_info_sd_dos		; Hyp.cls 2981
            jp nc, g_fl_ok		; Hyp.cls 2982
            ld (g_fl_res), a		; Hyp.cls 2983
            jp g_fp_done		; Hyp.cls 2984
; 2: the letter's path from Byte(2) (length, 31 at most, "/" put at its end when it has no "/" or
; ":"): 0 the letter itself again; a folder of a drive, else the DOS's error
fn_hyp_info_sd_uc_set:		; Hyp.cls 2987
            ld a, (g_FL_UB + 1)		; Hyp.cls 2988
            call g_fl_mapa		; Hyp.cls 2989
            jp c, g_fp_done		; Hyp.cls 2990
            push hl		; Hyp.cls 2991
            ld a, (g_FL_UB + 2)		; Hyp.cls 2992
            or a		; Hyp.cls 2993
            jr z, fn_hyp_info_sd_us_put		; Hyp.cls 2994
            cp 32		; Hyp.cls 2995
            jr nc, fn_hyp_info_sd_us_no		; Hyp.cls 2996
            ld b, a		; Hyp.cls 2997
            ld hl, g_FL_UB + 3		; Hyp.cls 2998
fn_hyp_info_sd_us_up:                           ; capitals [2999]
            ld a, (hl)		; Hyp.cls 3000
            cp 'a'		; Hyp.cls 3001
            jr c, fn_hyp_info_sd_us_c		; Hyp.cls 3002
            cp 'z' + 1		; Hyp.cls 3003
            jr nc, fn_hyp_info_sd_us_c		; Hyp.cls 3004
            sub 32		; Hyp.cls 3005
            ld (hl), a		; Hyp.cls 3006
fn_hyp_info_sd_us_c:		; Hyp.cls 3007
            inc hl		; Hyp.cls 3008
            djnz fn_hyp_info_sd_us_up		; Hyp.cls 3009
            dec hl		; Hyp.cls 3010
            ld a, (hl)		; Hyp.cls 3011
            cp ':'		; Hyp.cls 3012
            jr z, fn_hyp_info_sd_us_try		; Hyp.cls 3013
            cp '/'		; Hyp.cls 3014
            jr z, fn_hyp_info_sd_us_try		; Hyp.cls 3015
            ld a, (g_FL_UB + 2)		; Hyp.cls 3016
            cp 31		; Hyp.cls 3017
            jr nc, fn_hyp_info_sd_us_no		; Hyp.cls 3018
            inc a		; Hyp.cls 3019
            ld (g_FL_UB + 2), a		; Hyp.cls 3020
            inc hl		; Hyp.cls 3021
            ld (hl), '/'		; Hyp.cls 3022
fn_hyp_info_sd_us_try:		; Hyp.cls 3023
            ld hl, g_FL_UB + 2		; Hyp.cls 3024
            call fn_hyp_info_sd_folder          ; (DE at its 0) [3025]
            dec de		; Hyp.cls 3026
            ld a, (de)		; Hyp.cls 3027
            cp ':'		; Hyp.cls 3028
            jr z, fn_hyp_info_sd_us_put         ; (a drive alone: its current folder; its top) [3029]
            cp #5C		; Hyp.cls 3030
            jr z, fn_hyp_info_sd_us_put		; Hyp.cls 3031
            ld de, fn_hyp_info_sd_nm		; Hyp.cls 3032
            ld b, #10               ; _FFIRST: there, and a folder? [3033]
            ld ix, fn_hyp_info_sd_fib		; Hyp.cls 3034
            ld c, #40		; Hyp.cls 3035
            call fn_hyp_info_sd_dos		; Hyp.cls 3036
            jr c, fn_hyp_info_sd_us_err		; Hyp.cls 3037
            ld a, (fn_hyp_info_sd_fib + 14)		; Hyp.cls 3038
            and #10		; Hyp.cls 3039
            ld a, #D6               ; (.NODIR when a file) [3040]
            scf		; Hyp.cls 3041
            jr z, fn_hyp_info_sd_us_err		; Hyp.cls 3042
fn_hyp_info_sd_us_put:		; Hyp.cls 3043
            pop de		; Hyp.cls 3044
            ld hl, g_FL_UB + 2		; Hyp.cls 3045
            ld bc, 32		; Hyp.cls 3046
            ldir		; Hyp.cls 3047
            jp g_fl_ok		; Hyp.cls 3048
fn_hyp_info_sd_us_no:		; Hyp.cls 3049
            pop hl		; Hyp.cls 3050
            jp g_fp_done		; Hyp.cls 3051
fn_hyp_info_sd_us_err:		; Hyp.cls 3052
            pop hl		; Hyp.cls 3053
            or a		; Hyp.cls 3054
            jr nz, fn_hyp_info_sd_us_e1		; Hyp.cls 3055
            inc a		; Hyp.cls 3056
fn_hyp_info_sd_us_e1:		; Hyp.cls 3057
            ld (g_fl_res), a		; Hyp.cls 3058
            jp g_fp_done		; Hyp.cls 3059
; 5: the folder's entry Word(2): Byte(1) the letter (its path; none: 254 - the archive, listed
; by the search), 0 the path at Byte(28). Entry 0 fills the cache (folders too). Back: Byte(4)
; its bits (bit 4 a folder, 0 read only, 1 hidden, 2 system), Byte(5-8) its size, Byte(9-15)
; its date (the year as a word, month, day, hours, minutes, seconds), Byte(16-26) its name: 0;
; 1 no more
fn_hyp_info_sd_uc_dir:		; Hyp.cls 3065
            ld a, (g_FL_UB + 1)		; Hyp.cls 3066
            or a		; Hyp.cls 3067
            jr z, fn_hyp_info_sd_ud_p		; Hyp.cls 3068
            call g_fl_mapa		; Hyp.cls 3069
            jp c, fn_hyp_info_sd_ud_254		; Hyp.cls 3070
            jp z, fn_hyp_info_sd_ud_254		; Hyp.cls 3071
            jr fn_hyp_info_sd_ud_k		; Hyp.cls 3072
fn_hyp_info_sd_ud_p:		; Hyp.cls 3073
            ld hl, g_FL_UB + 28		; Hyp.cls 3074
            ld a, (hl)		; Hyp.cls 3075
            cp 32		; Hyp.cls 3076
            jp nc, g_fp_done		; Hyp.cls 3077
fn_hyp_info_sd_ud_k:		; Hyp.cls 3078
            ld de, (g_FL_UB + 2)		; Hyp.cls 3079
            ld a, d		; Hyp.cls 3080
            or e		; Hyp.cls 3081
            jr nz, fn_hyp_info_sd_ud_n		; Hyp.cls 3082
            ld a, 1		; Hyp.cls 3083
            call fn_hyp_info_sd_cache           ; (HL = the path) [3084]
            or a		; Hyp.cls 3085
            jr z, fn_hyp_info_sd_ud_n		; Hyp.cls 3086
            ld (g_fl_res), a		; Hyp.cls 3087
            jp g_fp_done		; Hyp.cls 3088
fn_hyp_info_sd_ud_n:		; Hyp.cls 3089
            ld a, (g_fl_cn)		; Hyp.cls 3090
            ld hl, (g_FL_UB + 2)		; Hyp.cls 3091
            ld c, a		; Hyp.cls 3092
            ld b, 0		; Hyp.cls 3093
            or a		; Hyp.cls 3094
            sbc hl, bc		; Hyp.cls 3095
            jp nc, fn_hyp_info_sd_ud_end        ; no more (1) [3096]
            ld hl, (g_FL_UB + 2)		; Hyp.cls 3097
            add hl, hl		; Hyp.cls 3098
            add hl, hl		; Hyp.cls 3099
            add hl, hl		; Hyp.cls 3100
            add hl, hl		; Hyp.cls 3101
            add hl, hl		; Hyp.cls 3102
            add hl, hl		; Hyp.cls 3103
            ld de, #6000		; Hyp.cls 3104
            add hl, de              ; the entry [3105]
            push hl		; Hyp.cls 3106
            ld bc, 13		; Hyp.cls 3107
            add hl, bc		; Hyp.cls 3108
            ld a, (hl)		; Hyp.cls 3109
            and #17		; Hyp.cls 3110
            ld (g_FL_UB + 4), a		; Hyp.cls 3111
            inc hl		; Hyp.cls 3112
            inc hl		; Hyp.cls 3113
            inc hl		; Hyp.cls 3114
            ld de, g_FL_UB + 5		; Hyp.cls 3115
            ld bc, 4		; Hyp.cls 3116
            ldir                    ; the size [3117]
            ld e, (hl)              ; time [3118]
            inc hl		; Hyp.cls 3119
            ld d, (hl)		; Hyp.cls 3120
            inc hl		; Hyp.cls 3121
            ld c, (hl)              ; date [3122]
            inc hl		; Hyp.cls 3123
            ld b, (hl)		; Hyp.cls 3124
            push de		; Hyp.cls 3125
            ld a, b		; Hyp.cls 3126
            srl a		; Hyp.cls 3127
            ld l, a		; Hyp.cls 3128
            ld h, 0		; Hyp.cls 3129
            ld de, 1980		; Hyp.cls 3130
            add hl, de		; Hyp.cls 3131
            ld (g_FL_UB + 9), hl    ; the year [3132]
            ld a, b		; Hyp.cls 3133
            and 1		; Hyp.cls 3134
            rlca		; Hyp.cls 3135
            rlca		; Hyp.cls 3136
            rlca		; Hyp.cls 3137
            ld h, a		; Hyp.cls 3138
            ld a, c		; Hyp.cls 3139
            rlca		; Hyp.cls 3140
            rlca		; Hyp.cls 3141
            rlca		; Hyp.cls 3142
            and 7		; Hyp.cls 3143
            or h		; Hyp.cls 3144
            ld (g_FL_UB + 11), a    ; the month [3145]
            ld a, c		; Hyp.cls 3146
            and 31		; Hyp.cls 3147
            ld (g_FL_UB + 12), a    ; the day [3148]
            pop de		; Hyp.cls 3149
            ld a, d		; Hyp.cls 3150
            srl a		; Hyp.cls 3151
            srl a		; Hyp.cls 3152
            srl a		; Hyp.cls 3153
            ld (g_FL_UB + 13), a    ; hours [3154]
            ld a, d		; Hyp.cls 3155
            and 7		; Hyp.cls 3156
            rlca		; Hyp.cls 3157
            rlca		; Hyp.cls 3158
            rlca		; Hyp.cls 3159
            ld h, a		; Hyp.cls 3160
            ld a, e		; Hyp.cls 3161
            rlca		; Hyp.cls 3162
            rlca		; Hyp.cls 3163
            rlca		; Hyp.cls 3164
            and 7		; Hyp.cls 3165
            or h		; Hyp.cls 3166
            ld (g_FL_UB + 14), a    ; minutes [3167]
            ld a, e		; Hyp.cls 3168
            and 31		; Hyp.cls 3169
            add a, a		; Hyp.cls 3170
            ld (g_FL_UB + 15), a    ; seconds [3171]
            pop hl		; Hyp.cls 3172
            inc hl		; Hyp.cls 3173
            ld de, g_FL_UB + 16		; Hyp.cls 3174
            ld bc, 11		; Hyp.cls 3175
            ldir                    ; the name [3176]
            xor a		; Hyp.cls 3177
            ld b, 28		; Hyp.cls 3178
            jp g_fl_uc_back		; Hyp.cls 3179
fn_hyp_info_sd_ud_254:		; Hyp.cls 3180
            ld a, 254		; Hyp.cls 3181
            ld (g_fl_res), a		; Hyp.cls 3182
            jp g_fp_done		; Hyp.cls 3183
fn_hyp_info_sd_ud_end:		; Hyp.cls 3184
            ld a, 1		; Hyp.cls 3185
            ld (g_fl_res), a		; Hyp.cls 3186
            jp g_fp_done		; Hyp.cls 3187
; ---- at the start (FileCall 99, the page in the window): every drive letter A-H the DOS's own
; ("A:" ...: a path, so the hooks take it); FileCall 99's answer the current drive's letter
; (_CURDRV) - Main's boot drive; then fl_done
fn_hyp_info_sd_drv:     db 'A'                  ; the current drive's letter [3191]
@sd_h_init:		; Hyp.cls 3192
            ld (fn_hyp_info_sd_par), hl         ; (fl_inst: HL FileCall's parameters, DE fin, BC fout) [3193]
            ld (fn_hyp_info_sd_pfin), de		; Hyp.cls 3194
            ld (fn_hyp_info_sd_pfout), bc		; Hyp.cls 3195
            ld a, 1		; Hyp.cls 3196
            ld (g_fl_cjf), a		; Hyp.cls 3197
            ld hl, g_FL_MAP		; Hyp.cls 3198
            ld de, g_FL_MAP + 1		; Hyp.cls 3199
            ld bc, 511		; Hyp.cls 3200
            ld (hl), 0		; Hyp.cls 3201
            ldir		; Hyp.cls 3202
            ld c, #19               ; _CURDRV: L = the drive (0 A) [3203]
            call 5		; Hyp.cls 3204
            di		; Hyp.cls 3205
            ld a, l		; Hyp.cls 3206
            and 7		; Hyp.cls 3207
            add a, 'A'		; Hyp.cls 3208
            ld (fn_hyp_info_sd_drv), a		; Hyp.cls 3209
            ld hl, g_FL_MAP         ; A: - H: "A:" - "H:" [3210]
            ld b, 'A'		; Hyp.cls 3211
fn_hyp_info_sd_in_lp:		; Hyp.cls 3212
            ld (hl), 2		; Hyp.cls 3213
            inc hl		; Hyp.cls 3214
            ld (hl), b		; Hyp.cls 3215
            inc hl		; Hyp.cls 3216
            ld (hl), ':'		; Hyp.cls 3217
            ld de, 30		; Hyp.cls 3218
            add hl, de		; Hyp.cls 3219
            inc b		; Hyp.cls 3220
            ld a, b		; Hyp.cls 3221
            cp 'I'		; Hyp.cls 3222
            jr nz, fn_hyp_info_sd_in_lp		; Hyp.cls 3223
            ld a, (fn_hyp_info_sd_drv)		; Hyp.cls 3224
            ld (g_fl_res), a		; Hyp.cls 3225
            jp g_fl_done		; Hyp.cls 3226
; ---- FileShut: the slot's files closed with the rest
@sd_shut_in:		; Hyp.cls 3228
            ld a, (fn_hyp_info_sd_fi)		; Hyp.cls 3229
            call fn_hyp_info_sd_hclose		; Hyp.cls 3230
            xor a		; Hyp.cls 3231
            ld (fn_hyp_info_sd_fi), a		; Hyp.cls 3232
            ret		; Hyp.cls 3233
@sd_shut_out:		; Hyp.cls 3234
            ld a, (fn_hyp_info_sd_fo)		; Hyp.cls 3235
            call fn_hyp_info_sd_hclose		; Hyp.cls 3236
            xor a		; Hyp.cls 3237
            ld (fn_hyp_info_sd_fo), a		; Hyp.cls 3238
            ret		; Hyp.cls 3239
    ENDIF		; Hyp.cls 3240
            ds #5300 - $		; Hyp.cls 3241
; page zero (#0000-#0080)
fn_hyp_info_hi_p0:		; Hyp.cls 3243
            db #C3		; Hyp.cls 3244
            dw fn_hyp_info_sb_bwb                           ; #0000: warm boot - the BIOS's WBOOT (the task [3245]
            db 0, 0                             ; ends); (#0001) - 3: the BIOS jump table [3246]
            db #C3		; Hyp.cls 3247
            dw fn_hyp_info_sb_start                         ; #0005: BDOS (#0006: the top of the TPA) [3248]
            ds #38 - 8		; Hyp.cls 3249
            db #C3		; Hyp.cls 3250
            dw fn_hyp_info_sb_int                           ; #0038: the interrupt [3251]
            ds #44 - #3B		; Hyp.cls 3252
    IFDEF NTC_MSXDOS		; Hyp.cls 3253
            ds #51 - #44                        ; (MSX: no #0044 glue - the switch is in page 3: sb_hout / sb_hin at HISW) <--- CHANGED [3254]
            dw 13680                   ; #0051: CyborgOS's version - the build's date (VER: as below)             <--- NEW [3255]
            db 7                    ; #0053: ... and its number that day                                     <--- NEW [3256]
            ds #5C - #54                                                                                               ; <--- NEW [3257]
    ELSE		; Hyp.cls 3258
            db #ED, #49                         ; #0044: out (c), c [3259]
            db #C3		; Hyp.cls 3260
            dw fn_hyp_info_sb_land                          ; #0046: this bank switched in [3261]
            ds #51 - #49                                                                                               ; <--- NEW [3262]
            dw 13680                   ; #0051: CyborgOS's version - the build's date, (year - 2000) * 512 + <--- NEW [3263]
            db 7                    ; #0053: month * 32 + day, and its number that day (VER reads them: <--- NEW [3264]
            ds #5C - #54                        ; CybSys.VersionDate / VersionNum; src/bas/Version.cls, the builder's) <--- CHANGED [3265]
    ENDIF		; Hyp.cls 3266
            db 0, "           "                 ; #005C: the default FCB [3267]
            ds #80 - #68		; Hyp.cls 3268
            db 0                                ; #0080: no command tail [3269]
fn_hyp_info_hi_p0e:		; Hyp.cls 3270
; the stubs: assembled here, run at STUB in the bank (DISP: their labels are the bank's
; addresses). The BDOS: what needs nothing of the hypervisor is answered here, with no
; switch - the console out (2, 9: collected at OBUF; the hypervisor gets them, IX = how many, at
; the next far call or interrupt, or when 128 wait), the keys (1, 6, 10, 11: from KEY, where
; the hypervisor leaves the slot's next key), the IOBYTE (7, 8), the disc's parameters (27, 31)
; and the calls with nothing to do (3, 4, 5, 28, 29, 30, 37 - 30 with #C0 on at DE is CyborgOS's
; UniDOS call), CP/M 3's 49 for the console's size (MODE); the rest is a far call. Then the
; BIOS (its jump table: (#0001) - 3) and the start-up (the default FCBs)
fn_hyp_info_sb_img:		; Hyp.cls 3279
            DISP 61184		; Hyp.cls 3280
fn_hyp_info_sb_start:		; Hyp.cls 3281
            ld a, c                             ; BDOS: C = function, DE = argument [3282]
            cp 6                                ; 6 and 11 with interrupts left as they are: a key poll [3283]
            jr z, fn_hyp_info_sb_f6                         ; loop is the time a slot has them in at all, and a [3284]
            cp 11                               ; tick missed there is the Next's pulse gone (sb_get [3285]
            jr z, fn_hyp_info_sb_stat                       ; closes them for the two instructions that take the key) [3286]
            di		; Hyp.cls 3287
            cp 2		; Hyp.cls 3288
            jp z, fn_hyp_info_sb_put		; Hyp.cls 3289
            cp 1		; Hyp.cls 3290
            jp z, fn_hyp_info_sb_f1		; Hyp.cls 3291
            cp 9		; Hyp.cls 3292
            jp z, fn_hyp_info_sb_str		; Hyp.cls 3293
            cp 10		; Hyp.cls 3294
            jp z, fn_hyp_info_sb_line		; Hyp.cls 3295
            cp 3		; Hyp.cls 3296
            jr z, fn_hyp_info_sb_rdr		; Hyp.cls 3297
            cp 7		; Hyp.cls 3298
            jr z, fn_hyp_info_sb_iob		; Hyp.cls 3299
            cp 8		; Hyp.cls 3300
            jr z, fn_hyp_info_sb_siob		; Hyp.cls 3301
            cp 27		; Hyp.cls 3302
            jr z, fn_hyp_info_sb_alv		; Hyp.cls 3303
            cp 31		; Hyp.cls 3304
            jr z, fn_hyp_info_sb_dpb		; Hyp.cls 3305
            cp 4		; Hyp.cls 3306
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3307
            cp 5		; Hyp.cls 3308
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3309
            cp 28		; Hyp.cls 3310
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3311
            cp 29		; Hyp.cls 3312
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3313
            cp 30		; Hyp.cls 3314
            jr z, fn_hyp_info_sb_f30		; Hyp.cls 3315
            cp 37		; Hyp.cls 3316
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3317
            cp 49		; Hyp.cls 3318
            jp z, fn_hyp_info_sb_scb		; Hyp.cls 3319
            jp fn_hyp_info_sb_call		; Hyp.cls 3320
fn_hyp_info_sb_f30:                                         ; 30: nothing - unless #C0 on at DE: CyborgOS's [3321]
            ld a, (de)                          ; UniDOS call (CD, DIR: the hypervisor's) [3322]
            cp #C0		; Hyp.cls 3323
            jp nc, fn_hyp_info_sb_call		; Hyp.cls 3324
fn_hyp_info_sb_zero:		; Hyp.cls 3325
            xor a                               ; 4, 5 (the printer: not yet), 28, 29, 30, 37 [3326]
fn_hyp_info_sb_ret:		; Hyp.cls 3327
            ld l, a		; Hyp.cls 3328
            ld h, 0		; Hyp.cls 3329
            ei		; Hyp.cls 3330
            ret		; Hyp.cls 3331
fn_hyp_info_sb_rdr:		; Hyp.cls 3332
            ld a, #1A                           ; 3: the reader - the end of a file [3333]
            jr fn_hyp_info_sb_ret		; Hyp.cls 3334
fn_hyp_info_sb_iob:		; Hyp.cls 3335
            ld a, (#0003)                       ; 7: the IOBYTE [3336]
            jr fn_hyp_info_sb_ret		; Hyp.cls 3337
fn_hyp_info_sb_siob:		; Hyp.cls 3338
            ld a, e                             ; 8 [3339]
            ld (#0003), a		; Hyp.cls 3340
            jr fn_hyp_info_sb_zero		; Hyp.cls 3341
fn_hyp_info_sb_alv:		; Hyp.cls 3342
            ld hl, fn_hyp_info_sb_alvec                     ; 27: the allocation vector (a CPC data disc's) [3343]
            ei		; Hyp.cls 3344
            ret		; Hyp.cls 3345
fn_hyp_info_sb_dpb:		; Hyp.cls 3346
            ld hl, fn_hyp_info_sb_dpbv                      ; 31: the disc parameter block [3347]
            ei		; Hyp.cls 3348
            ret		; Hyp.cls 3349
fn_hyp_info_sb_f6:		; Hyp.cls 3350
            ld a, e		; Hyp.cls 3351
            cp #FF		; Hyp.cls 3352
            jr z, fn_hyp_info_sb_get		; Hyp.cls 3353
            cp #FE		; Hyp.cls 3354
            jr c, fn_hyp_info_sb_put		; Hyp.cls 3355
fn_hyp_info_sb_stat:		; Hyp.cls 3356
            ld a, (63105)                       ; 6 / #FE, 11: is a key waiting (#FF / 0) [3357]
            or a		; Hyp.cls 3358
            jr z, fn_hyp_info_sb_poll		; Hyp.cls 3359
            ld a, #FF		; Hyp.cls 3360
            jr fn_hyp_info_sb_ret		; Hyp.cls 3361
fn_hyp_info_sb_get:		; Hyp.cls 3362
            ld hl, 63105                        ; 6 / #FF: the key or 0 (no wait) [3363]
            di		; Hyp.cls 3364
            ld a, (hl)		; Hyp.cls 3365
            ld (hl), 0		; Hyp.cls 3366
            or a		; Hyp.cls 3367
            jr nz, fn_hyp_info_sb_ret		; Hyp.cls 3368
fn_hyp_info_sb_poll:                                        ; no key: a program polling (Inkey, Input) gives the [3369]
            ld hl, fn_hyp_info_SB_POLLC                     ; hypervisor a turn every 256th empty poll - its keys [3370]
            inc (hl)                            ; reach KEY only when it runs, and a tight poll loop [3371]
            jr nz, fn_hyp_info_sb_zero                      ; with interrupts off (NTC: on for an instruction a [3372]
            ld c, 12                            ; call) can miss the Next's INT pulse for ever [3373]
            call fn_hyp_info_sb_call                        ; (a far call ends the slot's turn, as 12 does) [3374]
            jr fn_hyp_info_sb_zero		; Hyp.cls 3375
fn_hyp_info_sb_f1:		; Hyp.cls 3376
            call fn_hyp_info_sb_key                         ; 1: a key (waited for), echoed [3377]
            push af		; Hyp.cls 3378
            ld e, a		; Hyp.cls 3379
            call fn_hyp_info_sb_putc		; Hyp.cls 3380
            pop af		; Hyp.cls 3381
            jr fn_hyp_info_sb_ret		; Hyp.cls 3382
fn_hyp_info_sb_put:		; Hyp.cls 3383
            di		; Hyp.cls 3384
            call fn_hyp_info_sb_putc                        ; 2: E out (6 / E < #FE too) [3385]
            ei		; Hyp.cls 3386
            ret		; Hyp.cls 3387
fn_hyp_info_sb_str:		; Hyp.cls 3388
            ld h, d                             ; 9: the string at DE, to "$" [3389]
            ld l, e		; Hyp.cls 3390
fn_hyp_info_sb_st_lp:		; Hyp.cls 3391
            ld a, (hl)		; Hyp.cls 3392
            cp '$'		; Hyp.cls 3393
            jr z, fn_hyp_info_sb_zero		; Hyp.cls 3394
            push hl		; Hyp.cls 3395
            ld e, a		; Hyp.cls 3396
            call fn_hyp_info_sb_putc		; Hyp.cls 3397
            pop hl		; Hyp.cls 3398
            inc hl		; Hyp.cls 3399
            jr fn_hyp_info_sb_st_lp		; Hyp.cls 3400
; sb_putc - E collected at OBUF (the hypervisor shown them when 128 wait). Interrupts off
fn_hyp_info_sb_putc:		; Hyp.cls 3402
            ld hl, 62976 + 128                 ; the count [3403]
            ld a, (hl)		; Hyp.cls 3404
            inc (hl)		; Hyp.cls 3405
            ld l, a		; Hyp.cls 3406
            ld h, 62976 / 256		; Hyp.cls 3407
            ld (hl), e		; Hyp.cls 3408
            cp 127		; Hyp.cls 3409
            ret c		; Hyp.cls 3410
            push bc		; Hyp.cls 3411
            push de		; Hyp.cls 3412
            ld c, #80                           ; full: function #80, only the characters [3413]
            call fn_hyp_info_sb_call		; Hyp.cls 3414
            di		; Hyp.cls 3415
            pop de		; Hyp.cls 3416
            pop bc		; Hyp.cls 3417
            ret		; Hyp.cls 3418
; sb_key - A = the next key, waited for: none at KEY - a far call (#81) that has the hypervisor
; run the others until a key comes (or the clock moves on), then look again
fn_hyp_info_sb_key:		; Hyp.cls 3421
            ld hl, 63105		; Hyp.cls 3422
            ld a, (hl)		; Hyp.cls 3423
            or a		; Hyp.cls 3424
            jr z, fn_hyp_info_sb_k_wait		; Hyp.cls 3425
            ld (hl), 0		; Hyp.cls 3426
            ret		; Hyp.cls 3427
fn_hyp_info_sb_k_wait:		; Hyp.cls 3428
            ld c, #81                           ; (BC, DE: nothing after needs them) [3429]
            call fn_hyp_info_sb_call		; Hyp.cls 3430
            di		; Hyp.cls 3431
            jr fn_hyp_info_sb_key		; Hyp.cls 3432
; 10: a line typed into the buffer at DE (its size, then how many came, then them): BS / DEL
; rub out, Control + U / X the whole line, Control + C at its start ends the program, CR / LF
; end it (CR echoed)
fn_hyp_info_sb_line:		; Hyp.cls 3436
            ld (fn_hyp_info_sb_lbuf), de		; Hyp.cls 3437
            xor a		; Hyp.cls 3438
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3439
fn_hyp_info_sb_l_lp:		; Hyp.cls 3440
            call fn_hyp_info_sb_key		; Hyp.cls 3441
            cp 13		; Hyp.cls 3442
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 3443
            cp 10		; Hyp.cls 3444
            jr z, fn_hyp_info_sb_l_end		; Hyp.cls 3445
            cp 8		; Hyp.cls 3446
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 3447
            cp 127		; Hyp.cls 3448
            jr z, fn_hyp_info_sb_l_bs		; Hyp.cls 3449
            cp 21		; Hyp.cls 3450
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 3451
            cp 24		; Hyp.cls 3452
            jr z, fn_hyp_info_sb_l_kill		; Hyp.cls 3453
            cp 3		; Hyp.cls 3454
            jr nz, fn_hyp_info_sb_l_ch		; Hyp.cls 3455
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3456
            or a		; Hyp.cls 3457
            jr nz, fn_hyp_info_sb_l_lp		; Hyp.cls 3458
            ld c, 0                             ; Control + C: the program ends [3459]
            jp fn_hyp_info_sb_call		; Hyp.cls 3460
fn_hyp_info_sb_l_ch:		; Hyp.cls 3461
            cp 32		; Hyp.cls 3462
            jr c, fn_hyp_info_sb_l_lp		; Hyp.cls 3463
            ld b, a		; Hyp.cls 3464
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 3465
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3466
            cp (hl)		; Hyp.cls 3467
            jr nc, fn_hyp_info_sb_l_lp                      ; full [3468]
            inc a		; Hyp.cls 3469
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3470
            ld e, a		; Hyp.cls 3471
            ld d, 0		; Hyp.cls 3472
            inc hl		; Hyp.cls 3473
            add hl, de		; Hyp.cls 3474
            ld (hl), b		; Hyp.cls 3475
            ld e, b		; Hyp.cls 3476
            call fn_hyp_info_sb_putc		; Hyp.cls 3477
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 3478
fn_hyp_info_sb_l_kill:		; Hyp.cls 3479
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3480
            or a		; Hyp.cls 3481
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 3482
            call fn_hyp_info_sb_l_rub		; Hyp.cls 3483
            jr fn_hyp_info_sb_l_kill		; Hyp.cls 3484
fn_hyp_info_sb_l_bs:		; Hyp.cls 3485
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3486
            or a		; Hyp.cls 3487
            jr z, fn_hyp_info_sb_l_lp		; Hyp.cls 3488
            call fn_hyp_info_sb_l_rub		; Hyp.cls 3489
            jr fn_hyp_info_sb_l_lp		; Hyp.cls 3490
fn_hyp_info_sb_l_rub:		; Hyp.cls 3491
            dec a		; Hyp.cls 3492
            ld (fn_hyp_info_sb_lcnt), a		; Hyp.cls 3493
            ld e, 8		; Hyp.cls 3494
            call fn_hyp_info_sb_putc		; Hyp.cls 3495
            ld e, ' '		; Hyp.cls 3496
            call fn_hyp_info_sb_putc		; Hyp.cls 3497
            ld e, 8		; Hyp.cls 3498
            jp fn_hyp_info_sb_putc		; Hyp.cls 3499
fn_hyp_info_sb_l_end:		; Hyp.cls 3500
            ld hl, (fn_hyp_info_sb_lbuf)		; Hyp.cls 3501
            inc hl		; Hyp.cls 3502
            ld a, (fn_hyp_info_sb_lcnt)		; Hyp.cls 3503
            ld (hl), a		; Hyp.cls 3504
            ld e, 13		; Hyp.cls 3505
            call fn_hyp_info_sb_putc		; Hyp.cls 3506
            jp fn_hyp_info_sb_zero		; Hyp.cls 3507
fn_hyp_info_sb_lbuf:    equ #F6E9                           ; (the bank's own bytes after the program's name, [3508]
fn_hyp_info_sb_lcnt:    equ #F6EB                           ; #F6D8-#F6E4, not the stub's: it is at its limit) [3509]
fn_hyp_info_SB_POLLC:   equ #F6E8		; Hyp.cls 3510
fn_hyp_info_sb_call:		; Hyp.cls 3511
            di                                  ; (a poll's turn given with them in) [3512]
            push ix                             ; a far call: IX, IY and the alternate [3513]
            push iy                             ; registers kept over it (ex af, af') [3514]
            db #08		; Hyp.cls 3515
            exx		; Hyp.cls 3516
            push af		; Hyp.cls 3517
            push bc		; Hyp.cls 3518
            push de		; Hyp.cls 3519
            push hl		; Hyp.cls 3520
            exx		; Hyp.cls 3521
            db #08		; Hyp.cls 3522
            ld a, (62976 + 128)		; Hyp.cls 3523
            ld ixl, a		; Hyp.cls 3524
            ld ixh, 0		; Hyp.cls 3525
            ld a, c		; Hyp.cls 3526
            ld hl, fn_hyp_info_sb_far		; Hyp.cls 3527
            push hl		; Hyp.cls 3528
            ld (#FFFE), sp		; Hyp.cls 3529
            ld bc, #7FC0		; Hyp.cls 3530
            scf                                 ; carry: a far call [3531]
    IFDEF NTC_MSXDOS		; Hyp.cls 3532
            jp fn_hyp_info_sb_hout		; Hyp.cls 3533
    ELSE		; Hyp.cls 3534
            jp #0044		; Hyp.cls 3535
    ENDIF		; Hyp.cls 3536
fn_hyp_info_sb_far:		; Hyp.cls 3537
            db #08                              ; the answer in A and HL; the program's [3538]
            exx                                 ; other registers back [3539]
            pop hl		; Hyp.cls 3540
            pop de		; Hyp.cls 3541
            pop bc		; Hyp.cls 3542
            pop af		; Hyp.cls 3543
            exx		; Hyp.cls 3544
            db #08		; Hyp.cls 3545
            pop iy		; Hyp.cls 3546
            pop ix		; Hyp.cls 3547
            ei		; Hyp.cls 3548
            ret		; Hyp.cls 3549
fn_hyp_info_sb_int:		; Hyp.cls 3550
            push af                             ; an interrupt: everything kept [3551]
            push bc		; Hyp.cls 3552
            push de		; Hyp.cls 3553
            push hl		; Hyp.cls 3554
            db #08                              ; ex af, af' [3555]
            exx		; Hyp.cls 3556
            push af		; Hyp.cls 3557
            push bc		; Hyp.cls 3558
            push de		; Hyp.cls 3559
            push hl		; Hyp.cls 3560
            push ix		; Hyp.cls 3561
            push iy		; Hyp.cls 3562
            ld a, (62976 + 128)		; Hyp.cls 3563
            ld ixl, a		; Hyp.cls 3564
            ld ixh, 0		; Hyp.cls 3565
            ld hl, fn_hyp_info_sb_rest		; Hyp.cls 3566
            push hl		; Hyp.cls 3567
            ld (#FFFE), sp		; Hyp.cls 3568
            ld bc, #7FC0		; Hyp.cls 3569
            or a                                ; no carry: an interrupt [3570]
    IFDEF NTC_MSXDOS		; Hyp.cls 3571
            jp fn_hyp_info_sb_hout		; Hyp.cls 3572
    ELSE		; Hyp.cls 3573
            jp #0044		; Hyp.cls 3574
    ENDIF		; Hyp.cls 3575
fn_hyp_info_sb_rest:		; Hyp.cls 3576
            pop iy		; Hyp.cls 3577
            pop ix		; Hyp.cls 3578
            pop hl		; Hyp.cls 3579
            pop de		; Hyp.cls 3580
            pop bc		; Hyp.cls 3581
            pop af		; Hyp.cls 3582
            exx		; Hyp.cls 3583
            db #08                              ; ex af, af' [3584]
            pop hl		; Hyp.cls 3585
            pop de		; Hyp.cls 3586
            pop bc		; Hyp.cls 3587
            pop af		; Hyp.cls 3588
            ei		; Hyp.cls 3589
            ret		; Hyp.cls 3590
fn_hyp_info_sb_land:		; Hyp.cls 3591
            ld sp, (#FFFE)                      ; this bank's SP [3592]
            push af		; Hyp.cls 3593
            ld a, e                             ; E = 1: the hypervisor has the characters [3594]
            or a		; Hyp.cls 3595
            jr z, fn_hyp_info_sb_lkeep		; Hyp.cls 3596
            xor a		; Hyp.cls 3597
            ld (62976 + 128), a		; Hyp.cls 3598
fn_hyp_info_sb_lkeep:		; Hyp.cls 3599
            pop af		; Hyp.cls 3600
            ret		; Hyp.cls 3601
fn_hyp_info_sb_scb:		; Hyp.cls 3602
            ld h, d                             ; 49 (CP/M 3's system control block): the [3603]
            ld l, e                             ; console's width - 1 (#1A), its page length [3604]
            inc hl                              ; (#1C) - MODE's; other bytes 0, sets kept [3605]
            ld a, (hl)                          ; nowhere [3606]
            or a		; Hyp.cls 3607
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 3608
            ld a, (de)		; Hyp.cls 3609
            cp #1C		; Hyp.cls 3610
            ld hl, 63112		; Hyp.cls 3611
            jr z, fn_hyp_info_sb_scb_a		; Hyp.cls 3612
            cp #1A		; Hyp.cls 3613
            jp nz, fn_hyp_info_sb_zero		; Hyp.cls 3614
            ld a, (63111)		; Hyp.cls 3615
            dec a		; Hyp.cls 3616
            jp fn_hyp_info_sb_ret		; Hyp.cls 3617
fn_hyp_info_sb_scb_a:		; Hyp.cls 3618
            ld a, (hl)		; Hyp.cls 3619
            jp fn_hyp_info_sb_ret		; Hyp.cls 3620
; the BIOS: CP/M 2.2's 17 entries. The console ones as the BDOS's; the printer and punch take
; nothing yet; the disc ones (sectors) can't be had here: SELDSK gives 0 (no such drive),
; READ / WRITE 1 (an error)
fn_hyp_info_sb_bios:		; Hyp.cls 3624
            jp fn_hyp_info_sb_bboot                         ; BOOT [3625]
fn_hyp_info_sb_bwb:		; Hyp.cls 3626
            jp fn_hyp_info_sb_bboot                         ; WBOOT: (#0001) [3627]
            jp fn_hyp_info_sb_bconst                        ; CONST [3628]
            jp fn_hyp_info_sb_bconin                        ; CONIN [3629]
            jp fn_hyp_info_sb_bconout                       ; CONOUT [3630]
            jp fn_hyp_info_sb_bnone                         ; LIST [3631]
            jp fn_hyp_info_sb_bnone                         ; PUNCH [3632]
            jp fn_hyp_info_sb_brdr                          ; READER [3633]
            jp fn_hyp_info_sb_bnone                         ; HOME [3634]
            jp fn_hyp_info_sb_bseld                         ; SELDSK [3635]
            jp fn_hyp_info_sb_bnone                         ; SETTRK [3636]
            jp fn_hyp_info_sb_bnone                         ; SETSEC [3637]
            jp fn_hyp_info_sb_bdma                          ; SETDMA [3638]
            jp fn_hyp_info_sb_bfail                         ; READ [3639]
            jp fn_hyp_info_sb_bfail                         ; WRITE [3640]
            jp fn_hyp_info_sb_blstst                        ; LISTST [3641]
            jp fn_hyp_info_sb_bsectr                        ; SECTRAN [3642]
fn_hyp_info_sb_bboot:		; Hyp.cls 3643
            ld c, 0                             ; the task ends [3644]
            jp fn_hyp_info_sb_start		; Hyp.cls 3645
fn_hyp_info_sb_bconst:		; Hyp.cls 3646
            di		; Hyp.cls 3647
            ld a, (63105)		; Hyp.cls 3648
            or a		; Hyp.cls 3649
            jr z, fn_hyp_info_sb_bc_n		; Hyp.cls 3650
            ld a, #FF		; Hyp.cls 3651
fn_hyp_info_sb_bc_n:		; Hyp.cls 3652
            ei		; Hyp.cls 3653
            ret		; Hyp.cls 3654
fn_hyp_info_sb_bconin:		; Hyp.cls 3655
            di		; Hyp.cls 3656
            call fn_hyp_info_sb_key		; Hyp.cls 3657
            ei		; Hyp.cls 3658
            ret		; Hyp.cls 3659
fn_hyp_info_sb_bconout:		; Hyp.cls 3660
            di		; Hyp.cls 3661
            ld e, c		; Hyp.cls 3662
            call fn_hyp_info_sb_putc		; Hyp.cls 3663
            ei		; Hyp.cls 3664
fn_hyp_info_sb_bnone:		; Hyp.cls 3665
            ret		; Hyp.cls 3666
fn_hyp_info_sb_brdr:		; Hyp.cls 3667
            ld a, #1A		; Hyp.cls 3668
            ret		; Hyp.cls 3669
fn_hyp_info_sb_bseld:		; Hyp.cls 3670
            ld hl, 0		; Hyp.cls 3671
            ret		; Hyp.cls 3672
fn_hyp_info_sb_bdma:		; Hyp.cls 3673
            ld d, b		; Hyp.cls 3674
            ld e, c		; Hyp.cls 3675
            ld c, 26		; Hyp.cls 3676
            jp fn_hyp_info_sb_start		; Hyp.cls 3677
fn_hyp_info_sb_bfail:		; Hyp.cls 3678
            ld a, 1		; Hyp.cls 3679
            ret		; Hyp.cls 3680
fn_hyp_info_sb_blstst:		; Hyp.cls 3681
            ld a, #FF		; Hyp.cls 3682
            ret		; Hyp.cls 3683
fn_hyp_info_sb_bsectr:		; Hyp.cls 3684
            ld h, b		; Hyp.cls 3685
            ld l, c		; Hyp.cls 3686
            ret		; Hyp.cls 3687
; a CPC data format disc's parameters (31) and allocation vector (27): 180 1K blocks, 64
; directory entries in the first two
fn_hyp_info_sb_dpbv:		; Hyp.cls 3690
            dw 36                               ; SPT: 128 byte records a track [3691]
            db 3, 7, 0                          ; BSH, BLM, EXM [3692]
            dw 179, 63                          ; DSM, DRM [3693]
            db #C0, 0                           ; AL0, AL1 [3694]
            dw 16, 0                            ; CKS, OFF [3695]
fn_hyp_info_sb_alvec:		; Hyp.cls 3696
            db #C0		; Hyp.cls 3697
            ds 22		; Hyp.cls 3698
; the start-up: the default FCBs (#005C, #006C) from the command tail (#0080), as the CCP
; makes them - "B:NAME.EXT", * as ?s - then the program at #0100
fn_hyp_info_sb_init:		; Hyp.cls 3701
            ld hl, #005C		; Hyp.cls 3702
            call fn_hyp_info_sb_iclr		; Hyp.cls 3703
            ld hl, #006C		; Hyp.cls 3704
            call fn_hyp_info_sb_iclr		; Hyp.cls 3705
            ld hl, #0081		; Hyp.cls 3706
            ld a, (#0080)		; Hyp.cls 3707
            ld b, a		; Hyp.cls 3708
            ld de, #005C		; Hyp.cls 3709
            call fn_hyp_info_sb_parse		; Hyp.cls 3710
            ld de, #006C		; Hyp.cls 3711
            call fn_hyp_info_sb_parse		; Hyp.cls 3712
            jp #0100		; Hyp.cls 3713
fn_hyp_info_sb_iclr:		; Hyp.cls 3714
            ld (hl), 0		; Hyp.cls 3715
            inc hl		; Hyp.cls 3716
            ld c, 11		; Hyp.cls 3717
fn_hyp_info_sb_ic_sp:		; Hyp.cls 3718
            ld (hl), ' '		; Hyp.cls 3719
            inc hl		; Hyp.cls 3720
            dec c		; Hyp.cls 3721
            jr nz, fn_hyp_info_sb_ic_sp		; Hyp.cls 3722
            ld c, 4		; Hyp.cls 3723
fn_hyp_info_sb_ic_z:		; Hyp.cls 3724
            ld (hl), 0		; Hyp.cls 3725
            inc hl		; Hyp.cls 3726
            dec c		; Hyp.cls 3727
            jr nz, fn_hyp_info_sb_ic_z		; Hyp.cls 3728
            ret		; Hyp.cls 3729
; sb_parse - HL = the tail, B = characters left; DE = an FCB: the next word into it
fn_hyp_info_sb_parse:		; Hyp.cls 3731
            ld a, b		; Hyp.cls 3732
            or a		; Hyp.cls 3733
            ret z		; Hyp.cls 3734
            ld a, (hl)		; Hyp.cls 3735
            cp ' '		; Hyp.cls 3736
            jr nz, fn_hyp_info_sb_p_word		; Hyp.cls 3737
            inc hl		; Hyp.cls 3738
            dec b		; Hyp.cls 3739
            jr fn_hyp_info_sb_parse		; Hyp.cls 3740
fn_hyp_info_sb_p_word:		; Hyp.cls 3741
            ld (fn_hyp_info_sb_pfcb), de		; Hyp.cls 3742
            ld a, b		; Hyp.cls 3743
            cp 2		; Hyp.cls 3744
            jr c, fn_hyp_info_sb_p_name		; Hyp.cls 3745
            inc hl		; Hyp.cls 3746
            ld a, (hl)		; Hyp.cls 3747
            dec hl		; Hyp.cls 3748
            cp ':'		; Hyp.cls 3749
            jr nz, fn_hyp_info_sb_p_name		; Hyp.cls 3750
            ld a, (hl)		; Hyp.cls 3751
            sub '@'		; Hyp.cls 3752
            ld (de), a                          ; its drive [3753]
            inc hl		; Hyp.cls 3754
            inc hl		; Hyp.cls 3755
            dec b		; Hyp.cls 3756
            dec b		; Hyp.cls 3757
fn_hyp_info_sb_p_name:		; Hyp.cls 3758
            inc de		; Hyp.cls 3759
            ld c, 8		; Hyp.cls 3760
            call fn_hyp_info_sb_pfield		; Hyp.cls 3761
            ld a, b		; Hyp.cls 3762
            or a		; Hyp.cls 3763
            ret z		; Hyp.cls 3764
            ld a, (hl)		; Hyp.cls 3765
            cp '.'		; Hyp.cls 3766
            jr nz, fn_hyp_info_sb_p_skip		; Hyp.cls 3767
            inc hl		; Hyp.cls 3768
            dec b		; Hyp.cls 3769
            ld de, (fn_hyp_info_sb_pfcb)		; Hyp.cls 3770
            ld a, e		; Hyp.cls 3771
            add a, 9		; Hyp.cls 3772
            ld e, a		; Hyp.cls 3773
            ld c, 3		; Hyp.cls 3774
            call fn_hyp_info_sb_pfield		; Hyp.cls 3775
fn_hyp_info_sb_p_skip:		; Hyp.cls 3776
            ld a, b                             ; the rest of the word [3777]
            or a		; Hyp.cls 3778
            ret z		; Hyp.cls 3779
            ld a, (hl)		; Hyp.cls 3780
            cp ' '		; Hyp.cls 3781
            ret z		; Hyp.cls 3782
            inc hl		; Hyp.cls 3783
            dec b		; Hyp.cls 3784
            jr fn_hyp_info_sb_p_skip		; Hyp.cls 3785
; sb_pfield - up to C characters into the field at DE, to a "." or a space; * fills it with ?
fn_hyp_info_sb_pfield:		; Hyp.cls 3787
            ld a, b		; Hyp.cls 3788
            or a		; Hyp.cls 3789
            ret z		; Hyp.cls 3790
            ld a, (hl)		; Hyp.cls 3791
            cp ' '		; Hyp.cls 3792
            ret z		; Hyp.cls 3793
            cp '.'		; Hyp.cls 3794
            ret z		; Hyp.cls 3795
            cp '*'		; Hyp.cls 3796
            jr z, fn_hyp_info_sb_pf_star		; Hyp.cls 3797
            inc c		; Hyp.cls 3798
            dec c		; Hyp.cls 3799
            jr z, fn_hyp_info_sb_pf_on                      ; (the field full: the extra left out) [3800]
            ld (de), a		; Hyp.cls 3801
            inc de		; Hyp.cls 3802
            dec c		; Hyp.cls 3803
fn_hyp_info_sb_pf_on:		; Hyp.cls 3804
            inc hl		; Hyp.cls 3805
            dec b		; Hyp.cls 3806
            jr fn_hyp_info_sb_pfield		; Hyp.cls 3807
fn_hyp_info_sb_pf_star:		; Hyp.cls 3808
            inc c		; Hyp.cls 3809
            dec c		; Hyp.cls 3810
            jr z, fn_hyp_info_sb_pf_on		; Hyp.cls 3811
            ld a, '?'		; Hyp.cls 3812
            ld (de), a		; Hyp.cls 3813
            inc de		; Hyp.cls 3814
            dec c		; Hyp.cls 3815
            jr fn_hyp_info_sb_pf_star		; Hyp.cls 3816
fn_hyp_info_sb_pfcb:    dw 0		; Hyp.cls 3817
fn_hyp_info_sb_end:		; Hyp.cls 3818
            ENT		; Hyp.cls 3819
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= 62208 - 61184, "the bank stubs must fit below FONT"		; Hyp.cls 3820
            ASSERT fn_hyp_info_sb_end - fn_hyp_info_sb_start <= #340, "the stubs must leave a program's first stack (#F240-#F2FF) free"		; Hyp.cls 3821
    IFDEF NTC_MSXDOS		; Hyp.cls 3822
; The MSX's switch, both ways, in each bank's own page 3 below #FFFE (HISW): the mapper's pages
; change one port at a time, so the code doing it sits in the one page that changes last (hyp ->
; task) or not at all (task -> hyp). MSX-DOS 2 keeps #0038-#005B of the hypervisor's page 0 (its
; interrupt and slot code), so no #0044 glue there. Install copies this in and patches the
; immediates: the bank's own segments (pages 0-2) and the hypervisor's (msx_tpa).
; sb_hin: hyp -> task. Run maps the task's page 3 (out (#FF)), leaves ra / rclr / rhl in SWAP and
; jumps here: pages 0-2 to the task's, then sb_land.
; sb_hout: task -> hyp (the stubs' far call and interrupt): A and its carry into AF', pages 0-2
; to the hypervisor's, then its receiver msx_recv (Run's block) maps its page 3 and lands.
fn_hyp_info_hi_sw:		; Hyp.cls 3832
            DISP 65488		; Hyp.cls 3833
fn_hyp_info_sb_hin:		; Hyp.cls 3834
            ld a, 0                             ; (HISW + 1: the bank's page 0 segment) [3835]
            out (#FC), a		; Hyp.cls 3836
            ld a, 0                             ; (HISW + 5: page 1) [3837]
            out (#FD), a		; Hyp.cls 3838
            ld a, 0                             ; (HISW + 9: page 2) [3839]
            out (#FE), a		; Hyp.cls 3840
            ld a, (63185 + 2)		; Hyp.cls 3841
            ld e, a                             ; rclr -> E (for sb_land) [3842]
            ld hl, (63185 + 3)                 ; far-call result -> HL [3843]
            ld a, (63185 + 1)                  ; far-call result -> A [3844]
            jp fn_hyp_info_sb_land		; Hyp.cls 3845
fn_hyp_info_sb_hout:		; Hyp.cls 3846
            db #08                              ; ex af, af': A and the carry (far / interrupt) kept [3847]
            ld a, 0                             ; (HISW + 27: the hypervisor's page 0 segment) [3848]
            out (#FC), a		; Hyp.cls 3849
            ld a, 0                             ; (HISW + 31: page 1) [3850]
            out (#FD), a		; Hyp.cls 3851
            ld a, 0                             ; (HISW + 35: page 2) [3852]
            out (#FE), a		; Hyp.cls 3853
            jp msx_recv                         ; the hypervisor's pages 0-2: its receiver [3854]
fn_hyp_info_sb_hin_end:		; Hyp.cls 3855
            ENT		; Hyp.cls 3856
            ASSERT fn_hyp_info_sb_hout - fn_hyp_info_sb_hin == 25, "Install patches fn_hyp_info_sb_hin / fn_hyp_info_sb_hout at fixed offsets"		; Hyp.cls 3857
            ASSERT fn_hyp_info_sb_hin_end - fn_hyp_info_sb_hin <= #FFFE - 65488, "fn_hyp_info_sb_hin must fit below #FFFE"		; Hyp.cls 3858
fn_hyp_info_hi_swe:		; Hyp.cls 3859
    ENDIF		; Hyp.cls 3860
    IFDEF NTC_MSXDOS		; Hyp.cls 4478
; zxn: the SD card's code (sd_*: in FileShut's block, main RAM - this page code is full) reaches
; this block's names through these (a name with no colon is sjasmplus's, not the block's own)
@g_fl_peek: EQU asm_1_3931_n_fl_peek		; Hyp.cls 4481
@g_fl_poke: EQU asm_1_3931_n_fl_poke		; Hyp.cls 4482
@g_fl_toslot: EQU asm_1_3931_n_fl_toslot		; Hyp.cls 4483
@g_fl_fromslot: EQU asm_1_3931_n_fl_fromslot		; Hyp.cls 4484
@g_fl_ok: EQU asm_1_3931_n_fl_ok		; Hyp.cls 4485
@g_fp_done: EQU asm_1_3931_n_fp_done		; Hyp.cls 4486
@g_fp_sp: EQU asm_1_3931_n_fp_sp		; Hyp.cls 4487
@g_fl_done: EQU asm_1_3931_n_fl_done		; Hyp.cls 4488
@g_fl_srch: EQU asm_1_3931_n_fl_srch		; Hyp.cls 4489
@g_fl_uc_back: EQU asm_1_3931_n_fl_uc_back		; Hyp.cls 4490
@g_fl_uc_get: EQU asm_1_3931_n_fl_uc_get		; Hyp.cls 4491
@g_fl_inopen_a: EQU asm_1_3931_n_fl_inopen_a		; Hyp.cls 4492
@g_fl_rdrec_a: EQU asm_1_3931_n_fl_rdrec_a		; Hyp.cls 4493
@g_fl_rdrec: EQU asm_1_3931_n_fl_rdrec		; Hyp.cls 4494
@g_fl_bufa: dw var_hyp_filecall_buf                ; (where {buf} is: a dw, not an EQU - an EQU to a variable lags a pass) [4495]
@g_fl_arec: EQU asm_1_3931_n_fl_arec		; Hyp.cls 4496
@g_fl_aoff: EQU asm_1_3931_n_fl_aoff		; Hyp.cls 4497
@g_fl_aleft: EQU asm_1_3931_n_fl_aleft		; Hyp.cls 4498
@g_fl_inclose_a: EQU asm_1_3931_n_fl_inclose_a		; Hyp.cls 4499
@g_fl_arc_dir: EQU asm_1_3931_n_fl_arc_dir		; Hyp.cls 4500
@g_fl_mapa: EQU asm_1_3931_n_fl_mapa		; Hyp.cls 4501
@g_fl_name: EQU asm_1_3931_n_fl_name		; Hyp.cls 4502
@g_fl_n: EQU asm_1_3931_n_fl_n		; Hyp.cls 4503
@g_fl_cn: EQU asm_1_3931_n_fl_cn		; Hyp.cls 4504
@g_fl_cnt: EQU asm_1_3931_n_fl_cnt		; Hyp.cls 4505
@g_fl_at: EQU asm_1_3931_n_fl_at		; Hyp.cls 4506
@g_fl_res: EQU asm_1_3931_n_fl_res		; Hyp.cls 4507
@g_fl_slot: EQU asm_1_3931_n_fl_slot		; Hyp.cls 4508
@g_fl_outfcb: EQU asm_1_3931_n_fl_outfcb		; Hyp.cls 4509
@g_fl_outrec: EQU asm_1_3931_n_fl_outrec		; Hyp.cls 4510
@g_fl_yes: EQU asm_1_3931_n_fl_yes		; Hyp.cls 4511
@g_fl_sdf: EQU asm_1_3931_n_fl_sdf		; Hyp.cls 4512
@g_fl_exv: EQU asm_1_3931_n_fl_exv		; Hyp.cls 4513
@g_fl_cjf: EQU asm_1_3931_n_fl_cjf		; Hyp.cls 4514
@g_fl_name_s: EQU asm_1_3931_n_fl_name_s		; Hyp.cls 4515
@g_fl_new_s: EQU asm_1_3931_n_fl_new_s		; Hyp.cls 4516
@g_fl_inname: EQU asm_1_3931_n_fl_inname		; Hyp.cls 4517
@g_FL_UB: EQU asm_1_3931_n_FL_UB		; Hyp.cls 4518
@g_FL_MAP: EQU asm_1_3931_n_FL_MAP		; Hyp.cls 4519
@g_FL_EXK: EQU asm_1_3931_n_FL_EXK		; Hyp.cls 4520
@g_FL_CMAX: EQU asm_1_3931_n_FL_CMAX		; Hyp.cls 4521
    ENDIF		; Hyp.cls 4522
; ---- the page code: in the hypervisor's page (window data), called with it in the window
asm_1_3931_n_fp_start:		; Hyp.cls 4524
            ASSERT asm_1_3931_n_fp_start >= #5300, "FileCall's page code: after the disc buffers and the font"		; Hyp.cls 4525
asm_1_3931_n_fp_go:		; Hyp.cls 4526
            ld (asm_1_3931_n_fp_sp), sp		; Hyp.cls 4527
            ld a, (var_hyp_filecall_f)		; Hyp.cls 4528
            cp 15		; Hyp.cls 4529
            jp z, asm_1_3931_n_fl_open		; Hyp.cls 4530
            cp 16		; Hyp.cls 4531
            jp z, asm_1_3931_n_fl_close		; Hyp.cls 4532
            cp 19		; Hyp.cls 4533
            jp z, asm_1_3931_n_fl_del		; Hyp.cls 4534
            cp 23		; Hyp.cls 4535
            jp z, asm_1_3931_n_fl_ren		; Hyp.cls 4536
            cp 20		; Hyp.cls 4537
            jp z, asm_1_3931_n_fl_rdseq		; Hyp.cls 4538
            cp 33		; Hyp.cls 4539
            jp z, asm_1_3931_n_fl_rdran		; Hyp.cls 4540
            cp 21		; Hyp.cls 4541
            jp z, asm_1_3931_n_fl_write		; Hyp.cls 4542
            cp 34		; Hyp.cls 4543
            jp z, asm_1_3931_n_fl_write		; Hyp.cls 4544
            cp 22		; Hyp.cls 4545
            jp z, asm_1_3931_n_fl_make		; Hyp.cls 4546
            cp 17		; Hyp.cls 4547
            jp z, asm_1_3931_n_fl_srch1		; Hyp.cls 4548
            cp 18		; Hyp.cls 4549
            jp z, asm_1_3931_n_fl_srch		; Hyp.cls 4550
            cp 35		; Hyp.cls 4551
            jp z, asm_1_3931_n_fl_size		; Hyp.cls 4552
            cp 36		; Hyp.cls 4553
            jp z, asm_1_3931_n_fl_setran		; Hyp.cls 4554
            cp 100		; Hyp.cls 4555
            jp z, asm_1_3931_n_fl_hopen		; Hyp.cls 4556
            cp 101		; Hyp.cls 4557
            jp z, asm_1_3931_n_fl_hread		; Hyp.cls 4558
            cp 102		; Hyp.cls 4559
            jp z, asm_1_3931_n_fl_hclose		; Hyp.cls 4560
            cp 103		; Hyp.cls 4561
            jp z, asm_1_3931_n_fl_hload		; Hyp.cls 4562
            cp 30		; Hyp.cls 4563
            jp z, asm_1_3931_n_fl_unicall		; Hyp.cls 4564
            jp asm_1_3931_n_fp_done		; Hyp.cls 4565
; ---- the hypervisor's own reading (RUN, DIR, CD): 100 open the file named at fcb (dma
; characters, main RAM); 101 read dma bytes (128 at most) to buf: how many; 102 close; 103 the
; rest of it into the slot (setting) from address dma, fcb bytes at most: how many. Not while
; a slot reads a file (255)
asm_1_3931_n_fl_hopen:		; Hyp.cls 4570
            ld a, (var_hyp_fin)		; Hyp.cls 4571
            or a		; Hyp.cls 4572
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4573
            ld de, asm_1_3931_n_fl_name_s + 1		; Hyp.cls 4574
            ld hl, (var_hyp_filecall_fcb)          ; a name with no drive: the hypervisor's drive's path first [4575]
            ld bc, (var_hyp_filecall_dma)          ; when it has one (UniDOS: CD IDE: ...) [4576]
            ld a, ':'		; Hyp.cls 4577
            cpir		; Hyp.cls 4578
            jr z, asm_1_3931_n_fl_ho_nm		; Hyp.cls 4579
            ld a, (var_hyp_hdr)		; Hyp.cls 4580
            call asm_1_3931_n_fl_pfxm		; Hyp.cls 4581
asm_1_3931_n_fl_ho_nm:		; Hyp.cls 4582
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4583
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 4584
            ldir		; Hyp.cls 4585
            call asm_1_3931_n_fl_nlen		; Hyp.cls 4586
            call asm_1_3931_n_fl_inopen		; Hyp.cls 4587
            jr c, asm_1_3931_n_fl_ho_ok		; Hyp.cls 4588
            ld hl, asm_1_3931_n_fl_name_s        ; NAME.CYB not there: with UniDOS NAME.COM instead (RUN - a [4589]
            ld e, (hl)              ; .COM with no entry: UniDOS reads a file with no header to [4590]
            ld d, 0                 ; its real end) [4591]
            add hl, de		; Hyp.cls 4592
            ld a, (hl)		; Hyp.cls 4593
            cp 'B'		; Hyp.cls 4594
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4595
            ld (hl), 'M'		; Hyp.cls 4596
            dec hl		; Hyp.cls 4597
            ld a, (hl)		; Hyp.cls 4598
            cp 'Y'		; Hyp.cls 4599
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4600
            ld (hl), 'O'		; Hyp.cls 4601
    IFNDEF NTC_MSXDOS		; Hyp.cls 4602
            call asm_1_3931_n_fl_uni		; Hyp.cls 4603
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4604
    ENDIF		; Hyp.cls 4605
            call asm_1_3931_n_fl_inopen		; Hyp.cls 4606
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4607
            ld hl, (var_hyp_filecall_fcb)          ; (the caller's name too: NAME.COM) [4608]
            ld bc, (var_hyp_filecall_dma)		; Hyp.cls 4609
            add hl, bc		; Hyp.cls 4610
            dec hl		; Hyp.cls 4611
            ld (hl), 'M'		; Hyp.cls 4612
            dec hl		; Hyp.cls 4613
            ld (hl), 'O'		; Hyp.cls 4614
asm_1_3931_n_fl_ho_ok:		; Hyp.cls 4615
            ld a, 99                ; (99: the hypervisor's) [4616]
            ld (var_hyp_fin), a		; Hyp.cls 4617
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4618
asm_1_3931_n_fl_hread:		; Hyp.cls 4619
            ld a, (var_hyp_filecall_dma)		; Hyp.cls 4620
            ld (asm_1_3931_n_fl_n), a		; Hyp.cls 4621
            call asm_1_3931_n_fl_rdrec		; Hyp.cls 4622
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 4623
            jp asm_1_3931_n_fp_done		; Hyp.cls 4624
asm_1_3931_n_fl_hclose:		; Hyp.cls 4625
            ld a, (var_hyp_fin)		; Hyp.cls 4626
            cp 99		; Hyp.cls 4627
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4628
            call asm_1_3931_n_fl_inclose		; Hyp.cls 4629
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4630
asm_1_3931_n_fl_hload:		; Hyp.cls 4631
            ld hl, 0		; Hyp.cls 4632
            ld (asm_1_3931_n_fl_cnt), hl		; Hyp.cls 4633
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 4634
            ld (asm_1_3931_n_fl_at), hl		; Hyp.cls 4635
asm_1_3931_n_fl_hl_lp:		; Hyp.cls 4636
            ld hl, (var_hyp_filecall_fcb)          ; what is left to load (fcb bytes at most) [4637]
            ld de, (asm_1_3931_n_fl_cnt)		; Hyp.cls 4638
            or a		; Hyp.cls 4639
            sbc hl, de		; Hyp.cls 4640
            jr z, asm_1_3931_n_fl_hl_end		; Hyp.cls 4641
            ld a, h		; Hyp.cls 4642
            or a		; Hyp.cls 4643
            ld a, 128		; Hyp.cls 4644
            jr nz, asm_1_3931_n_fl_hl_n		; Hyp.cls 4645
            ld a, l		; Hyp.cls 4646
            cp 128		; Hyp.cls 4647
            jr c, asm_1_3931_n_fl_hl_n		; Hyp.cls 4648
            ld a, 128		; Hyp.cls 4649
asm_1_3931_n_fl_hl_n:		; Hyp.cls 4650
            ld (asm_1_3931_n_fl_n), a		; Hyp.cls 4651
            ld (asm_1_3931_n_fl_want), a		; Hyp.cls 4652
            call asm_1_3931_n_fl_rdrec           ; a record's worth into buf [4653]
            jr z, asm_1_3931_n_fl_hl_end		; Hyp.cls 4654
            ld b, a		; Hyp.cls 4655
            ld (asm_1_3931_n_fl_want + 1), a		; Hyp.cls 4656
            ld hl, (asm_1_3931_n_fl_cnt)		; Hyp.cls 4657
            ld e, a		; Hyp.cls 4658
            ld d, 0		; Hyp.cls 4659
            add hl, de		; Hyp.cls 4660
            ld (asm_1_3931_n_fl_cnt), hl		; Hyp.cls 4661
            ld hl, (asm_1_3931_n_fl_at)		; Hyp.cls 4662
            ld c, b		; Hyp.cls 4663
            ld b, 0		; Hyp.cls 4664
            call asm_1_3931_n_fl_fits		; Hyp.cls 4665
            jr c, asm_1_3931_n_fl_hl_slow		; Hyp.cls 4666
            push bc		; Hyp.cls 4667
            ld de, (var_hyp_filecall_buf)          ; in one page: one ldir [4668]
            call asm_1_3931_n_fl_toslot		; Hyp.cls 4669
            pop bc		; Hyp.cls 4670
            ld hl, (asm_1_3931_n_fl_at)		; Hyp.cls 4671
            add hl, bc		; Hyp.cls 4672
            jr asm_1_3931_n_fl_hl_put		; Hyp.cls 4673
asm_1_3931_n_fl_hl_slow:		; Hyp.cls 4674
            ld b, c		; Hyp.cls 4675
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4676
asm_1_3931_n_fl_hl_cp:		; Hyp.cls 4677
            ld a, (de)              ; into the slot [4678]
            call asm_1_3931_n_fl_poke		; Hyp.cls 4679
            inc hl		; Hyp.cls 4680
            inc de		; Hyp.cls 4681
            djnz asm_1_3931_n_fl_hl_cp		; Hyp.cls 4682
asm_1_3931_n_fl_hl_put:		; Hyp.cls 4683
            ld (asm_1_3931_n_fl_at), hl		; Hyp.cls 4684
            ld a, (asm_1_3931_n_fl_want)		; Hyp.cls 4685
            ld b, a		; Hyp.cls 4686
            ld a, (asm_1_3931_n_fl_want + 1)		; Hyp.cls 4687
            cp b		; Hyp.cls 4688
            jr z, asm_1_3931_n_fl_hl_lp          ; a whole one: on [4689]
asm_1_3931_n_fl_hl_end:		; Hyp.cls 4690
            ld hl, (asm_1_3931_n_fl_cnt)		; Hyp.cls 4691
            ld (asm_1_3931_n_fl_res16), hl		; Hyp.cls 4692
            ld a, 1		; Hyp.cls 4693
            ld (asm_1_3931_n_fl_r16), a		; Hyp.cls 4694
            jp asm_1_3931_n_fp_done		; Hyp.cls 4695
; ---- 15: open (to read)
asm_1_3931_n_fl_open:		; Hyp.cls 4697
            ld a, (var_hyp_fin)		; Hyp.cls 4698
            or a		; Hyp.cls 4699
            jr z, asm_1_3931_n_fl_op_new		; Hyp.cls 4700
            ld b, a		; Hyp.cls 4701
            ld a, (asm_1_3931_n_fl_slot)		; Hyp.cls 4702
            cp b		; Hyp.cls 4703
            jp nz, asm_1_3931_n_fp_done          ; another slot's being read [4704]
            call asm_1_3931_n_fl_inclose         ; this slot's: CP/M needs no close after reading - this open [4705]
asm_1_3931_n_fl_op_new:                          ; replaces it (Exists opens and leaves it) [4706]
            call asm_1_3931_n_fl_name		; Hyp.cls 4707
            call asm_1_3931_n_fl_inopen		; Hyp.cls 4708
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4709
            ld hl, asm_1_3931_n_fl_name_s        ; kept, to open it again (33 going back) [4710]
            ld de, asm_1_3931_n_fl_inname		; Hyp.cls 4711
            ld bc, asm_1_3931_n_FL_NL		; Hyp.cls 4712
            ldir		; Hyp.cls 4713
            ld a, (asm_1_3931_n_fl_slot)		; Hyp.cls 4714
            ld (var_hyp_fin), a		; Hyp.cls 4715
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4716
            ld (asm_1_3931_n_fl_infcb), hl		; Hyp.cls 4717
            ld a, 1		; Hyp.cls 4718
            ld (asm_1_3931_n_fl_infcb + 2), a		; Hyp.cls 4719
            ld hl, 0		; Hyp.cls 4720
            ld (asm_1_3931_n_fl_inrec), hl		; Hyp.cls 4721
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4722
; ---- 22: make (a new file, to write)
asm_1_3931_n_fl_make:		; Hyp.cls 4724
    IFDEF NTC_MSXDOS		; Hyp.cls 4725
            jp sd_h_make            ; zxn: the SD card's (the boot archive is read only: 255) [4726]
    ENDIF		; Hyp.cls 4727
            ld a, (var_hyp_fout)		; Hyp.cls 4728
            or a		; Hyp.cls 4729
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4730
            call asm_1_3931_n_fl_name		; Hyp.cls 4731
            call asm_1_3931_n_fl_plain		; Hyp.cls 4732
            ld hl, asm_1_3931_n_fl_name_s + 1		; Hyp.cls 4733
            ld a, (asm_1_3931_n_fl_name_s)		; Hyp.cls 4734
            ld b, a		; Hyp.cls 4735
            ld de, #4800		; Hyp.cls 4736
            call #BC8C              ; CAS OUT OPEN [4737]
            di		; Hyp.cls 4738
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4739
            ld a, (asm_1_3931_n_fl_slot)		; Hyp.cls 4740
            ld (var_hyp_fout), a		; Hyp.cls 4741
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4742
            ld (asm_1_3931_n_fl_outfcb), hl		; Hyp.cls 4743
            ld a, 1		; Hyp.cls 4744
            ld (asm_1_3931_n_fl_outfcb + 2), a		; Hyp.cls 4745
            ld hl, 0		; Hyp.cls 4746
            ld (asm_1_3931_n_fl_outrec), hl		; Hyp.cls 4747
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4748
; ---- 16: close
asm_1_3931_n_fl_close:		; Hyp.cls 4750
            call asm_1_3931_n_fl_isin		; Hyp.cls 4751
            jr nz, asm_1_3931_n_fl_cl_out		; Hyp.cls 4752
            call asm_1_3931_n_fl_inclose		; Hyp.cls 4753
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4754
asm_1_3931_n_fl_cl_out:		; Hyp.cls 4755
            call asm_1_3931_n_fl_isout		; Hyp.cls 4756
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4757
            xor a		; Hyp.cls 4758
            ld (var_hyp_fout), a		; Hyp.cls 4759
    IFDEF NTC_MSXDOS		; Hyp.cls 4760
            jp sd_h_clout		; Hyp.cls 4761
    ELSE		; Hyp.cls 4762
            call asm_1_3931_n_fl_plain		; Hyp.cls 4763
            call #BC8F              ; CAS OUT CLOSE [4764]
            di		; Hyp.cls 4765
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4766
    ENDIF		; Hyp.cls 4767
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4768
; ---- 19: delete (|ERA, "name")
asm_1_3931_n_fl_del:		; Hyp.cls 4770
            call asm_1_3931_n_fl_name		; Hyp.cls 4771
    IFDEF NTC_MSXDOS		; Hyp.cls 4772
            jp sd_h_del             ; zxn: the SD card's (the boot archive is read only: 255) [4773]
    ENDIF		; Hyp.cls 4774
            call asm_1_3931_n_fl_plain		; Hyp.cls 4775
            ld hl, asm_1_3931_n_fl_name_s + 1		; Hyp.cls 4776
            ld (asm_1_3931_n_fl_desc + 1), hl		; Hyp.cls 4777
            ld a, (asm_1_3931_n_fl_name_s)		; Hyp.cls 4778
            ld (asm_1_3931_n_fl_desc), a		; Hyp.cls 4779
            ld hl, asm_1_3931_n_fl_yes           ; (UniDOS asks before it deletes a folder - all it holds too -, [4780]
            ld a, (hl)              ; a read-only or a hidden file: KM WAIT CHAR, its text unseen, [4781]
            ld (hl), 0              ; the VDU off. KM CHAR RETURN: the answer waiting for it - N, [4782]
            or a                    ; so a CP/M program's delete never takes a folder; Y only after [4783]
            ld a, 'N'               ; BDOS 30 op 8, RMDIR's, for its empty folder) [4784]
            jr z, asm_1_3931_n_fl_del_n		; Hyp.cls 4785
            ld a, 'Y'		; Hyp.cls 4786
asm_1_3931_n_fl_del_n:		; Hyp.cls 4787
            call #BB0C		; Hyp.cls 4788
            ld hl, asm_1_3931_n_fl_era           ; KL FIND COMMAND; KM READ CHAR after [4789]
            call #BCD4              ; takes the answer back when nothing asked [4790]
            di		; Hyp.cls 4791
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4792
            ld ix, asm_1_3931_n_fl_par		; Hyp.cls 4793
            ld a, 1                 ; one parameter: the string [4794]
            call #001B              ; KL FAR PCALL [4795]
            call #BB09              ; KM READ CHAR (interrupts: off again in fl_done) [4796]
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4797
; ---- 23: rename (the disc ROM's |REN, "new", "old"): the old name at FCB 0-11, the new
; at 16-27 (its drive 0: the old one's)
asm_1_3931_n_fl_ren:		; Hyp.cls 4800
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4801
            call asm_1_3931_n_fl_peek		; Hyp.cls 4802
            ld (asm_1_3931_n_fl_dfl), a		; Hyp.cls 4803
            ld de, 16		; Hyp.cls 4804
            add hl, de		; Hyp.cls 4805
            call asm_1_3931_n_fl_namehl          ; the new name [4806]
            xor a		; Hyp.cls 4807
            ld (asm_1_3931_n_fl_dfl), a		; Hyp.cls 4808
            ld hl, asm_1_3931_n_fl_name_s		; Hyp.cls 4809
            ld de, asm_1_3931_n_fl_new_s		; Hyp.cls 4810
            ld bc, asm_1_3931_n_FL_NL		; Hyp.cls 4811
            ldir		; Hyp.cls 4812
            call asm_1_3931_n_fl_name            ; the old one [4813]
    IFDEF NTC_MSXDOS		; Hyp.cls 4814
            jp sd_h_ren             ; zxn: the SD card's (the boot archive is read only: 255) [4815]
    ENDIF		; Hyp.cls 4816
            call asm_1_3931_n_fl_plain		; Hyp.cls 4817
            ld hl, asm_1_3931_n_fl_name_s + 1		; Hyp.cls 4818
            ld (asm_1_3931_n_fl_desc + 1), hl		; Hyp.cls 4819
            ld a, (asm_1_3931_n_fl_name_s)		; Hyp.cls 4820
            ld (asm_1_3931_n_fl_desc), a		; Hyp.cls 4821
            ld hl, asm_1_3931_n_fl_new_s + 1		; Hyp.cls 4822
            ld (asm_1_3931_n_fl_desc2 + 1), hl		; Hyp.cls 4823
            ld a, (asm_1_3931_n_fl_new_s)		; Hyp.cls 4824
            ld (asm_1_3931_n_fl_desc2), a		; Hyp.cls 4825
            ld hl, asm_1_3931_n_fl_rencmd		; Hyp.cls 4826
            call #BCD4              ; KL FIND COMMAND [4827]
            di		; Hyp.cls 4828
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4829
            ld ix, asm_1_3931_n_fl_par2          ; IX+0: the last parameter (the old name), IX+2: the new [4830]
            ld a, 2		; Hyp.cls 4831
            call #001B              ; KL FAR PCALL [4832]
            jp asm_1_3931_n_fl_ok              ; (interrupts: off again in fl_done) [4833]
; ---- 33: read record r0-r1: on to it (from the start again if it is behind)
asm_1_3931_n_fl_rdran:		; Hyp.cls 4835
            call asm_1_3931_n_fl_isin		; Hyp.cls 4836
            jp nz, asm_1_3931_n_fl_rdout		; Hyp.cls 4837
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4838
            ld de, 33		; Hyp.cls 4839
            add hl, de		; Hyp.cls 4840
            call asm_1_3931_n_fl_peek		; Hyp.cls 4841
            ld e, a		; Hyp.cls 4842
            inc hl		; Hyp.cls 4843
            call asm_1_3931_n_fl_peek		; Hyp.cls 4844
            ld d, a		; Hyp.cls 4845
            ld (asm_1_3931_n_fl_want), de		; Hyp.cls 4846
            ld hl, (asm_1_3931_n_fl_inrec)		; Hyp.cls 4847
            or a		; Hyp.cls 4848
            sbc hl, de		; Hyp.cls 4849
            jr c, asm_1_3931_n_fl_rr_on		; Hyp.cls 4850
            jr z, asm_1_3931_n_fl_rr_on		; Hyp.cls 4851
            call asm_1_3931_n_fl_inclose         ; behind: open it again [4852]
            ld hl, asm_1_3931_n_fl_inname		; Hyp.cls 4853
            ld de, asm_1_3931_n_fl_name_s		; Hyp.cls 4854
            ld bc, asm_1_3931_n_FL_NL		; Hyp.cls 4855
            ldir		; Hyp.cls 4856
            call asm_1_3931_n_fl_inopen		; Hyp.cls 4857
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4858
            ld a, (asm_1_3931_n_fl_slot)		; Hyp.cls 4859
            ld (var_hyp_fin), a		; Hyp.cls 4860
            ld hl, 0		; Hyp.cls 4861
            ld (asm_1_3931_n_fl_inrec), hl		; Hyp.cls 4862
asm_1_3931_n_fl_rr_on:		; Hyp.cls 4863
            ld hl, (asm_1_3931_n_fl_inrec)		; Hyp.cls 4864
            ld de, (asm_1_3931_n_fl_want)		; Hyp.cls 4865
            or a		; Hyp.cls 4866
            sbc hl, de		; Hyp.cls 4867
            jr nc, asm_1_3931_n_fl_rdseq		; Hyp.cls 4868
            call asm_1_3931_n_fl_rdrec		; Hyp.cls 4869
            jp z, asm_1_3931_n_fl_eof		; Hyp.cls 4870
            ld hl, (asm_1_3931_n_fl_inrec)		; Hyp.cls 4871
            inc hl		; Hyp.cls 4872
            ld (asm_1_3931_n_fl_inrec), hl		; Hyp.cls 4873
            jr asm_1_3931_n_fl_rr_on		; Hyp.cls 4874
; ---- 20: read the next record
asm_1_3931_n_fl_rdseq:		; Hyp.cls 4876
            call asm_1_3931_n_fl_isin		; Hyp.cls 4877
            jr nz, asm_1_3931_n_fl_rdout		; Hyp.cls 4878
            call asm_1_3931_n_fl_rdrec		; Hyp.cls 4879
            jr z, asm_1_3931_n_fl_eof		; Hyp.cls 4880
            ex de, hl		; Hyp.cls 4881
            ld hl, (asm_1_3931_n_fl_inrec)		; Hyp.cls 4882
            inc hl		; Hyp.cls 4883
            ld (asm_1_3931_n_fl_inrec), hl		; Hyp.cls 4884
            ex de, hl		; Hyp.cls 4885
            ld b, a                 ; the record padded with #1A [4886]
            ld a, 128		; Hyp.cls 4887
            sub b		; Hyp.cls 4888
            jr z, asm_1_3931_n_fl_rd_put		; Hyp.cls 4889
            ld b, a		; Hyp.cls 4890
            ld a, #1A		; Hyp.cls 4891
asm_1_3931_n_fl_rd_pad:		; Hyp.cls 4892
            ld (hl), a		; Hyp.cls 4893
            inc hl		; Hyp.cls 4894
            djnz asm_1_3931_n_fl_rd_pad		; Hyp.cls 4895
asm_1_3931_n_fl_rd_put:		; Hyp.cls 4896
            ld hl, (var_hyp_filecall_dma)          ; into the slot's DMA: in one page, one ldir [4897]
            ld bc, 128		; Hyp.cls 4898
            call asm_1_3931_n_fl_fits		; Hyp.cls 4899
            jr c, asm_1_3931_n_fl_rd_slow		; Hyp.cls 4900
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4901
            call asm_1_3931_n_fl_toslot		; Hyp.cls 4902
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4903
asm_1_3931_n_fl_rd_slow:                         ; (across two pages: a byte at a time) [4904]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 4905
            ld de, (var_hyp_filecall_dma)		; Hyp.cls 4906
            ld b, 128		; Hyp.cls 4907
asm_1_3931_n_fl_rd_cp:		; Hyp.cls 4908
            ld a, (hl)		; Hyp.cls 4909
            ex de, hl		; Hyp.cls 4910
            call asm_1_3931_n_fl_poke		; Hyp.cls 4911
            ex de, hl		; Hyp.cls 4912
            inc hl		; Hyp.cls 4913
            inc de		; Hyp.cls 4914
            djnz asm_1_3931_n_fl_rd_cp		; Hyp.cls 4915
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4916
asm_1_3931_n_fl_rdout:		; Hyp.cls 4917
            call asm_1_3931_n_fl_isout           ; a file being written: nothing to read back [4918]
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4919
asm_1_3931_n_fl_eof:		; Hyp.cls 4920
            ld a, 1		; Hyp.cls 4921
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 4922
            jp asm_1_3931_n_fp_done		; Hyp.cls 4923
; ---- 21 / 34: write the next record
asm_1_3931_n_fl_write:		; Hyp.cls 4925
            call asm_1_3931_n_fl_isout		; Hyp.cls 4926
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4927
            ld hl, (var_hyp_filecall_dma)          ; the slot's DMA into buf [4928]
            ld bc, 128		; Hyp.cls 4929
            call asm_1_3931_n_fl_fits		; Hyp.cls 4930
            jr c, asm_1_3931_n_fl_wr_slow		; Hyp.cls 4931
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4932
            call asm_1_3931_n_fl_fromslot		; Hyp.cls 4933
            jr asm_1_3931_n_fl_wr_got		; Hyp.cls 4934
asm_1_3931_n_fl_wr_slow:		; Hyp.cls 4935
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4936
            ld b, 128		; Hyp.cls 4937
asm_1_3931_n_fl_wr_cp:		; Hyp.cls 4938
            call asm_1_3931_n_fl_peek		; Hyp.cls 4939
            ld (de), a		; Hyp.cls 4940
            inc hl		; Hyp.cls 4941
            inc de		; Hyp.cls 4942
            djnz asm_1_3931_n_fl_wr_cp		; Hyp.cls 4943
asm_1_3931_n_fl_wr_got:		; Hyp.cls 4944
    IFDEF NTC_MSXDOS		; Hyp.cls 4945
            jp sd_h_write           ; zxn: buf to the SD card's file [4946]
    ENDIF		; Hyp.cls 4947
            call asm_1_3931_n_fl_plain		; Hyp.cls 4948
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 4949
            ld b, 128		; Hyp.cls 4950
asm_1_3931_n_fl_wr_lp:		; Hyp.cls 4951
            ld a, (hl)		; Hyp.cls 4952
            push bc		; Hyp.cls 4953
            push hl		; Hyp.cls 4954
            call #BC95              ; CAS OUT CHAR [4955]
            di		; Hyp.cls 4956
            pop hl		; Hyp.cls 4957
            pop bc		; Hyp.cls 4958
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 4959
            inc hl		; Hyp.cls 4960
            djnz asm_1_3931_n_fl_wr_lp		; Hyp.cls 4961
            ld hl, (asm_1_3931_n_fl_outrec)		; Hyp.cls 4962
            inc hl		; Hyp.cls 4963
            ld (asm_1_3931_n_fl_outrec), hl		; Hyp.cls 4964
            jp asm_1_3931_n_fl_ok		; Hyp.cls 4965
; ---- 35: the file's size in records (r0-r2): counted, reading it through. The file this slot
; is reading is opened again after, at its record; another slot's being read: 255
asm_1_3931_n_fl_size:		; Hyp.cls 4968
            ld a, (var_hyp_fin)		; Hyp.cls 4969
            or a		; Hyp.cls 4970
            jr z, asm_1_3931_n_fl_sz_free		; Hyp.cls 4971
            ld b, a		; Hyp.cls 4972
            ld a, (asm_1_3931_n_fl_slot)		; Hyp.cls 4973
            cp b		; Hyp.cls 4974
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 4975
            call asm_1_3931_n_fl_inclose		; Hyp.cls 4976
            ld a, 1		; Hyp.cls 4977
asm_1_3931_n_fl_sz_free:		; Hyp.cls 4978
            ld (asm_1_3931_n_fl_had), a		; Hyp.cls 4979
            call asm_1_3931_n_fl_name		; Hyp.cls 4980
            call asm_1_3931_n_fl_inopen		; Hyp.cls 4981
            jr nc, asm_1_3931_n_fl_sz_back		; Hyp.cls 4982
            ld hl, 0		; Hyp.cls 4983
            ld (asm_1_3931_n_fl_cnt), hl		; Hyp.cls 4984
asm_1_3931_n_fl_sz_lp:		; Hyp.cls 4985
            call asm_1_3931_n_fl_rdrec		; Hyp.cls 4986
            jr z, asm_1_3931_n_fl_sz_end		; Hyp.cls 4987
            ld hl, (asm_1_3931_n_fl_cnt)		; Hyp.cls 4988
            inc hl		; Hyp.cls 4989
            ld (asm_1_3931_n_fl_cnt), hl		; Hyp.cls 4990
            cp 128		; Hyp.cls 4991
            jr z, asm_1_3931_n_fl_sz_lp		; Hyp.cls 4992
asm_1_3931_n_fl_sz_end:		; Hyp.cls 4993
            call asm_1_3931_n_fl_inclose		; Hyp.cls 4994
            ld hl, (asm_1_3931_n_fl_cnt)		; Hyp.cls 4995
            call asm_1_3931_n_fl_ranput		; Hyp.cls 4996
            xor a		; Hyp.cls 4997
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 4998
asm_1_3931_n_fl_sz_back:		; Hyp.cls 4999
            ld a, (asm_1_3931_n_fl_had)		; Hyp.cls 5000
            or a		; Hyp.cls 5001
            jp z, asm_1_3931_n_fp_done		; Hyp.cls 5002
            ld hl, asm_1_3931_n_fl_inname        ; the slot's read file again, on to its record [5003]
            ld de, asm_1_3931_n_fl_name_s		; Hyp.cls 5004
            ld bc, asm_1_3931_n_FL_NL		; Hyp.cls 5005
            ldir		; Hyp.cls 5006
            call asm_1_3931_n_fl_inopen		; Hyp.cls 5007
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 5008
            ld a, (asm_1_3931_n_fl_slot)		; Hyp.cls 5009
            ld (var_hyp_fin), a		; Hyp.cls 5010
            ld hl, (asm_1_3931_n_fl_inrec)		; Hyp.cls 5011
asm_1_3931_n_fl_sz_skip:		; Hyp.cls 5012
            ld a, h		; Hyp.cls 5013
            or l		; Hyp.cls 5014
            jp z, asm_1_3931_n_fp_done		; Hyp.cls 5015
            push hl		; Hyp.cls 5016
            call asm_1_3931_n_fl_rdrec		; Hyp.cls 5017
            pop hl		; Hyp.cls 5018
            dec hl		; Hyp.cls 5019
            jr asm_1_3931_n_fl_sz_skip		; Hyp.cls 5020
    IFDEF NTC_MSXDOS		; Hyp.cls 5021
; zxn: #5B00-#5CFF kept as scratch - the 48K ROM and the DOS keep their system variables there
; (BANKM #5B5C, BANK678 #5B67; the interrupt handler's KSTATE, LAST_K, FLAGS, FRAMES at #5C00-
; #5C7B), and this page is in the window during an esxDOS call (sd_x)
            ASSERT $ <= #5B00, "the page code up to asm_1_3931_n_fl_setran must end below #5B00 (asm_1_3931_n_fl_sysv)"		; Hyp.cls 5025
            ds #5B00 - $		; Hyp.cls 5026
asm_1_3931_n_fl_sysv:    ds #200		; Hyp.cls 5027
    ENDIF		; Hyp.cls 5028
; ---- 36: set the random record (r0-r2) from where the file is: the next record read or
; written; a file not open here: from the FCB's extent and record (ex * 128 + cr)
asm_1_3931_n_fl_setran:		; Hyp.cls 5031
            call asm_1_3931_n_fl_isin		; Hyp.cls 5032
            ld hl, (asm_1_3931_n_fl_inrec)		; Hyp.cls 5033
            jr z, asm_1_3931_n_fl_sr_put		; Hyp.cls 5034
            call asm_1_3931_n_fl_isout		; Hyp.cls 5035
            ld hl, (asm_1_3931_n_fl_outrec)		; Hyp.cls 5036
            jr z, asm_1_3931_n_fl_sr_put		; Hyp.cls 5037
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5038
            ld de, 32		; Hyp.cls 5039
            add hl, de		; Hyp.cls 5040
            call asm_1_3931_n_fl_peek            ; cr [5041]
            ld e, a		; Hyp.cls 5042
            ld bc, -20		; Hyp.cls 5043
            add hl, bc		; Hyp.cls 5044
            call asm_1_3931_n_fl_peek            ; ex [5045]
            ld h, a		; Hyp.cls 5046
            srl h		; Hyp.cls 5047
            ld a, e		; Hyp.cls 5048
            jr nc, asm_1_3931_n_fl_sr_lo		; Hyp.cls 5049
            or #80		; Hyp.cls 5050
asm_1_3931_n_fl_sr_lo:		; Hyp.cls 5051
            ld l, a		; Hyp.cls 5052
asm_1_3931_n_fl_sr_put:		; Hyp.cls 5053
            call asm_1_3931_n_fl_ranput		; Hyp.cls 5054
            jp asm_1_3931_n_fl_ok		; Hyp.cls 5055
; ---- 17 / 18: search the folder (UniDOS: the FCB's drive's, else the slot's) for BDOS 17's
; name ("?" any character; kept at SRCH in the bank, SRCH + 12 the entries passed - 18 goes on
; from there): the next one, as a CP/M directory entry at the DMA (its record count from its
; length, 128 at most). 17 examines the folder (Ctrl J) into the hypervisor's page (#6000-#7BFF:
; 112 entries at most), then 17 and 18 look there. No UniDOS (or an AMSDOS floppy): none (255)
asm_1_3931_n_fl_srch1:		; Hyp.cls 5061
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5062
            ld de, 63216		; Hyp.cls 5063
            ld b, 12		; Hyp.cls 5064
asm_1_3931_n_fl_s1_lp:		; Hyp.cls 5065
            call asm_1_3931_n_fl_peek		; Hyp.cls 5066
            ex de, hl		; Hyp.cls 5067
            call asm_1_3931_n_fl_poke		; Hyp.cls 5068
            ex de, hl		; Hyp.cls 5069
            inc hl		; Hyp.cls 5070
            inc de		; Hyp.cls 5071
            djnz asm_1_3931_n_fl_s1_lp		; Hyp.cls 5072
            ex de, hl		; Hyp.cls 5073
            xor a		; Hyp.cls 5074
            call asm_1_3931_n_fl_poke            ; none passed [5075]
            xor a		; Hyp.cls 5076
            ld (asm_1_3931_n_fl_cn), a		; Hyp.cls 5077
            ld hl, #6000		; Hyp.cls 5078
            ld (asm_1_3931_n_fl_at), hl		; Hyp.cls 5079
            ld de, asm_1_3931_n_fl_name_s + 1    ; "B:" (or B's path) [5080]
            ld hl, 63216		; Hyp.cls 5081
            call asm_1_3931_n_fl_peek		; Hyp.cls 5082
            or a		; Hyp.cls 5083
            jr z, asm_1_3931_n_fl_s_own		; Hyp.cls 5084
            add a, 64		; Hyp.cls 5085
            jr asm_1_3931_n_fl_s_drv		; Hyp.cls 5086
asm_1_3931_n_fl_s_own:		; Hyp.cls 5087
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 5088
            or a		; Hyp.cls 5089
            jr z, asm_1_3931_n_fl_s_nod		; Hyp.cls 5090
asm_1_3931_n_fl_s_drv:		; Hyp.cls 5091
            call asm_1_3931_n_fl_pfx		; Hyp.cls 5092
asm_1_3931_n_fl_s_nod:		; Hyp.cls 5093
    IFDEF NTC_MSXDOS		; Hyp.cls 5094
            jp sd_h_srch1           ; zxn: the folder (the SD card's, else the boot archive's) into the cache [5095]
    ENDIF		; Hyp.cls 5096
; UniDOS: the directory itself (Ctrl J examine), its files into the cache - no file opened (so
; not held up by another slot's reading)
    IFNDEF NTC_MSXDOS		; Hyp.cls 5099
            push de		; Hyp.cls 5100
            call asm_1_3931_n_fl_exdir		; Hyp.cls 5101
            pop de		; Hyp.cls 5102
            jp nz, asm_1_3931_n_fp_done          ; (none to list: no UniDOS, an AMSDOS floppy - 255) [5103]
asm_1_3931_n_fl_sx_lp:		; Hyp.cls 5104
            ld hl, (asm_1_3931_n_fl_at)		; Hyp.cls 5105
            inc hl                  ; (the name straight into the entry) [5106]
            ld ix, asm_1_3931_n_FL_DATE		; Hyp.cls 5107
            ld c, 13                ; examine next [5108]
            call asm_1_3931_n_fl_cjc		; Hyp.cls 5109
            jr nc, asm_1_3931_n_fl_sx_end		; Hyp.cls 5110
            jr nz, asm_1_3931_n_fl_sx_end		; Hyp.cls 5111
            bit 4, a		; Hyp.cls 5112
            jr nz, asm_1_3931_n_fl_sx_lp         ; (a folder: not for CP/M) [5113]
            ld hl, (asm_1_3931_n_fl_at)		; Hyp.cls 5114
            ld (hl), 1              ; in use [5115]
            ld a, b		; Hyp.cls 5116
            or c		; Hyp.cls 5117
            jr z, asm_1_3931_n_fl_sx_sz		; Hyp.cls 5118
            ld de, #FFFF            ; (64K or more) [5119]
asm_1_3931_n_fl_sx_sz:		; Hyp.cls 5120
            ld bc, 12		; Hyp.cls 5121
            add hl, bc		; Hyp.cls 5122
            ld (hl), b              ; kind, flags 0 [5123]
            inc hl		; Hyp.cls 5124
            ld (hl), b		; Hyp.cls 5125
            inc hl		; Hyp.cls 5126
            ld (hl), e              ; its length [5127]
            inc hl		; Hyp.cls 5128
            ld (hl), d		; Hyp.cls 5129
            ld hl, (asm_1_3931_n_fl_at)		; Hyp.cls 5130
            ld bc, 64		; Hyp.cls 5131
            add hl, bc		; Hyp.cls 5132
            ld (asm_1_3931_n_fl_at), hl		; Hyp.cls 5133
            ld hl, asm_1_3931_n_fl_cn		; Hyp.cls 5134
            inc (hl)		; Hyp.cls 5135
            ld a, (hl)		; Hyp.cls 5136
            cp asm_1_3931_n_FL_CMAX		; Hyp.cls 5137
            jr c, asm_1_3931_n_fl_sx_lp		; Hyp.cls 5138
asm_1_3931_n_fl_sx_end:		; Hyp.cls 5139
            jp asm_1_3931_n_fl_srch		; Hyp.cls 5140
    ENDIF		; Hyp.cls 5141
    IFDEF NTC_MSXDOS		; Hyp.cls 5142
; fl_arc_dir - the archive's entries into the search's cache (#6000: 64 bytes each - 1, the name
; 8 + 3, 0, 0, the length as a word; FL_CMAX at most): fl_cn how many, for fl_srch (17 / 18)
asm_1_3931_n_fl_arc_dir:		; Hyp.cls 5145
            xor a		; Hyp.cls 5146
            ld (asm_1_3931_n_fl_cn), a		; Hyp.cls 5147
            ld hl, #6000		; Hyp.cls 5148
            ld (asm_1_3931_n_fl_at), hl		; Hyp.cls 5149
            ld hl, 0		; Hyp.cls 5150
            call asm_1_3931_n_fl_arc_pg          ; the directory: HL = #C000 [5151]
            ld de, 4		; Hyp.cls 5152
            add hl, de		; Hyp.cls 5153
            ld e, (hl)		; Hyp.cls 5154
            inc hl		; Hyp.cls 5155
            ld d, (hl)              ; DE = the entries [5156]
            ld bc, 0                ; BC = this entry [5157]
asm_1_3931_n_fl_ad_lp:		; Hyp.cls 5158
            ld a, c		; Hyp.cls 5159
            cp e		; Hyp.cls 5160
            ld a, b		; Hyp.cls 5161
            sbc a, d		; Hyp.cls 5162
            jr nc, asm_1_3931_n_fl_ad_end		; Hyp.cls 5163
            ld a, (asm_1_3931_n_fl_cn)		; Hyp.cls 5164
            cp asm_1_3931_n_FL_CMAX		; Hyp.cls 5165
            jr nc, asm_1_3931_n_fl_ad_end		; Hyp.cls 5166
            push bc		; Hyp.cls 5167
            push de		; Hyp.cls 5168
            inc bc                  ; the entry's record: (n + 1) / 8, in it ((n + 1) and 7) * 16 [5169]
            ld h, b		; Hyp.cls 5170
            ld l, c		; Hyp.cls 5171
            srl h		; Hyp.cls 5172
            rr l		; Hyp.cls 5173
            srl h		; Hyp.cls 5174
            rr l		; Hyp.cls 5175
            srl h		; Hyp.cls 5176
            rr l		; Hyp.cls 5177
            call asm_1_3931_n_fl_arc_pg		; Hyp.cls 5178
            ld a, c		; Hyp.cls 5179
            and 7		; Hyp.cls 5180
            add a, a		; Hyp.cls 5181
            add a, a		; Hyp.cls 5182
            add a, a		; Hyp.cls 5183
            add a, a		; Hyp.cls 5184
            add a, l		; Hyp.cls 5185
            ld l, a		; Hyp.cls 5186
            ld de, (asm_1_3931_n_fl_at)		; Hyp.cls 5187
            ld a, 1		; Hyp.cls 5188
            ld (de), a              ; in use [5189]
            inc de		; Hyp.cls 5190
            ld bc, 11		; Hyp.cls 5191
            ldir                    ; the name [5192]
            ex de, hl		; Hyp.cls 5193
            ld (hl), 0              ; kind, flags [5194]
            inc hl		; Hyp.cls 5195
            ld (hl), 0		; Hyp.cls 5196
            inc hl		; Hyp.cls 5197
            ex de, hl		; Hyp.cls 5198
            ld a, (hl)              ; the length: a word (65535 from 64K) [5199]
            inc hl		; Hyp.cls 5200
            ld c, (hl)		; Hyp.cls 5201
            inc hl		; Hyp.cls 5202
            ld b, (hl)		; Hyp.cls 5203
            ld l, a		; Hyp.cls 5204
            ld h, c		; Hyp.cls 5205
            ld a, b		; Hyp.cls 5206
            or a		; Hyp.cls 5207
            jr z, asm_1_3931_n_fl_ad_ln		; Hyp.cls 5208
            ld hl, 65535		; Hyp.cls 5209
asm_1_3931_n_fl_ad_ln:		; Hyp.cls 5210
            ex de, hl		; Hyp.cls 5211
            ld (hl), e		; Hyp.cls 5212
            inc hl		; Hyp.cls 5213
            ld (hl), d		; Hyp.cls 5214
            ld hl, (asm_1_3931_n_fl_at)		; Hyp.cls 5215
            ld bc, 64		; Hyp.cls 5216
            add hl, bc		; Hyp.cls 5217
            ld (asm_1_3931_n_fl_at), hl		; Hyp.cls 5218
            ld hl, asm_1_3931_n_fl_cn		; Hyp.cls 5219
            inc (hl)		; Hyp.cls 5220
            pop de		; Hyp.cls 5221
            pop bc		; Hyp.cls 5222
            inc bc		; Hyp.cls 5223
            jr asm_1_3931_n_fl_ad_lp		; Hyp.cls 5224
asm_1_3931_n_fl_ad_end:		; Hyp.cls 5225
            jp asm_1_3931_n_fl_arc_off		; Hyp.cls 5226
    ENDIF		; Hyp.cls 5227
asm_1_3931_n_fl_srch:		; Hyp.cls 5228
            ld hl, 63216 + 12		; Hyp.cls 5229
            call asm_1_3931_n_fl_peek		; Hyp.cls 5230
            ld (asm_1_3931_n_fl_skip), a		; Hyp.cls 5231
            xor a		; Hyp.cls 5232
            ld (asm_1_3931_n_fl_k), a		; Hyp.cls 5233
asm_1_3931_n_fl_s_lp:		; Hyp.cls 5234
            ld a, (asm_1_3931_n_fl_cn)           ; the next entry, from the cache [5235]
            ld b, a		; Hyp.cls 5236
            ld a, (asm_1_3931_n_fl_k)		; Hyp.cls 5237
            cp b		; Hyp.cls 5238
            jp nc, asm_1_3931_n_fp_done          ; (none: 255) [5239]
            ld l, a		; Hyp.cls 5240
            ld h, 0		; Hyp.cls 5241
            add hl, hl		; Hyp.cls 5242
            add hl, hl		; Hyp.cls 5243
            add hl, hl		; Hyp.cls 5244
            add hl, hl		; Hyp.cls 5245
            add hl, hl		; Hyp.cls 5246
            add hl, hl		; Hyp.cls 5247
            ld de, #6000		; Hyp.cls 5248
            add hl, de		; Hyp.cls 5249
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5250
            ld bc, 64		; Hyp.cls 5251
            ldir		; Hyp.cls 5252
            ld hl, asm_1_3931_n_fl_k		; Hyp.cls 5253
            inc (hl)		; Hyp.cls 5254
            ld a, (asm_1_3931_n_fl_skip)		; Hyp.cls 5255
            cp (hl)		; Hyp.cls 5256
            jr nc, asm_1_3931_n_fl_s_lp          ; passed already [5257]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5258
            ld a, (hl)		; Hyp.cls 5259
            dec a		; Hyp.cls 5260
            jr nz, asm_1_3931_n_fl_s_lp          ; not in use (1) [5261]
            inc hl		; Hyp.cls 5262
            ld de, 63216 + 1		; Hyp.cls 5263
            ld b, 11		; Hyp.cls 5264
asm_1_3931_n_fl_s_cmp:		; Hyp.cls 5265
            ex de, hl		; Hyp.cls 5266
            call asm_1_3931_n_fl_peek		; Hyp.cls 5267
            ex de, hl		; Hyp.cls 5268
            and #7F		; Hyp.cls 5269
            cp '?'		; Hyp.cls 5270
            jr z, asm_1_3931_n_fl_s_any		; Hyp.cls 5271
            ld c, a		; Hyp.cls 5272
            ld a, (hl)		; Hyp.cls 5273
            and #7F		; Hyp.cls 5274
            cp c		; Hyp.cls 5275
            jr nz, asm_1_3931_n_fl_s_lp		; Hyp.cls 5276
asm_1_3931_n_fl_s_any:		; Hyp.cls 5277
            inc hl		; Hyp.cls 5278
            inc de		; Hyp.cls 5279
            djnz asm_1_3931_n_fl_s_cmp		; Hyp.cls 5280
            ld hl, (var_hyp_filecall_buf)          ; the entry: user 0, the name, extent 0, the records, no blocks [5281]
            ld (hl), 0		; Hyp.cls 5282
            ld de, 14		; Hyp.cls 5283
            add hl, de		; Hyp.cls 5284
            ld e, (hl)		; Hyp.cls 5285
            inc hl		; Hyp.cls 5286
            ld d, (hl)		; Hyp.cls 5287
            ex de, hl		; Hyp.cls 5288
            ld bc, 127		; Hyp.cls 5289
            add hl, bc		; Hyp.cls 5290
            jr c, asm_1_3931_n_fl_s_big		; Hyp.cls 5291
            ld a, h		; Hyp.cls 5292
            cp #40		; Hyp.cls 5293
            jr nc, asm_1_3931_n_fl_s_big		; Hyp.cls 5294
            sla l		; Hyp.cls 5295
            rla		; Hyp.cls 5296
            jr asm_1_3931_n_fl_s_rc		; Hyp.cls 5297
asm_1_3931_n_fl_s_big:		; Hyp.cls 5298
            ld a, 128		; Hyp.cls 5299
asm_1_3931_n_fl_s_rc:		; Hyp.cls 5300
            ex de, hl		; Hyp.cls 5301
            ld (hl), a		; Hyp.cls 5302
            ld b, 3		; Hyp.cls 5303
asm_1_3931_n_fl_s_z1:		; Hyp.cls 5304
            dec hl		; Hyp.cls 5305
            ld (hl), 0		; Hyp.cls 5306
            djnz asm_1_3931_n_fl_s_z1		; Hyp.cls 5307
            ld de, 4		; Hyp.cls 5308
            add hl, de		; Hyp.cls 5309
            ld b, 16		; Hyp.cls 5310
asm_1_3931_n_fl_s_z2:		; Hyp.cls 5311
            ld (hl), 0		; Hyp.cls 5312
            inc hl		; Hyp.cls 5313
            djnz asm_1_3931_n_fl_s_z2		; Hyp.cls 5314
            ld hl, (var_hyp_filecall_dma)		; Hyp.cls 5315
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 5316
            ld b, 32		; Hyp.cls 5317
asm_1_3931_n_fl_s_put:		; Hyp.cls 5318
            ld a, (de)		; Hyp.cls 5319
            call asm_1_3931_n_fl_poke		; Hyp.cls 5320
            inc hl		; Hyp.cls 5321
            inc de		; Hyp.cls 5322
            djnz asm_1_3931_n_fl_s_put		; Hyp.cls 5323
            ld hl, 63216 + 12		; Hyp.cls 5324
            ld a, (asm_1_3931_n_fl_k)		; Hyp.cls 5325
            call asm_1_3931_n_fl_poke		; Hyp.cls 5326
            jp asm_1_3931_n_fl_ok		; Hyp.cls 5327
asm_1_3931_n_fl_skip:    db 0		; Hyp.cls 5328
asm_1_3931_n_fl_k:       db 0		; Hyp.cls 5329
asm_1_3931_n_fl_cn:      db 0                    ; the folder's entries in the cache (#6000) [5330]
asm_1_3931_n_fl_ranput:                          ; the FCB's r0-r2 = HL [5331]
            ex de, hl		; Hyp.cls 5332
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5333
            ld bc, 33		; Hyp.cls 5334
            add hl, bc		; Hyp.cls 5335
            ld a, e		; Hyp.cls 5336
            call asm_1_3931_n_fl_poke		; Hyp.cls 5337
            inc hl		; Hyp.cls 5338
            ld a, d		; Hyp.cls 5339
            call asm_1_3931_n_fl_poke		; Hyp.cls 5340
            inc hl		; Hyp.cls 5341
            xor a		; Hyp.cls 5342
            jp asm_1_3931_n_fl_poke		; Hyp.cls 5343
; ---- the parts
    IFNDEF NTC_MSXDOS		; Hyp.cls 5345
asm_1_3931_n_fl_inopen:                          ; open fl_name_s to read: carry = done [5346]
            call asm_1_3931_n_fl_plain		; Hyp.cls 5347
            ld hl, asm_1_3931_n_fl_name_s + 1		; Hyp.cls 5348
            ld a, (asm_1_3931_n_fl_name_s)		; Hyp.cls 5349
            ld b, a		; Hyp.cls 5350
            ld de, #4000		; Hyp.cls 5351
            call #BC77              ; CAS IN OPEN [5352]
            di		; Hyp.cls 5353
            ld (asm_1_3931_n_fl_hdr), hl         ; (its header: BDOS 30 #C7) [5354]
            ret		; Hyp.cls 5355
asm_1_3931_n_fl_inclose:		; Hyp.cls 5356
            xor a		; Hyp.cls 5357
            ld (var_hyp_fin), a		; Hyp.cls 5358
            call asm_1_3931_n_fl_plain		; Hyp.cls 5359
            call #BC7A              ; CAS IN CLOSE [5360]
            di		; Hyp.cls 5361
            ret		; Hyp.cls 5362
asm_1_3931_n_fl_rdrec:                           ; read up to fl_n bytes (128) into buf: A = how many (Z [5363]
            call asm_1_3931_n_fl_plain           ; none), HL past them. A #1A is a byte (the soft end of file) [5364]
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 5365
            ld a, (asm_1_3931_n_fl_n)		; Hyp.cls 5366
            ld b, a		; Hyp.cls 5367
asm_1_3931_n_fl_rr_lp:		; Hyp.cls 5368
            push bc		; Hyp.cls 5369
            push hl		; Hyp.cls 5370
            call #BC80              ; CAS IN CHAR [5371]
            di		; Hyp.cls 5372
            pop hl		; Hyp.cls 5373
            pop bc		; Hyp.cls 5374
            jr c, asm_1_3931_n_fl_rr_b		; Hyp.cls 5375
            cp #1A		; Hyp.cls 5376
            jr nz, asm_1_3931_n_fl_rr_end		; Hyp.cls 5377
asm_1_3931_n_fl_rr_b:		; Hyp.cls 5378
            ld (hl), a		; Hyp.cls 5379
            inc hl		; Hyp.cls 5380
            djnz asm_1_3931_n_fl_rr_lp		; Hyp.cls 5381
asm_1_3931_n_fl_rr_end:		; Hyp.cls 5382
            ld a, (asm_1_3931_n_fl_n)		; Hyp.cls 5383
            sub b		; Hyp.cls 5384
            ld c, a		; Hyp.cls 5385
            ld a, 128		; Hyp.cls 5386
            ld (asm_1_3931_n_fl_n), a            ; (128 again for the next) [5387]
            ld a, c		; Hyp.cls 5388
            or a		; Hyp.cls 5389
            ret		; Hyp.cls 5390
    ENDIF		; Hyp.cls 5391
asm_1_3931_n_fl_fits:                            ; HL = a slot address, BC = bytes: NC = all in its 16K page. [5392]
            push hl                 ; Keeps BC, DE, HL [5393]
            ld a, h		; Hyp.cls 5394
            and #3F		; Hyp.cls 5395
            ld h, a		; Hyp.cls 5396
            add hl, bc		; Hyp.cls 5397
            ld a, h		; Hyp.cls 5398
            cp #40		; Hyp.cls 5399
            jr c, asm_1_3931_n_fl_ft_ok		; Hyp.cls 5400
            jr nz, asm_1_3931_n_fl_ft_no		; Hyp.cls 5401
            ld a, l		; Hyp.cls 5402
            or a		; Hyp.cls 5403
            jr nz, asm_1_3931_n_fl_ft_no		; Hyp.cls 5404
asm_1_3931_n_fl_ft_ok:		; Hyp.cls 5405
            pop hl		; Hyp.cls 5406
            or a		; Hyp.cls 5407
            ret		; Hyp.cls 5408
asm_1_3931_n_fl_ft_no:		; Hyp.cls 5409
            pop hl		; Hyp.cls 5410
            scf		; Hyp.cls 5411
            ret		; Hyp.cls 5412
asm_1_3931_n_fl_plain:                           ; the hypervisor's page in the window (the buffers) [5413]
            ld bc, (var_hyp_hps)		; Hyp.cls 5414
    IFDEF NTC_MSXDOS		; Hyp.cls 5415
            call msx_win		; Hyp.cls 5416
    ELSE		; Hyp.cls 5417
            out (c), c		; Hyp.cls 5418
    ENDIF		; Hyp.cls 5419
            ret		; Hyp.cls 5420
asm_1_3931_n_fl_name:                            ; fl_name_s = the FCB's file: length, "B:NAME.EXT" [5421]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5422
asm_1_3931_n_fl_namehl:                          ; (HL = an FCB in the slot) [5423]
            ld de, asm_1_3931_n_fl_name_s + 1		; Hyp.cls 5424
            call asm_1_3931_n_fl_peek            ; its drive: 0 = the slot's (or fl_dfl's) [5425]
            or a		; Hyp.cls 5426
            jr nz, asm_1_3931_n_fl_nm_d		; Hyp.cls 5427
            ld a, (asm_1_3931_n_fl_dfl)		; Hyp.cls 5428
            or a		; Hyp.cls 5429
            jr nz, asm_1_3931_n_fl_nm_d		; Hyp.cls 5430
            ld a, (var_hyp_filecall_drive)		; Hyp.cls 5431
            or a		; Hyp.cls 5432
            jr z, asm_1_3931_n_fl_nm_nod		; Hyp.cls 5433
            sub 64		; Hyp.cls 5434
asm_1_3931_n_fl_nm_d:		; Hyp.cls 5435
            add a, 64		; Hyp.cls 5436
            call asm_1_3931_n_fl_pfx             ; "B:", or B's path (UniDOS: "IDE:GAMES/") [5437]
asm_1_3931_n_fl_nm_nod:		; Hyp.cls 5438
            ld b, 11		; Hyp.cls 5439
asm_1_3931_n_fl_nm_lp:		; Hyp.cls 5440
            inc hl		; Hyp.cls 5441
            ld a, b		; Hyp.cls 5442
            cp 3		; Hyp.cls 5443
            jr nz, asm_1_3931_n_fl_nm_c		; Hyp.cls 5444
            ld a, '.'		; Hyp.cls 5445
            ld (de), a		; Hyp.cls 5446
            inc de		; Hyp.cls 5447
asm_1_3931_n_fl_nm_c:		; Hyp.cls 5448
            call asm_1_3931_n_fl_peek		; Hyp.cls 5449
            and #7F		; Hyp.cls 5450
            cp ' ' + 1		; Hyp.cls 5451
            jr c, asm_1_3931_n_fl_nm_sk		; Hyp.cls 5452
            ld (de), a		; Hyp.cls 5453
            inc de		; Hyp.cls 5454
asm_1_3931_n_fl_nm_sk:		; Hyp.cls 5455
            djnz asm_1_3931_n_fl_nm_lp		; Hyp.cls 5456
            ex de, hl		; Hyp.cls 5457
            ld de, asm_1_3931_n_fl_name_s + 1		; Hyp.cls 5458
            or a		; Hyp.cls 5459
            sbc hl, de		; Hyp.cls 5460
            ld a, l		; Hyp.cls 5461
            ld (asm_1_3931_n_fl_name_s), a		; Hyp.cls 5462
            ret		; Hyp.cls 5463
asm_1_3931_n_fl_ok:		; Hyp.cls 5464
            xor a		; Hyp.cls 5465
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 5466
asm_1_3931_n_fp_done:                            ; back to FileCall in main RAM (fp_done) [5467]
            ld sp, (asm_1_3931_n_fp_sp)		; Hyp.cls 5468
            ret		; Hyp.cls 5469
asm_1_3931_n_fl_era:     db "ER", "A" + #80		; Hyp.cls 5470
asm_1_3931_n_fl_rencmd:  db "RE", "N" + #80		; Hyp.cls 5471
asm_1_3931_n_fl_par2:    dw asm_1_3931_n_fl_desc, asm_1_3931_n_fl_desc2		; Hyp.cls 5472
asm_1_3931_n_fl_desc2:   db 0		; Hyp.cls 5473
            dw 0		; Hyp.cls 5474
asm_1_3931_n_fl_dfl:     db 0                    ; fl_name: the drive for an FCB whose own is 0 (rename) [5475]
asm_1_3931_n_fl_par:     dw asm_1_3931_n_fl_desc		; Hyp.cls 5476
asm_1_3931_n_fl_desc:    db 0		; Hyp.cls 5477
            dw 0		; Hyp.cls 5478
asm_1_3931_n_fl_n:       db 128                  ; bytes fl_rdrec reads [5479]
asm_1_3931_n_fl_cnt:     dw 0		; Hyp.cls 5480
asm_1_3931_n_fl_at:      dw 0		; Hyp.cls 5481
asm_1_3931_n_fl_infcb:   dw 0		; Hyp.cls 5482
            db 0                    ; (1: fl_infcb the open's - fl_is) [5483]
asm_1_3931_n_fl_inrec:   dw 0		; Hyp.cls 5484
asm_1_3931_n_fl_want:    dw 0		; Hyp.cls 5485
asm_1_3931_n_fl_outfcb:  dw 0		; Hyp.cls 5486
            db 0		; Hyp.cls 5487
asm_1_3931_n_fl_outrec:  dw 0                    ; the next record written (36) [5488]
asm_1_3931_n_fl_had:     db 0                    ; 35: this slot's read file closed for it [5489]
asm_1_3931_n_fp_sp:      dw 0		; Hyp.cls 5490
; ---- UniDOS: its Ctrl J BIOS command (found once, KL FIND COMMAND) - a drive letter can be a
; path (CD IDE:, CD SD:GAMES ...: any UniDOS device's folder), folders listed (examine). FL_MAP:
; letters A-P, 32 bytes each: the path's length (0 none: the letter itself, "B:"), the path
; ("IDE:GAMES/": a device or logical drive, its folders, the last "/" or ":"). Cleared when
; UniDOS is found, and only set with it: with AMSDOS no letter has a path. Up there with the
; names (48 characters: a path and NAME.EXT), BDOS 132's block, DIR's listing: the FILES.DIR
; cache is #6000-#7BFF (112 entries)
asm_1_3931_n_FL_CMAX:    equ 112                 ; the cache's entries [5498]
asm_1_3931_n_FL_NL:      equ 49                  ; a name: its length, then the characters [5499]
asm_1_3931_n_fl_name_s:  equ #7C00               ; length, then "B:NAME.EXT" (or "IDE:GAMES/NAME.EXT") [5500]
asm_1_3931_n_fl_inname:  equ asm_1_3931_n_fl_name_s + asm_1_3931_n_FL_NL   ; the one being read's (33 going back) [5501]
asm_1_3931_n_fl_new_s:   equ asm_1_3931_n_fl_inname + asm_1_3931_n_FL_NL   ; (23: the new name) [5502]
asm_1_3931_n_FL_UB:      equ #7D00               ; BDOS 132's block (72 bytes) [5503]
asm_1_3931_n_FL_EXK:     equ #7D48               ; the folder DIR lists (its path: length, 31 characters) [5504]
asm_1_3931_n_FL_DATE:    equ #7D68               ; a date examine gives (7), then a name (11) [5505]
asm_1_3931_n_FL_TN:      equ #7D70		; Hyp.cls 5506
asm_1_3931_n_FL_MAP:     equ #7E00		; Hyp.cls 5507
            ASSERT #6000 + asm_1_3931_n_FL_CMAX * 64 <= asm_1_3931_n_fl_name_s, "the search's cache, below the names"		; Hyp.cls 5508
            ASSERT asm_1_3931_n_fl_new_s + asm_1_3931_n_FL_NL <= asm_1_3931_n_FL_UB, "the names, below BDOS 132's block"		; Hyp.cls 5509
            ASSERT (asm_1_3931_n_FL_MAP & 255) = 0, "asm_1_3931_n_FL_MAP: a page's start (asm_1_3931_n_fl_mapa)"		; Hyp.cls 5510
asm_1_3931_n_fl_cjf:     db 0                    ; 0: not looked for yet, 1: UniDOS, 2: none [5511]
asm_1_3931_n_fl_cj:      dw 0                    ; Ctrl J's far address (address, ROM) [5512]
            db 0		; Hyp.cls 5513
asm_1_3931_n_fl_cjn:     db #8A                  ; (its name) [5514]
asm_1_3931_n_fl_exv:     db 0                    ; FL_EXK's listing is the one UniDOS examines now ... [5515]
asm_1_3931_n_fl_exi:     dw 0                    ; ... at this entry next [5516]
asm_1_3931_n_fl_ue:      dw 0		; Hyp.cls 5517
; carry: UniDOS here (the first time: looked for, the paths cleared)
asm_1_3931_n_fl_uni:		; Hyp.cls 5519
    IFDEF NTC_MSXDOS		; Hyp.cls 5520
            scf                     ; zxn: the SD card stands in for UniDOS (paths: FL_MAP) [5521]
            ret		; Hyp.cls 5522
    ELSE		; Hyp.cls 5523
            ld a, (asm_1_3931_n_fl_cjf)		; Hyp.cls 5524
            cp 1		; Hyp.cls 5525
            jr z, asm_1_3931_n_fl_un_y		; Hyp.cls 5526
            or a		; Hyp.cls 5527
            ret nz                  ; (2: none - NC) [5528]
            ld hl, asm_1_3931_n_fl_cjn		; Hyp.cls 5529
            call #BCD4              ; KL FIND COMMAND: C = its ROM, HL = its address [5530]
            di		; Hyp.cls 5531
            ld a, 2		; Hyp.cls 5532
            jr nc, asm_1_3931_n_fl_un_s		; Hyp.cls 5533
            ld (asm_1_3931_n_fl_cj), hl		; Hyp.cls 5534
            ld a, c		; Hyp.cls 5535
            ld (asm_1_3931_n_fl_cj + 2), a		; Hyp.cls 5536
            ld hl, asm_1_3931_n_FL_MAP		; Hyp.cls 5537
            ld de, asm_1_3931_n_FL_MAP + 1		; Hyp.cls 5538
            ld bc, 511		; Hyp.cls 5539
            ld (hl), 0		; Hyp.cls 5540
            ldir		; Hyp.cls 5541
            ld a, 1		; Hyp.cls 5542
asm_1_3931_n_fl_un_s:		; Hyp.cls 5543
            ld (asm_1_3931_n_fl_cjf), a		; Hyp.cls 5544
            jr asm_1_3931_n_fl_uni		; Hyp.cls 5545
asm_1_3931_n_fl_un_y:		; Hyp.cls 5546
            scf		; Hyp.cls 5547
            ret		; Hyp.cls 5548
; Ctrl J command C (the other registers its input; its output back)
asm_1_3931_n_fl_cjc:		; Hyp.cls 5550
            rst #18                 ; (RST 3: a far call) [5551]
            dw asm_1_3931_n_fl_cj		; Hyp.cls 5552
            di		; Hyp.cls 5553
            ret		; Hyp.cls 5554
    ENDIF		; Hyp.cls 5555
; A = a drive letter: HL = its FL_MAP entry, A = its path's length (Z: none). Carry: not A-P,
; or no UniDOS (no paths). A, HL only
asm_1_3931_n_fl_mapa:		; Hyp.cls 5558
            sub 'A'		; Hyp.cls 5559
            cp 16		; Hyp.cls 5560
            ccf		; Hyp.cls 5561
            ret c		; Hyp.cls 5562
            ld l, a		; Hyp.cls 5563
            ld a, (asm_1_3931_n_fl_cjf)		; Hyp.cls 5564
            cp 1		; Hyp.cls 5565
            scf		; Hyp.cls 5566
            ret nz		; Hyp.cls 5567
            ld h, 0		; Hyp.cls 5568
            add hl, hl		; Hyp.cls 5569
            add hl, hl		; Hyp.cls 5570
            add hl, hl		; Hyp.cls 5571
            add hl, hl		; Hyp.cls 5572
            add hl, hl		; Hyp.cls 5573
            ld a, h		; Hyp.cls 5574
            add a, asm_1_3931_n_FL_MAP / 256		; Hyp.cls 5575
            ld h, a		; Hyp.cls 5576
            ld a, (hl)		; Hyp.cls 5577
            or a		; Hyp.cls 5578
            ret		; Hyp.cls 5579
; A = a drive letter: "B:" at DE, or its path - DE past it (BC, HL kept)
asm_1_3931_n_fl_pfx:		; Hyp.cls 5581
            push af		; Hyp.cls 5582
            call asm_1_3931_n_fl_pfxm		; Hyp.cls 5583
            jr nz, asm_1_3931_n_fl_px_d		; Hyp.cls 5584
            pop af		; Hyp.cls 5585
            ld (de), a		; Hyp.cls 5586
            inc de		; Hyp.cls 5587
            ld a, ':'		; Hyp.cls 5588
            ld (de), a		; Hyp.cls 5589
            inc de		; Hyp.cls 5590
            ret		; Hyp.cls 5591
asm_1_3931_n_fl_px_d:		; Hyp.cls 5592
            pop af		; Hyp.cls 5593
            ret		; Hyp.cls 5594
; ... its path only, if it has one (NZ; Z: none, nothing put)
asm_1_3931_n_fl_pfxm:		; Hyp.cls 5596
            push hl		; Hyp.cls 5597
            call asm_1_3931_n_fl_mapa		; Hyp.cls 5598
            jr c, asm_1_3931_n_fl_pm_no		; Hyp.cls 5599
            jr z, asm_1_3931_n_fl_pm_no		; Hyp.cls 5600
            push bc		; Hyp.cls 5601
            ld c, a		; Hyp.cls 5602
            ld b, 0		; Hyp.cls 5603
            inc hl		; Hyp.cls 5604
            ldir		; Hyp.cls 5605
            pop bc		; Hyp.cls 5606
            or a		; Hyp.cls 5607
            jr asm_1_3931_n_fl_pm_r		; Hyp.cls 5608
asm_1_3931_n_fl_pm_no:		; Hyp.cls 5609
            xor a		; Hyp.cls 5610
asm_1_3931_n_fl_pm_r:		; Hyp.cls 5611
    IFDEF NTC_MSXDOS		; Hyp.cls 5612
            ld (asm_1_3931_n_fl_sdf), a          ; (zxn: a path put = the SD card's file) [5613]
    ENDIF		; Hyp.cls 5614
            pop hl		; Hyp.cls 5615
            ret		; Hyp.cls 5616
    IFDEF NTC_MSXDOS		; Hyp.cls 5617
asm_1_3931_n_fl_sdf:     db 0		; Hyp.cls 5618
    ENDIF		; Hyp.cls 5619
asm_1_3931_n_fl_nlen:                            ; fl_name_s's length: its characters end at DE [5620]
            ld hl, -(asm_1_3931_n_fl_name_s + 1)		; Hyp.cls 5621
            add hl, de		; Hyp.cls 5622
            ld a, l		; Hyp.cls 5623
            ld (asm_1_3931_n_fl_name_s), a		; Hyp.cls 5624
            ret		; Hyp.cls 5625
; the folder whose path is at fl_name_s + 1 to DE (fl_exdir2: fl_name_s, its length set)
; examined (Ctrl J 12): Z its listing ready (examine next: Ctrl J 13), NZ no UniDOS, a drive
; it can't examine (AMSDOS's floppies), not a folder
    IFNDEF NTC_MSXDOS		; Hyp.cls 5629
asm_1_3931_n_fl_exdir:		; Hyp.cls 5630
            call asm_1_3931_n_fl_nlen		; Hyp.cls 5631
asm_1_3931_n_fl_exdir2:		; Hyp.cls 5632
            call asm_1_3931_n_fl_uni		; Hyp.cls 5633
            jr nc, asm_1_3931_n_fl_ed_no		; Hyp.cls 5634
            xor a		; Hyp.cls 5635
            ld (asm_1_3931_n_fl_exv), a		; Hyp.cls 5636
            ld hl, asm_1_3931_n_fl_name_s		; Hyp.cls 5637
            ld b, (hl)		; Hyp.cls 5638
            inc hl		; Hyp.cls 5639
            ld ix, asm_1_3931_n_FL_DATE		; Hyp.cls 5640
            ld c, 12		; Hyp.cls 5641
            call asm_1_3931_n_fl_cjc		; Hyp.cls 5642
            ret c		; Hyp.cls 5643
asm_1_3931_n_fl_ed_no:		; Hyp.cls 5644
            ld a, 254               ; (254: no UniDOS, or a drive it can't examine) [5645]
            or a		; Hyp.cls 5646
            ret		; Hyp.cls 5647
    ENDIF		; Hyp.cls 5648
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
asm_1_3931_n_fl_unicall:		; Hyp.cls 5672
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5673
            ld de, asm_1_3931_n_FL_UB		; Hyp.cls 5674
            ld b, 72		; Hyp.cls 5675
asm_1_3931_n_fl_uc_in:		; Hyp.cls 5676
            call asm_1_3931_n_fl_peek		; Hyp.cls 5677
            ld (de), a		; Hyp.cls 5678
            inc hl		; Hyp.cls 5679
            inc de		; Hyp.cls 5680
            djnz asm_1_3931_n_fl_uc_in		; Hyp.cls 5681
            ld a, (asm_1_3931_n_FL_UB)		; Hyp.cls 5682
            sub #C0		; Hyp.cls 5683
            cp 9		; Hyp.cls 5684
            jp nc, asm_1_3931_n_fp_done          ; (CP/M's 30) [5685]
            ld (asm_1_3931_n_FL_UB), a		; Hyp.cls 5686
    IFDEF NTC_MSXDOS		; Hyp.cls 5687
            jp sd_h_uc              ; zxn: the SD card's folders [5688]
    ELSE		; Hyp.cls 5689
            call asm_1_3931_n_fl_uni		; Hyp.cls 5690
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 5691
            ld a, (asm_1_3931_n_FL_UB)		; Hyp.cls 5692
            or a		; Hyp.cls 5693
            jp z, asm_1_3931_n_fl_ok		; Hyp.cls 5694
            dec a		; Hyp.cls 5695
            jp z, asm_1_3931_n_fl_uc_get		; Hyp.cls 5696
            dec a		; Hyp.cls 5697
            jp z, asm_1_3931_n_fl_uc_set		; Hyp.cls 5698
            dec a		; Hyp.cls 5699
            jp z, asm_1_3931_n_fl_uc_dev		; Hyp.cls 5700
            dec a		; Hyp.cls 5701
            jp z, asm_1_3931_n_fl_uc_inf		; Hyp.cls 5702
            dec a		; Hyp.cls 5703
            jp z, asm_1_3931_n_fl_uc_dir		; Hyp.cls 5704
            dec a		; Hyp.cls 5705
            jr z, asm_1_3931_n_fl_uc_md		; Hyp.cls 5706
            cp 2		; Hyp.cls 5707
            jr z, asm_1_3931_n_fl_uc_yes		; Hyp.cls 5708
            ld a, (var_hyp_fin)           ; 7: the header of the file this slot reads (the disc ROM's, [5709]
            ld hl, asm_1_3931_n_fl_slot          ; from CAS IN OPEN: 69 bytes) to Byte(2) [5710]
            cp (hl)		; Hyp.cls 5711
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 5712
            ld hl, (asm_1_3931_n_fl_hdr)		; Hyp.cls 5713
            ld de, asm_1_3931_n_FL_UB + 2		; Hyp.cls 5714
            ld bc, 69		; Hyp.cls 5715
            ldir		; Hyp.cls 5716
            xor a		; Hyp.cls 5717
            ld b, 71		; Hyp.cls 5718
            jp asm_1_3931_n_fl_uc_back		; Hyp.cls 5719
    ENDIF		; Hyp.cls 5720
asm_1_3931_n_fl_hdr:     dw 0		; Hyp.cls 5721
    IFNDEF NTC_MSXDOS		; Hyp.cls 5722
asm_1_3931_n_fl_uc_yes:                          ; 8: the next delete (19) may take a folder (RMDIR's) [5723]
            ld a, 1		; Hyp.cls 5724
            ld (asm_1_3931_n_fl_yes), a		; Hyp.cls 5725
            jp asm_1_3931_n_fl_ok		; Hyp.cls 5726
    ENDIF		; Hyp.cls 5727
asm_1_3931_n_fl_yes:     db 0		; Hyp.cls 5728
    IFNDEF NTC_MSXDOS		; Hyp.cls 5729
asm_1_3931_n_fl_uc_md:                           ; 6: a folder made (CAS OUT OPEN, the path ending "/") [5730]
            ld a, (var_hyp_fout)		; Hyp.cls 5731
            or a		; Hyp.cls 5732
            jp nz, asm_1_3931_n_fp_done		; Hyp.cls 5733
            ld hl, asm_1_3931_n_FL_UB + 2		; Hyp.cls 5734
            ld a, (hl)		; Hyp.cls 5735
            or a		; Hyp.cls 5736
            jp z, asm_1_3931_n_fp_done		; Hyp.cls 5737
            ld b, a		; Hyp.cls 5738
            inc hl		; Hyp.cls 5739
            ld de, #4800		; Hyp.cls 5740
            call #BC8C              ; CAS OUT OPEN [5741]
            di		; Hyp.cls 5742
            jr nc, asm_1_3931_n_fl_md_nc		; Hyp.cls 5743
            call #BC92              ; (a file: CAS OUT ABANDON - not made) [5744]
            di		; Hyp.cls 5745
            ld a, 1		; Hyp.cls 5746
            jr asm_1_3931_n_fl_md_r		; Hyp.cls 5747
asm_1_3931_n_fl_md_nc:		; Hyp.cls 5748
            and #7F		; Hyp.cls 5749
            cp #17                  ; (DSK_ERR_DIRECTORY_FOUND: made) [5750]
            jp z, asm_1_3931_n_fl_ok		; Hyp.cls 5751
            or a		; Hyp.cls 5752
            jr nz, asm_1_3931_n_fl_md_r		; Hyp.cls 5753
            inc a		; Hyp.cls 5754
asm_1_3931_n_fl_md_r:		; Hyp.cls 5755
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 5756
            jp asm_1_3931_n_fp_done		; Hyp.cls 5757
    ENDIF		; Hyp.cls 5758
asm_1_3931_n_fl_uc_back:                         ; A the answer, the block's first B bytes back to the slot [5759]
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 5760
            ld a, (asm_1_3931_n_FL_UB)		; Hyp.cls 5761
            add a, #C0		; Hyp.cls 5762
            ld (asm_1_3931_n_FL_UB), a		; Hyp.cls 5763
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 5764
            ld de, asm_1_3931_n_FL_UB		; Hyp.cls 5765
asm_1_3931_n_fl_uc_out:		; Hyp.cls 5766
            ld a, (de)		; Hyp.cls 5767
            call asm_1_3931_n_fl_poke		; Hyp.cls 5768
            inc hl		; Hyp.cls 5769
            inc de		; Hyp.cls 5770
            djnz asm_1_3931_n_fl_uc_out		; Hyp.cls 5771
            jp asm_1_3931_n_fp_done		; Hyp.cls 5772
asm_1_3931_n_fl_uc_get:		; Hyp.cls 5773
            ld a, (asm_1_3931_n_FL_UB + 1)		; Hyp.cls 5774
            call asm_1_3931_n_fl_mapa		; Hyp.cls 5775
            jp c, asm_1_3931_n_fp_done		; Hyp.cls 5776
            ld de, asm_1_3931_n_FL_UB + 2		; Hyp.cls 5777
            ld c, (hl)		; Hyp.cls 5778
            ld b, 0		; Hyp.cls 5779
            inc bc		; Hyp.cls 5780
            ldir		; Hyp.cls 5781
            xor a		; Hyp.cls 5782
            ld b, 34		; Hyp.cls 5783
            jr asm_1_3931_n_fl_uc_back		; Hyp.cls 5784
    IFNDEF NTC_MSXDOS		; Hyp.cls 5785
asm_1_3931_n_fl_uc_dev:		; Hyp.cls 5786
            ld de, asm_1_3931_n_FL_UB + 2		; Hyp.cls 5787
            ld c, 1		; Hyp.cls 5788
            call asm_1_3931_n_fl_cjc		; Hyp.cls 5789
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 5790
            xor a		; Hyp.cls 5791
            ld b, 66		; Hyp.cls 5792
            jr asm_1_3931_n_fl_uc_back		; Hyp.cls 5793
asm_1_3931_n_fl_uc_inf:		; Hyp.cls 5794
            ld hl, asm_1_3931_n_FL_UB + 2		; Hyp.cls 5795
            ld de, asm_1_3931_n_FL_UB + 8		; Hyp.cls 5796
            ld c, 2		; Hyp.cls 5797
            call asm_1_3931_n_fl_cjc		; Hyp.cls 5798
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 5799
            xor a		; Hyp.cls 5800
            ld b, 72		; Hyp.cls 5801
            jr asm_1_3931_n_fl_uc_back		; Hyp.cls 5802
asm_1_3931_n_fl_uc_set:		; Hyp.cls 5803
            ld a, (asm_1_3931_n_FL_UB + 1)		; Hyp.cls 5804
            call asm_1_3931_n_fl_mapa		; Hyp.cls 5805
            jp c, asm_1_3931_n_fp_done		; Hyp.cls 5806
            ld (asm_1_3931_n_fl_ue), hl		; Hyp.cls 5807
            xor a		; Hyp.cls 5808
            ld (asm_1_3931_n_fl_exv), a		; Hyp.cls 5809
            ld a, (asm_1_3931_n_FL_UB + 2)		; Hyp.cls 5810
            or a		; Hyp.cls 5811
            jr z, asm_1_3931_n_fl_us_put         ; none: the letter itself again [5812]
            cp 32		; Hyp.cls 5813
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 5814
            ld b, a		; Hyp.cls 5815
            ld hl, asm_1_3931_n_FL_UB + 3		; Hyp.cls 5816
asm_1_3931_n_fl_us_up:                           ; capitals [5817]
            ld a, (hl)		; Hyp.cls 5818
            cp 'a'		; Hyp.cls 5819
            jr c, asm_1_3931_n_fl_us_c		; Hyp.cls 5820
            cp 'z' + 1		; Hyp.cls 5821
            jr nc, asm_1_3931_n_fl_us_c		; Hyp.cls 5822
            sub 32		; Hyp.cls 5823
            ld (hl), a		; Hyp.cls 5824
asm_1_3931_n_fl_us_c:		; Hyp.cls 5825
            inc hl		; Hyp.cls 5826
            djnz asm_1_3931_n_fl_us_up		; Hyp.cls 5827
            dec hl		; Hyp.cls 5828
            ld a, (hl)		; Hyp.cls 5829
            cp ':'		; Hyp.cls 5830
            jr z, asm_1_3931_n_fl_us_ex		; Hyp.cls 5831
            cp '/'		; Hyp.cls 5832
            jr z, asm_1_3931_n_fl_us_ex		; Hyp.cls 5833
            ld a, (asm_1_3931_n_FL_UB + 2)		; Hyp.cls 5834
            cp 31		; Hyp.cls 5835
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 5836
            inc a		; Hyp.cls 5837
            ld (asm_1_3931_n_FL_UB + 2), a		; Hyp.cls 5838
            inc hl		; Hyp.cls 5839
            ld (hl), '/'		; Hyp.cls 5840
asm_1_3931_n_fl_us_ex:		; Hyp.cls 5841
            ld a, (hl)              ; (its last character, kept: ':' a device's top) [5842]
            push af		; Hyp.cls 5843
            ld hl, asm_1_3931_n_FL_UB + 2        ; a folder? [5844]
            ld de, asm_1_3931_n_fl_name_s		; Hyp.cls 5845
            ld bc, 32		; Hyp.cls 5846
            ldir		; Hyp.cls 5847
            call asm_1_3931_n_fl_exdir2		; Hyp.cls 5848
            pop bc                  ; (B: the last character - the flags kept) [5849]
            jr z, asm_1_3931_n_fl_us_put		; Hyp.cls 5850
            cp 254		; Hyp.cls 5851
            jr z, asm_1_3931_n_fl_us_put         ; (a floppy AMSDOS runs - DFA:, DFB: - can't be examined: taken) [5852]
            cp 18                   ; a device's top with nothing on it (UniDOS's examine: 18, no [5853]
            jr nz, asm_1_3931_n_fl_us_e18        ; entry - an empty SD: or UMS:): taken, as BASIC takes it [5854]
            ld a, b		; Hyp.cls 5855
            cp ':'		; Hyp.cls 5856
            jr z, asm_1_3931_n_fl_us_put		; Hyp.cls 5857
            ld a, 18		; Hyp.cls 5858
asm_1_3931_n_fl_us_e18:		; Hyp.cls 5859
            or a		; Hyp.cls 5860
            jr nz, asm_1_3931_n_fl_us_err		; Hyp.cls 5861
            inc a		; Hyp.cls 5862
asm_1_3931_n_fl_us_err:		; Hyp.cls 5863
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 5864
            jp asm_1_3931_n_fp_done		; Hyp.cls 5865
asm_1_3931_n_fl_us_put:		; Hyp.cls 5866
            ld hl, asm_1_3931_n_FL_UB + 2		; Hyp.cls 5867
            ld de, (asm_1_3931_n_fl_ue)		; Hyp.cls 5868
            ld bc, 32		; Hyp.cls 5869
            ldir		; Hyp.cls 5870
            jp asm_1_3931_n_fl_ok		; Hyp.cls 5871
asm_1_3931_n_fl_uc_dir:		; Hyp.cls 5872
            ld de, asm_1_3931_n_fl_name_s + 1    ; the folder's path [5873]
            ld a, (asm_1_3931_n_FL_UB + 1)		; Hyp.cls 5874
            or a		; Hyp.cls 5875
            jr z, asm_1_3931_n_fl_ud_p		; Hyp.cls 5876
            call asm_1_3931_n_fl_pfx		; Hyp.cls 5877
            jr asm_1_3931_n_fl_ud_k		; Hyp.cls 5878
asm_1_3931_n_fl_ud_p:		; Hyp.cls 5879
            ld hl, asm_1_3931_n_FL_UB + 28		; Hyp.cls 5880
            ld a, (hl)		; Hyp.cls 5881
            cp 32		; Hyp.cls 5882
            jp nc, asm_1_3931_n_fp_done		; Hyp.cls 5883
            ld c, a		; Hyp.cls 5884
            ld b, 0		; Hyp.cls 5885
            inc hl		; Hyp.cls 5886
            ldir		; Hyp.cls 5887
asm_1_3931_n_fl_ud_k:		; Hyp.cls 5888
            call asm_1_3931_n_fl_nlen		; Hyp.cls 5889
            ld hl, asm_1_3931_n_fl_name_s        ; the same folder, still the one examined, at this entry: [5890]
            ld de, asm_1_3931_n_FL_EXK           ; on from there [5891]
            ld a, (asm_1_3931_n_fl_exv)		; Hyp.cls 5892
            or a		; Hyp.cls 5893
            jr z, asm_1_3931_n_fl_ud_new		; Hyp.cls 5894
            ld a, (hl)		; Hyp.cls 5895
            inc a		; Hyp.cls 5896
            ld b, a		; Hyp.cls 5897
asm_1_3931_n_fl_ud_cmp:		; Hyp.cls 5898
            ld a, (de)		; Hyp.cls 5899
            cp (hl)		; Hyp.cls 5900
            jr nz, asm_1_3931_n_fl_ud_new		; Hyp.cls 5901
            inc hl		; Hyp.cls 5902
            inc de		; Hyp.cls 5903
            djnz asm_1_3931_n_fl_ud_cmp		; Hyp.cls 5904
            ld hl, (asm_1_3931_n_fl_exi)		; Hyp.cls 5905
            ld de, (asm_1_3931_n_FL_UB + 2)		; Hyp.cls 5906
            or a		; Hyp.cls 5907
            sbc hl, de		; Hyp.cls 5908
            jr z, asm_1_3931_n_fl_ud_next		; Hyp.cls 5909
asm_1_3931_n_fl_ud_new:		; Hyp.cls 5910
            ld hl, asm_1_3931_n_fl_name_s		; Hyp.cls 5911
            ld de, asm_1_3931_n_FL_EXK		; Hyp.cls 5912
            ld bc, 32		; Hyp.cls 5913
            ldir		; Hyp.cls 5914
            call asm_1_3931_n_fl_exdir2		; Hyp.cls 5915
            jr z, asm_1_3931_n_fl_ud_ok		; Hyp.cls 5916
            or a		; Hyp.cls 5917
            jr nz, asm_1_3931_n_fl_us_err		; Hyp.cls 5918
            inc a		; Hyp.cls 5919
            jr asm_1_3931_n_fl_us_err		; Hyp.cls 5920
asm_1_3931_n_fl_ud_ok:		; Hyp.cls 5921
            ld hl, 0		; Hyp.cls 5922
            ld (asm_1_3931_n_fl_exi), hl		; Hyp.cls 5923
            ld a, 1		; Hyp.cls 5924
            ld (asm_1_3931_n_fl_exv), a		; Hyp.cls 5925
asm_1_3931_n_fl_ud_skip:                         ; on to entry Word(2) [5926]
            ld hl, (asm_1_3931_n_fl_exi)		; Hyp.cls 5927
            ld de, (asm_1_3931_n_FL_UB + 2)		; Hyp.cls 5928
            or a		; Hyp.cls 5929
            sbc hl, de		; Hyp.cls 5930
            jr z, asm_1_3931_n_fl_ud_next		; Hyp.cls 5931
            ld hl, asm_1_3931_n_FL_TN		; Hyp.cls 5932
            ld ix, asm_1_3931_n_FL_DATE		; Hyp.cls 5933
            ld c, 13		; Hyp.cls 5934
            call asm_1_3931_n_fl_cjc		; Hyp.cls 5935
            jr nc, asm_1_3931_n_fl_ud_end		; Hyp.cls 5936
            jr nz, asm_1_3931_n_fl_ud_end		; Hyp.cls 5937
            ld hl, (asm_1_3931_n_fl_exi)		; Hyp.cls 5938
            inc hl		; Hyp.cls 5939
            ld (asm_1_3931_n_fl_exi), hl		; Hyp.cls 5940
            jr asm_1_3931_n_fl_ud_skip		; Hyp.cls 5941
asm_1_3931_n_fl_ud_next:		; Hyp.cls 5942
            ld hl, asm_1_3931_n_FL_UB + 16		; Hyp.cls 5943
            ld ix, asm_1_3931_n_FL_UB + 9		; Hyp.cls 5944
            ld c, 13		; Hyp.cls 5945
            call asm_1_3931_n_fl_cjc		; Hyp.cls 5946
            jr nc, asm_1_3931_n_fl_ud_end		; Hyp.cls 5947
            jr nz, asm_1_3931_n_fl_ud_end		; Hyp.cls 5948
            ld (asm_1_3931_n_FL_UB + 4), a		; Hyp.cls 5949
            ld (asm_1_3931_n_FL_UB + 5), de		; Hyp.cls 5950
            ld (asm_1_3931_n_FL_UB + 7), bc		; Hyp.cls 5951
            ld hl, (asm_1_3931_n_fl_exi)		; Hyp.cls 5952
            inc hl		; Hyp.cls 5953
            ld (asm_1_3931_n_fl_exi), hl		; Hyp.cls 5954
            xor a		; Hyp.cls 5955
            ld b, 28		; Hyp.cls 5956
            jp asm_1_3931_n_fl_uc_back		; Hyp.cls 5957
asm_1_3931_n_fl_ud_end:		; Hyp.cls 5958
            xor a		; Hyp.cls 5959
            ld (asm_1_3931_n_fl_exv), a		; Hyp.cls 5960
            inc a		; Hyp.cls 5961
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 5962
            jp asm_1_3931_n_fp_done		; Hyp.cls 5963
    ENDIF		; Hyp.cls 5964
asm_1_3931_n_fp_end:		; Hyp.cls 5965
            ASSERT asm_1_3931_n_fp_end <= #6000, "FileCall's page code: below the search's cache (#6000)"		; Hyp.cls 5966
; ---- the service page's code (window data from #6000, copied there by FileCall 99)
            ds #6000 - $		; Hyp.cls 6186
asm_1_6070_n_sv_go:		; Hyp.cls 6187
            ld (asm_1_6070_n_sv_sp), sp		; Hyp.cls 6188
            ld hl, (var_hyp_svc_p)            ; p 0: slot t's claims freed (Main's FilesShut) [6189]
            ld a, h		; Hyp.cls 6190
            or l		; Hyp.cls 6191
            jp z, asm_1_6070_n_sv_cfree		; Hyp.cls 6192
            ld hl, (var_hyp_svc_p)            ; the request (16 bytes) from the slot [6193]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 6194
            call asm_1_6070_n_sv_sw		; Hyp.cls 6195
            push bc		; Hyp.cls 6196
            pop ix		; Hyp.cls 6197
            ld iy, (var_hyp_svp)		; Hyp.cls 6198
            ld de, asm_1_6070_n_sv_blk		; Hyp.cls 6199
            ld a, 16		; Hyp.cls 6200
            call asm_1_6070_n_sv_dx		; Hyp.cls 6201
            ld hl, (asm_1_6070_n_sv_blk + 8)     ; how many: 2K at most [6202]
            bit 7, h		; Hyp.cls 6203
            jr nz, asm_1_6070_n_sv_n2		; Hyp.cls 6204
            ld de, 2049		; Hyp.cls 6205
            or a		; Hyp.cls 6206
            sbc hl, de		; Hyp.cls 6207
            add hl, de		; Hyp.cls 6208
            jr c, asm_1_6070_n_sv_n1		; Hyp.cls 6209
asm_1_6070_n_sv_n2:		; Hyp.cls 6210
            ld hl, 2048		; Hyp.cls 6211
asm_1_6070_n_sv_n1:		; Hyp.cls 6212
            ld (asm_1_6070_n_sv_n), hl		; Hyp.cls 6213
            xor a		; Hyp.cls 6214
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 6215
            ld a, 2                 ; (the copies to the slot: its bank) [6216]
            ld (asm_1_6070_n_sv_dk), a		; Hyp.cls 6217
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6218
            ld (asm_1_6070_n_sv_ds), hl		; Hyp.cls 6219
            ld hl, (asm_1_6070_n_sv_blk + 6)		; Hyp.cls 6220
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6221
            ld a, (asm_1_6070_n_sv_blk)		; Hyp.cls 6222
            cp 10		; Hyp.cls 6223
            jp z, asm_1_6070_n_sv_mem		; Hyp.cls 6224
            cp 11		; Hyp.cls 6225
            jp z, asm_1_6070_n_sv_ptr		; Hyp.cls 6226
            cp 13		; Hyp.cls 6227
            jp z, asm_1_6070_n_sv_store		; Hyp.cls 6228
            cp 14		; Hyp.cls 6229
            jp z, asm_1_6070_n_sv_store		; Hyp.cls 6230
            cp 15		; Hyp.cls 6231
            jp z, asm_1_6070_n_sv_tab		; Hyp.cls 6232
            cp 16		; Hyp.cls 6233
            jp c, asm_1_6070_n_sv_err		; Hyp.cls 6234
            cp 20		; Hyp.cls 6235
            jp c, asm_1_6070_n_sv_claim		; Hyp.cls 6236
            cp 28		; Hyp.cls 6237
            jp c, asm_1_6070_n_sv_net		; Hyp.cls 6238
            cp 34		; Hyp.cls 6239
            jp c, asm_1_6070_n_sv_port		; Hyp.cls 6240
            jp z, asm_1_6070_n_pt_list		; Hyp.cls 6241
asm_1_6070_n_sv_err:		; Hyp.cls 6242
            ld sp, (asm_1_6070_n_sv_sp)		; Hyp.cls 6243
            ld a, 255		; Hyp.cls 6244
            ret		; Hyp.cls 6245
asm_1_6070_n_sv_ok:		; Hyp.cls 6246
            ld sp, (asm_1_6070_n_sv_sp)		; Hyp.cls 6247
            xor a		; Hyp.cls 6248
            ret		; Hyp.cls 6249
; 10: memory
asm_1_6070_n_sv_mem:		; Hyp.cls 6251
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 6252
            cp 4		; Hyp.cls 6253
            jr z, asm_1_6070_n_sv_m4             ; 4: the caller's Word(6) into slot Word(2) at Word(4) [6254]
            ld hl, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 6255
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 6256
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 6257
            or a		; Hyp.cls 6258
            jr nz, asm_1_6070_n_sv_m1		; Hyp.cls 6259
            ld de, (mem_count)      ; 0: a page (below Pages) [6260]
            push hl		; Hyp.cls 6261
            or a		; Hyp.cls 6262
            sbc hl, de		; Hyp.cls 6263
            pop hl		; Hyp.cls 6264
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 6265
            call asm_1_6070_n_sv_pgset		; Hyp.cls 6266
            ld (asm_1_6070_n_sv_ss), bc		; Hyp.cls 6267
            ld a, 1		; Hyp.cls 6268
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 6269
            jr asm_1_6070_n_sv_mgo		; Hyp.cls 6270
asm_1_6070_n_sv_m1:		; Hyp.cls 6271
            dec a		; Hyp.cls 6272
            jr nz, asm_1_6070_n_sv_m2		; Hyp.cls 6273
            ld (asm_1_6070_n_sv_ss), hl          ; 1: a ROM [6274]
            ld a, 1		; Hyp.cls 6275
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 6276
            ld a, 3		; Hyp.cls 6277
            jr asm_1_6070_n_sv_mgo1		; Hyp.cls 6278
asm_1_6070_n_sv_m2:		; Hyp.cls 6279
            dec a		; Hyp.cls 6280
            jr nz, asm_1_6070_n_sv_m3		; Hyp.cls 6281
            ld a, 4                 ; 2: main RAM [6282]
            jr asm_1_6070_n_sv_mgo1		; Hyp.cls 6283
asm_1_6070_n_sv_m3:		; Hyp.cls 6284
            dec a		; Hyp.cls 6285
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 6286
            call asm_1_6070_n_sv_slot            ; 3: a slot's memory (one in use) [6287]
            jp z, asm_1_6070_n_sv_err		; Hyp.cls 6288
            ld (asm_1_6070_n_sv_ss), de		; Hyp.cls 6289
            ld a, 2		; Hyp.cls 6290
            jr asm_1_6070_n_sv_mgo1		; Hyp.cls 6291
asm_1_6070_n_sv_mgo:		; Hyp.cls 6292
            ld a, 1		; Hyp.cls 6293
asm_1_6070_n_sv_mgo1:		; Hyp.cls 6294
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 6295
            call asm_1_6070_n_sv_copy		; Hyp.cls 6296
            jr asm_1_6070_n_sv_ok		; Hyp.cls 6297
; 10 Byte(1) 4: the caller's own Word(6) written into slot Word(2) at Word(4), Word(8) bytes
asm_1_6070_n_sv_m4:		; Hyp.cls 6299
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 6300
            call asm_1_6070_n_sv_slot            ; the target slot (one in use): DE its RAM setting [6301]
            jp z, asm_1_6070_n_sv_err		; Hyp.cls 6302
            ld (asm_1_6070_n_sv_ds), de          ; dest: that slot's bank, at Word(4) [6303]
            ld a, 2		; Hyp.cls 6304
            ld (asm_1_6070_n_sv_dk), a		; Hyp.cls 6305
            ld hl, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 6306
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6307
            ld hl, (var_hyp_svc_setting)      ; source: the caller's bank, at Word(6) [6308]
            ld (asm_1_6070_n_sv_ss), hl		; Hyp.cls 6309
            ld a, 2		; Hyp.cls 6310
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 6311
            ld hl, (asm_1_6070_n_sv_blk + 6)		; Hyp.cls 6312
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 6313
            xor a		; Hyp.cls 6314
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 6315
            call asm_1_6070_n_sv_copy		; Hyp.cls 6316
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6317
; HL = a slot number: Z when it isn't one in use, else DE = its RAM setting
asm_1_6070_n_sv_slot:		; Hyp.cls 6319
            ld a, h		; Hyp.cls 6320
            or a		; Hyp.cls 6321
            jr nz, asm_1_6070_n_sv_sl0		; Hyp.cls 6322
            or l		; Hyp.cls 6323
            ret z		; Hyp.cls 6324
            ld de, (var_hyp_svns)		; Hyp.cls 6325
            ld a, (de)		; Hyp.cls 6326
            cp l		; Hyp.cls 6327
            jr c, asm_1_6070_n_sv_sl0		; Hyp.cls 6328
            add hl, hl		; Hyp.cls 6329
            push hl		; Hyp.cls 6330
            ld de, (var_hyp_svst)		; Hyp.cls 6331
            add hl, de		; Hyp.cls 6332
            ld a, (hl)		; Hyp.cls 6333
            pop hl		; Hyp.cls 6334
            or a		; Hyp.cls 6335
            ret z		; Hyp.cls 6336
            ld de, (var_hyp_svsg)		; Hyp.cls 6337
            add hl, de		; Hyp.cls 6338
            ld e, (hl)		; Hyp.cls 6339
            inc hl		; Hyp.cls 6340
            ld d, (hl)		; Hyp.cls 6341
            or 1                    ; (NZ) [6342]
            ret		; Hyp.cls 6343
asm_1_6070_n_sv_sl0:		; Hyp.cls 6344
            xor a		; Hyp.cls 6345
            ret		; Hyp.cls 6346
; 13 / 14: a 2K block of the store (13 from the slot, 14 to it) - Byte(1) 1: from Word(4) bytes into
; the block (any part of its 16K page, not past the page's end: Pluto's KEYMAN reads a key a byte at a time)
asm_1_6070_n_sv_store:		; Hyp.cls 6349
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 6350
            ld a, h		; Hyp.cls 6351
            or a		; Hyp.cls 6352
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 6353
            ld a, l		; Hyp.cls 6354
            and 7		; Hyp.cls 6355
            add a, a		; Hyp.cls 6356
            add a, a		; Hyp.cls 6357
            add a, a		; Hyp.cls 6358
            ld (asm_1_6070_n_sv_sa + 1), a       ; the block's place in its page [6359]
            xor a		; Hyp.cls 6360
            ld (asm_1_6070_n_sv_sa), a		; Hyp.cls 6361
            srl l		; Hyp.cls 6362
            srl l		; Hyp.cls 6363
            srl l		; Hyp.cls 6364
            ld a, (asm_1_6070_n_sv_blk + 1)      ; Byte(1) 1: Word(4) bytes on from the block's start (its page's end the limit) [6365]
            or a		; Hyp.cls 6366
            jr z, asm_1_6070_n_sv_sto0		; Hyp.cls 6367
            ld a, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 6368
            ld (asm_1_6070_n_sv_sa), a		; Hyp.cls 6369
            ld a, (asm_1_6070_n_sv_blk + 5)		; Hyp.cls 6370
            ld b, a		; Hyp.cls 6371
            ld a, (asm_1_6070_n_sv_sa + 1)		; Hyp.cls 6372
            add a, b		; Hyp.cls 6373
            and #3F		; Hyp.cls 6374
            ld (asm_1_6070_n_sv_sa + 1), a		; Hyp.cls 6375
asm_1_6070_n_sv_sto0:		; Hyp.cls 6376
            ld h, #FF               ; its page: the slot's byte at #FF00 + block / 8 [6377]
            ld de, (var_hyp_svc_setting)		; Hyp.cls 6378
            call asm_1_6070_n_sv_sw		; Hyp.cls 6379
            push bc		; Hyp.cls 6380
            pop ix		; Hyp.cls 6381
            ld iy, (var_hyp_svp)		; Hyp.cls 6382
            ld de, asm_1_6070_n_sv_tmp		; Hyp.cls 6383
            ld a, 1		; Hyp.cls 6384
            call asm_1_6070_n_sv_dx		; Hyp.cls 6385
            ld a, (asm_1_6070_n_sv_tmp)		; Hyp.cls 6386
            or a		; Hyp.cls 6387
            jp z, asm_1_6070_n_sv_err		; Hyp.cls 6388
            ld l, a		; Hyp.cls 6389
            ld h, 0		; Hyp.cls 6390
            call asm_1_6070_n_sv_pgset		; Hyp.cls 6391
            ld (asm_1_6070_n_sv_ss), bc		; Hyp.cls 6392
            ld a, 1		; Hyp.cls 6393
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 6394
            ld a, (asm_1_6070_n_sv_blk)		; Hyp.cls 6395
            cp 14		; Hyp.cls 6396
            jr z, asm_1_6070_n_sv_st1		; Hyp.cls 6397
            ld hl, (asm_1_6070_n_sv_sa)          ; 13: the slot to the page [6398]
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6399
            ld hl, (asm_1_6070_n_sv_ss)		; Hyp.cls 6400
            ld (asm_1_6070_n_sv_ds), hl		; Hyp.cls 6401
            ld a, 1		; Hyp.cls 6402
            ld (asm_1_6070_n_sv_dk), a		; Hyp.cls 6403
            ld hl, (asm_1_6070_n_sv_blk + 6)		; Hyp.cls 6404
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 6405
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 6406
            ld (asm_1_6070_n_sv_ss), hl		; Hyp.cls 6407
            ld a, 2		; Hyp.cls 6408
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 6409
asm_1_6070_n_sv_st1:		; Hyp.cls 6410
            call asm_1_6070_n_sv_copy		; Hyp.cls 6411
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6412
; 11: the pointer, while the slot is in front
asm_1_6070_n_sv_ptr:		; Hyp.cls 6414
            ld hl, (var_hyp_svfr)		; Hyp.cls 6415
            ld a, (hl)		; Hyp.cls 6416
            ld hl, var_hyp_svc_t		; Hyp.cls 6417
            cp (hl)		; Hyp.cls 6418
            jp nz, asm_1_6070_n_sv_ok		; Hyp.cls 6419
            ld a, (var_hyp_pon)		; Hyp.cls 6420
            or a		; Hyp.cls 6421
            call nz, asm_1_6070_n_pt_xor		; Hyp.cls 6422
            xor a		; Hyp.cls 6423
            ld (var_hyp_pon), a		; Hyp.cls 6424
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 6425
            or a		; Hyp.cls 6426
            jp z, asm_1_6070_n_sv_ok		; Hyp.cls 6427
            ld a, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 6428
            ld hl, var_hyp_scc		; Hyp.cls 6429
            cp (hl)		; Hyp.cls 6430
            jp nc, asm_1_6070_n_sv_ok            ; (off the screen: none) [6431]
            ld (var_hyp_pox), a		; Hyp.cls 6432
            ld a, (asm_1_6070_n_sv_blk + 3)		; Hyp.cls 6433
            ld (var_hyp_poy), a		; Hyp.cls 6434
            call asm_1_6070_n_pt_xor		; Hyp.cls 6435
            ld a, 1		; Hyp.cls 6436
            ld (var_hyp_pon), a		; Hyp.cls 6437
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6438
asm_1_6070_n_pt_xor:                             ; the checkerboard XORed at pox, poy (the screen is main RAM) [6439]
            ld a, (var_hyp_poy)		; Hyp.cls 6440
            ld e, a		; Hyp.cls 6441
            ld d, 0		; Hyp.cls 6442
            ld hl, 0		; Hyp.cls 6443
            ld a, (var_hyp_scc)		; Hyp.cls 6444
            ld b, 8		; Hyp.cls 6445
asm_1_6070_n_pt_mul:		; Hyp.cls 6446
            add hl, hl		; Hyp.cls 6447
            rlca		; Hyp.cls 6448
            jr nc, asm_1_6070_n_pt_mn		; Hyp.cls 6449
            add hl, de		; Hyp.cls 6450
asm_1_6070_n_pt_mn:		; Hyp.cls 6451
            djnz asm_1_6070_n_pt_mul		; Hyp.cls 6452
            ld a, (var_hyp_pox)		; Hyp.cls 6453
            ld e, a		; Hyp.cls 6454
            add hl, de		; Hyp.cls 6455
            ld de, (var_hyp_sco)		; Hyp.cls 6456
            add hl, de		; Hyp.cls 6457
            ld a, h		; Hyp.cls 6458
            and #07		; Hyp.cls 6459
            or #C0		; Hyp.cls 6460
            ld h, a		; Hyp.cls 6461
            ld b, 4		; Hyp.cls 6462
asm_1_6070_n_pt_ln:		; Hyp.cls 6463
            ld a, (hl)		; Hyp.cls 6464
            xor #AA		; Hyp.cls 6465
            ld (hl), a		; Hyp.cls 6466
            ld a, h		; Hyp.cls 6467
            add a, 8		; Hyp.cls 6468
            ld h, a		; Hyp.cls 6469
            ld a, (hl)		; Hyp.cls 6470
            xor #55		; Hyp.cls 6471
            ld (hl), a		; Hyp.cls 6472
            ld a, h		; Hyp.cls 6473
            add a, 8		; Hyp.cls 6474
            ld h, a		; Hyp.cls 6475
            djnz asm_1_6070_n_pt_ln		; Hyp.cls 6476
            ret		; Hyp.cls 6477
; 15: a table
asm_1_6070_n_sv_tab:		; Hyp.cls 6479
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 6480
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6481
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 6482
            or a		; Hyp.cls 6483
            jr z, asm_1_6070_n_sv_t0		; Hyp.cls 6484
            dec a		; Hyp.cls 6485
            jp z, asm_1_6070_n_sv_t1		; Hyp.cls 6486
            dec a		; Hyp.cls 6487
            jp z, asm_1_6070_n_sv_t2		; Hyp.cls 6488
            dec a		; Hyp.cls 6489
            jp z, asm_1_6070_n_sv_t3		; Hyp.cls 6490
            dec a		; Hyp.cls 6491
            jp z, asm_1_6070_n_sv_t4		; Hyp.cls 6492
            jp asm_1_6070_n_sv_err		; Hyp.cls 6493
; 4: the claims - CL_N records of 10 bytes: the slot holding it (0: a free record), the unit,
; the name (8 characters, spaces after it)
asm_1_6070_n_sv_t4:		; Hyp.cls 6496
            ld hl, asm_1_6070_n_sv_cl		; Hyp.cls 6497
            ld de, (asm_1_6070_n_sv_da)		; Hyp.cls 6498
            ld bc, asm_1_6070_n_CL_N * 10		; Hyp.cls 6499
            call asm_1_6070_n_sv_out		; Hyp.cls 6500
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6501
; 0: the slots - a word how many, then from 16 a record each: state, in front, MODE, the name's
; length, the name
asm_1_6070_n_sv_t0:		; Hyp.cls 6504
            call asm_1_6070_n_sv_clr		; Hyp.cls 6505
            ld hl, (var_hyp_svns)		; Hyp.cls 6506
            ld a, (hl)		; Hyp.cls 6507
            ld (asm_1_6070_n_sv_rec), a		; Hyp.cls 6508
            ld (asm_1_6070_n_sv_tn), a		; Hyp.cls 6509
            call asm_1_6070_n_sv_out16		; Hyp.cls 6510
            ld a, 1		; Hyp.cls 6511
            ld (asm_1_6070_n_sv_tj), a		; Hyp.cls 6512
asm_1_6070_n_sv_t0lp:		; Hyp.cls 6513
            ld a, (asm_1_6070_n_sv_tn)		; Hyp.cls 6514
            ld b, a		; Hyp.cls 6515
            ld a, (asm_1_6070_n_sv_tj)		; Hyp.cls 6516
            cp b		; Hyp.cls 6517
            jr z, asm_1_6070_n_sv_t0a		; Hyp.cls 6518
            jp nc, asm_1_6070_n_sv_ok		; Hyp.cls 6519
asm_1_6070_n_sv_t0a:		; Hyp.cls 6520
            ld hl, (asm_1_6070_n_sv_da)		; Hyp.cls 6521
            ld de, 16		; Hyp.cls 6522
            add hl, de		; Hyp.cls 6523
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6524
            call asm_1_6070_n_sv_clr		; Hyp.cls 6525
            ld a, (asm_1_6070_n_sv_tj)		; Hyp.cls 6526
            ld l, a		; Hyp.cls 6527
            ld h, 0		; Hyp.cls 6528
            add hl, hl		; Hyp.cls 6529
            ld de, (var_hyp_svst)		; Hyp.cls 6530
            add hl, de		; Hyp.cls 6531
            ld a, (hl)		; Hyp.cls 6532
            ld (asm_1_6070_n_sv_rec), a          ; its state [6533]
            ld hl, (var_hyp_svfr)		; Hyp.cls 6534
            ld a, (asm_1_6070_n_sv_tj)		; Hyp.cls 6535
            cp (hl)		; Hyp.cls 6536
            jr nz, asm_1_6070_n_sv_t0b		; Hyp.cls 6537
            ld a, 1		; Hyp.cls 6538
            ld (asm_1_6070_n_sv_rec + 1), a      ; in front [6539]
asm_1_6070_n_sv_t0b:		; Hyp.cls 6540
            ld a, (asm_1_6070_n_sv_rec)		; Hyp.cls 6541
            or a		; Hyp.cls 6542
            jr z, asm_1_6070_n_sv_t0d		; Hyp.cls 6543
            ld a, (asm_1_6070_n_sv_tj)           ; its RAM setting [6544]
            ld l, a		; Hyp.cls 6545
            ld h, 0		; Hyp.cls 6546
            add hl, hl		; Hyp.cls 6547
            ld de, (var_hyp_svsg)		; Hyp.cls 6548
            add hl, de		; Hyp.cls 6549
            ld e, (hl)		; Hyp.cls 6550
            inc hl		; Hyp.cls 6551
            ld d, (hl)		; Hyp.cls 6552
            ld (asm_1_6070_n_sv_tsg), de		; Hyp.cls 6553
            ld hl, 63113          ; MODE [6554]
            ld a, 1		; Hyp.cls 6555
            call asm_1_6070_n_sv_from		; Hyp.cls 6556
            ld a, (asm_1_6070_n_sv_tmp)		; Hyp.cls 6557
            ld (asm_1_6070_n_sv_rec + 2), a		; Hyp.cls 6558
            ld a, (asm_1_6070_n_sv_rec)		; Hyp.cls 6559
            cp 2		; Hyp.cls 6560
            jr nz, asm_1_6070_n_sv_t0d		; Hyp.cls 6561
            ld de, (asm_1_6070_n_sv_tsg)		; Hyp.cls 6562
            ld hl, #F6D8            ; the program's name: its length, then 12 [6563]
            ld a, 13		; Hyp.cls 6564
            call asm_1_6070_n_sv_from		; Hyp.cls 6565
            ld a, (asm_1_6070_n_sv_tmp)		; Hyp.cls 6566
            cp 13		; Hyp.cls 6567
            jr c, asm_1_6070_n_sv_t0c		; Hyp.cls 6568
            ld a, 12		; Hyp.cls 6569
asm_1_6070_n_sv_t0c:		; Hyp.cls 6570
            ld (asm_1_6070_n_sv_rec + 3), a		; Hyp.cls 6571
            ld hl, asm_1_6070_n_sv_tmp + 1		; Hyp.cls 6572
            ld de, asm_1_6070_n_sv_rec + 4		; Hyp.cls 6573
            ld bc, 12		; Hyp.cls 6574
            ldir		; Hyp.cls 6575
asm_1_6070_n_sv_t0d:		; Hyp.cls 6576
            ld hl, asm_1_6070_n_sv_tj		; Hyp.cls 6577
            push hl		; Hyp.cls 6578
            call asm_1_6070_n_sv_out16		; Hyp.cls 6579
            pop hl		; Hyp.cls 6580
            inc (hl)		; Hyp.cls 6581
            jp asm_1_6070_n_sv_t0lp		; Hyp.cls 6582
; 1: the memory - words: the tables' end, the top, the pages, total K, free pages; from 16 a byte a page
asm_1_6070_n_sv_t1:		; Hyp.cls 6584
            call asm_1_6070_n_sv_clr		; Hyp.cls 6585
            ld hl, (mem_tend)		; Hyp.cls 6586
            ld (asm_1_6070_n_sv_rec), hl		; Hyp.cls 6587
            call mem_top		; Hyp.cls 6588
            ld (asm_1_6070_n_sv_rec + 2), hl		; Hyp.cls 6589
            ld hl, (mem_count)		; Hyp.cls 6590
            ld (asm_1_6070_n_sv_rec + 4), hl		; Hyp.cls 6591
            call mem_ramsize		; Hyp.cls 6592
            ld (asm_1_6070_n_sv_rec + 6), hl		; Hyp.cls 6593
            call mem_freepages		; Hyp.cls 6594
            ld (asm_1_6070_n_sv_rec + 8), hl		; Hyp.cls 6595
            ld hl, asm_1_6070_n_sv_rec		; Hyp.cls 6596
            ld de, (asm_1_6070_n_sv_da)		; Hyp.cls 6597
            ld bc, 18               ; (and pages 0, 1: 0) [6598]
            call asm_1_6070_n_sv_out		; Hyp.cls 6599
            ld hl, (mem_count)      ; pages 2 on: the RAT (2030 at most) [6600]
            dec hl		; Hyp.cls 6601
            ld a, h		; Hyp.cls 6602
            or l		; Hyp.cls 6603
            jp z, asm_1_6070_n_sv_ok		; Hyp.cls 6604
            ld de, 2031		; Hyp.cls 6605
            or a		; Hyp.cls 6606
            sbc hl, de		; Hyp.cls 6607
            add hl, de		; Hyp.cls 6608
            jr c, asm_1_6070_n_sv_t1a		; Hyp.cls 6609
            ld hl, 2030		; Hyp.cls 6610
asm_1_6070_n_sv_t1a:		; Hyp.cls 6611
            ld (asm_1_6070_n_sv_n), hl		; Hyp.cls 6612
            ld hl, (mem_ttype)		; Hyp.cls 6613
            inc hl		; Hyp.cls 6614
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 6615
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 6616
            ld de, 18		; Hyp.cls 6617
            add hl, de		; Hyp.cls 6618
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6619
            xor a		; Hyp.cls 6620
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 6621
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 6622
            call asm_1_6070_n_sv_copy		; Hyp.cls 6623
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6624
; 2: the upper ROMs 0-31 - 64 bytes each: the first 16, then 48 of the name table (0s if none)
asm_1_6070_n_sv_t2:		; Hyp.cls 6626
    IFDEF NTC_MSXDOS		; Hyp.cls 6627
            jp asm_1_6070_n_sv_err               ; zxn: no upper ROMs [6628]
    ENDIF		; Hyp.cls 6629
            xor a		; Hyp.cls 6630
            ld (asm_1_6070_n_sv_tj), a		; Hyp.cls 6631
asm_1_6070_n_sv_t2lp:		; Hyp.cls 6632
            call asm_1_6070_n_sv_clr		; Hyp.cls 6633
            ld a, (asm_1_6070_n_sv_tj)		; Hyp.cls 6634
            ld c, a		; Hyp.cls 6635
            call #B90F              ; KL ROM SELECT (#C000 only: this code at #6000 stays) [6636]
            di		; Hyp.cls 6637
            push bc		; Hyp.cls 6638
            ld hl, #C000		; Hyp.cls 6639
            ld de, asm_1_6070_n_sv_rec		; Hyp.cls 6640
            ld bc, 16		; Hyp.cls 6641
            ldir		; Hyp.cls 6642
            ld hl, (asm_1_6070_n_sv_rec + 4)		; Hyp.cls 6643
            ld a, h		; Hyp.cls 6644
            and #C0		; Hyp.cls 6645
            cp #C0		; Hyp.cls 6646
            jr nz, asm_1_6070_n_sv_t2a		; Hyp.cls 6647
            ld de, #FF90		; Hyp.cls 6648
            or a		; Hyp.cls 6649
            sbc hl, de		; Hyp.cls 6650
            add hl, de		; Hyp.cls 6651
            jr nc, asm_1_6070_n_sv_t2a		; Hyp.cls 6652
            ld de, asm_1_6070_n_sv_rec + 16		; Hyp.cls 6653
            ld bc, 48		; Hyp.cls 6654
            ldir		; Hyp.cls 6655
asm_1_6070_n_sv_t2a:		; Hyp.cls 6656
            pop bc		; Hyp.cls 6657
            call #B918              ; KL ROM DESELECT [6658]
            di		; Hyp.cls 6659
            ld hl, asm_1_6070_n_sv_rec		; Hyp.cls 6660
            ld de, (asm_1_6070_n_sv_da)		; Hyp.cls 6661
            ld bc, 64		; Hyp.cls 6662
            call asm_1_6070_n_sv_out		; Hyp.cls 6663
            ld hl, (asm_1_6070_n_sv_da)		; Hyp.cls 6664
            ld de, 64		; Hyp.cls 6665
            add hl, de		; Hyp.cls 6666
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6667
            ld hl, asm_1_6070_n_sv_tj		; Hyp.cls 6668
            inc (hl)		; Hyp.cls 6669
            ld a, (hl)		; Hyp.cls 6670
            cp 32		; Hyp.cls 6671
            jr c, asm_1_6070_n_sv_t2lp		; Hyp.cls 6672
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6673
; 3: the RAM discs - the driver's table (its page, #6A00: 128 bytes), 0s if none
asm_1_6070_n_sv_t3:		; Hyp.cls 6675
            call asm_1_6070_n_sv_clr		; Hyp.cls 6676
            ld hl, (var_hyp_svdp)		; Hyp.cls 6677
            ld e, (hl)		; Hyp.cls 6678
            inc hl		; Hyp.cls 6679
            ld d, (hl)		; Hyp.cls 6680
            ld a, d		; Hyp.cls 6681
            or e		; Hyp.cls 6682
            jr z, asm_1_6070_n_sv_t3a		; Hyp.cls 6683
            ex de, hl		; Hyp.cls 6684
            call asm_1_6070_n_sv_pgset		; Hyp.cls 6685
            ld (asm_1_6070_n_sv_ss), bc		; Hyp.cls 6686
            ld hl, #6A00		; Hyp.cls 6687
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 6688
            ld hl, 128		; Hyp.cls 6689
            ld (asm_1_6070_n_sv_n), hl		; Hyp.cls 6690
            ld a, 1		; Hyp.cls 6691
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 6692
            xor a		; Hyp.cls 6693
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 6694
            call asm_1_6070_n_sv_copy		; Hyp.cls 6695
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6696
asm_1_6070_n_sv_t3a:		; Hyp.cls 6697
            ld hl, asm_1_6070_n_sv_rec		; Hyp.cls 6698
            ld de, (asm_1_6070_n_sv_da)		; Hyp.cls 6699
            ld bc, 128		; Hyp.cls 6700
            call asm_1_6070_n_sv_out		; Hyp.cls 6701
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6702
; sv_from - A bytes from slot (sv_tsg's) HL into sv_tmp
asm_1_6070_n_sv_from:		; Hyp.cls 6704
            ld de, (asm_1_6070_n_sv_tsg)		; Hyp.cls 6705
            push af		; Hyp.cls 6706
            call asm_1_6070_n_sv_sw		; Hyp.cls 6707
            push bc		; Hyp.cls 6708
            pop ix		; Hyp.cls 6709
            ld iy, (var_hyp_svp)		; Hyp.cls 6710
            ld de, asm_1_6070_n_sv_tmp		; Hyp.cls 6711
            pop af		; Hyp.cls 6712
            jp asm_1_6070_n_sv_dx		; Hyp.cls 6713
; sv_clr - sv_rec (128 bytes) 0
asm_1_6070_n_sv_clr:		; Hyp.cls 6715
            ld hl, asm_1_6070_n_sv_rec		; Hyp.cls 6716
            ld de, asm_1_6070_n_sv_rec + 1		; Hyp.cls 6717
            ld bc, 127		; Hyp.cls 6718
            ld (hl), 0		; Hyp.cls 6719
            ldir		; Hyp.cls 6720
            ret		; Hyp.cls 6721
; sv_out16 - sv_rec's first 16 to the slot at sv_da; sv_out - BC bytes from HL (here) to the slot's DE
asm_1_6070_n_sv_out16:		; Hyp.cls 6723
            ld hl, asm_1_6070_n_sv_rec		; Hyp.cls 6724
            ld de, (asm_1_6070_n_sv_da)		; Hyp.cls 6725
            ld bc, 16		; Hyp.cls 6726
asm_1_6070_n_sv_out:		; Hyp.cls 6727
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 6728
            ld (asm_1_6070_n_sv_da), de		; Hyp.cls 6729
            ld (asm_1_6070_n_sv_n), bc		; Hyp.cls 6730
            ld a, 1		; Hyp.cls 6731
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 6732
            ld hl, (var_hyp_svp)		; Hyp.cls 6733
            ld (asm_1_6070_n_sv_ss), hl		; Hyp.cls 6734
            xor a		; Hyp.cls 6735
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 6736
            ld hl, (asm_1_6070_n_sv_da)		; Hyp.cls 6737
            push hl		; Hyp.cls 6738
            call asm_1_6070_n_sv_copy		; Hyp.cls 6739
            pop hl		; Hyp.cls 6740
            ld (asm_1_6070_n_sv_da), hl          ; (where it went: kept) [6741]
            ret		; Hyp.cls 6742
; sv_copy - sv_n bytes from the source (sv_sk: 0 main RAM outside the window, 1 a page - RAM setting
; sv_ss, 2 a bank - C2 setting sv_ss, 3 ROM sv_ss, 4 main RAM anywhere) at sv_sa to the
; destination (sv_dk: 1 a page, 2 a bank; sv_ds) at sv_da, 128 at most a go, none across a 16K
; page's end; sv_stop: at the source's page end, stop
asm_1_6070_n_sv_copy:		; Hyp.cls 6747
            ld hl, (asm_1_6070_n_sv_n)		; Hyp.cls 6748
            ld a, h		; Hyp.cls 6749
            or l		; Hyp.cls 6750
            ret z		; Hyp.cls 6751
            ld bc, 128		; Hyp.cls 6752
            or a		; Hyp.cls 6753
            sbc hl, bc		; Hyp.cls 6754
            add hl, bc		; Hyp.cls 6755
            jr nc, asm_1_6070_n_sc_c1		; Hyp.cls 6756
            ld b, h		; Hyp.cls 6757
            ld c, l		; Hyp.cls 6758
asm_1_6070_n_sc_c1:		; Hyp.cls 6759
            ld (asm_1_6070_n_sv_c), bc		; Hyp.cls 6760
            ld a, (asm_1_6070_n_sv_sk)		; Hyp.cls 6761
            or a		; Hyp.cls 6762
            jr z, asm_1_6070_n_sc_dl		; Hyp.cls 6763
            ld hl, (asm_1_6070_n_sv_sa)		; Hyp.cls 6764
            call asm_1_6070_n_sc_room		; Hyp.cls 6765
asm_1_6070_n_sc_dl:		; Hyp.cls 6766
            ld hl, (asm_1_6070_n_sv_da)		; Hyp.cls 6767
            call asm_1_6070_n_sc_room		; Hyp.cls 6768
            ld a, (asm_1_6070_n_sv_sk)           ; the source: IX its RAM setting, HL where [6769]
            ld hl, (asm_1_6070_n_sv_sa)		; Hyp.cls 6770
            ld ix, 0		; Hyp.cls 6771
            or a		; Hyp.cls 6772
            jr z, asm_1_6070_n_sc_sok		; Hyp.cls 6773
            cp 1		; Hyp.cls 6774
            jr nz, asm_1_6070_n_sc_s2		; Hyp.cls 6775
            ld ix, (asm_1_6070_n_sv_ss)		; Hyp.cls 6776
            call asm_1_6070_n_sc_win		; Hyp.cls 6777
            jr asm_1_6070_n_sc_sok		; Hyp.cls 6778
asm_1_6070_n_sc_s2:		; Hyp.cls 6779
            cp 2		; Hyp.cls 6780
            jr nz, asm_1_6070_n_sc_s3		; Hyp.cls 6781
            ld de, (asm_1_6070_n_sv_ss)		; Hyp.cls 6782
            call asm_1_6070_n_sv_sw		; Hyp.cls 6783
            push bc		; Hyp.cls 6784
            pop ix		; Hyp.cls 6785
            jr asm_1_6070_n_sc_sok		; Hyp.cls 6786
asm_1_6070_n_sc_s3:		; Hyp.cls 6787
            cp 3		; Hyp.cls 6788
            jr nz, asm_1_6070_n_sc_s4		; Hyp.cls 6789
    IFDEF NTC_MSXDOS		; Hyp.cls 6790
            jp asm_1_6070_n_sv_err               ; zxn: no upper ROMs [6791]
    ENDIF		; Hyp.cls 6792
            ld a, (asm_1_6070_n_sv_ss)           ; a ROM: its bytes into buf first [6793]
            ld c, a		; Hyp.cls 6794
            call #B90F              ; KL ROM SELECT [6795]
            di		; Hyp.cls 6796
            push bc		; Hyp.cls 6797
            ld hl, (asm_1_6070_n_sv_sa)		; Hyp.cls 6798
            ld a, h		; Hyp.cls 6799
            or #C0		; Hyp.cls 6800
            ld h, a		; Hyp.cls 6801
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6802
            ld bc, (asm_1_6070_n_sv_c)		; Hyp.cls 6803
            ldir		; Hyp.cls 6804
            pop bc		; Hyp.cls 6805
            call #B918              ; KL ROM DESELECT [6806]
            di		; Hyp.cls 6807
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6808
            jr asm_1_6070_n_sc_sok		; Hyp.cls 6809
asm_1_6070_n_sc_s4:		; Hyp.cls 6810
            ld a, h                 ; main RAM: its #4000-#7FFF is page 1 [6811]
            and #C0		; Hyp.cls 6812
            cp #40		; Hyp.cls 6813
            jr nz, asm_1_6070_n_sc_sok		; Hyp.cls 6814
            push hl		; Hyp.cls 6815
            ld hl, 1		; Hyp.cls 6816
            call asm_1_6070_n_sv_pgset		; Hyp.cls 6817
            pop hl		; Hyp.cls 6818
            push bc		; Hyp.cls 6819
            pop ix		; Hyp.cls 6820
asm_1_6070_n_sc_sok:		; Hyp.cls 6821
            push hl		; Hyp.cls 6822
            ld a, (asm_1_6070_n_sv_dk)           ; the destination: IY, DE [6823]
            ld hl, (asm_1_6070_n_sv_da)		; Hyp.cls 6824
            cp 1		; Hyp.cls 6825
            jr nz, asm_1_6070_n_sc_d2		; Hyp.cls 6826
            ld iy, (asm_1_6070_n_sv_ds)		; Hyp.cls 6827
            call asm_1_6070_n_sc_win		; Hyp.cls 6828
            jr asm_1_6070_n_sc_dok		; Hyp.cls 6829
asm_1_6070_n_sc_d2:		; Hyp.cls 6830
            ld de, (asm_1_6070_n_sv_ds)		; Hyp.cls 6831
            call asm_1_6070_n_sv_sw		; Hyp.cls 6832
            push bc		; Hyp.cls 6833
            pop iy		; Hyp.cls 6834
asm_1_6070_n_sc_dok:		; Hyp.cls 6835
            ex de, hl		; Hyp.cls 6836
            pop hl		; Hyp.cls 6837
            ld a, (asm_1_6070_n_sv_c)		; Hyp.cls 6838
            call asm_1_6070_n_sv_dx		; Hyp.cls 6839
            ld bc, (asm_1_6070_n_sv_c)		; Hyp.cls 6840
            ld hl, (asm_1_6070_n_sv_sa)		; Hyp.cls 6841
            add hl, bc		; Hyp.cls 6842
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 6843
            ld hl, (asm_1_6070_n_sv_da)		; Hyp.cls 6844
            add hl, bc		; Hyp.cls 6845
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 6846
            ld hl, (asm_1_6070_n_sv_n)		; Hyp.cls 6847
            or a		; Hyp.cls 6848
            sbc hl, bc		; Hyp.cls 6849
            ld (asm_1_6070_n_sv_n), hl		; Hyp.cls 6850
            ld a, (asm_1_6070_n_sv_stop)		; Hyp.cls 6851
            or a		; Hyp.cls 6852
            jp z, asm_1_6070_n_sv_copy		; Hyp.cls 6853
            ld a, (asm_1_6070_n_sv_sa + 1)		; Hyp.cls 6854
            and #3F		; Hyp.cls 6855
            ld b, a		; Hyp.cls 6856
            ld a, (asm_1_6070_n_sv_sa)		; Hyp.cls 6857
            or b		; Hyp.cls 6858
            jp nz, asm_1_6070_n_sv_copy		; Hyp.cls 6859
            ret		; Hyp.cls 6860
asm_1_6070_n_sc_room:                            ; sv_c no more than to HL's 16K page's end [6861]
            ld a, h		; Hyp.cls 6862
            and #3F		; Hyp.cls 6863
            ld h, a		; Hyp.cls 6864
            ex de, hl		; Hyp.cls 6865
            ld hl, 16384		; Hyp.cls 6866
            or a		; Hyp.cls 6867
            sbc hl, de		; Hyp.cls 6868
            ld de, (asm_1_6070_n_sv_c)		; Hyp.cls 6869
            or a		; Hyp.cls 6870
            sbc hl, de		; Hyp.cls 6871
            ret nc		; Hyp.cls 6872
            add hl, de		; Hyp.cls 6873
            ld (asm_1_6070_n_sv_c), hl		; Hyp.cls 6874
            ret		; Hyp.cls 6875
asm_1_6070_n_sc_win:                             ; HL: its place in the window [6876]
            ld a, h		; Hyp.cls 6877
            and #3F		; Hyp.cls 6878
            or #40		; Hyp.cls 6879
            ld h, a		; Hyp.cls 6880
            ret		; Hyp.cls 6881
; sv_sw - DE = a bank's C2 setting, HL = an address in it: BC = the setting with its page in the
; window, HL = the address there
asm_1_6070_n_sv_sw:		; Hyp.cls 6884
            ld a, h		; Hyp.cls 6885
            rlca		; Hyp.cls 6886
            rlca		; Hyp.cls 6887
            and 3		; Hyp.cls 6888
            add a, 4		; Hyp.cls 6889
            ld b, a		; Hyp.cls 6890
            ld a, e		; Hyp.cls 6891
            and #F8		; Hyp.cls 6892
            or b		; Hyp.cls 6893
            ld c, a		; Hyp.cls 6894
            ld b, d		; Hyp.cls 6895
            jr asm_1_6070_n_sc_win		; Hyp.cls 6896
; sv_pgset - HL = a page: BC = its RAM setting (the Memory class's port table; 0 main RAM)
asm_1_6070_n_sv_pgset:		; Hyp.cls 6898
            ld a, h		; Hyp.cls 6899
            or l		; Hyp.cls 6900
            ld bc, #7FC0		; Hyp.cls 6901
            ret z		; Hyp.cls 6902
            add hl, hl		; Hyp.cls 6903
            ld de, (mem_tport)		; Hyp.cls 6904
            add hl, de		; Hyp.cls 6905
            dec hl		; Hyp.cls 6906
            ld b, (hl)		; Hyp.cls 6907
            dec hl		; Hyp.cls 6908
            ld c, (hl)		; Hyp.cls 6909
            ret		; Hyp.cls 6910
; ---- 16-19: the claims - hardware a program drives itself (FDC, SOUND, MF2, NVRAM, M4 ...): a
; name (Byte(2-9): 8 characters, spaces after) and a unit (Byte(1): which of them - a LUN), held
; by one slot at a time; all a slot's freed when its program ends, is killed or reset (p 0). The
; answer: 16 claim - 0 yours (now, or already), else the slot holding it (255: CL_N in use);
; 17 release - 0 done, 1 not yours; 18 take - yours now, whoever had it: the slot that had it
; (0 nobody); 19 held - 0 yours, else the slot holding it (254 nobody)
asm_1_6070_n_CL_N:       equ 16		; Hyp.cls 6917
asm_1_6070_n_sv_claim:		; Hyp.cls 6918
            ld b, a                 ; B = the op [6919]
            call asm_1_6070_n_cl_find            ; Z: HL = its record [6920]
            ld a, (var_hyp_svc_t)		; Hyp.cls 6921
            ld c, a                 ; C = this slot [6922]
            jr nz, asm_1_6070_n_cl_none		; Hyp.cls 6923
            ld a, b		; Hyp.cls 6924
            cp 17		; Hyp.cls 6925
            jr z, asm_1_6070_n_cl_rel		; Hyp.cls 6926
            ld a, (hl)              ; who has it [6927]
            ld (asm_1_6070_n_sv_tn), a		; Hyp.cls 6928
            ld a, b		; Hyp.cls 6929
            cp 18		; Hyp.cls 6930
            jr nz, asm_1_6070_n_cl_who		; Hyp.cls 6931
            ld (hl), c              ; 18: taken [6932]
            ld a, (asm_1_6070_n_sv_tn)		; Hyp.cls 6933
            jr asm_1_6070_n_cl_ret		; Hyp.cls 6934
asm_1_6070_n_cl_who:		; Hyp.cls 6935
            ld a, (asm_1_6070_n_sv_tn)           ; 16, 19: 0 when it is this slot's [6936]
            cp c		; Hyp.cls 6937
            jp z, asm_1_6070_n_sv_ok		; Hyp.cls 6938
            jr asm_1_6070_n_cl_ret		; Hyp.cls 6939
asm_1_6070_n_cl_rel:		; Hyp.cls 6940
            ld a, (hl)		; Hyp.cls 6941
            cp c		; Hyp.cls 6942
            jr nz, asm_1_6070_n_cl_one		; Hyp.cls 6943
            ld (hl), 0		; Hyp.cls 6944
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6945
asm_1_6070_n_cl_none:		; Hyp.cls 6946
            ld a, b		; Hyp.cls 6947
            cp 17		; Hyp.cls 6948
            jr z, asm_1_6070_n_cl_one		; Hyp.cls 6949
            cp 19		; Hyp.cls 6950
            ld a, 254		; Hyp.cls 6951
            jr z, asm_1_6070_n_cl_ret		; Hyp.cls 6952
            ld hl, asm_1_6070_n_sv_cl            ; 16, 18: into a free record [6953]
            ld de, 10		; Hyp.cls 6954
            ld b, asm_1_6070_n_CL_N		; Hyp.cls 6955
asm_1_6070_n_cl_fr:		; Hyp.cls 6956
            ld a, (hl)		; Hyp.cls 6957
            or a		; Hyp.cls 6958
            jr z, asm_1_6070_n_cl_put		; Hyp.cls 6959
            add hl, de		; Hyp.cls 6960
            djnz asm_1_6070_n_cl_fr		; Hyp.cls 6961
            jp asm_1_6070_n_sv_err		; Hyp.cls 6962
asm_1_6070_n_cl_put:		; Hyp.cls 6963
            ld (hl), c		; Hyp.cls 6964
            inc hl		; Hyp.cls 6965
            ex de, hl		; Hyp.cls 6966
            ld hl, asm_1_6070_n_sv_blk + 1		; Hyp.cls 6967
            ld bc, 9		; Hyp.cls 6968
            ldir		; Hyp.cls 6969
            jp asm_1_6070_n_sv_ok		; Hyp.cls 6970
asm_1_6070_n_cl_one:		; Hyp.cls 6971
            ld a, 1		; Hyp.cls 6972
asm_1_6070_n_cl_ret:		; Hyp.cls 6973
            ld sp, (asm_1_6070_n_sv_sp)		; Hyp.cls 6974
            ret		; Hyp.cls 6975
; cl_find - Z: HL = the record with sv_blk's unit and name, else NZ (B kept)
asm_1_6070_n_cl_find:		; Hyp.cls 6977
            ld hl, asm_1_6070_n_sv_cl		; Hyp.cls 6978
            ld c, asm_1_6070_n_CL_N		; Hyp.cls 6979
asm_1_6070_n_cl_f1:		; Hyp.cls 6980
            ld a, (hl)		; Hyp.cls 6981
            or a		; Hyp.cls 6982
            jr z, asm_1_6070_n_cl_f3             ; (a free record) [6983]
            push hl		; Hyp.cls 6984
            push bc		; Hyp.cls 6985
            inc hl		; Hyp.cls 6986
            ld de, asm_1_6070_n_sv_blk + 1		; Hyp.cls 6987
            ld b, 9		; Hyp.cls 6988
asm_1_6070_n_cl_f2:		; Hyp.cls 6989
            ld a, (de)		; Hyp.cls 6990
            cp (hl)		; Hyp.cls 6991
            jr nz, asm_1_6070_n_cl_f4		; Hyp.cls 6992
            inc hl		; Hyp.cls 6993
            inc de		; Hyp.cls 6994
            djnz asm_1_6070_n_cl_f2		; Hyp.cls 6995
asm_1_6070_n_cl_f4:		; Hyp.cls 6996
            pop bc		; Hyp.cls 6997
            pop hl		; Hyp.cls 6998
            ret z		; Hyp.cls 6999
asm_1_6070_n_cl_f3:		; Hyp.cls 7000
            ld de, 10		; Hyp.cls 7001
            add hl, de		; Hyp.cls 7002
            dec c		; Hyp.cls 7003
            jr nz, asm_1_6070_n_cl_f1		; Hyp.cls 7004
            or 1		; Hyp.cls 7005
            ret		; Hyp.cls 7006
; p 0: slot t's claims all freed
asm_1_6070_n_sv_cfree:		; Hyp.cls 7008
            ld a, (var_hyp_svc_t)		; Hyp.cls 7009
            ld c, a		; Hyp.cls 7010
            ld hl, asm_1_6070_n_sv_cl		; Hyp.cls 7011
            ld de, 10		; Hyp.cls 7012
            ld b, asm_1_6070_n_CL_N		; Hyp.cls 7013
asm_1_6070_n_cl_cf:		; Hyp.cls 7014
            ld a, (hl)		; Hyp.cls 7015
            cp c		; Hyp.cls 7016
            jr nz, asm_1_6070_n_cl_cf1		; Hyp.cls 7017
            ld (hl), 0		; Hyp.cls 7018
asm_1_6070_n_cl_cf1:		; Hyp.cls 7019
            add hl, de		; Hyp.cls 7020
            djnz asm_1_6070_n_cl_cf		; Hyp.cls 7021
            call asm_1_6070_n_pt_free            ; its ports closed, its calls forgotten (C = the slot) [7022]
            ld a, (asm_1_6070_n_nt_rom)          ; its sockets closed [7023]
            inc a		; Hyp.cls 7024
            jp z, asm_1_6070_n_sv_ok		; Hyp.cls 7025
            ld b, 0		; Hyp.cls 7026
asm_1_6070_n_cl_cs:		; Hyp.cls 7027
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 7028
            ld e, b		; Hyp.cls 7029
            ld d, 0		; Hyp.cls 7030
            add hl, de		; Hyp.cls 7031
            ld a, (hl)		; Hyp.cls 7032
            cp c		; Hyp.cls 7033
            jr nz, asm_1_6070_n_cl_cs1		; Hyp.cls 7034
            push bc		; Hyp.cls 7035
            ld a, b		; Hyp.cls 7036
            call asm_1_6070_n_nt_close		; Hyp.cls 7037
            pop bc		; Hyp.cls 7038
asm_1_6070_n_cl_cs1:		; Hyp.cls 7039
            inc b		; Hyp.cls 7040
            ld a, b		; Hyp.cls 7041
            cp 8		; Hyp.cls 7042
            jr c, asm_1_6070_n_cl_cs		; Hyp.cls 7043
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7044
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
asm_1_6070_n_NT_N:       equ 8                   ; sockets 0-7 [7066]
asm_1_6070_n_sv_net:		; Hyp.cls 7067
    IFDEF NTC_MSXDOS		; Hyp.cls 7068
            jp asm_1_6070_n_es_net               ; zxn: the ESP (below) [7069]
    ENDIF		; Hyp.cls 7070
            ld b, a		; Hyp.cls 7071
            cp 20		; Hyp.cls 7072
            jr z, asm_1_6070_n_nt_20		; Hyp.cls 7073
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 7074
            inc a		; Hyp.cls 7075
            jp z, asm_1_6070_n_sv_err            ; (no network) [7076]
            ld a, b		; Hyp.cls 7077
            cp 21		; Hyp.cls 7078
            jp z, asm_1_6070_n_nt_look		; Hyp.cls 7079
            cp 23		; Hyp.cls 7080
            jp z, asm_1_6070_n_nt_sock		; Hyp.cls 7081
            call asm_1_6070_n_nt_chk             ; (the rest: one of the slot's sockets) [7082]
            ld a, b		; Hyp.cls 7083
            cp 22		; Hyp.cls 7084
            jp z, asm_1_6070_n_nt_stat		; Hyp.cls 7085
            cp 24		; Hyp.cls 7086
            jp z, asm_1_6070_n_nt_conn		; Hyp.cls 7087
            cp 25		; Hyp.cls 7088
            jp z, asm_1_6070_n_nt_send		; Hyp.cls 7089
            cp 26		; Hyp.cls 7090
            jp z, asm_1_6070_n_nt_recv		; Hyp.cls 7091
            ld a, (asm_1_6070_n_sv_blk + 1)      ; 27 [7092]
            call asm_1_6070_n_nt_close		; Hyp.cls 7093
            jp asm_1_6070_n_nt_ans		; Hyp.cls 7094
asm_1_6070_n_nt_20:		; Hyp.cls 7095
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7096
            or a		; Hyp.cls 7097
            jr nz, asm_1_6070_n_nt_20a		; Hyp.cls 7098
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 7099
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7100
asm_1_6070_n_nt_20a:		; Hyp.cls 7101
            cp 7		; Hyp.cls 7102
            jp z, asm_1_6070_n_nt_shared		; Hyp.cls 7103
            cp 6		; Hyp.cls 7104
            jp z, asm_1_6070_n_nt_boot		; Hyp.cls 7105
            cp 5		; Hyp.cls 7106
            jp z, asm_1_6070_n_nt_host		; Hyp.cls 7107
            cp 4		; Hyp.cls 7108
            jr z, asm_1_6070_n_nt_uptime		; Hyp.cls 7109
            cp 3		; Hyp.cls 7110
            jr z, asm_1_6070_n_nt_time		; Hyp.cls 7111
            dec a		; Hyp.cls 7112
            jp nz, asm_1_6070_n_nt_off		; Hyp.cls 7113
    IFDEF NTC_MSXDOS		; Hyp.cls 7114
            jp asm_1_6070_n_sv_err               ; zxn: no M4 (the Next's own network is to come) [7115]
    ENDIF		; Hyp.cls 7116
            ld a, (asm_1_6070_n_sv_blk + 2)      ; on: the M4's ROM, where its answers and sockets are [7117]
            ld (asm_1_6070_n_nt_rom), a		; Hyp.cls 7118
            ld a, 1                 ; the network indicator: up [7119]
            ld (var_hyp_ntu), a		; Hyp.cls 7120
            ld hl, #FF02		; Hyp.cls 7121
            ld de, asm_1_6070_n_nt_rsp		; Hyp.cls 7122
            ld bc, 2		; Hyp.cls 7123
            call asm_1_6070_n_nt_rd		; Hyp.cls 7124
            ld hl, #FF06		; Hyp.cls 7125
            ld de, asm_1_6070_n_nt_skt		; Hyp.cls 7126
            ld bc, 2		; Hyp.cls 7127
            call asm_1_6070_n_nt_rd		; Hyp.cls 7128
            ld c, 255               ; M4 0: CyborgOS's [7129]
            call asm_1_6070_n_nt_m4c		; Hyp.cls 7130
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7131
asm_1_6070_n_nt_off:		; Hyp.cls 7132
    IFDEF NTC_MSXDOS		; Hyp.cls 7133
            jp asm_1_6070_n_sv_ok                ; zxn: nothing to close [7134]
    ENDIF		; Hyp.cls 7135
            ld b, 0                 ; off: every socket closed, M4 0 given back [7136]
asm_1_6070_n_nt_of1:		; Hyp.cls 7137
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 7138
            ld e, b		; Hyp.cls 7139
            ld d, 0		; Hyp.cls 7140
            add hl, de		; Hyp.cls 7141
            ld a, (hl)		; Hyp.cls 7142
            or a		; Hyp.cls 7143
            jr z, asm_1_6070_n_nt_of2		; Hyp.cls 7144
            push bc		; Hyp.cls 7145
            ld a, b		; Hyp.cls 7146
            call asm_1_6070_n_nt_close		; Hyp.cls 7147
            pop bc		; Hyp.cls 7148
asm_1_6070_n_nt_of2:		; Hyp.cls 7149
            inc b		; Hyp.cls 7150
            ld a, b		; Hyp.cls 7151
            cp asm_1_6070_n_NT_N		; Hyp.cls 7152
            jr c, asm_1_6070_n_nt_of1		; Hyp.cls 7153
            ld c, 0		; Hyp.cls 7154
            call asm_1_6070_n_nt_m4c		; Hyp.cls 7155
            ld a, 255		; Hyp.cls 7156
            ld (asm_1_6070_n_nt_rom), a		; Hyp.cls 7157
            xor a                   ; the network indicator: off [7158]
            ld (var_hyp_ntu), a		; Hyp.cls 7159
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7160
asm_1_6070_n_nt_time:		; Hyp.cls 7161
    IFDEF NTC_MSXDOS		; Hyp.cls 7162
            call msx_t300               ; zxn: the interrupt count (300 a second, as the CPC's) [7163]
    ELSE		; Hyp.cls 7164
            call #BD0D              ; 3: KL TIME PLEASE - its low word (300 a second) to Word(6) [7165]
            di		; Hyp.cls 7166
    ENDIF		; Hyp.cls 7167
            ld (asm_1_6070_n_sv_tmp + 4), hl		; Hyp.cls 7168
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7169
            ld de, 6		; Hyp.cls 7170
            add hl, de		; Hyp.cls 7171
            ex de, hl		; Hyp.cls 7172
            ld hl, asm_1_6070_n_sv_tmp + 4		; Hyp.cls 7173
            ld bc, 2		; Hyp.cls 7174
            call asm_1_6070_n_sv_out		; Hyp.cls 7175
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7176
asm_1_6070_n_nt_uptime:		; Hyp.cls 7177
    IFDEF NTC_MSXDOS		; Hyp.cls 7178
            call msx_t300               ; zxn: the interrupt count (16 bits: wraps at 65536 / 300 s) [7179]
            ld de, 0		; Hyp.cls 7180
    ELSE		; Hyp.cls 7181
            call #BD0D              ; 4: KL TIME PLEASE - all 32 bits (300 a second since the reset) to Word(6), Word(8) [7182]
            di		; Hyp.cls 7183
    ENDIF		; Hyp.cls 7184
            ld (asm_1_6070_n_sv_tmp + 4), hl		; Hyp.cls 7185
            ld (asm_1_6070_n_sv_tmp + 6), de		; Hyp.cls 7186
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7187
            ld de, 6		; Hyp.cls 7188
            add hl, de		; Hyp.cls 7189
            ex de, hl		; Hyp.cls 7190
            ld hl, asm_1_6070_n_sv_tmp + 4		; Hyp.cls 7191
            ld bc, 4		; Hyp.cls 7192
            call asm_1_6070_n_sv_out		; Hyp.cls 7193
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7194
asm_1_6070_n_nt_ans:		; Hyp.cls 7195
            ld a, (asm_1_6070_n_sv_tmp + 3)      ; the M4's answer [7196]
asm_1_6070_n_nt_ret:		; Hyp.cls 7197
            ld sp, (asm_1_6070_n_sv_sp)		; Hyp.cls 7198
            ret		; Hyp.cls 7199
asm_1_6070_n_nt_boot:                            ; 6: the boot drive's letter (CybSys.BootDrive: A, or the Next's D = [7200]
            ld a, (var_hyp_svbd)          ; C:CYBORGOS/): CD on it gives the slot a free letter, as on A and B [7201]
            jp asm_1_6070_n_nt_ret               ; (the letter is every slot's: its path changed would move them all) [7202]
asm_1_6070_n_nt_shared:                          ; 7: the other slots (open) on drive letter Byte(2) - their dv(), [7203]
            ld a, (var_hyp_svc_t)             ; 0 being the boot drive's (CybSys.Shared: CD moves a letter only [7204]
            ld c, a                 ; nobody else is on - a letter's path is every slot's) [7205]
            ld b, 0                 ; B = the count [7206]
            ld hl, (var_hyp_svns)		; Hyp.cls 7207
            ld a, (hl)		; Hyp.cls 7208
            or a		; Hyp.cls 7209
            jr z, asm_1_6070_n_ns_end		; Hyp.cls 7210
            ld e, a                 ; E = the slot [7211]
asm_1_6070_n_ns_lp:		; Hyp.cls 7212
            ld a, e		; Hyp.cls 7213
            cp c		; Hyp.cls 7214
            jr z, asm_1_6070_n_ns_nx		; Hyp.cls 7215
            ld l, e		; Hyp.cls 7216
            ld h, 0		; Hyp.cls 7217
            add hl, hl		; Hyp.cls 7218
            push hl		; Hyp.cls 7219
            push de		; Hyp.cls 7220
            ld de, (var_hyp_svst)		; Hyp.cls 7221
            add hl, de		; Hyp.cls 7222
            ld a, (hl)		; Hyp.cls 7223
            pop de		; Hyp.cls 7224
            pop hl		; Hyp.cls 7225
            or a		; Hyp.cls 7226
            jr z, asm_1_6070_n_ns_nx		; Hyp.cls 7227
            push de		; Hyp.cls 7228
            ld de, (var_hyp_svdv)		; Hyp.cls 7229
            add hl, de		; Hyp.cls 7230
            pop de		; Hyp.cls 7231
            ld a, (hl)		; Hyp.cls 7232
            or a		; Hyp.cls 7233
            jr nz, asm_1_6070_n_ns_d		; Hyp.cls 7234
            ld a, (var_hyp_svbd)		; Hyp.cls 7235
asm_1_6070_n_ns_d:		; Hyp.cls 7236
            ld d, a		; Hyp.cls 7237
            ld a, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7238
            cp d		; Hyp.cls 7239
            jr nz, asm_1_6070_n_ns_nx		; Hyp.cls 7240
            inc b		; Hyp.cls 7241
asm_1_6070_n_ns_nx:		; Hyp.cls 7242
            dec e		; Hyp.cls 7243
            jr nz, asm_1_6070_n_ns_lp		; Hyp.cls 7244
asm_1_6070_n_ns_end:		; Hyp.cls 7245
            ld a, b		; Hyp.cls 7246
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7247
asm_1_6070_n_nt_host:                            ; 5: the host machine (CybSys.Host): 0 an Amstrad CPC, 1 a ZX Spectrum Next [7248]
    IFDEF NTC_MSXDOS		; Hyp.cls 7249
            ld a, 1		; Hyp.cls 7250
    ELSE		; Hyp.cls 7251
            xor a		; Hyp.cls 7252
    ENDIF		; Hyp.cls 7253
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7254
; 21: a name looked up
asm_1_6070_n_nt_look:		; Hyp.cls 7256
            ld a, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7257
            cp 64		; Hyp.cls 7258
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 7259
            ld c, a		; Hyp.cls 7260
            ld b, 0		; Hyp.cls 7261
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7262
            ld de, asm_1_6070_n_nt_pk + 3		; Hyp.cls 7263
            push bc		; Hyp.cls 7264
            call asm_1_6070_n_sv_in		; Hyp.cls 7265
            pop bc		; Hyp.cls 7266
            ld hl, asm_1_6070_n_nt_pk + 3		; Hyp.cls 7267
            add hl, bc		; Hyp.cls 7268
            ld (hl), 0		; Hyp.cls 7269
            ld a, c		; Hyp.cls 7270
            add a, 3		; Hyp.cls 7271
            ld hl, #4336            ; C_NETHOSTIP [7272]
            call asm_1_6070_n_nt_hdr		; Hyp.cls 7273
            call asm_1_6070_n_nt_go		; Hyp.cls 7274
            jr asm_1_6070_n_nt_ans		; Hyp.cls 7275
; 22: a socket's 16 bytes to the slot
asm_1_6070_n_nt_stat:		; Hyp.cls 7277
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7278
            call asm_1_6070_n_nt_ent		; Hyp.cls 7279
            ld de, asm_1_6070_n_sv_tmp		; Hyp.cls 7280
            ld bc, 16		; Hyp.cls 7281
            call asm_1_6070_n_nt_rd		; Hyp.cls 7282
            ld hl, asm_1_6070_n_sv_tmp		; Hyp.cls 7283
            ld de, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7284
            ld bc, 16		; Hyp.cls 7285
            call asm_1_6070_n_sv_out		; Hyp.cls 7286
            ld a, (asm_1_6070_n_sv_tmp)		; Hyp.cls 7287
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7288
; 23: a TCP socket
asm_1_6070_n_nt_sock:		; Hyp.cls 7290
            ld hl, #0600            ; (domain 0, type 0, protocol 6: TCP) [7291]
            ld (asm_1_6070_n_nt_pk + 4), hl		; Hyp.cls 7292
            xor a		; Hyp.cls 7293
            ld (asm_1_6070_n_nt_pk + 3), a		; Hyp.cls 7294
            ld a, 5		; Hyp.cls 7295
            ld hl, #4331            ; C_NETSOCKET [7296]
            call asm_1_6070_n_nt_hdr		; Hyp.cls 7297
            call asm_1_6070_n_nt_go		; Hyp.cls 7298
            ld a, (asm_1_6070_n_sv_tmp + 3)		; Hyp.cls 7299
            cp asm_1_6070_n_NT_N		; Hyp.cls 7300
            jp nc, asm_1_6070_n_nt_sk1		; Hyp.cls 7301
            ld e, a		; Hyp.cls 7302
            ld d, 0		; Hyp.cls 7303
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 7304
            add hl, de		; Hyp.cls 7305
            ld a, (var_hyp_svc_t)		; Hyp.cls 7306
            ld (hl), a		; Hyp.cls 7307
            jp asm_1_6070_n_nt_ans		; Hyp.cls 7308
asm_1_6070_n_nt_sk1:		; Hyp.cls 7309
            cp 255		; Hyp.cls 7310
            jp z, asm_1_6070_n_nt_ret		; Hyp.cls 7311
            call asm_1_6070_n_nt_close           ; (one this can't keep: closed) [7312]
            ld a, 255		; Hyp.cls 7313
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7314
; 24: connected to an IP address and port
asm_1_6070_n_nt_conn:		; Hyp.cls 7316
            ld hl, asm_1_6070_n_sv_blk + 1		; Hyp.cls 7317
            ld de, asm_1_6070_n_nt_pk + 3		; Hyp.cls 7318
            ld bc, 7		; Hyp.cls 7319
            ldir		; Hyp.cls 7320
            ld a, 9		; Hyp.cls 7321
            ld hl, #4332            ; C_NETCONNECT [7322]
            call asm_1_6070_n_nt_hdr		; Hyp.cls 7323
            call asm_1_6070_n_nt_go		; Hyp.cls 7324
            jp asm_1_6070_n_nt_ans		; Hyp.cls 7325
; 25: bytes sent
asm_1_6070_n_nt_send:		; Hyp.cls 7327
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [7328]
            ld (var_hyp_nta), a		; Hyp.cls 7329
            ld hl, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7330
            ld a, h		; Hyp.cls 7331
            or a		; Hyp.cls 7332
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 7333
            ld a, l		; Hyp.cls 7334
            or a		; Hyp.cls 7335
            jp z, asm_1_6070_n_sv_err		; Hyp.cls 7336
            cp 241		; Hyp.cls 7337
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 7338
            ld (asm_1_6070_n_nt_pk + 4), hl		; Hyp.cls 7339
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7340
            ld (asm_1_6070_n_nt_pk + 3), a		; Hyp.cls 7341
            ld b, h		; Hyp.cls 7342
            ld c, l		; Hyp.cls 7343
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7344
            ld de, asm_1_6070_n_nt_pk + 6		; Hyp.cls 7345
            call asm_1_6070_n_sv_in		; Hyp.cls 7346
            ld a, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7347
            add a, 5		; Hyp.cls 7348
            ld hl, #4334            ; C_NETSEND [7349]
            call asm_1_6070_n_nt_hdr		; Hyp.cls 7350
            call asm_1_6070_n_nt_go		; Hyp.cls 7351
            jp asm_1_6070_n_nt_ans		; Hyp.cls 7352
; 26: bytes received
asm_1_6070_n_nt_recv:		; Hyp.cls 7354
            ld a, 4                 ; the network indicator: blink for the next ~2s (4 x 0.5s) [7355]
            ld (var_hyp_nta), a		; Hyp.cls 7356
            ld hl, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7357
            ld de, 2049		; Hyp.cls 7358
            or a		; Hyp.cls 7359
            sbc hl, de		; Hyp.cls 7360
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 7361
            ld hl, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7362
            ld (asm_1_6070_n_nt_pk + 4), hl		; Hyp.cls 7363
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7364
            ld (asm_1_6070_n_nt_pk + 3), a		; Hyp.cls 7365
            ld a, 5		; Hyp.cls 7366
            ld hl, #4335            ; C_NETRECV [7367]
            call asm_1_6070_n_nt_hdr		; Hyp.cls 7368
            call asm_1_6070_n_nt_go		; Hyp.cls 7369
            ld hl, 0		; Hyp.cls 7370
            ld a, (asm_1_6070_n_sv_tmp + 3)		; Hyp.cls 7371
            or a		; Hyp.cls 7372
            jr nz, asm_1_6070_n_nt_rc1		; Hyp.cls 7373
            ld hl, (asm_1_6070_n_sv_tmp + 4)     ; how many (no more than asked for) [7374]
            ld de, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7375
            or a		; Hyp.cls 7376
            sbc hl, de		; Hyp.cls 7377
            add hl, de		; Hyp.cls 7378
            jr c, asm_1_6070_n_nt_rc0		; Hyp.cls 7379
            ex de, hl		; Hyp.cls 7380
asm_1_6070_n_nt_rc0:		; Hyp.cls 7381
            ld (asm_1_6070_n_sv_n), hl		; Hyp.cls 7382
            push hl		; Hyp.cls 7383
            ld hl, (asm_1_6070_n_nt_rsp)         ; from the M4's ROM to the slot [7384]
            ld de, 6		; Hyp.cls 7385
            add hl, de		; Hyp.cls 7386
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 7387
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 7388
            ld (asm_1_6070_n_sv_ss), a		; Hyp.cls 7389
            ld a, 3		; Hyp.cls 7390
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 7391
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7392
            ld (asm_1_6070_n_sv_da), hl		; Hyp.cls 7393
            xor a		; Hyp.cls 7394
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 7395
            call asm_1_6070_n_sv_copy		; Hyp.cls 7396
            pop hl		; Hyp.cls 7397
asm_1_6070_n_nt_rc1:		; Hyp.cls 7398
            ld (asm_1_6070_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [7399]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7400
            ld de, 6		; Hyp.cls 7401
            add hl, de		; Hyp.cls 7402
            ex de, hl		; Hyp.cls 7403
            ld hl, asm_1_6070_n_sv_tmp + 4		; Hyp.cls 7404
            ld bc, 2		; Hyp.cls 7405
            call asm_1_6070_n_sv_out		; Hyp.cls 7406
            jp asm_1_6070_n_nt_ans		; Hyp.cls 7407
; nt_chk - Byte(1): a socket of this slot's (else the request fails)
asm_1_6070_n_nt_chk:		; Hyp.cls 7409
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7410
            cp asm_1_6070_n_NT_N		; Hyp.cls 7411
            jp nc, asm_1_6070_n_nt_chk1		; Hyp.cls 7412
            ld e, a		; Hyp.cls 7413
            ld d, 0		; Hyp.cls 7414
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 7415
            add hl, de		; Hyp.cls 7416
            ld a, (var_hyp_svc_t)		; Hyp.cls 7417
            cp (hl)		; Hyp.cls 7418
            ret z		; Hyp.cls 7419
            jp asm_1_6070_n_sv_err		; Hyp.cls 7420
asm_1_6070_n_nt_chk1:		; Hyp.cls 7421
            cp 255                  ; (255: the lookup's - 22 only) [7422]
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 7423
            ld a, b		; Hyp.cls 7424
            cp 22		; Hyp.cls 7425
            ret z		; Hyp.cls 7426
            jp asm_1_6070_n_sv_err		; Hyp.cls 7427
; nt_close - socket A closed (no longer anyone's)
asm_1_6070_n_nt_close:		; Hyp.cls 7429
    IFDEF NTC_MSXDOS		; Hyp.cls 7430
            jp asm_1_6070_n_es_close             ; zxn: the ESP's link [7431]
    ENDIF		; Hyp.cls 7432
            ld (asm_1_6070_n_nt_pk + 3), a		; Hyp.cls 7433
            cp asm_1_6070_n_NT_N		; Hyp.cls 7434
            jr nc, asm_1_6070_n_nt_cl1		; Hyp.cls 7435
            ld e, a		; Hyp.cls 7436
            ld d, 0		; Hyp.cls 7437
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 7438
            add hl, de		; Hyp.cls 7439
            ld (hl), 0		; Hyp.cls 7440
asm_1_6070_n_nt_cl1:		; Hyp.cls 7441
            ld a, 3		; Hyp.cls 7442
            ld hl, #4333            ; C_NETCLOSE [7443]
            call asm_1_6070_n_nt_hdr		; Hyp.cls 7444
; nt_go - the packet at nt_pk to the M4 (its size first); the answer's first 8 bytes to sv_tmp
asm_1_6070_n_nt_go:		; Hyp.cls 7446
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 7447
            ld bc, #FE00		; Hyp.cls 7448
            ld d, (hl)		; Hyp.cls 7449
            inc d		; Hyp.cls 7450
asm_1_6070_n_nt_go1:		; Hyp.cls 7451
            inc b		; Hyp.cls 7452
            outi		; Hyp.cls 7453
            dec d		; Hyp.cls 7454
            jr nz, asm_1_6070_n_nt_go1		; Hyp.cls 7455
            ld bc, #FC00		; Hyp.cls 7456
            out (c), c		; Hyp.cls 7457
            ld hl, (asm_1_6070_n_nt_rsp)		; Hyp.cls 7458
            ld de, asm_1_6070_n_sv_tmp		; Hyp.cls 7459
            ld bc, 8		; Hyp.cls 7460
; nt_rd - BC bytes of the M4's ROM from HL to DE (here)
asm_1_6070_n_nt_rd:		; Hyp.cls 7462
            push hl		; Hyp.cls 7463
            push de		; Hyp.cls 7464
            push bc		; Hyp.cls 7465
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 7466
            ld c, a		; Hyp.cls 7467
            call #B90F              ; KL ROM SELECT [7468]
            di		; Hyp.cls 7469
            ld (asm_1_6070_n_nt_old), bc		; Hyp.cls 7470
            pop bc		; Hyp.cls 7471
            pop de		; Hyp.cls 7472
            pop hl		; Hyp.cls 7473
            ld a, h		; Hyp.cls 7474
            or #C0		; Hyp.cls 7475
            ld h, a		; Hyp.cls 7476
            ldir		; Hyp.cls 7477
            ld bc, (asm_1_6070_n_nt_old)		; Hyp.cls 7478
            call #B918              ; KL ROM DESELECT [7479]
            di		; Hyp.cls 7480
            ret		; Hyp.cls 7481
; nt_hdr - the packet's size A, its command HL
asm_1_6070_n_nt_hdr:		; Hyp.cls 7483
            ld (asm_1_6070_n_nt_pk), a		; Hyp.cls 7484
            ld (asm_1_6070_n_nt_pk + 1), hl		; Hyp.cls 7485
            ret		; Hyp.cls 7486
; nt_ent - socket A's 16 bytes in the M4's table: HL (255: the first - the lookup's)
asm_1_6070_n_nt_ent:		; Hyp.cls 7488
            cp 255		; Hyp.cls 7489
            jr nz, asm_1_6070_n_nt_e1		; Hyp.cls 7490
            xor a		; Hyp.cls 7491
asm_1_6070_n_nt_e1:		; Hyp.cls 7492
            ld l, a		; Hyp.cls 7493
            ld h, 0		; Hyp.cls 7494
            add hl, hl		; Hyp.cls 7495
            add hl, hl		; Hyp.cls 7496
            add hl, hl		; Hyp.cls 7497
            add hl, hl		; Hyp.cls 7498
            ld de, (asm_1_6070_n_nt_skt)		; Hyp.cls 7499
            add hl, de		; Hyp.cls 7500
            ret		; Hyp.cls 7501
; nt_m4c - the claim on M4 0 held by C (255 CyborgOS, 0 given back)
asm_1_6070_n_nt_m4c:		; Hyp.cls 7503
            push bc		; Hyp.cls 7504
            ld hl, asm_1_6070_n_sv_blk + 1		; Hyp.cls 7505
            ld (hl), 0		; Hyp.cls 7506
            inc hl		; Hyp.cls 7507
            ld (hl), 'M'		; Hyp.cls 7508
            inc hl		; Hyp.cls 7509
            ld (hl), '4'		; Hyp.cls 7510
            ld b, 6		; Hyp.cls 7511
asm_1_6070_n_nt_m4c1:		; Hyp.cls 7512
            inc hl		; Hyp.cls 7513
            ld (hl), ' '		; Hyp.cls 7514
            djnz asm_1_6070_n_nt_m4c1		; Hyp.cls 7515
            call asm_1_6070_n_cl_find		; Hyp.cls 7516
            pop bc		; Hyp.cls 7517
            jr nz, asm_1_6070_n_nt_m4c2		; Hyp.cls 7518
            ld (hl), c              ; (CyborgOS's now - or no one's) [7519]
            ret		; Hyp.cls 7520
asm_1_6070_n_nt_m4c2:		; Hyp.cls 7521
            ld a, c		; Hyp.cls 7522
            or a		; Hyp.cls 7523
            ret z		; Hyp.cls 7524
            ld hl, asm_1_6070_n_sv_cl            ; into a free record [7525]
            ld de, 10		; Hyp.cls 7526
            ld b, asm_1_6070_n_CL_N		; Hyp.cls 7527
asm_1_6070_n_nt_m4c3:		; Hyp.cls 7528
            ld a, (hl)		; Hyp.cls 7529
            or a		; Hyp.cls 7530
            jr z, asm_1_6070_n_nt_m4c4		; Hyp.cls 7531
            add hl, de		; Hyp.cls 7532
            djnz asm_1_6070_n_nt_m4c3		; Hyp.cls 7533
            ret		; Hyp.cls 7534
asm_1_6070_n_nt_m4c4:		; Hyp.cls 7535
            ld (hl), c		; Hyp.cls 7536
            inc hl		; Hyp.cls 7537
            ex de, hl		; Hyp.cls 7538
            ld hl, asm_1_6070_n_sv_blk + 1		; Hyp.cls 7539
            ld bc, 9		; Hyp.cls 7540
            ldir		; Hyp.cls 7541
            ret		; Hyp.cls 7542
; sv_in - BC bytes from the slot's HL to DE (here, in the service page)
asm_1_6070_n_sv_in:		; Hyp.cls 7544
            ld (asm_1_6070_n_sv_sa), hl		; Hyp.cls 7545
            ld (asm_1_6070_n_sv_da), de		; Hyp.cls 7546
            ld (asm_1_6070_n_sv_n), bc		; Hyp.cls 7547
            ld a, 2		; Hyp.cls 7548
            ld (asm_1_6070_n_sv_sk), a		; Hyp.cls 7549
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 7550
            ld (asm_1_6070_n_sv_ss), hl		; Hyp.cls 7551
            ld a, 1		; Hyp.cls 7552
            ld (asm_1_6070_n_sv_dk), a		; Hyp.cls 7553
            ld hl, (var_hyp_svp)		; Hyp.cls 7554
            ld (asm_1_6070_n_sv_ds), hl		; Hyp.cls 7555
            xor a		; Hyp.cls 7556
            ld (asm_1_6070_n_sv_stop), a		; Hyp.cls 7557
            call asm_1_6070_n_sv_copy		; Hyp.cls 7558
            ld a, 2                 ; (the copies to the slot again) [7559]
            ld (asm_1_6070_n_sv_dk), a		; Hyp.cls 7560
            ld hl, (var_hyp_svc_setting)		; Hyp.cls 7561
            ld (asm_1_6070_n_sv_ds), hl		; Hyp.cls 7562
            ret		; Hyp.cls 7563
    IFDEF NTC_MSXDOS		; Hyp.cls 7564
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
asm_1_6070_n_ES_TX:      equ #133B		; Hyp.cls 7577
asm_1_6070_n_ES_RX:      equ #143B		; Hyp.cls 7578
asm_1_6070_n_ES_SEL:     equ #153B		; Hyp.cls 7579
asm_1_6070_n_ES_NL:      equ 5                   ; links (sockets) 0-4 [7580]
asm_1_6070_n_es_net:		; Hyp.cls 7581
            ld b, a                 ; MSX: no network yet (the GR8NET's TCP/IP UNAPI to come) - 20/0 [7582]
            cp 20                   ; says off, the rest of 20 / 21-27 an error. The ESP's code below [7583]
            jp nz, asm_1_6070_n_sv_err           ; isn't reached [7584]
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7585
            or a		; Hyp.cls 7586
            jr z, asm_1_6070_n_es_n0		; Hyp.cls 7587
            jp asm_1_6070_n_sv_err		; Hyp.cls 7588
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7589
            cp 1		; Hyp.cls 7590
            jp z, asm_1_6070_n_es_init		; Hyp.cls 7591
            cp 2		; Hyp.cls 7592
            jp z, asm_1_6070_n_es_off		; Hyp.cls 7593
            cp 8		; Hyp.cls 7594
            jp z, asm_1_6070_n_es_info		; Hyp.cls 7595
            cp 9		; Hyp.cls 7596
            jp z, asm_1_6070_n_es_set		; Hyp.cls 7597
            cp 10		; Hyp.cls 7598
            jp z, asm_1_6070_n_es_list		; Hyp.cls 7599
            jp asm_1_6070_n_nt_20a               ; (3-7: the clock, the host ... - not the network's) [7600]
asm_1_6070_n_es_n0:		; Hyp.cls 7601
            ld a, (asm_1_6070_n_nt_rom)          ; 0: 255 off, else on [7602]
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7603
asm_1_6070_n_es_n1:		; Hyp.cls 7604
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 7605
            inc a		; Hyp.cls 7606
            jp z, asm_1_6070_n_sv_err            ; (no network) [7607]
            call asm_1_6070_n_es_pump		; Hyp.cls 7608
            ld a, (asm_1_6070_n_sv_blk)          ; (the op again: es_pump used B) [7609]
            ld b, a		; Hyp.cls 7610
            cp 21		; Hyp.cls 7611
            jp z, asm_1_6070_n_es_look		; Hyp.cls 7612
            cp 23		; Hyp.cls 7613
            jp z, asm_1_6070_n_es_sock		; Hyp.cls 7614
            call asm_1_6070_n_nt_chk             ; (the rest: one of the slot's sockets) [7615]
            ld a, b		; Hyp.cls 7616
            cp 22		; Hyp.cls 7617
            jp z, asm_1_6070_n_es_stat		; Hyp.cls 7618
            cp 24		; Hyp.cls 7619
            jp z, asm_1_6070_n_es_conn		; Hyp.cls 7620
            cp 25		; Hyp.cls 7621
            jp z, asm_1_6070_n_es_send		; Hyp.cls 7622
            cp 26		; Hyp.cls 7623
            jp z, asm_1_6070_n_es_recv		; Hyp.cls 7624
            ld a, (asm_1_6070_n_sv_blk + 1)      ; 27 [7625]
            call asm_1_6070_n_nt_close		; Hyp.cls 7626
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7627

; 20/1: on - the ESP's UART chosen, 115200 from the video timing's clock, then AT, ATE0, every
; link closed, AT+CIPMUX=1, AT+CIPRECVMODE=1 (a firmware without passive receive: not on)
asm_1_6070_n_es_init:		; Hyp.cls 7631
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 7632
            inc a		; Hyp.cls 7633
            jp nz, asm_1_6070_n_sv_ok            ; (on already) [7634]
            ld bc, asm_1_6070_n_ES_SEL		; Hyp.cls 7635
            xor a		; Hyp.cls 7636
            out (c), a              ; the ESP's UART [7637]
            ld bc, #243B		; Hyp.cls 7638
            ld a, #11		; Hyp.cls 7639
            out (c), a		; Hyp.cls 7640
            inc b		; Hyp.cls 7641
            in a, (c)               ; the video timing: its clock [7642]
            and 7		; Hyp.cls 7643
            add a, a		; Hyp.cls 7644
            ld e, a		; Hyp.cls 7645
            ld d, 0		; Hyp.cls 7646
            ld hl, asm_1_6070_n_es_baud		; Hyp.cls 7647
            add hl, de		; Hyp.cls 7648
            ld e, (hl)		; Hyp.cls 7649
            inc hl		; Hyp.cls 7650
            ld d, (hl)              ; DE = clock / 115200 [7651]
            ld bc, asm_1_6070_n_ES_RX		; Hyp.cls 7652
            ld a, e		; Hyp.cls 7653
            and #7F		; Hyp.cls 7654
            out (c), a              ; its low 7 bits [7655]
            sla e		; Hyp.cls 7656
            rl d		; Hyp.cls 7657
            ld a, d		; Hyp.cls 7658
            and #7F		; Hyp.cls 7659
            or #80		; Hyp.cls 7660
            out (c), a              ; the next 7 [7661]
            call asm_1_6070_n_es_flush		; Hyp.cls 7662
            xor a		; Hyp.cls 7663
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 7664
            ld hl, asm_1_6070_n_es_tab		; Hyp.cls 7665
            ld b, 48		; Hyp.cls 7666
asm_1_6070_n_es_i0:		; Hyp.cls 7667
            ld (hl), a		; Hyp.cls 7668
            inc hl		; Hyp.cls 7669
            djnz asm_1_6070_n_es_i0		; Hyp.cls 7670
            ld hl, asm_1_6070_n_es_s_at          ; AT (twice: the first may meet half a line) [7671]
            call asm_1_6070_n_es_sync		; Hyp.cls 7672
            ld hl, asm_1_6070_n_es_s_at		; Hyp.cls 7673
            call asm_1_6070_n_es_sync		; Hyp.cls 7674
            jr nz, asm_1_6070_n_es_ifail		; Hyp.cls 7675
            ld hl, asm_1_6070_n_es_s_e0		; Hyp.cls 7676
            call asm_1_6070_n_es_sync		; Hyp.cls 7677
            ld hl, asm_1_6070_n_es_s_cl5		; Hyp.cls 7678
            call asm_1_6070_n_es_sync            ; (every link closed: an error is all right) [7679]
            ld hl, asm_1_6070_n_es_s_mux		; Hyp.cls 7680
            call asm_1_6070_n_es_sync		; Hyp.cls 7681
            jr nz, asm_1_6070_n_es_ifail		; Hyp.cls 7682
            ld hl, asm_1_6070_n_es_s_rcv		; Hyp.cls 7683
            call asm_1_6070_n_es_sync		; Hyp.cls 7684
            jr nz, asm_1_6070_n_es_ifail		; Hyp.cls 7685
            xor a		; Hyp.cls 7686
            ld (asm_1_6070_n_nt_rom), a          ; on (0: the ESP, as the M4's ROM number would be) [7687]
            inc a		; Hyp.cls 7688
            ld (var_hyp_ntu), a           ; the network indicator: up [7689]
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7690
asm_1_6070_n_es_ifail:		; Hyp.cls 7691
            ld a, 1		; Hyp.cls 7692
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7693
asm_1_6070_n_es_baud:    dw 243, 248, 256, 260, 269, 278, 286, 234   ; 28.0 28.57 29.46 30 31 32 33 27 MHz / 115200 [7694]

; 20/2: off - every link closed
asm_1_6070_n_es_off:		; Hyp.cls 7697
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 7698
            inc a		; Hyp.cls 7699
            jp z, asm_1_6070_n_sv_ok		; Hyp.cls 7700
            call asm_1_6070_n_es_idle		; Hyp.cls 7701
            ld hl, asm_1_6070_n_es_s_cl5		; Hyp.cls 7702
            call asm_1_6070_n_es_sync		; Hyp.cls 7703
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 7704
            ld b, asm_1_6070_n_NT_N		; Hyp.cls 7705
asm_1_6070_n_es_o1:		; Hyp.cls 7706
            ld (hl), 0		; Hyp.cls 7707
            inc hl		; Hyp.cls 7708
            djnz asm_1_6070_n_es_o1		; Hyp.cls 7709
            ld a, 255		; Hyp.cls 7710
            ld (asm_1_6070_n_nt_rom), a		; Hyp.cls 7711
            xor a		; Hyp.cls 7712
            ld (var_hyp_ntu), a		; Hyp.cls 7713
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7714

; 21: a name looked up (Word(2), Byte(4) its length): AT+CIPDOMAIN="name" - 1: started (22 with
; 255: 5 looking, 0 found, its IP at +4; 255 not found)
asm_1_6070_n_es_look:		; Hyp.cls 7718
            ld a, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7719
            cp 64		; Hyp.cls 7720
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 7721
            ld c, a		; Hyp.cls 7722
            ld b, 0		; Hyp.cls 7723
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7724
            ld de, asm_1_6070_n_nt_pk		; Hyp.cls 7725
            push bc		; Hyp.cls 7726
            call asm_1_6070_n_sv_in		; Hyp.cls 7727
            pop bc		; Hyp.cls 7728
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 7729
            add hl, bc		; Hyp.cls 7730
            ld (hl), 0		; Hyp.cls 7731
            call asm_1_6070_n_es_idle		; Hyp.cls 7732
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 7733
            ld hl, asm_1_6070_n_es_s_dom		; Hyp.cls 7734
            call asm_1_6070_n_es_puts		; Hyp.cls 7735
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 7736
            call asm_1_6070_n_es_puts		; Hyp.cls 7737
            ld a, '"'		; Hyp.cls 7738
            call asm_1_6070_n_es_put		; Hyp.cls 7739
            call asm_1_6070_n_es_crlf		; Hyp.cls 7740
            ld a, 5		; Hyp.cls 7741
            ld (asm_1_6070_n_es_tab + 40), a     ; the lookup's: looking [7742]
            ld a, 5		; Hyp.cls 7743
            ld (asm_1_6070_n_es_bl), a		; Hyp.cls 7744
            ld a, 2		; Hyp.cls 7745
            call asm_1_6070_n_es_start		; Hyp.cls 7746
            ld a, 1		; Hyp.cls 7747
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7748

; 22: socket Byte(1)'s 16 bytes to Word(2) (255: the lookup's) - its state
asm_1_6070_n_es_stat:		; Hyp.cls 7751
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7752
            call asm_1_6070_n_es_ent		; Hyp.cls 7753
            ld de, asm_1_6070_n_sv_tmp		; Hyp.cls 7754
            ld bc, 8		; Hyp.cls 7755
            ldir		; Hyp.cls 7756
            ld hl, asm_1_6070_n_sv_tmp + 8		; Hyp.cls 7757
            ld b, 8		; Hyp.cls 7758
asm_1_6070_n_es_st1:		; Hyp.cls 7759
            ld (hl), 0		; Hyp.cls 7760
            inc hl		; Hyp.cls 7761
            djnz asm_1_6070_n_es_st1		; Hyp.cls 7762
            ld hl, asm_1_6070_n_sv_tmp		; Hyp.cls 7763
            ld de, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7764
            ld bc, 16		; Hyp.cls 7765
            call asm_1_6070_n_sv_out		; Hyp.cls 7766
            ld a, (asm_1_6070_n_sv_tmp)		; Hyp.cls 7767
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7768

; 23: a socket: a free link (255 none)
asm_1_6070_n_es_sock:		; Hyp.cls 7771
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 7772
            ld b, 0		; Hyp.cls 7773
asm_1_6070_n_es_sk1:		; Hyp.cls 7774
            ld a, (hl)		; Hyp.cls 7775
            or a		; Hyp.cls 7776
            jr z, asm_1_6070_n_es_sk2		; Hyp.cls 7777
            inc hl		; Hyp.cls 7778
            inc b		; Hyp.cls 7779
            ld a, b		; Hyp.cls 7780
            cp asm_1_6070_n_ES_NL		; Hyp.cls 7781
            jr c, asm_1_6070_n_es_sk1		; Hyp.cls 7782
            ld a, 255		; Hyp.cls 7783
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7784
asm_1_6070_n_es_sk2:		; Hyp.cls 7785
            ld a, (var_hyp_svc_t)		; Hyp.cls 7786
            ld (hl), a              ; the slot's now [7787]
            ld a, b		; Hyp.cls 7788
            ld (asm_1_6070_n_sv_tmp), a		; Hyp.cls 7789
            call asm_1_6070_n_es_ent		; Hyp.cls 7790
            ld b, 8		; Hyp.cls 7791
asm_1_6070_n_es_sk3:		; Hyp.cls 7792
            ld (hl), 0		; Hyp.cls 7793
            inc hl		; Hyp.cls 7794
            djnz asm_1_6070_n_es_sk3		; Hyp.cls 7795
            ld a, (asm_1_6070_n_sv_tmp)		; Hyp.cls 7796
            jp asm_1_6070_n_nt_ret		; Hyp.cls 7797

; 24: socket Byte(1) connected to IP Byte(2-5), port Word(6): AT+CIPSTART=n,"TCP","a.b.c.d",port
asm_1_6070_n_es_conn:		; Hyp.cls 7800
            call asm_1_6070_n_es_idle		; Hyp.cls 7801
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 7802
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7803
            call asm_1_6070_n_es_ent		; Hyp.cls 7804
            push hl		; Hyp.cls 7805
            ld (hl), 1              ; connecting [7806]
            ld de, 4		; Hyp.cls 7807
            add hl, de		; Hyp.cls 7808
            ex de, hl		; Hyp.cls 7809
            ld hl, asm_1_6070_n_sv_blk + 2       ; its IP kept (NETSTAT) [7810]
            ld bc, 4		; Hyp.cls 7811
            ldir		; Hyp.cls 7812
            pop hl		; Hyp.cls 7813
            ld hl, asm_1_6070_n_es_s_start		; Hyp.cls 7814
            call asm_1_6070_n_es_puts		; Hyp.cls 7815
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7816
            add a, '0'		; Hyp.cls 7817
            call asm_1_6070_n_es_put		; Hyp.cls 7818
            ld hl, asm_1_6070_n_es_s_tcp		; Hyp.cls 7819
            call asm_1_6070_n_es_puts		; Hyp.cls 7820
            ld b, 4		; Hyp.cls 7821
            ld hl, asm_1_6070_n_sv_blk + 2		; Hyp.cls 7822
asm_1_6070_n_es_c1:		; Hyp.cls 7823
            push bc		; Hyp.cls 7824
            push hl		; Hyp.cls 7825
            ld l, (hl)		; Hyp.cls 7826
            ld h, 0		; Hyp.cls 7827
            call asm_1_6070_n_es_putdec		; Hyp.cls 7828
            pop hl		; Hyp.cls 7829
            pop bc		; Hyp.cls 7830
            inc hl		; Hyp.cls 7831
            ld a, b		; Hyp.cls 7832
            cp 1		; Hyp.cls 7833
            ld a, '.'		; Hyp.cls 7834
            call nz, asm_1_6070_n_es_put		; Hyp.cls 7835
            djnz asm_1_6070_n_es_c1		; Hyp.cls 7836
            ld a, '"'		; Hyp.cls 7837
            call asm_1_6070_n_es_put		; Hyp.cls 7838
            ld a, ','		; Hyp.cls 7839
            call asm_1_6070_n_es_put		; Hyp.cls 7840
            ld hl, (asm_1_6070_n_sv_blk + 6)		; Hyp.cls 7841
            call asm_1_6070_n_es_putdec		; Hyp.cls 7842
            call asm_1_6070_n_es_crlf		; Hyp.cls 7843
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7844
            ld (asm_1_6070_n_es_bl), a		; Hyp.cls 7845
            ld a, 3		; Hyp.cls 7846
            call asm_1_6070_n_es_start		; Hyp.cls 7847
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7848

; 25: Word(4) bytes (1-240) from Word(2) sent on socket Byte(1): AT+CIPSEND=n,len, then (es_pump)
; the data at the ESP's > and SEND OK - the state 2 meanwhile
asm_1_6070_n_es_send:		; Hyp.cls 7852
            ld hl, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7853
            ld a, h		; Hyp.cls 7854
            or a		; Hyp.cls 7855
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 7856
            ld a, l		; Hyp.cls 7857
            or a		; Hyp.cls 7858
            jp z, asm_1_6070_n_sv_err		; Hyp.cls 7859
            cp 241		; Hyp.cls 7860
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 7861
            call asm_1_6070_n_es_idle		; Hyp.cls 7862
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 7863
            ld bc, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7864
            ld (asm_1_6070_n_es_sl), bc		; Hyp.cls 7865
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7866
            ld de, asm_1_6070_n_nt_pk		; Hyp.cls 7867
            call asm_1_6070_n_sv_in		; Hyp.cls 7868
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7869
            call asm_1_6070_n_es_ent		; Hyp.cls 7870
            ld (hl), 2              ; sending [7871]
            ld hl, asm_1_6070_n_es_s_send		; Hyp.cls 7872
            call asm_1_6070_n_es_puts		; Hyp.cls 7873
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7874
            add a, '0'		; Hyp.cls 7875
            call asm_1_6070_n_es_put		; Hyp.cls 7876
            ld a, ','		; Hyp.cls 7877
            call asm_1_6070_n_es_put		; Hyp.cls 7878
            ld hl, (asm_1_6070_n_es_sl)		; Hyp.cls 7879
            call asm_1_6070_n_es_putdec		; Hyp.cls 7880
            call asm_1_6070_n_es_crlf		; Hyp.cls 7881
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7882
            ld (asm_1_6070_n_es_bl), a		; Hyp.cls 7883
            ld a, 4		; Hyp.cls 7884
            call asm_1_6070_n_es_start		; Hyp.cls 7885
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7886

; 26: up to Word(4) bytes of socket Byte(1)'s to Word(2) - how many to the request's Word(6). The
; ESP has them (passive): AT+CIPRECVDATA=n,len, its answer +CIPRECVDATA,len:data (or
; +CIPRECVDATA:len,data) waited for here - 160 at most a call (14 ms at 115200: within a frame)
asm_1_6070_n_es_recv:		; Hyp.cls 7891
            ld hl, 0		; Hyp.cls 7892
            ld (asm_1_6070_n_es_rn), hl		; Hyp.cls 7893
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7894
            call asm_1_6070_n_es_ent		; Hyp.cls 7895
            inc hl		; Hyp.cls 7896
            inc hl		; Hyp.cls 7897
            ld a, (hl)		; Hyp.cls 7898
            inc hl		; Hyp.cls 7899
            or (hl)		; Hyp.cls 7900
            jp z, asm_1_6070_n_es_r9             ; (nothing waiting) [7901]
            call asm_1_6070_n_es_idle		; Hyp.cls 7902
            jp nz, asm_1_6070_n_es_r9            ; (the ESP busy: none this time) [7903]
            ld hl, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 7904
            ld de, 161		; Hyp.cls 7905
            or a		; Hyp.cls 7906
            sbc hl, de		; Hyp.cls 7907
            add hl, de		; Hyp.cls 7908
            jr c, asm_1_6070_n_es_r1		; Hyp.cls 7909
            ld hl, 160		; Hyp.cls 7910
asm_1_6070_n_es_r1:		; Hyp.cls 7911
            ld a, h		; Hyp.cls 7912
            or l		; Hyp.cls 7913
            jp z, asm_1_6070_n_es_r9		; Hyp.cls 7914
            push hl		; Hyp.cls 7915
            ld hl, asm_1_6070_n_es_s_rdat		; Hyp.cls 7916
            call asm_1_6070_n_es_puts		; Hyp.cls 7917
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 7918
            add a, '0'		; Hyp.cls 7919
            call asm_1_6070_n_es_put		; Hyp.cls 7920
            ld a, ','		; Hyp.cls 7921
            call asm_1_6070_n_es_put		; Hyp.cls 7922
            pop hl		; Hyp.cls 7923
            call asm_1_6070_n_es_putdec		; Hyp.cls 7924
            call asm_1_6070_n_es_crlf		; Hyp.cls 7925
            ld a, 7                 ; (7: a receive - es_line hands its data line here) [7926]
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 7927
            ld hl, 0		; Hyp.cls 7928
            ld (asm_1_6070_n_es_rn), hl		; Hyp.cls 7929
            call msx_t300		; Hyp.cls 7930
            ld (asm_1_6070_n_es_t0), hl		; Hyp.cls 7931
            call asm_1_6070_n_es_now		; Hyp.cls 7932
            ld (asm_1_6070_n_es_f0), hl		; Hyp.cls 7933
asm_1_6070_n_es_r2:		; Hyp.cls 7934
            call asm_1_6070_n_es_pump            ; until its OK (es_busy 0) - 2 s at most [7935]
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 7936
            or a		; Hyp.cls 7937
            jr z, asm_1_6070_n_es_r3		; Hyp.cls 7938
            call asm_1_6070_n_es_since		; Hyp.cls 7939
            ld de, 100		; Hyp.cls 7940
            or a		; Hyp.cls 7941
            sbc hl, de		; Hyp.cls 7942
            jr c, asm_1_6070_n_es_r2		; Hyp.cls 7943
            xor a		; Hyp.cls 7944
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 7945
asm_1_6070_n_es_r3:		; Hyp.cls 7946
            ld hl, (asm_1_6070_n_es_rn)          ; how many came [7947]
            ld (asm_1_6070_n_es_rn), hl		; Hyp.cls 7948
            ld a, h		; Hyp.cls 7949
            or l		; Hyp.cls 7950
            jr z, asm_1_6070_n_es_r4		; Hyp.cls 7951
            push hl		; Hyp.cls 7952
            ld b, h		; Hyp.cls 7953
            ld c, l		; Hyp.cls 7954
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 7955
            ld de, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 7956
            call asm_1_6070_n_sv_out		; Hyp.cls 7957
            pop bc		; Hyp.cls 7958
asm_1_6070_n_es_r4:		; Hyp.cls 7959
            ld a, (asm_1_6070_n_sv_blk + 1)      ; the bytes waiting less those [7960]
            call asm_1_6070_n_es_ent		; Hyp.cls 7961
            inc hl		; Hyp.cls 7962
            inc hl		; Hyp.cls 7963
            ld e, (hl)		; Hyp.cls 7964
            inc hl		; Hyp.cls 7965
            ld d, (hl)		; Hyp.cls 7966
            ex de, hl		; Hyp.cls 7967
            ld bc, (asm_1_6070_n_es_rn)		; Hyp.cls 7968
            ld a, b		; Hyp.cls 7969
            or c		; Hyp.cls 7970
            jr z, asm_1_6070_n_es_r5             ; (none came: none waiting) [7971]
            or a		; Hyp.cls 7972
            sbc hl, bc		; Hyp.cls 7973
            jr nc, asm_1_6070_n_es_r6		; Hyp.cls 7974
asm_1_6070_n_es_r5:		; Hyp.cls 7975
            ld hl, 0		; Hyp.cls 7976
asm_1_6070_n_es_r6:		; Hyp.cls 7977
            ex de, hl		; Hyp.cls 7978
            ld (hl), d		; Hyp.cls 7979
            dec hl		; Hyp.cls 7980
            ld (hl), e		; Hyp.cls 7981
asm_1_6070_n_es_r9:		; Hyp.cls 7982
            ld hl, (asm_1_6070_n_es_rn)		; Hyp.cls 7983
            ld (asm_1_6070_n_sv_tmp + 4), hl     ; how many: to the request's Word(6) [7984]
            ld hl, (var_hyp_svc_p)		; Hyp.cls 7985
            ld de, 6		; Hyp.cls 7986
            add hl, de		; Hyp.cls 7987
            ex de, hl		; Hyp.cls 7988
            ld hl, asm_1_6070_n_sv_tmp + 4		; Hyp.cls 7989
            ld bc, 2		; Hyp.cls 7990
            call asm_1_6070_n_sv_out		; Hyp.cls 7991
            jp asm_1_6070_n_sv_ok		; Hyp.cls 7992

; 20/8: the details (IPCONFIG) - 64 bytes to Word(2), as the CPC's: AT+CWJAP_CUR? (the network's
; name, the signal), AT+CIPSTA_CUR? (the IP, gateway, netmask), AT+CIPSTAMAC_CUR? (the MAC)
asm_1_6070_n_es_info:		; Hyp.cls 7996
            ld hl, asm_1_6070_n_nt_pk + 192		; Hyp.cls 7997
            ld b, 64		; Hyp.cls 7998
asm_1_6070_n_es_fz:		; Hyp.cls 7999
            ld (hl), 0		; Hyp.cls 8000
            inc hl		; Hyp.cls 8001
            djnz asm_1_6070_n_es_fz		; Hyp.cls 8002
            ld a, 255		; Hyp.cls 8003
            ld (asm_1_6070_n_nt_pk + 193), a		; Hyp.cls 8004
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 8005
            inc a		; Hyp.cls 8006
            jr z, asm_1_6070_n_es_f9		; Hyp.cls 8007
            ld a, 1		; Hyp.cls 8008
            ld (asm_1_6070_n_nt_pk + 192), a     ; on [8009]
            call asm_1_6070_n_es_idle		; Hyp.cls 8010
            jr nz, asm_1_6070_n_es_f9		; Hyp.cls 8011
            ld a, 1		; Hyp.cls 8012
            ld (asm_1_6070_n_es_cap), a          ; (lines starting +CWJAP / +CIPSTA: es_capl) [8013]
            ld hl, asm_1_6070_n_es_s_jap		; Hyp.cls 8014
            call asm_1_6070_n_es_sync		; Hyp.cls 8015
            ld hl, asm_1_6070_n_es_s_sta		; Hyp.cls 8016
            call asm_1_6070_n_es_sync		; Hyp.cls 8017
            ld hl, asm_1_6070_n_es_s_mac		; Hyp.cls 8018
            call asm_1_6070_n_es_sync		; Hyp.cls 8019
            xor a		; Hyp.cls 8020
            ld (asm_1_6070_n_es_cap), a		; Hyp.cls 8021
asm_1_6070_n_es_f9:		; Hyp.cls 8022
            ld hl, asm_1_6070_n_nt_pk + 192		; Hyp.cls 8023
            ld de, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 8024
            ld bc, 64		; Hyp.cls 8025
            call asm_1_6070_n_sv_out		; Hyp.cls 8026
            ld a, (asm_1_6070_n_nt_pk + 192)		; Hyp.cls 8027
            jp asm_1_6070_n_nt_ret		; Hyp.cls 8028

; 20/9: the network joined - Word(2), Byte(4): name,password -> AT+CWJAP_DEF="name","password"
; (kept by the ESP; in the background: IPCONFIG shows it when joined)
asm_1_6070_n_es_set:		; Hyp.cls 8032
            ld a, (asm_1_6070_n_sv_blk + 4)		; Hyp.cls 8033
            cp 100		; Hyp.cls 8034
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 8035
            ld c, a		; Hyp.cls 8036
            ld b, 0		; Hyp.cls 8037
            ld hl, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 8038
            ld de, asm_1_6070_n_nt_pk		; Hyp.cls 8039
            push bc		; Hyp.cls 8040
            call asm_1_6070_n_sv_in		; Hyp.cls 8041
            pop bc		; Hyp.cls 8042
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 8043
            add hl, bc		; Hyp.cls 8044
            ld (hl), 0		; Hyp.cls 8045
            call asm_1_6070_n_es_idle		; Hyp.cls 8046
            jp nz, asm_1_6070_n_sv_err		; Hyp.cls 8047
            ld hl, asm_1_6070_n_es_s_join		; Hyp.cls 8048
            call asm_1_6070_n_es_puts		; Hyp.cls 8049
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 8050
asm_1_6070_n_es_j1:		; Hyp.cls 8051
            ld a, (hl)		; Hyp.cls 8052
            or a		; Hyp.cls 8053
            jr z, asm_1_6070_n_es_j2		; Hyp.cls 8054
            cp ','		; Hyp.cls 8055
            jr nz, asm_1_6070_n_es_j3		; Hyp.cls 8056
            ld a, '"'		; Hyp.cls 8057
            call asm_1_6070_n_es_put		; Hyp.cls 8058
            ld a, ','		; Hyp.cls 8059
            call asm_1_6070_n_es_put		; Hyp.cls 8060
            ld a, '"'		; Hyp.cls 8061
asm_1_6070_n_es_j3:		; Hyp.cls 8062
            call asm_1_6070_n_es_put		; Hyp.cls 8063
            inc hl		; Hyp.cls 8064
            jr asm_1_6070_n_es_j1		; Hyp.cls 8065
asm_1_6070_n_es_j2:		; Hyp.cls 8066
            ld a, '"'		; Hyp.cls 8067
            call asm_1_6070_n_es_put		; Hyp.cls 8068
            call asm_1_6070_n_es_crlf		; Hyp.cls 8069
            ld a, 1		; Hyp.cls 8070
            call asm_1_6070_n_es_start		; Hyp.cls 8071
            jp asm_1_6070_n_sv_ok		; Hyp.cls 8072

; 20/10: the sockets (NETSTAT) - 8 bytes each to Word(2): the slot, the state, the bytes
; waiting, the IP - A how many in use
asm_1_6070_n_es_list:		; Hyp.cls 8076
            ld hl, asm_1_6070_n_nt_pk + 192		; Hyp.cls 8077
            ld b, 64		; Hyp.cls 8078
asm_1_6070_n_es_l0:		; Hyp.cls 8079
            ld (hl), 0		; Hyp.cls 8080
            inc hl		; Hyp.cls 8081
            djnz asm_1_6070_n_es_l0		; Hyp.cls 8082
            ld c, 0		; Hyp.cls 8083
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 8084
            inc a		; Hyp.cls 8085
            jr z, asm_1_6070_n_es_l9		; Hyp.cls 8086
            ld b, 0		; Hyp.cls 8087
asm_1_6070_n_es_l1:		; Hyp.cls 8088
            push bc		; Hyp.cls 8089
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 8090
            ld e, b		; Hyp.cls 8091
            ld d, 0		; Hyp.cls 8092
            add hl, de		; Hyp.cls 8093
            ld a, (hl)		; Hyp.cls 8094
            or a		; Hyp.cls 8095
            jr z, asm_1_6070_n_es_l2		; Hyp.cls 8096
            ld l, b		; Hyp.cls 8097
            ld h, 0		; Hyp.cls 8098
            add hl, hl		; Hyp.cls 8099
            add hl, hl		; Hyp.cls 8100
            add hl, hl		; Hyp.cls 8101
            ld de, asm_1_6070_n_nt_pk + 192		; Hyp.cls 8102
            add hl, de		; Hyp.cls 8103
            ld (hl), a              ; the slot [8104]
            inc hl		; Hyp.cls 8105
            push hl		; Hyp.cls 8106
            ld a, b		; Hyp.cls 8107
            call asm_1_6070_n_es_ent		; Hyp.cls 8108
            pop de		; Hyp.cls 8109
            ldi                     ; the state [8110]
            inc hl		; Hyp.cls 8111
            ldi                     ; the bytes waiting [8112]
            ldi		; Hyp.cls 8113
            ldi                     ; the IP [8114]
            ldi		; Hyp.cls 8115
            ldi		; Hyp.cls 8116
            ldi		; Hyp.cls 8117
            pop bc		; Hyp.cls 8118
            inc c		; Hyp.cls 8119
            push bc		; Hyp.cls 8120
asm_1_6070_n_es_l2:		; Hyp.cls 8121
            pop bc		; Hyp.cls 8122
            inc b		; Hyp.cls 8123
            ld a, b		; Hyp.cls 8124
            cp asm_1_6070_n_ES_NL		; Hyp.cls 8125
            jr c, asm_1_6070_n_es_l1		; Hyp.cls 8126
asm_1_6070_n_es_l9:		; Hyp.cls 8127
            ld a, c		; Hyp.cls 8128
            ld (asm_1_6070_n_sv_tmp), a		; Hyp.cls 8129
            ld hl, asm_1_6070_n_nt_pk + 192		; Hyp.cls 8130
            ld de, (asm_1_6070_n_sv_blk + 2)		; Hyp.cls 8131
            ld bc, 64		; Hyp.cls 8132
            call asm_1_6070_n_sv_out		; Hyp.cls 8133
            ld a, (asm_1_6070_n_sv_tmp)		; Hyp.cls 8134
            jp asm_1_6070_n_nt_ret		; Hyp.cls 8135

; es_close - link A closed (nt_close's, on the Next): no longer anyone's; AT+CIPCLOSE=n if it was
; connected (in the background)
asm_1_6070_n_es_close:		; Hyp.cls 8139
            cp asm_1_6070_n_ES_NL		; Hyp.cls 8140
            ret nc		; Hyp.cls 8141
            ld c, a		; Hyp.cls 8142
            ld e, a		; Hyp.cls 8143
            ld d, 0		; Hyp.cls 8144
            ld hl, asm_1_6070_n_nt_own		; Hyp.cls 8145
            add hl, de		; Hyp.cls 8146
            ld (hl), 0		; Hyp.cls 8147
            ld a, c		; Hyp.cls 8148
            call asm_1_6070_n_es_ent		; Hyp.cls 8149
            ld a, (hl)		; Hyp.cls 8150
            ld (hl), 0		; Hyp.cls 8151
            inc hl		; Hyp.cls 8152
            ld (hl), 0		; Hyp.cls 8153
            inc hl		; Hyp.cls 8154
            ld (hl), 0		; Hyp.cls 8155
            inc hl		; Hyp.cls 8156
            ld (hl), 0		; Hyp.cls 8157
            cp 3		; Hyp.cls 8158
            ret z                   ; (closed already) [8159]
            ld a, (asm_1_6070_n_nt_rom)		; Hyp.cls 8160
            inc a		; Hyp.cls 8161
            ret z		; Hyp.cls 8162
            push bc		; Hyp.cls 8163
            call asm_1_6070_n_es_idle		; Hyp.cls 8164
            pop bc		; Hyp.cls 8165
            ret nz		; Hyp.cls 8166
            ld hl, asm_1_6070_n_es_s_close		; Hyp.cls 8167
            call asm_1_6070_n_es_puts		; Hyp.cls 8168
            ld a, c		; Hyp.cls 8169
            add a, '0'		; Hyp.cls 8170
            call asm_1_6070_n_es_put		; Hyp.cls 8171
            call asm_1_6070_n_es_crlf		; Hyp.cls 8172
            ld a, 6		; Hyp.cls 8173
            jp asm_1_6070_n_es_start		; Hyp.cls 8174

; ---- the ESP's talk
; es_start - a command sent (kind A: 1 OK / ERROR awaited, 2 a lookup, 3 a connect, 4 a send's >,
; 6 a close): in flight from now (es_pump moves it on); its clock started
asm_1_6070_n_es_start:		; Hyp.cls 8179
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 8180
            call msx_t300		; Hyp.cls 8181
            ld (asm_1_6070_n_es_t0), hl		; Hyp.cls 8182
            ret		; Hyp.cls 8183
; es_now - HL = frames counted from the raster (a service runs with interrupts off: the clock
; stands still, so a wait here counts the raster's returns to its top - called often enough to see
; each: every wait below calls it each time round)
asm_1_6070_n_es_now:		; Hyp.cls 8187
            push bc		; Hyp.cls 8188
            push de		; Hyp.cls 8189
            ld bc, #243B		; Hyp.cls 8190
asm_1_6070_n_es_nw1:		; Hyp.cls 8191
            ld a, #1E		; Hyp.cls 8192
            out (c), a		; Hyp.cls 8193
            inc b		; Hyp.cls 8194
            in d, (c)		; Hyp.cls 8195
            dec b		; Hyp.cls 8196
            ld a, #1F		; Hyp.cls 8197
            out (c), a		; Hyp.cls 8198
            inc b		; Hyp.cls 8199
            in e, (c)		; Hyp.cls 8200
            dec b		; Hyp.cls 8201
            ld a, #1E		; Hyp.cls 8202
            out (c), a		; Hyp.cls 8203
            inc b		; Hyp.cls 8204
            in a, (c)		; Hyp.cls 8205
            dec b		; Hyp.cls 8206
            cp d		; Hyp.cls 8207
            jr nz, asm_1_6070_n_es_nw1		; Hyp.cls 8208
            and 1		; Hyp.cls 8209
            ld d, a                 ; DE = the line now [8210]
            ld hl, (asm_1_6070_n_es_lln)		; Hyp.cls 8211
            ld (asm_1_6070_n_es_lln), de		; Hyp.cls 8212
            or a		; Hyp.cls 8213
            sbc hl, de		; Hyp.cls 8214
            jr c, asm_1_6070_n_es_nw2		; Hyp.cls 8215
            jr z, asm_1_6070_n_es_nw2		; Hyp.cls 8216
            ld hl, (asm_1_6070_n_es_frm)         ; (lower than before: a new frame) [8217]
            inc hl		; Hyp.cls 8218
            ld (asm_1_6070_n_es_frm), hl		; Hyp.cls 8219
asm_1_6070_n_es_nw2:		; Hyp.cls 8220
            ld hl, (asm_1_6070_n_es_frm)		; Hyp.cls 8221
            pop de		; Hyp.cls 8222
            pop bc		; Hyp.cls 8223
            ret		; Hyp.cls 8224
; es_since - HL = frames since es_f0
asm_1_6070_n_es_since:		; Hyp.cls 8226
            call asm_1_6070_n_es_now		; Hyp.cls 8227
            ld de, (asm_1_6070_n_es_f0)		; Hyp.cls 8228
            or a		; Hyp.cls 8229
            sbc hl, de		; Hyp.cls 8230
            ret		; Hyp.cls 8231
; es_idle - NZ when a command is still in flight after waiting (0.3 s) for it
asm_1_6070_n_es_idle:		; Hyp.cls 8233
            call asm_1_6070_n_es_now		; Hyp.cls 8234
            ld (asm_1_6070_n_es_f0), hl		; Hyp.cls 8235
asm_1_6070_n_es_id1:		; Hyp.cls 8236
            call asm_1_6070_n_es_pump		; Hyp.cls 8237
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 8238
            or a		; Hyp.cls 8239
            ret z		; Hyp.cls 8240
            call asm_1_6070_n_es_since		; Hyp.cls 8241
            ld de, 15		; Hyp.cls 8242
            or a		; Hyp.cls 8243
            sbc hl, de		; Hyp.cls 8244
            jr c, asm_1_6070_n_es_id1		; Hyp.cls 8245
            or 1		; Hyp.cls 8246
            ret		; Hyp.cls 8247
; es_sync - command HL sent, its OK / ERROR waited for (1 s): Z when OK
asm_1_6070_n_es_sync:		; Hyp.cls 8249
            call asm_1_6070_n_es_puts		; Hyp.cls 8250
            call asm_1_6070_n_es_crlf		; Hyp.cls 8251
            ld a, 1		; Hyp.cls 8252
            call asm_1_6070_n_es_start		; Hyp.cls 8253
            call asm_1_6070_n_es_now		; Hyp.cls 8254
            ld (asm_1_6070_n_es_f0), hl		; Hyp.cls 8255
asm_1_6070_n_es_sy1:		; Hyp.cls 8256
            call asm_1_6070_n_es_pump		; Hyp.cls 8257
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 8258
            or a		; Hyp.cls 8259
            jr z, asm_1_6070_n_es_sy2		; Hyp.cls 8260
            call asm_1_6070_n_es_since		; Hyp.cls 8261
            ld de, 50		; Hyp.cls 8262
            or a		; Hyp.cls 8263
            sbc hl, de		; Hyp.cls 8264
            jr c, asm_1_6070_n_es_sy1		; Hyp.cls 8265
            xor a		; Hyp.cls 8266
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 8267
            or 1		; Hyp.cls 8268
            ret		; Hyp.cls 8269
asm_1_6070_n_es_sy2:		; Hyp.cls 8270
            ld a, (asm_1_6070_n_es_res)		; Hyp.cls 8271
            or a		; Hyp.cls 8272
            ret		; Hyp.cls 8273
; es_pump - what the ESP has said read: lines (es_line); a send's > (its data sent); a
; receive's data (es_busy 7: the count after +CIPRECVDATA, then that many bytes); and a command
; that has waited 15 s given up
asm_1_6070_n_es_pump:		; Hyp.cls 8277
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 8278
            or a		; Hyp.cls 8279
            jr z, asm_1_6070_n_es_pu1		; Hyp.cls 8280
            call msx_t300		; Hyp.cls 8281
            ld de, (asm_1_6070_n_es_t0)		; Hyp.cls 8282
            or a		; Hyp.cls 8283
            sbc hl, de		; Hyp.cls 8284
            ld de, 4500		; Hyp.cls 8285
            or a		; Hyp.cls 8286
            sbc hl, de		; Hyp.cls 8287
            jr c, asm_1_6070_n_es_pu1		; Hyp.cls 8288
            call asm_1_6070_n_es_fail            ; (15 s: no answer) [8289]
asm_1_6070_n_es_pu1:		; Hyp.cls 8290
            ld bc, asm_1_6070_n_ES_TX		; Hyp.cls 8291
            in a, (c)		; Hyp.cls 8292
            and 1		; Hyp.cls 8293
            ret z		; Hyp.cls 8294
            ld bc, asm_1_6070_n_ES_RX		; Hyp.cls 8295
            in a, (c)		; Hyp.cls 8296
            ld c, a		; Hyp.cls 8297
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 8298
            cp 4		; Hyp.cls 8299
            jr nz, asm_1_6070_n_es_pu2		; Hyp.cls 8300
            ld a, c		; Hyp.cls 8301
            cp '>'		; Hyp.cls 8302
            jr nz, asm_1_6070_n_es_pu2		; Hyp.cls 8303
            call asm_1_6070_n_es_data            ; the send's data, now [8304]
            jr asm_1_6070_n_es_pu1		; Hyp.cls 8305
asm_1_6070_n_es_pu2:		; Hyp.cls 8306
            ld a, c		; Hyp.cls 8307
            cp 13		; Hyp.cls 8308
            jr z, asm_1_6070_n_es_pu1		; Hyp.cls 8309
            cp 10		; Hyp.cls 8310
            jr z, asm_1_6070_n_es_pu4		; Hyp.cls 8311
            ld hl, asm_1_6070_n_es_lp		; Hyp.cls 8312
            ld e, (hl)		; Hyp.cls 8313
            ld a, e		; Hyp.cls 8314
            cp 95		; Hyp.cls 8315
            jr nc, asm_1_6070_n_es_pu1		; Hyp.cls 8316
            inc (hl)		; Hyp.cls 8317
            ld d, 0		; Hyp.cls 8318
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8319
            add hl, de		; Hyp.cls 8320
            ld (hl), c		; Hyp.cls 8321
            inc hl		; Hyp.cls 8322
            ld (hl), 0		; Hyp.cls 8323
            ld a, (asm_1_6070_n_es_busy)         ; a receive: +CIPRECVDATA,n: (or :n,) - the data follows now [8324]
            cp 7		; Hyp.cls 8325
            jr nz, asm_1_6070_n_es_pu1		; Hyp.cls 8326
            ld a, c		; Hyp.cls 8327
            cp ':'		; Hyp.cls 8328
            jr z, asm_1_6070_n_es_pu3		; Hyp.cls 8329
            cp ','		; Hyp.cls 8330
            jr nz, asm_1_6070_n_es_pu1		; Hyp.cls 8331
asm_1_6070_n_es_pu3:		; Hyp.cls 8332
            call asm_1_6070_n_es_rhead		; Hyp.cls 8333
            jr asm_1_6070_n_es_pu1		; Hyp.cls 8334
asm_1_6070_n_es_pu4:		; Hyp.cls 8335
            ld a, (asm_1_6070_n_es_lp)		; Hyp.cls 8336
            or a		; Hyp.cls 8337
            call nz, asm_1_6070_n_es_line		; Hyp.cls 8338
            xor a		; Hyp.cls 8339
            ld (asm_1_6070_n_es_lp), a		; Hyp.cls 8340
            ld (asm_1_6070_n_es_ln), a		; Hyp.cls 8341
            jr asm_1_6070_n_es_pu1		; Hyp.cls 8342
; es_rhead - in a receive, es_ln so far "+CIPRECVDATA,n:" or "+CIPRECVDATA:n," : n read, then
; that many bytes into nt_pk (es_rn)
asm_1_6070_n_es_rhead:		; Hyp.cls 8345
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8346
            ld de, asm_1_6070_n_es_k_rdat		; Hyp.cls 8347
            call asm_1_6070_n_es_pfx		; Hyp.cls 8348
            ret nz		; Hyp.cls 8349
            ld a, (hl)              ; the count: after , or : [8350]
            cp ','		; Hyp.cls 8351
            jr z, asm_1_6070_n_es_rh1		; Hyp.cls 8352
            cp ':'		; Hyp.cls 8353
            ret nz		; Hyp.cls 8354
asm_1_6070_n_es_rh1:		; Hyp.cls 8355
            inc hl		; Hyp.cls 8356
            ld a, (hl)		; Hyp.cls 8357
            cp '0'		; Hyp.cls 8358
            ret c		; Hyp.cls 8359
            cp '9' + 1		; Hyp.cls 8360
            ret nc		; Hyp.cls 8361
            call asm_1_6070_n_es_num             ; DE = n, HL past it [8362]
            ld a, (hl)		; Hyp.cls 8363
            or a		; Hyp.cls 8364
            jr nz, asm_1_6070_n_es_rh2           ; (no separator yet: not all there) [8365]
            ret		; Hyp.cls 8366
asm_1_6070_n_es_rh2:		; Hyp.cls 8367
            ld a, (asm_1_6070_n_es_lp)           ; ("+CIPRECVDATA:n," ends with , ; ",n:" with : - the last character) [8368]
            dec a		; Hyp.cls 8369
            ld c, a		; Hyp.cls 8370
            ld b, 0		; Hyp.cls 8371
            push hl		; Hyp.cls 8372
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8373
            add hl, bc		; Hyp.cls 8374
            ld a, (hl)		; Hyp.cls 8375
            pop hl		; Hyp.cls 8376
            ld b, a		; Hyp.cls 8377
            ld a, (asm_1_6070_n_es_ln + 12)      ; the character after +CIPRECVDATA [8378]
            cp ','		; Hyp.cls 8379
            jr nz, asm_1_6070_n_es_rh3		; Hyp.cls 8380
            ld a, b		; Hyp.cls 8381
            cp ':'		; Hyp.cls 8382
            ret nz		; Hyp.cls 8383
            jr asm_1_6070_n_es_rh4		; Hyp.cls 8384
asm_1_6070_n_es_rh3:		; Hyp.cls 8385
            ld a, b		; Hyp.cls 8386
            cp ','		; Hyp.cls 8387
            ret nz		; Hyp.cls 8388
asm_1_6070_n_es_rh4:		; Hyp.cls 8389
            ld hl, 160              ; (no more than asked: 160) [8390]
            or a		; Hyp.cls 8391
            sbc hl, de		; Hyp.cls 8392
            ret c		; Hyp.cls 8393
            ld (asm_1_6070_n_es_rn), de		; Hyp.cls 8394
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 8395
asm_1_6070_n_es_rh5:		; Hyp.cls 8396
            ld a, d		; Hyp.cls 8397
            or e		; Hyp.cls 8398
            jr z, asm_1_6070_n_es_rh7		; Hyp.cls 8399
            push hl		; Hyp.cls 8400
            push de		; Hyp.cls 8401
            call asm_1_6070_n_es_now             ; (each byte waited for - 0.5 s) [8402]
            ld (asm_1_6070_n_es_f1), hl		; Hyp.cls 8403
            pop de		; Hyp.cls 8404
            pop hl		; Hyp.cls 8405
asm_1_6070_n_es_rh6:		; Hyp.cls 8406
            ld bc, asm_1_6070_n_ES_TX		; Hyp.cls 8407
            in a, (c)		; Hyp.cls 8408
            and 1		; Hyp.cls 8409
            jr nz, asm_1_6070_n_es_rh8		; Hyp.cls 8410
            push hl		; Hyp.cls 8411
            push de		; Hyp.cls 8412
            call asm_1_6070_n_es_now		; Hyp.cls 8413
            ld de, (asm_1_6070_n_es_f1)		; Hyp.cls 8414
            or a		; Hyp.cls 8415
            sbc hl, de		; Hyp.cls 8416
            ld de, 25		; Hyp.cls 8417
            or a		; Hyp.cls 8418
            sbc hl, de		; Hyp.cls 8419
            pop de		; Hyp.cls 8420
            pop hl		; Hyp.cls 8421
            jr c, asm_1_6070_n_es_rh6		; Hyp.cls 8422
            jr asm_1_6070_n_es_rh7		; Hyp.cls 8423
asm_1_6070_n_es_rh8:		; Hyp.cls 8424
            ld bc, asm_1_6070_n_ES_RX		; Hyp.cls 8425
            in a, (c)		; Hyp.cls 8426
            ld (hl), a		; Hyp.cls 8427
            inc hl		; Hyp.cls 8428
            dec de		; Hyp.cls 8429
            jr asm_1_6070_n_es_rh5		; Hyp.cls 8430
asm_1_6070_n_es_rh7:		; Hyp.cls 8431
            xor a		; Hyp.cls 8432
            ld (asm_1_6070_n_es_lp), a		; Hyp.cls 8433
            ld (asm_1_6070_n_es_ln), a		; Hyp.cls 8434
            ret		; Hyp.cls 8435
; es_data - the send's bytes (nt_pk, es_sl) to the ESP: then SEND OK awaited (5)
asm_1_6070_n_es_data:		; Hyp.cls 8437
            ld hl, asm_1_6070_n_nt_pk		; Hyp.cls 8438
            ld de, (asm_1_6070_n_es_sl)		; Hyp.cls 8439
asm_1_6070_n_es_da1:		; Hyp.cls 8440
            ld a, d		; Hyp.cls 8441
            or e		; Hyp.cls 8442
            jr z, asm_1_6070_n_es_da2		; Hyp.cls 8443
            ld a, (hl)		; Hyp.cls 8444
            call asm_1_6070_n_es_put		; Hyp.cls 8445
            inc hl		; Hyp.cls 8446
            dec de		; Hyp.cls 8447
            jr asm_1_6070_n_es_da1		; Hyp.cls 8448
asm_1_6070_n_es_da2:		; Hyp.cls 8449
            ld a, 5		; Hyp.cls 8450
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 8451
            ret		; Hyp.cls 8452
; es_line - a line the ESP said (es_ln, es_lp long)
asm_1_6070_n_es_line:		; Hyp.cls 8454
            ld a, (asm_1_6070_n_es_cap)          ; (IPCONFIG's: its lines first) [8455]
            or a		; Hyp.cls 8456
            call nz, asm_1_6070_n_es_capl		; Hyp.cls 8457
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8458
            ld de, asm_1_6070_n_es_k_ok		; Hyp.cls 8459
            call asm_1_6070_n_es_pfz		; Hyp.cls 8460
            jp z, asm_1_6070_n_es_ok		; Hyp.cls 8461
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8462
            ld de, asm_1_6070_n_es_k_sendok		; Hyp.cls 8463
            call asm_1_6070_n_es_pfz		; Hyp.cls 8464
            jp z, asm_1_6070_n_es_sendok		; Hyp.cls 8465
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8466
            ld de, asm_1_6070_n_es_k_err		; Hyp.cls 8467
            call asm_1_6070_n_es_pfz		; Hyp.cls 8468
            jp z, asm_1_6070_n_es_err		; Hyp.cls 8469
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8470
            ld de, asm_1_6070_n_es_k_fail		; Hyp.cls 8471
            call asm_1_6070_n_es_pfx		; Hyp.cls 8472
            jp z, asm_1_6070_n_es_err		; Hyp.cls 8473
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8474
            ld de, asm_1_6070_n_es_k_sfail		; Hyp.cls 8475
            call asm_1_6070_n_es_pfz		; Hyp.cls 8476
            jp z, asm_1_6070_n_es_err		; Hyp.cls 8477
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8478
            ld de, asm_1_6070_n_es_k_dom		; Hyp.cls 8479
            call asm_1_6070_n_es_pfx		; Hyp.cls 8480
            jp z, asm_1_6070_n_es_dom		; Hyp.cls 8481
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8482
            ld de, asm_1_6070_n_es_k_ipd		; Hyp.cls 8483
            call asm_1_6070_n_es_pfx		; Hyp.cls 8484
            jp z, asm_1_6070_n_es_ipd		; Hyp.cls 8485
            ld a, (asm_1_6070_n_es_ln)           ; n,CONNECT / n,CLOSED / n,CONNECT FAIL [8486]
            sub '0'		; Hyp.cls 8487
            cp asm_1_6070_n_ES_NL		; Hyp.cls 8488
            ret nc		; Hyp.cls 8489
            ld c, a		; Hyp.cls 8490
            ld a, (asm_1_6070_n_es_ln + 1)		; Hyp.cls 8491
            cp ','		; Hyp.cls 8492
            ret nz		; Hyp.cls 8493
            ld hl, asm_1_6070_n_es_ln + 2		; Hyp.cls 8494
            ld de, asm_1_6070_n_es_k_conn		; Hyp.cls 8495
            call asm_1_6070_n_es_pfz		; Hyp.cls 8496
            jp z, asm_1_6070_n_es_lconn		; Hyp.cls 8497
            ld hl, asm_1_6070_n_es_ln + 2		; Hyp.cls 8498
            ld de, asm_1_6070_n_es_k_closed		; Hyp.cls 8499
            call asm_1_6070_n_es_pfz		; Hyp.cls 8500
            ret nz		; Hyp.cls 8501
            ld a, c                 ; closed: by the other end (or by us) [8502]
            call asm_1_6070_n_es_ent		; Hyp.cls 8503
            ld (hl), 3		; Hyp.cls 8504
            ret		; Hyp.cls 8505
asm_1_6070_n_es_lconn:		; Hyp.cls 8506
            ld a, c		; Hyp.cls 8507
            call asm_1_6070_n_es_ent		; Hyp.cls 8508
            ld (hl), 0              ; connected: ready [8509]
            ret		; Hyp.cls 8510
asm_1_6070_n_es_ok:		; Hyp.cls 8511
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 8512
            cp 4		; Hyp.cls 8513
            ret z                   ; (a send: its > comes next) [8514]
            cp 5		; Hyp.cls 8515
            ret z                   ; (a send: SEND OK comes next) [8516]
            cp 7		; Hyp.cls 8517
            jr z, asm_1_6070_n_es_ok7		; Hyp.cls 8518
            cp 2		; Hyp.cls 8519
            jr nz, asm_1_6070_n_es_ok1		; Hyp.cls 8520
            ld a, (asm_1_6070_n_es_tab + 40)     ; a lookup ended without an address: not found [8521]
            cp 5		; Hyp.cls 8522
            jr nz, asm_1_6070_n_es_ok1		; Hyp.cls 8523
            ld a, 255		; Hyp.cls 8524
            ld (asm_1_6070_n_es_tab + 40), a		; Hyp.cls 8525
asm_1_6070_n_es_ok1:		; Hyp.cls 8526
            cp 3		; Hyp.cls 8527
            jr nz, asm_1_6070_n_es_ok2		; Hyp.cls 8528
            ld a, (asm_1_6070_n_es_bl)           ; a connect's OK: ready (its n,CONNECT may come first) [8529]
            call asm_1_6070_n_es_ent		; Hyp.cls 8530
            ld (hl), 0		; Hyp.cls 8531
asm_1_6070_n_es_ok2:		; Hyp.cls 8532
            xor a		; Hyp.cls 8533
            ld (asm_1_6070_n_es_res), a		; Hyp.cls 8534
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 8535
            ret		; Hyp.cls 8536
asm_1_6070_n_es_ok7:		; Hyp.cls 8537
            xor a		; Hyp.cls 8538
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 8539
            ret		; Hyp.cls 8540
asm_1_6070_n_es_sendok:		; Hyp.cls 8541
            ld a, (asm_1_6070_n_es_bl)		; Hyp.cls 8542
            call asm_1_6070_n_es_ent		; Hyp.cls 8543
            ld (hl), 0              ; sent: ready [8544]
            xor a		; Hyp.cls 8545
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 8546
            ret		; Hyp.cls 8547
asm_1_6070_n_es_err:		; Hyp.cls 8548
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 8549
            or a		; Hyp.cls 8550
            ret z		; Hyp.cls 8551
asm_1_6070_n_es_fail:                            ; the command in flight failed [8552]
            ld a, (asm_1_6070_n_es_busy)		; Hyp.cls 8553
            cp 1		; Hyp.cls 8554
            jr z, asm_1_6070_n_es_e1		; Hyp.cls 8555
            cp 6		; Hyp.cls 8556
            jr z, asm_1_6070_n_es_e1		; Hyp.cls 8557
            cp 7		; Hyp.cls 8558
            jr z, asm_1_6070_n_es_e1		; Hyp.cls 8559
            ld a, (asm_1_6070_n_es_bl)		; Hyp.cls 8560
            call asm_1_6070_n_es_ent		; Hyp.cls 8561
            ld (hl), 255		; Hyp.cls 8562
asm_1_6070_n_es_e1:		; Hyp.cls 8563
            ld a, 1		; Hyp.cls 8564
            ld (asm_1_6070_n_es_res), a		; Hyp.cls 8565
            xor a		; Hyp.cls 8566
            ld (asm_1_6070_n_es_busy), a		; Hyp.cls 8567
            ret		; Hyp.cls 8568
asm_1_6070_n_es_dom:                             ; +CIPDOMAIN:a.b.c.d (or "a.b.c.d") [8569]
            ld de, asm_1_6070_n_es_tab + 44		; Hyp.cls 8570
            call asm_1_6070_n_es_ip		; Hyp.cls 8571
            xor a		; Hyp.cls 8572
            ld (asm_1_6070_n_es_tab + 40), a     ; found [8573]
            ret		; Hyp.cls 8574
asm_1_6070_n_es_ipd:                             ; +IPD,n,len: len more bytes waiting on link n [8575]
            ld a, (hl)		; Hyp.cls 8576
            sub '0'		; Hyp.cls 8577
            cp asm_1_6070_n_ES_NL		; Hyp.cls 8578
            ret nc		; Hyp.cls 8579
            ld c, a		; Hyp.cls 8580
            inc hl		; Hyp.cls 8581
            inc hl                  ; (past n,) [8582]
            call asm_1_6070_n_es_num             ; DE = len [8583]
            ld a, c		; Hyp.cls 8584
            push de		; Hyp.cls 8585
            call asm_1_6070_n_es_ent		; Hyp.cls 8586
            inc hl		; Hyp.cls 8587
            inc hl		; Hyp.cls 8588
            ld e, (hl)		; Hyp.cls 8589
            inc hl		; Hyp.cls 8590
            ld d, (hl)		; Hyp.cls 8591
            ex (sp), hl		; Hyp.cls 8592
            add hl, de		; Hyp.cls 8593
            ex de, hl		; Hyp.cls 8594
            pop hl		; Hyp.cls 8595
            ld (hl), d		; Hyp.cls 8596
            dec hl		; Hyp.cls 8597
            ld (hl), e		; Hyp.cls 8598
            ret		; Hyp.cls 8599
; es_capl - IPCONFIG's lines: +CWJAP_CUR:"name","bssid",ch,rssi - connected, its name and signal;
; +CIPSTA_CUR:ip:"a.b.c.d" (gateway:, netmask:); +CIPSTAMAC_CUR:"aa:bb:..."
asm_1_6070_n_es_capl:		; Hyp.cls 8602
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8603
            ld de, asm_1_6070_n_es_k_jap		; Hyp.cls 8604
            call asm_1_6070_n_es_pfx		; Hyp.cls 8605
            jr nz, asm_1_6070_n_es_cp2		; Hyp.cls 8606
            ld a, 2		; Hyp.cls 8607
            ld (asm_1_6070_n_nt_pk + 192), a     ; connected [8608]
            ld de, asm_1_6070_n_nt_pk + 220      ; "Connected to " and the name [8609]
            push hl		; Hyp.cls 8610
            ld hl, asm_1_6070_n_es_k_conto		; Hyp.cls 8611
            ld bc, 13		; Hyp.cls 8612
            ldir		; Hyp.cls 8613
            pop hl		; Hyp.cls 8614
            inc hl                  ; (past ") [8615]
            ld b, 17		; Hyp.cls 8616
asm_1_6070_n_es_cp1:		; Hyp.cls 8617
            ld a, (hl)		; Hyp.cls 8618
            cp '"'		; Hyp.cls 8619
            jr z, asm_1_6070_n_es_cp1b		; Hyp.cls 8620
            or a		; Hyp.cls 8621
            jr z, asm_1_6070_n_es_cp1b		; Hyp.cls 8622
            ld (de), a		; Hyp.cls 8623
            inc hl		; Hyp.cls 8624
            inc de		; Hyp.cls 8625
            djnz asm_1_6070_n_es_cp1		; Hyp.cls 8626
asm_1_6070_n_es_cp1b:		; Hyp.cls 8627
            ld hl, asm_1_6070_n_es_ln            ; the signal: after the last comma, -n [8628]
            ld a, (asm_1_6070_n_es_lp)		; Hyp.cls 8629
            ld e, a		; Hyp.cls 8630
            ld d, 0		; Hyp.cls 8631
            add hl, de		; Hyp.cls 8632
asm_1_6070_n_es_cp1c:		; Hyp.cls 8633
            dec hl		; Hyp.cls 8634
            ld a, (hl)		; Hyp.cls 8635
            cp ','		; Hyp.cls 8636
            jr nz, asm_1_6070_n_es_cp1c		; Hyp.cls 8637
            inc hl		; Hyp.cls 8638
            ld a, (hl)		; Hyp.cls 8639
            cp '-'		; Hyp.cls 8640
            ret nz		; Hyp.cls 8641
            inc hl		; Hyp.cls 8642
            call asm_1_6070_n_es_num		; Hyp.cls 8643
            ld a, e		; Hyp.cls 8644
            ld (asm_1_6070_n_nt_pk + 193), a		; Hyp.cls 8645
            ret		; Hyp.cls 8646
asm_1_6070_n_es_cp2:		; Hyp.cls 8647
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8648
            ld de, asm_1_6070_n_es_k_sta		; Hyp.cls 8649
            call asm_1_6070_n_es_pfx		; Hyp.cls 8650
            jr nz, asm_1_6070_n_es_cp5		; Hyp.cls 8651
            ld de, asm_1_6070_n_es_k_ip		; Hyp.cls 8652
            push hl		; Hyp.cls 8653
            call asm_1_6070_n_es_pfx		; Hyp.cls 8654
            pop bc		; Hyp.cls 8655
            jr nz, asm_1_6070_n_es_cp3		; Hyp.cls 8656
            ld de, asm_1_6070_n_nt_pk + 194		; Hyp.cls 8657
            jp asm_1_6070_n_es_ip		; Hyp.cls 8658
asm_1_6070_n_es_cp3:		; Hyp.cls 8659
            ld h, b		; Hyp.cls 8660
            ld l, c		; Hyp.cls 8661
            ld de, asm_1_6070_n_es_k_mask		; Hyp.cls 8662
            push hl		; Hyp.cls 8663
            call asm_1_6070_n_es_pfx		; Hyp.cls 8664
            pop bc		; Hyp.cls 8665
            jr nz, asm_1_6070_n_es_cp4		; Hyp.cls 8666
            ld de, asm_1_6070_n_nt_pk + 198		; Hyp.cls 8667
            jp asm_1_6070_n_es_ip		; Hyp.cls 8668
asm_1_6070_n_es_cp4:		; Hyp.cls 8669
            ld h, b		; Hyp.cls 8670
            ld l, c		; Hyp.cls 8671
            ld de, asm_1_6070_n_es_k_gw		; Hyp.cls 8672
            call asm_1_6070_n_es_pfx		; Hyp.cls 8673
            ret nz		; Hyp.cls 8674
            ld de, asm_1_6070_n_nt_pk + 202		; Hyp.cls 8675
            jp asm_1_6070_n_es_ip		; Hyp.cls 8676
asm_1_6070_n_es_cp5:		; Hyp.cls 8677
            ld hl, asm_1_6070_n_es_ln		; Hyp.cls 8678
            ld de, asm_1_6070_n_es_k_mac		; Hyp.cls 8679
            call asm_1_6070_n_es_pfx		; Hyp.cls 8680
            ret nz		; Hyp.cls 8681
            inc hl                  ; (past ") [8682]
            ld de, asm_1_6070_n_nt_pk + 214		; Hyp.cls 8683
            ld b, 6		; Hyp.cls 8684
asm_1_6070_n_es_cp6:		; Hyp.cls 8685
            call asm_1_6070_n_es_hex2		; Hyp.cls 8686
            ld (de), a		; Hyp.cls 8687
            inc de		; Hyp.cls 8688
            inc hl                  ; (past :) [8689]
            djnz asm_1_6070_n_es_cp6		; Hyp.cls 8690
            ret		; Hyp.cls 8691
; ---- the pieces
; es_pfx - Z when the text at HL starts with DE's (0 at its end); HL then past it
asm_1_6070_n_es_pfx:		; Hyp.cls 8694
            ld a, (de)		; Hyp.cls 8695
            or a		; Hyp.cls 8696
            ret z		; Hyp.cls 8697
            cp (hl)		; Hyp.cls 8698
            ret nz		; Hyp.cls 8699
            inc hl		; Hyp.cls 8700
            inc de		; Hyp.cls 8701
            jr asm_1_6070_n_es_pfx		; Hyp.cls 8702
; es_pfz - Z when the text at HL is DE's, all of it
asm_1_6070_n_es_pfz:		; Hyp.cls 8704
            call asm_1_6070_n_es_pfx		; Hyp.cls 8705
            ret nz		; Hyp.cls 8706
            ld a, (hl)		; Hyp.cls 8707
            or a		; Hyp.cls 8708
            ret		; Hyp.cls 8709
; es_num - DE = the decimal number at HL (HL past it)
asm_1_6070_n_es_num:		; Hyp.cls 8711
            ld de, 0		; Hyp.cls 8712
asm_1_6070_n_es_nu1:		; Hyp.cls 8713
            ld a, (hl)		; Hyp.cls 8714
            sub '0'		; Hyp.cls 8715
            ret c		; Hyp.cls 8716
            cp 10		; Hyp.cls 8717
            ret nc		; Hyp.cls 8718
            push hl		; Hyp.cls 8719
            ld h, d		; Hyp.cls 8720
            ld l, e		; Hyp.cls 8721
            add hl, hl		; Hyp.cls 8722
            add hl, hl		; Hyp.cls 8723
            add hl, de		; Hyp.cls 8724
            add hl, hl		; Hyp.cls 8725
            ld e, a		; Hyp.cls 8726
            ld d, 0		; Hyp.cls 8727
            add hl, de		; Hyp.cls 8728
            ex de, hl		; Hyp.cls 8729
            pop hl		; Hyp.cls 8730
            inc hl		; Hyp.cls 8731
            jr asm_1_6070_n_es_nu1		; Hyp.cls 8732
; es_ip - a.b.c.d at HL (a " before it skipped) into the 4 bytes at DE
asm_1_6070_n_es_ip:		; Hyp.cls 8734
            ld a, (hl)		; Hyp.cls 8735
            cp '"'		; Hyp.cls 8736
            jr nz, asm_1_6070_n_es_ip1		; Hyp.cls 8737
            inc hl		; Hyp.cls 8738
asm_1_6070_n_es_ip1:		; Hyp.cls 8739
            ld b, 4		; Hyp.cls 8740
asm_1_6070_n_es_ip2:		; Hyp.cls 8741
            push de		; Hyp.cls 8742
            call asm_1_6070_n_es_num		; Hyp.cls 8743
            ld a, e		; Hyp.cls 8744
            pop de		; Hyp.cls 8745
            ld (de), a		; Hyp.cls 8746
            inc de		; Hyp.cls 8747
            inc hl                  ; (past .) [8748]
            djnz asm_1_6070_n_es_ip2		; Hyp.cls 8749
            ret		; Hyp.cls 8750
; es_hex2 - A = the two hex digits at HL (HL past them)
asm_1_6070_n_es_hex2:		; Hyp.cls 8752
            call asm_1_6070_n_es_hex1		; Hyp.cls 8753
            add a, a		; Hyp.cls 8754
            add a, a		; Hyp.cls 8755
            add a, a		; Hyp.cls 8756
            add a, a		; Hyp.cls 8757
            ld c, a		; Hyp.cls 8758
            call asm_1_6070_n_es_hex1		; Hyp.cls 8759
            or c		; Hyp.cls 8760
            ret		; Hyp.cls 8761
asm_1_6070_n_es_hex1:		; Hyp.cls 8762
            ld a, (hl)		; Hyp.cls 8763
            inc hl		; Hyp.cls 8764
            or #20		; Hyp.cls 8765
            sub '0'		; Hyp.cls 8766
            cp 10		; Hyp.cls 8767
            ret c		; Hyp.cls 8768
            sub 'a' - '0' - 10		; Hyp.cls 8769
            and 15		; Hyp.cls 8770
            ret		; Hyp.cls 8771
; es_ent - HL = link A's 8 bytes in es_tab (255: the lookup's, the sixth)
asm_1_6070_n_es_ent:		; Hyp.cls 8773
            cp 255		; Hyp.cls 8774
            jr nz, asm_1_6070_n_es_en1		; Hyp.cls 8775
            ld a, 5		; Hyp.cls 8776
asm_1_6070_n_es_en1:		; Hyp.cls 8777
            ld l, a		; Hyp.cls 8778
            ld h, 0		; Hyp.cls 8779
            add hl, hl		; Hyp.cls 8780
            add hl, hl		; Hyp.cls 8781
            add hl, hl		; Hyp.cls 8782
            ld de, asm_1_6070_n_es_tab		; Hyp.cls 8783
            add hl, de		; Hyp.cls 8784
            ret		; Hyp.cls 8785
; es_put - A to the ESP (when its send buffer has room); es_puts - the text at HL (0 at its end)
asm_1_6070_n_es_put:		; Hyp.cls 8787
            push bc		; Hyp.cls 8788
            push af		; Hyp.cls 8789
            ld bc, asm_1_6070_n_ES_TX		; Hyp.cls 8790
asm_1_6070_n_es_pt1:		; Hyp.cls 8791
            in a, (c)		; Hyp.cls 8792
            and 2		; Hyp.cls 8793
            jr nz, asm_1_6070_n_es_pt1		; Hyp.cls 8794
            pop af		; Hyp.cls 8795
            out (c), a		; Hyp.cls 8796
            pop bc		; Hyp.cls 8797
            ret		; Hyp.cls 8798
asm_1_6070_n_es_puts:		; Hyp.cls 8799
            ld a, (hl)		; Hyp.cls 8800
            or a		; Hyp.cls 8801
            ret z		; Hyp.cls 8802
            call asm_1_6070_n_es_put		; Hyp.cls 8803
            inc hl		; Hyp.cls 8804
            jr asm_1_6070_n_es_puts		; Hyp.cls 8805
asm_1_6070_n_es_crlf:		; Hyp.cls 8806
            ld a, 13		; Hyp.cls 8807
            call asm_1_6070_n_es_put		; Hyp.cls 8808
            ld a, 10		; Hyp.cls 8809
            jr asm_1_6070_n_es_put		; Hyp.cls 8810
; es_putdec - HL in decimal to the ESP
asm_1_6070_n_es_putdec:		; Hyp.cls 8812
            ld de, 10000		; Hyp.cls 8813
            ld b, 0                 ; (B: a digit sent - the noughts after it too) [8814]
            call asm_1_6070_n_es_pd1		; Hyp.cls 8815
            ld de, 1000		; Hyp.cls 8816
            call asm_1_6070_n_es_pd1		; Hyp.cls 8817
            ld de, 100		; Hyp.cls 8818
            call asm_1_6070_n_es_pd1		; Hyp.cls 8819
            ld de, 10		; Hyp.cls 8820
            call asm_1_6070_n_es_pd1		; Hyp.cls 8821
            ld a, l		; Hyp.cls 8822
            add a, '0'		; Hyp.cls 8823
            jr asm_1_6070_n_es_put		; Hyp.cls 8824
asm_1_6070_n_es_pd1:		; Hyp.cls 8825
            ld a, '0' - 1		; Hyp.cls 8826
asm_1_6070_n_es_pd2:		; Hyp.cls 8827
            inc a		; Hyp.cls 8828
            or a		; Hyp.cls 8829
            sbc hl, de		; Hyp.cls 8830
            jr nc, asm_1_6070_n_es_pd2		; Hyp.cls 8831
            add hl, de		; Hyp.cls 8832
            cp '0'		; Hyp.cls 8833
            jr nz, asm_1_6070_n_es_pd3		; Hyp.cls 8834
            inc b		; Hyp.cls 8835
            dec b		; Hyp.cls 8836
            ret z		; Hyp.cls 8837
asm_1_6070_n_es_pd3:		; Hyp.cls 8838
            ld b, 1		; Hyp.cls 8839
            jr asm_1_6070_n_es_put		; Hyp.cls 8840
; es_flush - what the ESP has said so far thrown away
asm_1_6070_n_es_flush:		; Hyp.cls 8842
            ld bc, asm_1_6070_n_ES_TX		; Hyp.cls 8843
            in a, (c)		; Hyp.cls 8844
            and 1		; Hyp.cls 8845
            ret z		; Hyp.cls 8846
            ld bc, asm_1_6070_n_ES_RX		; Hyp.cls 8847
            in a, (c)		; Hyp.cls 8848
            jr asm_1_6070_n_es_flush		; Hyp.cls 8849
asm_1_6070_n_es_s_at:    db "AT", 0		; Hyp.cls 8850
asm_1_6070_n_es_s_e0:    db "ATE0", 0		; Hyp.cls 8851
asm_1_6070_n_es_s_cl5:   db "AT+CIPCLOSE=5", 0		; Hyp.cls 8852
asm_1_6070_n_es_s_mux:   db "AT+CIPMUX=1", 0		; Hyp.cls 8853
asm_1_6070_n_es_s_rcv:   db "AT+CIPRECVMODE=1", 0		; Hyp.cls 8854
asm_1_6070_n_es_s_dom:   db "AT+CIPDOMAIN=", 34, 0		; Hyp.cls 8855
asm_1_6070_n_es_s_start: db "AT+CIPSTART=", 0		; Hyp.cls 8856
asm_1_6070_n_es_s_tcp:   db ",", 34, "TCP", 34, ",", 34, 0		; Hyp.cls 8857
asm_1_6070_n_es_s_send:  db "AT+CIPSEND=", 0		; Hyp.cls 8858
asm_1_6070_n_es_s_rdat:  db "AT+CIPRECVDATA=", 0		; Hyp.cls 8859
asm_1_6070_n_es_s_close: db "AT+CIPCLOSE=", 0		; Hyp.cls 8860
asm_1_6070_n_es_s_jap:   db "AT+CWJAP_CUR?", 0		; Hyp.cls 8861
asm_1_6070_n_es_s_sta:   db "AT+CIPSTA_CUR?", 0		; Hyp.cls 8862
asm_1_6070_n_es_s_mac:   db "AT+CIPSTAMAC_CUR?", 0		; Hyp.cls 8863
asm_1_6070_n_es_s_join:  db "AT+CWJAP_DEF=", 34, 0		; Hyp.cls 8864
asm_1_6070_n_es_k_ok:    db "OK", 0		; Hyp.cls 8865
asm_1_6070_n_es_k_sendok: db "SEND OK", 0		; Hyp.cls 8866
asm_1_6070_n_es_k_err:   db "ERROR", 0		; Hyp.cls 8867
asm_1_6070_n_es_k_fail:  db "FAIL", 0		; Hyp.cls 8868
asm_1_6070_n_es_k_sfail: db "SEND FAIL", 0		; Hyp.cls 8869
asm_1_6070_n_es_k_dom:   db "+CIPDOMAIN:", 0		; Hyp.cls 8870
asm_1_6070_n_es_k_ipd:   db "+IPD,", 0		; Hyp.cls 8871
asm_1_6070_n_es_k_conn:  db "CONNECT", 0		; Hyp.cls 8872
asm_1_6070_n_es_k_closed: db "CLOSED", 0		; Hyp.cls 8873
asm_1_6070_n_es_k_rdat:  db "+CIPRECVDATA", 0		; Hyp.cls 8874
asm_1_6070_n_es_k_jap:   db "+CWJAP_CUR:", 0		; Hyp.cls 8875
asm_1_6070_n_es_k_sta:   db "+CIPSTA_CUR:", 0		; Hyp.cls 8876
asm_1_6070_n_es_k_ip:    db "ip:", 0		; Hyp.cls 8877
asm_1_6070_n_es_k_mask:  db "netmask:", 0		; Hyp.cls 8878
asm_1_6070_n_es_k_gw:    db "gateway:", 0		; Hyp.cls 8879
asm_1_6070_n_es_k_mac:   db "+CIPSTAMAC_CUR:", 0		; Hyp.cls 8880
asm_1_6070_n_es_k_conto: db "Connected to "		; Hyp.cls 8881
asm_1_6070_n_es_busy:    db 0                    ; the command in flight: 0 none, 1 OK awaited, 2 a lookup, 3 a connect, [8882]
asm_1_6070_n_es_bl:      db 0                    ; 4 a send's >, 5 its SEND OK, 6 a close, 7 a receive; es_bl its link [8883]
asm_1_6070_n_es_res:     db 0                    ; the last one's end: 0 OK, 1 an error [8884]
asm_1_6070_n_es_cap:     db 0                    ; 1: IPCONFIG's lines to es_capl [8885]
asm_1_6070_n_es_lp:      db 0                    ; the line so far: its length, its text [8886]
asm_1_6070_n_es_ln:      ds 96		; Hyp.cls 8887
asm_1_6070_n_es_tab:     ds 48                   ; links 0-4 and the lookup's: 8 bytes each [8888]
asm_1_6070_n_es_sl:      dw 0                    ; a send's length (its data in nt_pk) [8889]
asm_1_6070_n_es_rn:      dw 0                    ; a receive's: how many came (in nt_pk) [8890]
asm_1_6070_n_es_t0:      dw 0                    ; the clock when the command in flight was sent [8891]
asm_1_6070_n_es_f0:      dw 0                    ; frames (es_now) when a wait began [8892]
asm_1_6070_n_es_f1:      dw 0		; Hyp.cls 8893
asm_1_6070_n_es_frm:     dw 0                    ; frames counted [8894]
asm_1_6070_n_es_lln:     dw 0                    ; the raster's line last seen [8895]
    ENDIF		; Hyp.cls 8896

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
asm_1_6070_n_PT_N:       equ 8		; Hyp.cls 8913
asm_1_6070_n_PT_SZ:      equ 140		; Hyp.cls 8914
asm_1_6070_n_sv_port:		; Hyp.cls 8915
            ld (asm_1_6070_n_pt_op), a		; Hyp.cls 8916
            call asm_1_6070_n_pt_find            ; Z: HL = the port named Byte(2-9); pt_fr: a free record (0: none) [8917]
            ld (asm_1_6070_n_pt_rec), hl		; Hyp.cls 8918
            ld a, 0		; Hyp.cls 8919
            jr z, asm_1_6070_n_sp_f		; Hyp.cls 8920
            inc a		; Hyp.cls 8921
asm_1_6070_n_sp_f:		; Hyp.cls 8922
            ld (asm_1_6070_n_pt_has), a          ; 0 there, 1 not [8923]
            ld a, (var_hyp_svc_t)		; Hyp.cls 8924
            ld (asm_1_6070_n_pt_me), a		; Hyp.cls 8925
            ld a, (asm_1_6070_n_sv_blk + 12)     ; the length: 128 at most [8926]
            cp 129		; Hyp.cls 8927
            jr c, asm_1_6070_n_sp_l		; Hyp.cls 8928
            ld a, 128		; Hyp.cls 8929
            ld (asm_1_6070_n_sv_blk + 12), a		; Hyp.cls 8930
asm_1_6070_n_sp_l:		; Hyp.cls 8931
            ld a, (asm_1_6070_n_pt_op)		; Hyp.cls 8932
            cp 28		; Hyp.cls 8933
            jr z, asm_1_6070_n_pt_open		; Hyp.cls 8934
            ld a, (asm_1_6070_n_pt_has)		; Hyp.cls 8935
            or a		; Hyp.cls 8936
            jr nz, asm_1_6070_n_pt_two           ; (no such port) [8937]
            ld hl, (asm_1_6070_n_pt_rec)		; Hyp.cls 8938
            ld a, (asm_1_6070_n_pt_op)		; Hyp.cls 8939
            cp 29		; Hyp.cls 8940
            jr z, asm_1_6070_n_pt_close		; Hyp.cls 8941
            cp 30		; Hyp.cls 8942
            jp z, asm_1_6070_n_pt_call		; Hyp.cls 8943
            cp 31		; Hyp.cls 8944
            jp z, asm_1_6070_n_pt_poll		; Hyp.cls 8945
            cp 32		; Hyp.cls 8946
            jp z, asm_1_6070_n_pt_recv		; Hyp.cls 8947
            jp asm_1_6070_n_pt_reply		; Hyp.cls 8948
asm_1_6070_n_pt_two:		; Hyp.cls 8949
            ld a, 2		; Hyp.cls 8950
            jr asm_1_6070_n_pt_ret		; Hyp.cls 8951
asm_1_6070_n_pt_one:		; Hyp.cls 8952
            ld a, 1		; Hyp.cls 8953
asm_1_6070_n_pt_ret:		; Hyp.cls 8954
            ld sp, (asm_1_6070_n_sv_sp)		; Hyp.cls 8955
            ret		; Hyp.cls 8956
; 28: open
asm_1_6070_n_pt_open:		; Hyp.cls 8958
            ld a, (asm_1_6070_n_pt_has)		; Hyp.cls 8959
            or a		; Hyp.cls 8960
            jr nz, asm_1_6070_n_po_new		; Hyp.cls 8961
            ld hl, (asm_1_6070_n_pt_rec)		; Hyp.cls 8962
            ld a, (asm_1_6070_n_pt_me)		; Hyp.cls 8963
            cp (hl)		; Hyp.cls 8964
            jp z, asm_1_6070_n_sv_ok		; Hyp.cls 8965
            jr asm_1_6070_n_pt_two		; Hyp.cls 8966
asm_1_6070_n_po_new:		; Hyp.cls 8967
            ld hl, (asm_1_6070_n_pt_fr)		; Hyp.cls 8968
            ld a, h		; Hyp.cls 8969
            or l		; Hyp.cls 8970
            jp z, asm_1_6070_n_sv_err		; Hyp.cls 8971
            ld a, (asm_1_6070_n_pt_me)		; Hyp.cls 8972
            ld (hl), a		; Hyp.cls 8973
            inc hl		; Hyp.cls 8974
            ex de, hl		; Hyp.cls 8975
            ld hl, asm_1_6070_n_sv_blk + 2		; Hyp.cls 8976
            ld bc, 8		; Hyp.cls 8977
            ldir		; Hyp.cls 8978
            ex de, hl		; Hyp.cls 8979
            xor a		; Hyp.cls 8980
            ld (hl), a              ; free [8981]
            inc hl		; Hyp.cls 8982
            ld (hl), a              ; no caller [8983]
            jp asm_1_6070_n_sv_ok		; Hyp.cls 8984
; 29: close
asm_1_6070_n_pt_close:		; Hyp.cls 8986
            ld a, (asm_1_6070_n_pt_me)		; Hyp.cls 8987
            cp (hl)		; Hyp.cls 8988
            jr nz, asm_1_6070_n_pt_two		; Hyp.cls 8989
            ld (hl), 0		; Hyp.cls 8990
            jp asm_1_6070_n_sv_ok		; Hyp.cls 8991
; 30: call - the message into the box (the box busy: 1)
asm_1_6070_n_pt_call:		; Hyp.cls 8993
            ld de, 9		; Hyp.cls 8994
            add hl, de		; Hyp.cls 8995
            ld a, (hl)		; Hyp.cls 8996
            or a		; Hyp.cls 8997
            jr nz, asm_1_6070_n_pt_one		; Hyp.cls 8998
            inc hl		; Hyp.cls 8999
            ld a, (asm_1_6070_n_pt_me)		; Hyp.cls 9000
            ld (hl), a              ; the caller [9001]
            inc hl		; Hyp.cls 9002
            ld a, (asm_1_6070_n_sv_blk + 12)		; Hyp.cls 9003
            ld (hl), a              ; the length [9004]
            inc hl		; Hyp.cls 9005
            ex de, hl               ; DE = the box [9006]
            ld c, a		; Hyp.cls 9007
            ld b, 0		; Hyp.cls 9008
            ld a, b		; Hyp.cls 9009
            or c		; Hyp.cls 9010
            jr z, asm_1_6070_n_pc_0		; Hyp.cls 9011
            ld hl, (asm_1_6070_n_sv_blk + 10)		; Hyp.cls 9012
            call asm_1_6070_n_sv_in		; Hyp.cls 9013
asm_1_6070_n_pc_0:		; Hyp.cls 9014
            ld hl, (asm_1_6070_n_pt_rec)		; Hyp.cls 9015
            ld de, 9		; Hyp.cls 9016
            add hl, de		; Hyp.cls 9017
            ld (hl), 1              ; a message in [9018]
            jp asm_1_6070_n_sv_ok		; Hyp.cls 9019
; 31: the answer to this slot's call
asm_1_6070_n_pt_poll:		; Hyp.cls 9021
            ld de, 9		; Hyp.cls 9022
            add hl, de		; Hyp.cls 9023
            ld a, (hl)		; Hyp.cls 9024
            or a		; Hyp.cls 9025
            jp z, asm_1_6070_n_pt_two            ; (no call) [9026]
            inc hl		; Hyp.cls 9027
            ld a, (asm_1_6070_n_pt_me)		; Hyp.cls 9028
            cp (hl)		; Hyp.cls 9029
            jp nz, asm_1_6070_n_pt_two           ; (not this slot's call) [9030]
            dec hl		; Hyp.cls 9031
            ld a, (hl)		; Hyp.cls 9032
            cp 3		; Hyp.cls 9033
            jp nz, asm_1_6070_n_pt_one           ; not answered yet [9034]
            ld (hl), 0              ; the box free again [9035]
            inc hl		; Hyp.cls 9036
            ld (hl), 0		; Hyp.cls 9037
            call asm_1_6070_n_pt_give            ; the answer to the slot, its length to Byte(12) [9038]
            jp asm_1_6070_n_sv_ok		; Hyp.cls 9039
; 32: the server's next message
asm_1_6070_n_pt_recv:		; Hyp.cls 9041
            ld a, (asm_1_6070_n_pt_me)		; Hyp.cls 9042
            cp (hl)		; Hyp.cls 9043
            jp nz, asm_1_6070_n_pt_two		; Hyp.cls 9044
            ld de, 9		; Hyp.cls 9045
            add hl, de		; Hyp.cls 9046
            ld a, (hl)		; Hyp.cls 9047
            cp 1		; Hyp.cls 9048
            jp nz, asm_1_6070_n_pt_one           ; nothing in [9049]
            ld (hl), 2              ; received [9050]
            call asm_1_6070_n_pt_give		; Hyp.cls 9051
            jp asm_1_6070_n_sv_ok		; Hyp.cls 9052
; 33: the server's reply
asm_1_6070_n_pt_reply:		; Hyp.cls 9054
            ld a, (asm_1_6070_n_pt_me)		; Hyp.cls 9055
            cp (hl)		; Hyp.cls 9056
            jp nz, asm_1_6070_n_pt_two		; Hyp.cls 9057
            ld de, 9		; Hyp.cls 9058
            add hl, de		; Hyp.cls 9059
            ld a, (hl)		; Hyp.cls 9060
            cp 2		; Hyp.cls 9061
            jp nz, asm_1_6070_n_pt_two           ; (nothing received to reply to) [9062]
            inc hl		; Hyp.cls 9063
            ld a, (hl)		; Hyp.cls 9064
            dec hl		; Hyp.cls 9065
            or a		; Hyp.cls 9066
            jr nz, asm_1_6070_n_pr_1		; Hyp.cls 9067
            ld (hl), a              ; its caller gone: dropped, the box free [9068]
            jp asm_1_6070_n_sv_ok		; Hyp.cls 9069
asm_1_6070_n_pr_1:		; Hyp.cls 9070
            ld (hl), 3              ; answered [9071]
            inc hl		; Hyp.cls 9072
            inc hl		; Hyp.cls 9073
            ld a, (asm_1_6070_n_sv_blk + 12)		; Hyp.cls 9074
            ld (hl), a		; Hyp.cls 9075
            inc hl		; Hyp.cls 9076
            ex de, hl		; Hyp.cls 9077
            ld c, a		; Hyp.cls 9078
            ld b, 0		; Hyp.cls 9079
            ld a, b		; Hyp.cls 9080
            or c		; Hyp.cls 9081
            jp z, asm_1_6070_n_sv_ok		; Hyp.cls 9082
            ld hl, (asm_1_6070_n_sv_blk + 10)		; Hyp.cls 9083
            call asm_1_6070_n_sv_in		; Hyp.cls 9084
            jp asm_1_6070_n_sv_ok		; Hyp.cls 9085
; 34: port Byte(1) (0-7) - its name to the request's Byte(2-9), its slot to Byte(10) (0: free);
; 255 no such port number (PROBE lists the services with it)
asm_1_6070_n_pt_list:		; Hyp.cls 9088
            ld a, (asm_1_6070_n_sv_blk + 1)		; Hyp.cls 9089
            cp asm_1_6070_n_PT_N		; Hyp.cls 9090
            jp nc, asm_1_6070_n_sv_err		; Hyp.cls 9091
            ld hl, asm_1_6070_n_pt_tab		; Hyp.cls 9092
            ld de, asm_1_6070_n_PT_SZ		; Hyp.cls 9093
            or a		; Hyp.cls 9094
            jr z, asm_1_6070_n_pl_2		; Hyp.cls 9095
            ld b, a		; Hyp.cls 9096
asm_1_6070_n_pl_1:		; Hyp.cls 9097
            add hl, de		; Hyp.cls 9098
            djnz asm_1_6070_n_pl_1		; Hyp.cls 9099
asm_1_6070_n_pl_2:		; Hyp.cls 9100
            ld a, (hl)              ; the slot (0 free) [9101]
            inc hl		; Hyp.cls 9102
            ld de, asm_1_6070_n_sv_rec		; Hyp.cls 9103
            ld bc, 8		; Hyp.cls 9104
            ldir		; Hyp.cls 9105
            ld (de), a		; Hyp.cls 9106
            ld hl, (var_hyp_svc_p)		; Hyp.cls 9107
            ld de, 2		; Hyp.cls 9108
            add hl, de		; Hyp.cls 9109
            ex de, hl		; Hyp.cls 9110
            ld hl, asm_1_6070_n_sv_rec		; Hyp.cls 9111
            ld bc, 9		; Hyp.cls 9112
            call asm_1_6070_n_sv_out		; Hyp.cls 9113
            jp asm_1_6070_n_sv_ok		; Hyp.cls 9114
; pt_give - the port's box (pt_rec) to the slot's Word(10); its length and the caller to the
; request's Byte(12), Byte(13)
asm_1_6070_n_pt_give:		; Hyp.cls 9117
            ld hl, (asm_1_6070_n_pt_rec)		; Hyp.cls 9118
            ld de, 10		; Hyp.cls 9119
            add hl, de		; Hyp.cls 9120
            ld a, (hl)		; Hyp.cls 9121
            ld (asm_1_6070_n_pt_tmp + 1), a      ; the caller [9122]
            inc hl		; Hyp.cls 9123
            ld a, (hl)		; Hyp.cls 9124
            ld (asm_1_6070_n_pt_tmp), a          ; the length [9125]
            inc hl		; Hyp.cls 9126
            ld c, a		; Hyp.cls 9127
            ld b, 0		; Hyp.cls 9128
            or a		; Hyp.cls 9129
            jr z, asm_1_6070_n_pg_0		; Hyp.cls 9130
            ld de, (asm_1_6070_n_sv_blk + 10)		; Hyp.cls 9131
            call asm_1_6070_n_sv_out		; Hyp.cls 9132
asm_1_6070_n_pg_0:		; Hyp.cls 9133
            ld hl, (var_hyp_svc_p)		; Hyp.cls 9134
            ld de, 12		; Hyp.cls 9135
            add hl, de		; Hyp.cls 9136
            ex de, hl		; Hyp.cls 9137
            ld hl, asm_1_6070_n_pt_tmp		; Hyp.cls 9138
            ld bc, 2		; Hyp.cls 9139
            jp asm_1_6070_n_sv_out		; Hyp.cls 9140
; pt_find - Z: HL = the port named sv_blk's Byte(2-9), else NZ; pt_fr: a free record (0 none)
asm_1_6070_n_pt_find:		; Hyp.cls 9142
            ld hl, 0		; Hyp.cls 9143
            ld (asm_1_6070_n_pt_fr), hl		; Hyp.cls 9144
            ld hl, asm_1_6070_n_pt_tab		; Hyp.cls 9145
            ld b, asm_1_6070_n_PT_N		; Hyp.cls 9146
asm_1_6070_n_pf_1:		; Hyp.cls 9147
            ld a, (hl)		; Hyp.cls 9148
            or a		; Hyp.cls 9149
            jr nz, asm_1_6070_n_pf_2		; Hyp.cls 9150
            ld a, (asm_1_6070_n_pt_fr + 1)		; Hyp.cls 9151
            or a		; Hyp.cls 9152
            jr nz, asm_1_6070_n_pf_n		; Hyp.cls 9153
            ld (asm_1_6070_n_pt_fr), hl		; Hyp.cls 9154
            jr asm_1_6070_n_pf_n		; Hyp.cls 9155
asm_1_6070_n_pf_2:		; Hyp.cls 9156
            push hl		; Hyp.cls 9157
            push bc		; Hyp.cls 9158
            inc hl		; Hyp.cls 9159
            ld de, asm_1_6070_n_sv_blk + 2		; Hyp.cls 9160
            ld b, 8		; Hyp.cls 9161
asm_1_6070_n_pf_3:		; Hyp.cls 9162
            ld a, (de)		; Hyp.cls 9163
            cp (hl)		; Hyp.cls 9164
            jr nz, asm_1_6070_n_pf_4		; Hyp.cls 9165
            inc hl		; Hyp.cls 9166
            inc de		; Hyp.cls 9167
            djnz asm_1_6070_n_pf_3		; Hyp.cls 9168
asm_1_6070_n_pf_4:		; Hyp.cls 9169
            pop bc		; Hyp.cls 9170
            pop hl		; Hyp.cls 9171
            ret z		; Hyp.cls 9172
asm_1_6070_n_pf_n:		; Hyp.cls 9173
            ld de, asm_1_6070_n_PT_SZ		; Hyp.cls 9174
            add hl, de		; Hyp.cls 9175
            djnz asm_1_6070_n_pf_1		; Hyp.cls 9176
            or 1		; Hyp.cls 9177
            ret		; Hyp.cls 9178
; pt_free - slot C's ports closed; its calls forgotten (a message not received yet, an answer not
; taken: the box free; one being worked on: its reply dropped). Keeps C
asm_1_6070_n_pt_free:		; Hyp.cls 9181
            ld hl, asm_1_6070_n_pt_tab		; Hyp.cls 9182
            ld b, asm_1_6070_n_PT_N		; Hyp.cls 9183
asm_1_6070_n_pt_fr1:		; Hyp.cls 9184
            ld a, (hl)		; Hyp.cls 9185
            cp c		; Hyp.cls 9186
            jr nz, asm_1_6070_n_pt_fr2		; Hyp.cls 9187
            ld (hl), 0		; Hyp.cls 9188
asm_1_6070_n_pt_fr2:		; Hyp.cls 9189
            push hl		; Hyp.cls 9190
            ld de, 10		; Hyp.cls 9191
            add hl, de		; Hyp.cls 9192
            ld a, (hl)		; Hyp.cls 9193
            cp c		; Hyp.cls 9194
            jr nz, asm_1_6070_n_pt_fr4		; Hyp.cls 9195
            ld (hl), 0              ; no caller [9196]
            dec hl		; Hyp.cls 9197
            ld a, (hl)		; Hyp.cls 9198
            cp 2		; Hyp.cls 9199
            jr z, asm_1_6070_n_pt_fr4            ; (being worked on: its reply dropped then) [9200]
            ld (hl), 0		; Hyp.cls 9201
asm_1_6070_n_pt_fr4:		; Hyp.cls 9202
            pop hl		; Hyp.cls 9203
            ld de, asm_1_6070_n_PT_SZ		; Hyp.cls 9204
            add hl, de		; Hyp.cls 9205
            djnz asm_1_6070_n_pt_fr1		; Hyp.cls 9206
            ret		; Hyp.cls 9207
asm_1_6070_n_pt_op:      db 0		; Hyp.cls 9208
asm_1_6070_n_pt_has:     db 0		; Hyp.cls 9209
asm_1_6070_n_pt_me:      db 0		; Hyp.cls 9210
asm_1_6070_n_pt_rec:     dw 0		; Hyp.cls 9211
asm_1_6070_n_pt_fr:      dw 0		; Hyp.cls 9212
asm_1_6070_n_pt_tmp:     dw 0		; Hyp.cls 9213
asm_1_6070_n_nt_rom:     db 255		; Hyp.cls 9214
asm_1_6070_n_nt_old:     dw 0		; Hyp.cls 9215
asm_1_6070_n_nt_rsp:     dw 0		; Hyp.cls 9216
asm_1_6070_n_nt_skt:     dw 0		; Hyp.cls 9217
asm_1_6070_n_nt_own:     ds asm_1_6070_n_NT_N		; Hyp.cls 9218
asm_1_6070_n_sv_sp:      dw 0		; Hyp.cls 9219
asm_1_6070_n_sv_n:       dw 0		; Hyp.cls 9220
asm_1_6070_n_sv_c:       dw 0		; Hyp.cls 9221
asm_1_6070_n_sv_sk:      db 0		; Hyp.cls 9222
asm_1_6070_n_sv_ss:      dw 0		; Hyp.cls 9223
asm_1_6070_n_sv_sa:      dw 0		; Hyp.cls 9224
asm_1_6070_n_sv_dk:      db 0		; Hyp.cls 9225
asm_1_6070_n_sv_ds:      dw 0		; Hyp.cls 9226
asm_1_6070_n_sv_da:      dw 0		; Hyp.cls 9227
asm_1_6070_n_sv_stop:    db 0		; Hyp.cls 9228
asm_1_6070_n_sv_tj:      db 0		; Hyp.cls 9229
asm_1_6070_n_sv_tn:      db 0		; Hyp.cls 9230
asm_1_6070_n_sv_tsg:     dw 0		; Hyp.cls 9231
asm_1_6070_n_sv_blk:     ds 16		; Hyp.cls 9232
asm_1_6070_n_sv_tmp:     ds 16		; Hyp.cls 9233
asm_1_6070_n_sv_rec:     ds 128		; Hyp.cls 9234
asm_1_6070_n_sv_cl:      ds asm_1_6070_n_CL_N * 10            ; the claims (16-19; table 4) [9235]
asm_1_6070_n_nt_pk:      ds 256                  ; a packet to the M4 (21-27) [9236]
asm_1_6070_n_pt_tab:     ds asm_1_6070_n_PT_N * asm_1_6070_n_PT_SZ         ; the ports (28-33) [9237]
asm_1_6070_n_sv_end:		; Hyp.cls 9238
            ASSERT asm_1_6070_n_sv_end <= #8000, "the service page's code"		; Hyp.cls 9239
			ENDM
; ============================================================
; NTC program - generated by NTC BASIC (VB style BASIC to NTC)
; platform: msxdos (MSX-DOS 2 / Nextor (a .COM: the mapper, the frame interrupt)), starts in normal mode
; ============================================================

			org #0100

NTC_TERM	equ 0		; Option Terminal: 0 none, 1 VT52, 2 ANSI, 3 ADM-3A, 4 Televideo (CP/M)
NTC_TERM_RT	equ 0		; 1: the program calls StdIO.SetTerminal (the terminal is chosen while it runs)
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

			IF ($ < 32768) && (ntc_rg1_e - ntc_rg1 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg1:
; ============================================================
; Main Thread
; ============================================================

main_thread:
			dw kw_bssinit, ntc_bss, ntc_bss_size		; the arrays: do they fit, clear them

			; Main.bas 74: For i = 1 To Peek(&H80)                         ' (read first: a BDOS call can use #0080)
			dw kw_ltov, 1, var_i
			dw kw_lptrtov8, 128, for1_l
			dw kw_forupv_n, var_i, for1_l, for1_e
for1_t:

			; Main.bas 75: If i <= 72 Then tl = tl + Chr$(Peek(&H80 + i))
			dw kw_scplevl, var_i, 72
			dw kw_goto_iffalse_n, if2_1
			dw kw_addl, var_i, 128, tmp1
			dw kw_vptrtov8, tmp1, tmp1
			dw kw_strchr, stmp1, tmp1
			dw kw_strcat, var_tl, stmp1
if2_1:

			; Main.bas 76: Next
			dw kw_next1v_n, var_i, for1_l, for1_t
for1_e:

			; Main.bas 77: tl = UCase$(tl)
			dw kw_strucase, var_tl, var_tl

			; Main.bas 78: Mode 2
			dw kw_model, 2

			; Main.bas 79: #asm
			dw asm_0_79_n

			; Main.bas 150: If InStr(tl, "NOV9990") = 0 Then               ' a V9990 (GFX9000, Video9000 at #60): the console on
			dw kw_strinstr, lit_1, var_tl, str0, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if3_1

			; Main.bas 151: If V9.Probe() Then V9.Init (Peek(&HFFE8) \ 2) And 1   ' it (V9.cls: B3, 80 x 26) - PAL as the MSX
			dw p_v9_probe_c
			dw kw_goto_ifzero_n, var_v9_probe_probe, if4_1
			dw kw_lptrtov8, -24, tmp0
			dw kw_divvl, tmp0, 2, tmp0
			dw kw_andvl, tmp0, 1, tmp0
			dw p_v9_init_c, tmp0
if4_1:

			; Main.bas 152: End If
if3_1:

			; Main.bas 163: Hyp.Vdu 0                         ' the firmware's text off (TXT VDU DISABLE): AMSDOS says "NAME.CYB not
			dw p_hyp_vdu_c, lit_0

			; Main.bas 167: k = Memory.Banks()
			dw fn_memory_banks, var_k

			; Main.bas 169: If k < 4 Then Hyp.Vdu 1 : Print "CyborgOS needs 320K" : End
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

			; Main.bas 173: ns = k \ 2                                      ' half the banks are slots (the first bank never:
			dw kw_divvl, var_k, 2, var_ns

			; Main.bas 174: If ns > MAXS Then ns = MAXS                     ' its pages are the hypervisor's)
			dw kw_scpgtvl, var_ns, 20
			dw kw_goto_iffalse_n, if6_1
			dw kw_ltov, 20, var_ns
if6_1:

			; Main.bas 175: Hot.Slots ns                                    ' (more than 10: Control + a number twice is 11-20)
			dw p_hot_slots_c, var_ns

			; Main.bas 179: i = Memory.AllocPage(Memory.TypeUser)           ' (page 1)
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 180: hp = Memory.AllocPage(Memory.TypeUser)          ' bank 1's page 0 (C4): the disc buffers ...
			dw fn_memory_allocpage, lit_85, var_hp

			; Main.bas 181: Memory.SelectPage hp
			dw fn_memory_selectpage, var_hp, var_memory_selectpage_selectpage

			; Main.bas 182: Hyp.UsePage                                     ' (its RAM setting, for Hyp.FileCall)
			dw fn_hyp_usepage

			; Main.bas 183: Hyp.FontInit                                    ' (the font into it, at #5000)
			dw fn_hyp_fontinit

			; Main.bas 184: i = Memory.AllocPage(Memory.TypeUser)           ' bank 1's page 1 (C5): the services (Hyp.Svc: BDOS
			dw fn_memory_allocpage, lit_85, var_i

			; Main.bas 185: Memory.SelectPage i                             ' 131 ops 10-15), out of main RAM
			dw fn_memory_selectpage, var_i, var_memory_selectpage_selectpage

			; Main.bas 186: Hyp.UseSvc
			dw fn_hyp_usesvc

			; Main.bas 187: Hyp.SvcVars VarPtr(st), VarPtr(sg), VarPtr(ns), VarPtr(front), VarPtr(dp)
			dw p_hyp_svcvars_c, vp_arr_st, vp_arr_sg, vp_var_ns, vp_var_front, vp_var_dp

			; Main.bas 188: bz = Hyp.FileCall(99, 0, 0, 0, 0, 0, VarPtr(rb)) ' (the bank image and FileCall's page code into it,
			dw p_hyp_filecall_c, lit_99, lit_0, lit_0, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_bz

			; Main.bas 191: i = Hyp.Svc(0, 0, 0, VarPtr(rb))                ' (the services' code into the service page: #6000 on)
			dw p_hyp_svc_c, lit_0, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_i

			; Main.bas 192: For i = 0 To ns                                 ' the kernel's bank (0), then the slots'
			dw kw_ztov, var_i
			dw kw_vtov, var_ns, for7_l
			dw kw_forupv_n, var_i, for7_l, for7_e
for7_t:

			; Main.bas 193: bk(i) = Memory.AllocBank()
			dw fn_memory_allocbank, var_memory_allocbank_allocbank
			dw kw_aset, arr_bk, var_i, var_memory_allocbank_allocbank

			; Main.bas 194: Memory.SelectPage Memory.BankPage(bk(i), 0)
			dw kw_aget, arr_bk, var_i, tmp0
			dw p_memory_bankpage_c, tmp0, lit_0
			dw kw_vtov, var_memory_bankpage_bankpage, tmp0
			dw fn_memory_selectpage, tmp0, var_memory_selectpage_selectpage

			; Main.bas 195: sg(i) = Hyp.Setting()
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_aset, arr_sg, var_i, var_hyp_setting_setting

			; Main.bas 196: wp(i) = (sg(i) And &HFFF8) Or 7                ' its page 3 (#C000-#FFFF: OBUF, the console) in the window
			dw kw_aget, arr_sg, var_i, tmp1
			dw kw_andvl, tmp1, -8, tmp1
			dw kw_orvl, tmp1, 7, tmp1
			dw kw_aset, arr_wp, var_i, tmp1

			; Main.bas 197: For k = 0 To 3
			dw kw_ztov, var_k
for8_t:

			; Main.bas 198: bpg(i * 4 + k) = Memory.BankPage(bk(i), k)
			dw kw_4x, var_i, tmp0
			dw kw_add, tmp0, var_k, tmp0
			dw kw_aget, arr_bk, var_i, tmp1
			dw p_memory_bankpage_c, tmp1, var_k
			dw kw_aset, arr_bpg, tmp0, var_memory_bankpage_bankpage

			; Main.bas 199: Next
			dw kw_next1l_n, var_k, 3, for8_t
for8_e:

			; Main.bas 206: Next
			dw kw_next1v_n, var_i, for7_l, for7_t
for7_e:

			; Main.bas 207: kwp = wp(0)
			dw kw_vtov, arr_wp, var_kwp

			; Main.bas 210: a = ""
			dw kw_strcpy, var_a, str3

			; Main.bas 211: If Peek(&HBE80) = 67 And Peek(&HBE81) = 89 And Peek(&HBE82) = 66 And Peek(&HBE83) = 32 Then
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

			; Main.bas 212: i = &HBE84
			dw kw_ltov, -16764, var_i

			; Main.bas 213: Do While Peek(i) <> 0 And i < &HBEC0
do10_t:
			dw kw_vptrtov8, var_i, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_i, -16704
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do10_e

			; Main.bas 214: a = a + Chr$(Peek(i))
			dw kw_vptrtov8, var_i, tmp1
			dw kw_strchr, stmp1, tmp1
			dw kw_strcat, var_a, stmp1

			; Main.bas 215: i = i + 1
			dw kw_inc, var_i

			; Main.bas 216: Loop
			dw do10_t_go
do10_e:

			; Main.bas 217: a = UCase$(a)
			dw kw_strucase, var_a, var_a

			; Main.bas 218: End If
if9_1:

			; Main.bas 219: i = InStr(a, " KEYREP ")
			dw kw_strinstr, lit_1, var_a, str4, var_i

			; Main.bas 220: If i > 0 Then
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if11_1

			; Main.bas 221: k = Val(Mid$(a, i + 8))
			dw kw_addl, var_i, 8, tmp1
			dw kw_strmid, stmp0, var_a, tmp1, lit_255
			dw kw_strval, stmp0, var_k

			; Main.bas 222: If k > 1 Then Hyp.KeyRep k : Hot.Speed k             ' (the double tap's time too: real time, not ticks)
			dw kw_scpgtvl, var_k, 1
			dw kw_goto_iffalse_n, if12_1
			dw p_hyp_keyrep_c, var_k
			dw p_hot_speed_c, var_k
if12_1:

			; Main.bas 223: End If
if11_1:

			; Main.bas 224: bd = 65                                         ' the boot drive: "CYB d" (A without it)
			dw kw_ltov, 65, var_bd

			; Main.bas 226: bd = bz                                         ' MSX: the DOS's current drive (FileCall 99's answer)
			dw kw_vtov, var_bz, var_bd

			; Main.bas 228: If a <> "" Then bd = Asc(a)
			dw kw_strcmpne, var_a, str3
			dw kw_goto_iffalse_n, if13_1
			dw kw_strasc, var_a, var_bd
if13_1:

			; Main.bas 229: mz = 0 : nz = 0
			dw kw_ztov, var_mz
			dw kw_ztov, var_nz

			; Main.bas 231: i = ProbeDiscs()                                ' MSX: no Z made at boot - the commands run from the boot
			dw p_probediscs_c
			dw kw_vtov, var_probediscs_probediscs, var_i

			; Main.bas 251: i = Hyp.Drive(bd)
			dw p_hyp_drive_c, var_bd
			dw kw_vtov, var_hyp_drive_drive, var_i

			; Main.bas 252: dn = "KERNEL.CYB"
			dw kw_strcpy, var_dn, str5

			; Main.bas 253: If Hyp.FileCall(100, VarPtr(dn), 0, 0, Len(dn), 0, 0) <> 0 Then
			dw kw_strlen, var_dn, tmp4
			dw p_hyp_filecall_c, lit_100, vp_var_dn, lit_0, lit_0, tmp4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if14_1

			; Main.bas 254: Hyp.Vdu 1 : Mode 1
			dw p_hyp_vdu_c, lit_1
			dw kw_model, 1

			; Main.bas 255: Print "CyborgOS: no KERNEL.CYB"
			dw kw_printstrvar, str6
			dw kw_printnl

			; Main.bas 256: End
			dw kw_printnl0
			dw kw_printstrvar, str2
			dw kw_waitkey
			dw kw_stop

			; Main.bas 257: End If
if14_1:

			; Main.bas 258: stamp = BankStamp()                               ' (the bank image's: REVIVE takes a bank DUMP wrote only from this build)
			dw p_bankstamp_c
			dw kw_vtov, var_bankstamp_bankstamp, var_stamp

			; Main.bas 259: Install 0
			dw p_install_c, lit_0

			; Main.bas 260: i = Hyp.FileCall(103, KB - &H100, 0, sg(0), &H100, 0, VarPtr(rb))   ' (#0100 to its block)
			dw p_hyp_filecall_c, lit_103, lit_m4864, lit_0, arr_sg, lit_256, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 261: i = Hyp.FileCall(102, 0, 0, 0, 0, 0, 0)
			dw p_hyp_filecall_c, lit_102, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_i

			; Main.bas 262: Launch 0
			dw p_launch_c, lit_0

			; Main.bas 263: Memory.WriteByte Far(0, &H80), 0                ' (no command tail)
			dw p_far_c, lit_0, lit_128
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 264: kra = 0
			dw kw_ztov, var_kra

			; Main.bas 265: Do
do15_t:

			; Main.bas 266: Hyp.Reply kra, kra
			dw p_hyp_reply_c, var_kra, var_kra

			; Main.bas 267: k = Hyp.Run(sg(0))
			dw p_hyp_run_c, arr_sg
			dw kw_vtov, var_hyp_run_run, var_k

			; Main.bas 268: kra = 0
			dw kw_ztov, var_kra

			; Main.bas 269: i = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, var_i

			; Main.bas 270: If i > 0 Then KShow i
			dw kw_scpgtvl, var_i, 0
			dw kw_goto_iffalse_n, if16_1
			dw p_kshow_c, var_i
if16_1:

			; Main.bas 271: If k = 1 Then
			dw kw_cpeqvl, var_k, 1
			dw kw_goto_iffalse_n, do15_t

			; Main.bas 272: i = Hyp.Fn()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_i

			; Main.bas 273: If i = 132 Then
			dw kw_cpeqvl, var_i, 132
			dw kw_goto_iffalse_n, if18_1

			; Main.bas 274: Serve
			dw p_serve_c

			; Main.bas 275: ElseIf i = 0 Then
			dw do15_t_go
if18_1:
			dw kw_cpeqvl, var_i, 0
			dw kw_goto_iffalse_n, if18_2

			; Main.bas 276: Quit -1                     ' (the kernel ended: a fault in it)
			dw p_quit_c, lit_m1

			; Main.bas 277: ElseIf i <> 128 And i <> 129 Then
			dw do15_t_go
if18_2:
			dw kw_cpnevl, var_i, 128
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_i, 129
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do15_t

			; Main.bas 278: kra = 255
			dw kw_ltov, 255, var_kra

			; Main.bas 279: End If
if18_3:
if18_e:

			; Main.bas 280: End If
if17_1:

			; Main.bas 281: Loop
			dw do15_t_go
do15_e:
			dw kw_printnl0
			dw kw_printstrvar, str2
			dw kw_waitkey
			dw kw_stop

ntc_rg1_e:
			IF ($ < 32768) && (ntc_rg2_e - ntc_rg2 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg2:
; ============================================================
; sub serve (normal mode)
; ============================================================

p_serve:

			; Main.bas 296: Dim t As Integer, c As Integer

			; Main.bas 297: KIn
			dw fn_kin

			; Main.bas 298: t = kw(1)
			dw kw_vtov, arr_kw+2, var_serve_t

			; Main.bas 299: Select Case kw(0)                               ' (the op: the kernel's word, high byte 0)
			dw kw_vtov, arr_kw, var_serve___sel21

			; Main.bas 300: Case 12                                       ' RUN t a k n: up to n And 255 slices, n \ 256 calls here
			dw kw_cpeqvl, var_serve___sel21, 12
			dw kw_goto_iffalse_n, sel21_1
sel21_b1:

			; Main.bas 301: Hyp.Reply kw(2), kw(2)
			dw p_hyp_reply_c, arr_kw+4, arr_kw+4

			; Main.bas 302: kw(11) = 0 : kw(13) = 0 : kw(14) = 0
			dw kw_ztov, arr_kw+22
			dw kw_ztov, arr_kw+26
			dw kw_ztov, arr_kw+28

			; Main.bas 303: c = kw(4) \ 256
			dw kw_divvl, arr_kw+8, 256, var_serve_c

			; Main.bas 304: Do
do22_t:

			; Main.bas 305: kw(8) = Hyp.Run(sg(t))
			dw kw_aget, arr_sg, var_serve_t, tmp0
			dw p_hyp_run_c, tmp0
			dw kw_vtov, var_hyp_run_run, arr_kw+16

			; Main.bas 306: kw(13) = kw(13) + 1
			dw kw_inc, arr_kw+26

			; Main.bas 307: kw(9) = Hyp.Count()
			dw p_hyp_count_c
			dw kw_vtov, var_hyp_count_count, arr_kw+18

			; Main.bas 308: If kw(9) > 0 Then Hyp.Con wp(t), 0, kw(9), IIf(t = front, 1, 0) : kw(11) = kw(11) + kw(9)   ' straight from the bank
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

			; Main.bas 309: If kw(8) = 0 Then
			dw kw_cpeqvl, arr_kw+16, 0
			dw kw_goto_iffalse_n, if25_1

			; Main.bas 310: kw(14) = kw(14) + 1                     ' a slice used
			dw kw_inc, arr_kw+28

			; Main.bas 311: If kw(14) >= (kw(4) And 255) Then Exit Do
			dw kw_andvl, arr_kw+8, 255, tmp1
			dw kw_scpgevv, arr_kw+28, tmp1
			dw kw_goto_iffalse_n, do22_t
			dw do22_e_go
if26_1:

			; Main.bas 312: Else
			dw do22_t_go
if25_1:

			; Main.bas 313: OwnCall t                               ' a BDOS call: answered here if it is C0's (cw 0 on,
			dw p_owncall_c, var_serve_t

			; Main.bas 314: If cw = 1 Then                          ' 2 the turn over, 3 a port's wait), else the kernel's
			dw kw_cpeqvl, var_cw, 1
			dw kw_goto_iffalse_n, if27_1

			; Main.bas 315: kw(9) = Hyp.Fn() : kw(10) = Hyp.Arg()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, arr_kw+18
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, arr_kw+20

			; Main.bas 316: Exit Do
			dw do22_e_go

			; Main.bas 317: End If
if27_1:

			; Main.bas 318: Hyp.Reply ca, ca
			dw p_hyp_reply_c, var_ca, var_ca

			; Main.bas 319: c = c - 1
			dw kw_dec, var_serve_c

			; Main.bas 320: If cw <> 0 Or c <= 0 Then
			dw kw_cpnevl, var_cw, 0
			dw kw_ftov, tmp0
			dw kw_scplevl, var_serve_c, 0
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, do22_t

			; Main.bas 321: kw(8) = cw : kw(9) = ca
			dw kw_vtov, var_cw, arr_kw+16
			dw kw_vtov, var_ca, arr_kw+18

			; Main.bas 322: If cw = 0 Then kw(8) = 2
			dw kw_cpeqvl, var_cw, 0
			dw kw_goto_iffalse_n, do22_e
			dw kw_ltov, 2, arr_kw+16
if29_1:

			; Main.bas 323: Exit Do
			dw do22_e_go

			; Main.bas 324: End If
if28_1:

			; Main.bas 325: End If
if25_e:

			; Main.bas 326: Loop
			dw do22_t_go
do22_e:

			; Main.bas 327: If kw(3) <> 0 Then kw(12) = Memory.ReadByte(Far(t, Hyp.KEY))
			dw kw_cpnevl, arr_kw+6, 0
			dw kw_goto_iffalse_n, sel21_e
			dw p_far_c, var_serve_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, arr_kw+24
if30_1:

			; Main.bas 328: Case 22                                       ' HOT w (once a pass of the kernel's loop)
			dw sel21_e_go
sel21_1:
			dw kw_cpeqvl, var_serve___sel21, 22
			dw kw_goto_iffalse_n, sel21_2
sel21_b2:

			; Main.bas 329: kw(8) = Hot.Take()
			dw p_hot_take_c
			dw kw_vtov, var_hot_take_take, arr_kw+16

			; Main.bas 330: If kw(8) = 0 And t <> 0 Then kw(9) = Inkey : kw(10) = Hot.Control() : kw(11) = Hot.Held()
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

			; Main.bas 331: Case 1
			dw sel21_e_go
sel21_2:
			dw kw_cpeqvl, var_serve___sel21, 1
			dw kw_goto_iffalse_n, sel21_3
sel21_b3:

			; Main.bas 332: kw(8) = Memory.ReadByte(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, arr_kw+16

			; Main.bas 333: Case 2
			dw sel21_e_go
sel21_3:
			dw kw_cpeqvl, var_serve___sel21, 2
			dw kw_goto_iffalse_n, sel21_4
sel21_b4:

			; Main.bas 334: Memory.WriteByte Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, arr_kw+6

			; Main.bas 335: Case 7                                        ' CON t n f
			dw sel21_e_go
sel21_4:
			dw kw_cpeqvl, var_serve___sel21, 7
			dw kw_goto_iffalse_n, sel21_5
sel21_b5:

			; Main.bas 336: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 337: Hyp.Con wp(t), VarPtr(kd), kw(2), kw(3)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, vp_arr_kd, arr_kw+4, arr_kw+6

			; Main.bas 338: Case 32
			dw sel21_e_go
sel21_5:
			dw kw_cpeqvl, var_serve___sel21, 32
			dw kw_goto_iffalse_n, sel21_6
sel21_b6:

			; Main.bas 339: kw(8) = Inkey : kw(9) = Hot.Control() : kw(10) = Hot.Held()
			dw kw_inkey, tmp0
			dw kw_vtov, tmp0, arr_kw+16
			dw p_hot_control_c
			dw kw_vtov, var_hot_control_control, arr_kw+18
			dw p_hot_held_c
			dw kw_vtov, var_hot_held_held, arr_kw+20

			; Main.bas 340: Case 3
			dw sel21_e_go
sel21_6:
			dw kw_cpeqvl, var_serve___sel21, 3
			dw kw_goto_iffalse_n, sel21_7
sel21_b7:

			; Main.bas 341: kw(8) = Memory.ReadWord(Far(t, kw(2)))
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readword, ltmp0, arr_kw+16

			; Main.bas 342: Case 4
			dw sel21_e_go
sel21_7:
			dw kw_cpeqvl, var_serve___sel21, 4
			dw kw_goto_iffalse_n, sel21_8
sel21_b8:

			; Main.bas 343: Memory.WriteWord Far(t, kw(2)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, arr_kw+6

			; Main.bas 344: Case 5                                        ' TOSLOT t a n
			dw sel21_e_go
sel21_8:
			dw kw_cpeqvl, var_serve___sel21, 5
			dw kw_goto_iffalse_n, sel21_9
sel21_b9:

			; Main.bas 345: KDIn VarPtr(kd), kw(3)
			dw p_kdin_c, vp_arr_kd, arr_kw+6

			; Main.bas 346: Memory.Copy NearP(VarPtr(kd)), Far(t, kw(2)), kw(3)
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp0
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 347: Case 6                                        ' FROMSLOT t a n
			dw sel21_e_go
sel21_9:
			dw kw_cpeqvl, var_serve___sel21, 6
			dw kw_goto_iffalse_n, sel21_10
sel21_b10:

			; Main.bas 348: Memory.Copy Far(t, kw(2)), NearP(VarPtr(kd)), kw(3)
			dw p_far_c, var_serve_t, arr_kw+4
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, arr_kw+6, var_memory_copy_copy

			; Main.bas 349: KDOut VarPtr(kd), kw(3)
			dw p_kdout_c, vp_arr_kd, arr_kw+6

			; Main.bas 350: Case 8
			dw sel21_e_go
sel21_10:
			dw kw_cpeqvl, var_serve___sel21, 8
			dw kw_goto_iffalse_n, sel21_11
sel21_b11:

			; Main.bas 351: Hyp.Con wp(t), kw(2), kw(3), kw(4)
			dw kw_aget, arr_wp, var_serve_t, tmp0
			dw p_hyp_con_c, tmp0, arr_kw+4, arr_kw+6, arr_kw+8

			; Main.bas 352: Case 9
			dw sel21_e_go
sel21_11:
			dw kw_cpeqvl, var_serve___sel21, 9
			dw kw_goto_iffalse_n, sel21_12
sel21_b12:

			; Main.bas 353: kw(8) = Hyp.Scr(t, kw(2))
			dw p_hyp_scr_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_hyp_scr_scr, arr_kw+16

			; Main.bas 354: Case 13                                       ' FILE f x t d
			dw sel21_e_go
sel21_12:
			dw kw_cpeqvl, var_serve___sel21, 13
			dw kw_goto_iffalse_n, sel21_13
sel21_b13:

			; Main.bas 355: If t = 100 Then
			dw kw_cpeqvl, var_serve_t, 100
			dw kw_goto_iffalse_n, if32_1

			; Main.bas 356: KDIn VarPtr(kd), kw(2)
			dw p_kdin_c, vp_arr_kd, arr_kw+4

			; Main.bas 357: kw(8) = Hyp.FileCall(100, VarPtr(kd), 0, 0, kw(2), 0, 0)
			dw p_hyp_filecall_c, lit_100, vp_arr_kd, lit_0, lit_0, arr_kw+4, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 358: KDOut VarPtr(kd), kw(2)                  ' (NAME.CYB not there, NAME.COM: the name back)
			dw p_kdout_c, vp_arr_kd, arr_kw+4

			; Main.bas 359: ElseIf t >= 100 Then
			dw sel21_e_go
if32_1:
			dw kw_scpgevl, var_serve_t, 100
			dw kw_goto_iffalse_n, if32_2

			; Main.bas 360: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), kw(4), 0, VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, arr_kw+8, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 361: Else
			dw sel21_e_go
if32_2:

			; Main.bas 362: kw(8) = Hyp.FileCall(t, kw(2), kw(3), sg(kw(3)), dm(kw(3)), dv(kw(3)), VarPtr(rb))
			dw kw_aget, arr_sg, arr_kw+6, tmp3
			dw kw_aget, arr_dm, arr_kw+6, tmp4
			dw kw_aget, arr_dv, arr_kw+6, tmp5
			dw p_hyp_filecall_c, var_serve_t, arr_kw+4, arr_kw+6, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, arr_kw+16

			; Main.bas 363: End If
if32_e:

			; Main.bas 364: Case 14
			dw sel21_e_go
sel21_13:
			dw kw_cpeqvl, var_serve___sel21, 14
			dw kw_goto_iffalse_n, sel21_14
sel21_b14:

			; Main.bas 365: kw(8) = Hyp.Drive(t)
			dw p_hyp_drive_c, var_serve_t
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 366: Case 28
			dw sel21_e_go
sel21_14:
			dw kw_cpeqvl, var_serve___sel21, 28
			dw kw_goto_iffalse_n, sel21_15
sel21_b15:

			; Main.bas 367: kw(8) = dv(t)
			dw kw_aget, arr_dv, var_serve_t, arr_kw+16

			; Main.bas 368: Case 29
			dw sel21_e_go
sel21_15:
			dw kw_cpeqvl, var_serve___sel21, 29
			dw kw_goto_iffalse_n, sel21_16
sel21_b16:

			; Main.bas 369: dv(t) = kw(2)
			dw kw_aset, arr_dv, var_serve_t, arr_kw+4

			; Main.bas 370: Case 31                                       ' OWNDRIVE t
			dw sel21_e_go
sel21_16:
			dw kw_cpeqvl, var_serve___sel21, 31
			dw kw_goto_iffalse_n, sel21_17
sel21_b17:

			; Main.bas 371: If dv(t) = 0 Then dv(t) = bd
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw kw_cpeqvl, tmp0, 0
			dw kw_goto_iffalse_n, if33_1
			dw kw_aset, arr_dv, var_serve_t, var_bd
if33_1:

			; Main.bas 372: kw(8) = Hyp.Drive(dv(t))
			dw kw_aget, arr_dv, var_serve_t, tmp0
			dw p_hyp_drive_c, tmp0
			dw kw_vtov, var_hyp_drive_drive, arr_kw+16

			; Main.bas 373: Case 16
			dw sel21_e_go
sel21_17:
			dw kw_cpeqvl, var_serve___sel21, 16
			dw kw_goto_iffalse_n, sel21_18
sel21_b18:

			; Main.bas 374: kw(8) = Hyp.Svc(t, kw(2), sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_serve_t, tmp2
			dw p_hyp_svc_c, var_serve_t, arr_kw+4, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, arr_kw+16

			; Main.bas 375: Case 11                                       ' SAY n col row
			dw sel21_e_go
sel21_18:
			dw kw_cpeqvl, var_serve___sel21, 11
			dw kw_goto_iffalse_n, sel21_19
sel21_b19:

			; Main.bas 376: KDIn VarPtr(kd), t
			dw p_kdin_c, vp_arr_kd, var_serve_t

			; Main.bas 377: Hyp.Say VarPtr(kd), t, kw(2), kw(3)
			dw p_hyp_say_c, vp_arr_kd, var_serve_t, arr_kw+4, arr_kw+6

			; Main.bas 378: Case 10
			dw sel21_e_go
sel21_19:
			dw kw_cpeqvl, var_serve___sel21, 10
			dw kw_goto_iffalse_n, sel21_20
sel21_b20:

			; Main.bas 379: Hyp.Inks t, kw(2), kw(3)                    ' (the MSX: on a V9990 only)
			dw p_hyp_inks_c, var_serve_t, arr_kw+4, arr_kw+6

			; Main.bas 380: Case 23
			dw sel21_e_go
sel21_20:
			dw kw_cpeqvl, var_serve___sel21, 23
			dw kw_goto_iffalse_n, sel21_21
sel21_b21:

			; Main.bas 388: Case 24
			dw sel21_e_go
sel21_21:
			dw kw_cpeqvl, var_serve___sel21, 24
			dw kw_goto_iffalse_n, sel21_22
sel21_b22:

			; Main.bas 389: st(t) = kw(2)
			dw kw_aset, arr_st, var_serve_t, arr_kw+4

			; Main.bas 390: Case 25
			dw sel21_e_go
sel21_22:
			dw kw_cpeqvl, var_serve___sel21, 25
			dw kw_goto_iffalse_n, sel21_23
sel21_b23:

			; Main.bas 391: front = t
			dw kw_vtov, var_serve_t, var_front

			; Main.bas 392: Case 19
			dw sel21_e_go
sel21_23:
			dw kw_cpeqvl, var_serve___sel21, 19
			dw kw_goto_iffalse_n, sel21_24
sel21_b24:

			; Main.bas 393: Install t
			dw p_install_c, var_serve_t

			; Main.bas 394: Case 30
			dw sel21_e_go
sel21_24:
			dw kw_cpeqvl, var_serve___sel21, 30
			dw kw_goto_iffalse_n, sel21_25
sel21_b25:

			; Main.bas 395: Launch t
			dw p_launch_c, var_serve_t

			; Main.bas 396: Case 15
			dw sel21_e_go
sel21_25:
			dw kw_cpeqvl, var_serve___sel21, 15
			dw kw_goto_iffalse_n, sel21_26
sel21_b26:

			; Main.bas 397: Hyp.FileShut t
			dw p_hyp_fileshut_c, var_serve_t

			; Main.bas 398: c = Hyp.Svc(t, 0, 0, VarPtr(rb))           ' its claims freed (the service page)
			dw p_hyp_svc_c, var_serve_t, lit_0, lit_0, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_serve_c

			; Main.bas 399: Case 17
			dw sel21_e_go
sel21_26:
			dw kw_cpeqvl, var_serve___sel21, 17
			dw kw_goto_iffalse_n, sel21_27
sel21_b27:

			; Main.bas 400: kw(8) = RamDisc(t, kw(2))
			dw p_ramdisc_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_ramdisc_ramdisc, arr_kw+16

			; Main.bas 401: Case 18
			dw sel21_e_go
sel21_27:
			dw kw_cpeqvl, var_serve___sel21, 18
			dw kw_goto_iffalse_n, sel21_28
sel21_b28:

			; Main.bas 402: kw(8) = StoreSize(t, kw(2))
			dw p_storesize_c, var_serve_t, arr_kw+4
			dw kw_vtov, var_storesize_storesize, arr_kw+16

			; Main.bas 403: Case 43                                       ' PAGE p: p 0 a free page for the kernel's lists (r0 its number, 0 none),
			dw sel21_e_go
sel21_28:
			dw kw_cpeqvl, var_serve___sel21, 43
			dw kw_goto_iffalse_n, sel21_29
sel21_b29:

			; Main.bas 404: If kw(2) = 0 Then kw(8) = Memory.AllocPage(Memory.TypeUser) Else kw(8) = Memory.FreePage(kw(2))   ' else page p given back
			dw kw_cpeqvl, arr_kw+4, 0
			dw kw_goto_iffalse_n, if34_1
			dw fn_memory_allocpage, lit_85, arr_kw+16
			dw sel21_e_go
if34_1:
			dw fn_memory_freepage, arr_kw+4, arr_kw+16
if34_e:

			; Main.bas 405: Case 44, 45                                   ' COPY (44: page p at o to slot t at a; 45: the other way): n bytes (1K at
			dw sel21_e_go
sel21_29:
			dw kw_cpeqvl, var_serve___sel21, 44
			dw kw_goto_iftrue_n, sel21_b30
			dw kw_cpeqvl, var_serve___sel21, 45
			dw kw_goto_iffalse_n, sel21_30
sel21_b30:

			; Main.bas 406: c = (kw(1) \ 32) And &H3FF                  ' most) - p1 = t + 32 * n (t 0: the kernel's bank), p2 p, p3 o, p4 a
			dw kw_divvl, arr_kw+2, 32, tmp0
			dw kw_andvl, tmp0, 1023, var_serve_c

			; Main.bas 407: If c = 0 Then c = 1024
			dw kw_cpeqvl, var_serve_c, 0
			dw kw_goto_iffalse_n, if35_1
			dw kw_ltov, 1024, var_serve_c
if35_1:

			; Main.bas 408: t = kw(1) And 31
			dw kw_andvl, arr_kw+2, 31, var_serve_t

			; Main.bas 409: If kw(0) = 44 Then                          ' read: the page -> the slot (Memory.Copy is src, dst, n)
			dw kw_cpeqvl, arr_kw, 44
			dw kw_goto_iffalse_n, if36_1

			; Main.bas 410: Memory.Copy Hyp.FarPtr(kw(2), kw(3)), Far(t, kw(4)), c
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 411: Else                                        ' write: the slot -> the page
			dw sel21_e_go
if36_1:

			; Main.bas 412: Memory.Copy Far(t, kw(4)), Hyp.FarPtr(kw(2), kw(3)), c
			dw p_far_c, var_serve_t, arr_kw+8
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_farptr, arr_kw+4, arr_kw+6, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_serve_c, var_memory_copy_copy

			; Main.bas 413: End If
if36_e:

			; Main.bas 414: Case 20                                       ' MEMINFO
			dw sel21_e_go
sel21_30:
			dw kw_cpeqvl, var_serve___sel21, 20
			dw kw_goto_iffalse_n, sel21_31
sel21_b31:

			; Main.bas 415: kw(8) = Memory.TableEnd() : kw(9) = Memory.Top() : kw(10) = Memory.Pages()
			dw fn_memory_tableend, arr_kw+16
			dw fn_memory_top, arr_kw+18
			dw fn_memory_pages, arr_kw+20

			; Main.bas 416: kw(11) = Memory.RamSize() : kw(12) = Memory.FreePages()
			dw fn_memory_ramsize, arr_kw+22
			dw fn_memory_freepages, arr_kw+24

			; Main.bas 417: Case 21                                       ' MEMMAP p
			dw sel21_e_go
sel21_31:
			dw kw_cpeqvl, var_serve___sel21, 21
			dw kw_goto_iffalse_n, sel21_32
sel21_b32:

			; Main.bas 418: en = Memory.Map(t, 32)
			dw fn_memory_map, var_serve_t, lit_32, var_memory_map_map
			dw kw_strcpy, var_en, var_memory_map_map

			; Main.bas 419: kw(8) = Len(en)
			dw kw_strlen, var_en, arr_kw+16

			; Main.bas 420: KDOut VarPtr(en), Len(en)
			dw kw_strlen, var_en, tmp1
			dw p_kdout_c, vp_var_en, tmp1

			; Main.bas 421: Case 26                                       ' BOOT
			dw sel21_e_go
sel21_32:
			dw kw_cpeqvl, var_serve___sel21, 26
			dw kw_goto_iffalse_n, sel21_33
sel21_b33:

			; Main.bas 422: kw(8) = ns : kw(9) = bd : kw(11) = mz : kw(12) = LNMAX : kw(13) = nz
			dw kw_vtov, var_ns, arr_kw+16
			dw kw_vtov, var_bd, arr_kw+18
			dw kw_vtov, var_mz, arr_kw+22
			dw kw_ltov, 65, arr_kw+24
			dw kw_vtov, var_nz, arr_kw+26

			; Main.bas 424: kw(10) = 3                                  ' (the host: the MSX - C0 runs the slots, the CPC's keys)
			dw kw_ltov, 3, arr_kw+20

			; Main.bas 428: Case 33                                       ' BOOTDONE
			dw sel21_e_go
sel21_33:
			dw kw_cpeqvl, var_serve___sel21, 33
			dw kw_goto_iffalse_n, sel21_34
sel21_b34:

			; Main.bas 429: Hyp.BootDrive bd, VarPtr(dv)                ' Z, which is made from the archive (RAMDISC.CYB is on A).
			dw p_hyp_bootdrive_c, var_bd, vp_arr_dv

			; Main.bas 430: kw(8) = bd                                  ' (CybSys.BootDrive: CD on it takes a free letter, as on A)
			dw kw_vtov, var_bd, arr_kw+16

			; Main.bas 431: kw(9) = Hyp.ShiftDown()                     ' (Shift held: no AUTOEXEC)
			dw p_hyp_shiftdown_c
			dw kw_vtov, var_hyp_shiftdown_shiftdown, arr_kw+18

			; Main.bas 432: Case 27
			dw sel21_e_go
sel21_34:
			dw kw_cpeqvl, var_serve___sel21, 27
			dw kw_goto_iffalse_n, sel21_35
sel21_b35:

			; Main.bas 433: Quit t
			dw p_quit_c, var_serve_t

			; Main.bas 434: Case 37                                       ' SLOT t g v: r0 its DMA, r1 True when it has a file open,
			dw sel21_e_go
sel21_35:
			dw kw_cpeqvl, var_serve___sel21, 37
			dw kw_goto_iffalse_n, sel21_36
sel21_b36:

			; Main.bas 435: If kw(2) = 1 Then dm(t) = kw(3)             ' r2 the build's stamp (DUMP / REVIVE); g 1: its DMA = v, 3:
			dw kw_cpeqvl, arr_kw+4, 1
			dw kw_goto_iffalse_n, if37_1
			dw kw_aset, arr_dm, var_serve_t, arr_kw+6
if37_1:

			; Main.bas 436: If kw(2) = 3 Then SlotKeep t                ' its own words kept (the scrollback's, #FF20-#FF27), 2: its
			dw kw_cpeqvl, arr_kw+4, 3
			dw kw_goto_iffalse_n, if38_1
			dw p_slotkeep_c, var_serve_t
if38_1:

			; Main.bas 437: If kw(2) = 2 Then SlotBack t                ' bank made its own again after REVIVE wrote a dumped one
			dw kw_cpeqvl, arr_kw+4, 2
			dw kw_goto_iffalse_n, if39_1
			dw p_slotback_c, var_serve_t
if39_1:

			; Main.bas 438: kw(8) = dm(t) : kw(9) = Hyp.FileOwns(t) : kw(10) = stamp
			dw kw_aget, arr_dm, var_serve_t, arr_kw+16
			dw p_hyp_fileowns_c, var_serve_t
			dw kw_vtov, var_hyp_fileowns_fileowns, arr_kw+18
			dw kw_vtov, var_stamp, arr_kw+20

			; Main.bas 439: End Select
sel21_36:
sel21_e:

			; Main.bas 440: kw(15) = Hyp.T300()
			dw p_hyp_t300_c
			dw kw_vtov, var_hyp_t300_t300, arr_kw+30

			; Main.bas 441: KOut
			dw fn_kout
			dw p_serve_r

ntc_rg2_e:
			IF ($ < 32768) && (ntc_rg3_e - ntc_rg3 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg3:
; ============================================================
; sub kdin (normal mode)
; ============================================================

p_kdin:

			; Main.bas 497: #asm
			dw asm_0_497_n
			dw p_kdin_r

ntc_rg3_e:
			IF ($ < 32768) && (ntc_rg4_e - ntc_rg4 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg4:
; ============================================================
; sub kdout (normal mode)
; ============================================================

p_kdout:

			; Main.bas 528: #asm
			dw asm_0_528_n
			dw p_kdout_r

ntc_rg4_e:
			IF ($ < 32768) && (ntc_rg5_e - ntc_rg5 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg5:
; ============================================================
; sub kshow (normal mode)
; ============================================================

p_kshow:

			; Main.bas 558: Dim t As Integer

			; Main.bas 559: t = front
			dw kw_vtov, var_front, var_kshow_t

			; Main.bas 560: If t = 0 Then t = 1
			dw kw_cpeqvl, var_kshow_t, 0
			dw kw_goto_iffalse_n, if40_1
			dw kw_ltov, 1, var_kshow_t
if40_1:

			; Main.bas 561: Memory.Copy Far(0, Hyp.OBUF), NearP(VarPtr(kd)), n
			dw p_far_c, lit_0, lit_m2560
			dw kw_l_mov, var_far_far, ltmp0
			dw p_nearp_c, vp_arr_kd
			dw kw_l_mov, var_nearp_nearp, ltmp1
ntc_rf1:
			dw fn_memory_copy, ltmp0, ltmp1, 0, var_memory_copy_copy

			; Main.bas 562: Hyp.Con wp(t), VarPtr(kd), n, IIf(t = front, 1, 0)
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
ntc_rf2:
			dw p_hyp_con_c, tmp0, vp_arr_kd, 0, tmp3
			dw p_kshow_r

ntc_rg5_e:
			IF ($ < 32768) && (ntc_rg6_e - ntc_rg6 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg6:
; ============================================================
; sub quit (normal mode)
; ============================================================

p_quit:

			; Main.bas 567: i = Hyp.Scr(0, 2)               ' the screen as at the start (80 x 25)
			dw p_hyp_scr_c, lit_0, lit_2
			dw kw_vtov, var_hyp_scr_scr, var_i

			; Main.bas 568: Hyp.Vdu 1
			dw p_hyp_vdu_c, lit_1

			; Main.bas 569: Mode 1
			dw kw_model, 1

			; Main.bas 570: If n < 0 Then
ntc_rf3:
			dw kw_scpltvl, 0, 0
			dw kw_goto_iffalse_n, if42_1

			; Main.bas 571: Print "CyborgOS: the kernel ended"
			dw kw_printstrvar, str7
			dw kw_printnl

			; Main.bas 572: Else
			dw if42_e_go
if42_1:

			; Main.bas 573: Print "CyborgOS ended, "; n; " programs ran"
			dw kw_printstrvar, str8
ntc_rf4:
			dw kw_printint, 0
			dw kw_printstrvar, str9
			dw kw_printnl

			; Main.bas 574: End If
if42_e:

			; Main.bas 575: End
			dw kw_printnl0
			dw kw_printstrvar, str2
			dw kw_waitkey
			dw kw_stop

ntc_rg6_e:
			IF ($ < 32768) && (ntc_rg7_e - ntc_rg7 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg7:
; ============================================================
; sub owncall (normal mode)
; ============================================================

p_owncall:

			; Main.bas 582: Dim f As Integer, e As Integer, j As Integer, o As Integer

			; Main.bas 583: f = Hyp.Fn() : e = Hyp.Arg()
			dw p_hyp_fn_c
			dw kw_vtov, var_hyp_fn_fn, var_owncall_f
			dw p_hyp_arg_c
			dw kw_vtov, var_hyp_arg_arg, var_owncall_e

			; Main.bas 584: ca = 0 : cw = 0
			dw kw_ztov, var_ca
			dw kw_ztov, var_cw

			; Main.bas 585: Select Case f
			dw kw_vtov, var_owncall_f, var_owncall___sel43

			; Main.bas 586: Case 128                                      ' only the characters (already shown)
			dw kw_cpeqvl, var_owncall___sel43, 128
			dw kw_goto_iffalse_n, sel43_1
sel43_b1:

			; Main.bas 587: Case 26                                       ' the DMA address (CP/M's record buffer)
			dw sel43_e_go
sel43_1:
			dw kw_cpeqvl, var_owncall___sel43, 26
			dw kw_goto_iffalse_n, sel43_2
sel43_b2:

			; Main.bas 588: dm(t) = e
			dw kw_aset, arr_dm, var_owncall_t, var_owncall_e

			; Main.bas 589: Case 14                                       ' select a disc: the slot's drive (as CD)
			dw sel43_e_go
sel43_2:
			dw kw_cpeqvl, var_owncall___sel43, 14
			dw kw_goto_iffalse_n, sel43_3
sel43_b3:

			; Main.bas 590: dv(t) = 65 + (e And 255)
			dw kw_andvl, var_owncall_e, 255, tmp2
			dw kw_addl, tmp2, 65, tmp1
			dw kw_aset, arr_dv, var_owncall_t, tmp1

			; Main.bas 591: Case 25
			dw sel43_e_go
sel43_3:
			dw kw_cpeqvl, var_owncall___sel43, 25
			dw kw_goto_iffalse_n, sel43_4
sel43_b4:

			; Main.bas 592: If dv(t) <> 0 Then ca = dv(t) - 65
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel43_e
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, var_ca
if44_1:

			; Main.bas 593: Case 24                                       ' the login vector: the slot's drive (a bit a drive:
			dw sel43_e_go
sel43_4:
			dw kw_cpeqvl, var_owncall___sel43, 24
			dw kw_goto_iffalse_n, sel43_5
sel43_b5:

			; Main.bas 594: ca = 1                                      ' A 1, B 2, C 4 - A to H: the low byte)
			dw kw_ltov, 1, var_ca

			; Main.bas 595: If dv(t) <> 0 Then
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, sel43_e

			; Main.bas 596: For j = 1 To (dv(t) - 65) And 7
			dw kw_ltov, 1, var_owncall_j
			dw kw_aget, arr_dv, var_owncall_t, tmp0
			dw kw_addl, tmp0, -65, tmp0
			dw kw_andvl, tmp0, 7, for46_l
			dw kw_forupv_n, var_owncall_j, for46_l, sel43_e
for46_t:

			; Main.bas 597: ca = ca * 2
			dw kw_2x, var_ca, var_ca

			; Main.bas 598: Next
			dw kw_next1v_n, var_owncall_j, for46_l, for46_t
for46_e:

			; Main.bas 599: End If
if45_1:

			; Main.bas 600: Case 13, 32                                   ' reset the discs; user number: nothing to do
			dw sel43_e_go
sel43_5:
			dw kw_cpeqvl, var_owncall___sel43, 13
			dw kw_goto_iftrue_n, sel43_e
			dw kw_cpeqvl, var_owncall___sel43, 32
			dw kw_goto_iffalse_n, sel43_6
sel43_b6:

			; Main.bas 601: Case 15 To 36                                 ' files: Hyp.FileCall
			dw sel43_e_go
sel43_6:
			dw kw_scpltvl, var_owncall___sel43, 15
			dw kw_goto_iftrue_n, sel43_7
			dw kw_scplevl, var_owncall___sel43, 36
			dw kw_goto_iffalse_n, sel43_7
sel43_b7:

			; Main.bas 602: ca = Hyp.FileCall(f, e, t, sg(t), dm(t), dv(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, var_owncall_f, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca

			; Main.bas 603: Case 131                                      ' CyborgOS's own: memory, the pointer, the store's
			dw sel43_e_go
sel43_7:
			dw kw_cpeqvl, var_owncall___sel43, 131
			dw kw_goto_iffalse_n, sel43_8
sel43_b8:

			; Main.bas 604: o = Memory.ReadByte(Far(t, e))              ' blocks, tables, the claims (16-19), the network,
			dw p_far_c, var_owncall_t, var_owncall_e
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_owncall_o

			; Main.bas 605: If o = 42 Then                              ' the stubs' frame resume points (SlotFrame)
			dw kw_cpeqvl, var_owncall_o, 42
			dw kw_goto_iffalse_n, if47_1

			; Main.bas 606: Memory.WriteWord Far(t, e + 2), Hyp.Info(7)   ' (5, 6 here: the switch-back receiver's)
			dw kw_addl, var_owncall_e, 2, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_7, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 607: Memory.WriteWord Far(t, e + 4), Hyp.Info(8)
			dw kw_addl, var_owncall_e, 4, tmp1
			dw p_far_c, var_owncall_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_8, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 608: ca = 0
			dw kw_ztov, var_ca

			; Main.bas 609: ElseIf o >= 48 And o < 64 Then          ' the lists (48-63): the kernel's
			dw sel43_e_go
if47_1:
			dw kw_scpgevl, var_owncall_o, 48
			dw kw_ftov, tmp0
			dw kw_scpltvl, var_owncall_o, 64
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if47_2

			; Main.bas 610: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 611: ElseIf o = 10 Or o = 11 Or o >= 13 Then        ' the ports (28-33): in the service page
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

			; Main.bas 612: ca = Hyp.Svc(t, e, sg(t), VarPtr(rb))
			dw kw_aget, arr_sg, var_owncall_t, tmp2
			dw p_hyp_svc_c, var_owncall_t, var_owncall_e, tmp2, vp_arr_rb
			dw kw_vtov, var_hyp_svc_svc, var_ca

			; Main.bas 613: If ca = 1 And o >= 30 Then cw = 3         ' (a port's "not yet": the slot sleeps a tick)
			dw kw_cpeqvl, var_ca, 1
			dw kw_ftov, tmp0
			dw kw_scpgevl, var_owncall_o, 30
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, sel43_e
			dw kw_ltov, 3, var_cw
if48_1:

			; Main.bas 614: ElseIf o = 12 Then                          ' the slot's store: Word(2) K
			dw sel43_e_go
if47_3:
			dw kw_cpeqvl, var_owncall_o, 12
			dw kw_goto_iffalse_n, if47_4

			; Main.bas 615: ca = StoreSize(t, Memory.ReadWord(Far(t, e + 2)))
			dw kw_addl, var_owncall_e, 2, tmp2
			dw p_far_c, var_owncall_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_storesize_c, var_owncall_t, tmp1
			dw kw_vtov, var_storesize_storesize, var_ca

			; Main.bas 616: Else
			dw sel43_e_go
if47_4:

			; Main.bas 617: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 618: End If
if47_e:

			; Main.bas 619: Case 12
			dw sel43_e_go
sel43_8:
			dw kw_cpeqvl, var_owncall___sel43, 12
			dw kw_goto_iffalse_n, sel43_9
sel43_b9:

			; Main.bas 620: ca = &H22 : cw = 2                          ' CP/M 2.2
			dw kw_ltov, 34, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 621: Case 40                                       ' write random with zero fill: as 34
			dw sel43_e_go
sel43_9:
			dw kw_cpeqvl, var_owncall___sel43, 40
			dw kw_goto_iffalse_n, sel43_10
sel43_b10:

			; Main.bas 622: ca = Hyp.FileCall(34, e, t, sg(t), dm(t), dv(t), VarPtr(rb)) : cw = 2
			dw kw_aget, arr_sg, var_owncall_t, tmp3
			dw kw_aget, arr_dm, var_owncall_t, tmp4
			dw kw_aget, arr_dv, var_owncall_t, tmp5
			dw p_hyp_filecall_c, lit_34, var_owncall_e, var_owncall_t, tmp3, tmp4, tmp5, vp_arr_rb
			dw kw_vtov, var_hyp_filecall_filecall, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 623: Case 130                                      ' RAMDISC.CYB: the RAM discs' driver
			dw sel43_e_go
sel43_10:
			dw kw_cpeqvl, var_owncall___sel43, 130
			dw kw_goto_iffalse_n, sel43_11
sel43_b11:

			; Main.bas 624: ca = RamDisc(t, e) : cw = 2
			dw p_ramdisc_c, var_owncall_t, var_owncall_e
			dw kw_vtov, var_ramdisc_ramdisc, var_ca
			dw kw_ltov, 2, var_cw

			; Main.bas 625: Case Else
			dw sel43_e_go
sel43_11:

			; Main.bas 626: cw = 1
			dw kw_ltov, 1, var_cw

			; Main.bas 627: End Select
sel43_e:
			dw p_owncall_r

ntc_rg7_e:
			IF ($ < 32768) && (ntc_rg8_e - ntc_rg8 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg8:
; ============================================================
; function ramdisc (normal mode)
; ============================================================

p_ramdisc:

			; Main.bas 637: Dim g As Integer, o As Integer, f As Long

			; Main.bas 638: o = Memory.ReadByte(Far(t, p))
			dw p_far_c, var_ramdisc_t, var_ramdisc_p
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_ramdisc_o

			; Main.bas 639: If dp = 0 Then
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if49_1

			; Main.bas 640: RamDisc = 255
			dw kw_ltov, 255, var_ramdisc_ramdisc

			; Main.bas 641: If o = 3 Then Exit Function                              ' (the list: none)
			dw kw_cpeqvl, var_ramdisc_o, 3
			dw kw_goto_iffalse_n, if50_1
			dw p_ramdisc_r
if50_1:

			; Main.bas 642: dp = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_dp

			; Main.bas 643: If dp = 0 Then RamDisc = 2 : Exit Function
			dw kw_cpeqvl, var_dp, 0
			dw kw_goto_iffalse_n, if51_1
			dw kw_ltov, 2, var_ramdisc_ramdisc
			dw p_ramdisc_r
if51_1:

			; Main.bas 644: f = Far(t, Memory.ReadWord(Far(t, p + 2)))                 ' (Far's FarPtr: one result for all calls)
			dw kw_addl, var_ramdisc_p, 2, tmp2
			dw p_far_c, var_ramdisc_t, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readword, ltmp1, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp1
			dw p_far_c, var_ramdisc_t, tmp1
			dw kw_l_mov, var_far_far, var_ramdisc_f

			; Main.bas 645: Memory.Copy f, Hyp.FarPtr(dp, 0), Memory.ReadWord(Far(t, p + 4))
			dw fn_hyp_farptr, var_dp, lit_0, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw kw_addl, var_ramdisc_p, 4, tmp3
			dw p_far_c, var_ramdisc_t, tmp3
			dw kw_l_mov, var_far_far, ltmp2
			dw fn_memory_readword, ltmp2, var_memory_readword_readword
			dw kw_vtov, var_memory_readword_readword, tmp2
			dw fn_memory_copy, var_ramdisc_f, ltmp1, tmp2, var_memory_copy_copy

			; Main.bas 646: g = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_ramdisc_g

			; Main.bas 647: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 648: g = Hyp.FileCall(110, 0, 0, 0, 0, 0, 0)                    ' (its tables cleared)
			dw p_hyp_filecall_c, lit_110, lit_0, lit_0, lit_0, lit_0, lit_0, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_g

			; Main.bas 649: End If
if49_1:

			; Main.bas 650: g = 0
			dw kw_ztov, var_ramdisc_g

			; Main.bas 651: If o = 2 Then
			dw kw_cpeqvl, var_ramdisc_o, 2
			dw kw_goto_iffalse_n, if52_1

			; Main.bas 652: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_ramdisc_g

			; Main.bas 653: RamDisc = 2
			dw kw_ltov, 2, var_ramdisc_ramdisc

			; Main.bas 654: If g = 0 Then Exit Function
			dw kw_cpeqvl, var_ramdisc_g, 0
			dw kw_goto_iffalse_n, if53_1
			dw p_ramdisc_r
if53_1:

			; Main.bas 655: RamDisc = Memory.SelectPage(g)
			dw fn_memory_selectpage, var_ramdisc_g, var_ramdisc_ramdisc

			; Main.bas 656: End If
if52_1:

			; Main.bas 657: RamDisc = Hyp.FileCall(116, p, t, sg(t), g, Hyp.Setting(), 0)
			dw kw_aget, arr_sg, var_ramdisc_t, tmp3
			dw fn_hyp_setting, var_hyp_setting_setting
			dw kw_vtov, var_hyp_setting_setting, tmp5
			dw p_hyp_filecall_c, lit_116, var_ramdisc_p, var_ramdisc_t, tmp3, var_ramdisc_g, tmp5, lit_0
			dw kw_vtov, var_hyp_filecall_filecall, var_ramdisc_ramdisc

			; Main.bas 658: If RamDisc < 0 Then RamDisc = Memory.FreePage(RamDisc And &H7FFF) : RamDisc = 0   ' (a page back: + #8000)
			dw kw_scpltvl, var_ramdisc_ramdisc, 0
			dw kw_goto_iffalse_n, if54_1
			dw kw_andvl, var_ramdisc_ramdisc, 32767, tmp0
			dw fn_memory_freepage, tmp0, var_ramdisc_ramdisc
			dw kw_ztov, var_ramdisc_ramdisc
if54_1:

			; Main.bas 659: If g <> 0 And RamDisc <> 0 Then RamDisc = Memory.FreePage(g) : RamDisc = 2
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
			IF ($ < 32768) && (ntc_rg9_e - ntc_rg9 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg9:
; ============================================================
; function storesize (normal mode)
; ============================================================

p_storesize:

			; Main.bas 667: Dim n As Integer, j As Integer, g As Integer

			; Main.bas 668: n = (kb + 15) \ 16
			dw kw_addl, var_storesize_kb, 15, tmp0
			dw kw_divvl, tmp0, 16, var_storesize_n

			; Main.bas 669: If kb < 0 Or n > 32 Then n = 32
			dw kw_scpltvl, var_storesize_kb, 0
			dw kw_ftov, tmp0
			dw kw_scpgtvl, var_storesize_n, 32
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if56_1
			dw kw_ltov, 32, var_storesize_n
if56_1:

			; Main.bas 670: For j = 0 To 31
			dw kw_ztov, var_storesize_j
for57_t:

			; Main.bas 671: g = Memory.ReadByte(Far(t, STORE + j))
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf5:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_readbyte, ltmp0, var_storesize_g

			; Main.bas 672: If j < n And g = 0 Then
			dw kw_scpltvv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if58_1

			; Main.bas 673: g = Memory.AllocPage(Memory.TypeUser)
			dw fn_memory_allocpage, lit_85, var_storesize_g

			; Main.bas 674: If g = 0 Then StoreSize = 2 : Exit Function
			dw kw_cpeqvl, var_storesize_g, 0
			dw kw_goto_iffalse_n, if59_1
			dw kw_ltov, 2, var_storesize_storesize
			dw p_storesize_r
if59_1:

			; Main.bas 675: Memory.WriteByte Far(t, STORE + j), g
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf6:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, var_storesize_g

			; Main.bas 676: ElseIf j >= n And g <> 0 Then
			dw if58_e_go
if58_1:
			dw kw_scpgevv, var_storesize_j, var_storesize_n
			dw kw_ftov, tmp0
			dw kw_cpnevl, var_storesize_g, 0
			dw kw_ftov, tmp1
			dw kw_andvv, tmp0, tmp1, tmp0
			dw kw_goto_ifzero_n, tmp0, if58_2

			; Main.bas 677: g = Memory.FreePage(g)
			dw fn_memory_freepage, var_storesize_g, var_memory_freepage_freepage
			dw kw_vtov, var_memory_freepage_freepage, var_storesize_g

			; Main.bas 678: Memory.WriteByte Far(t, STORE + j), 0
			dw kw_addl, var_storesize_j, -256, tmp1
ntc_rf7:
			dw p_far_c, 0, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 679: End If
if58_2:
if58_e:

			; Main.bas 680: Next
			dw kw_next1l_n, var_storesize_j, 31, for57_t
for57_e:
			dw p_storesize_r

ntc_rg9_e:
			IF ($ < 32768) && (ntc_rg10_e - ntc_rg10 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg10:
; ============================================================
; function probediscs (normal mode)
; ============================================================

p_probediscs:

			; Main.bas 687: Dim p As Integer, su As Integer, j As Integer, a As Integer, pg As Integer, r As Integer

			; Main.bas 688: ProbeDiscs = 0
			dw kw_ztov, var_probediscs_probediscs

			; Main.bas 689: For p = 2 To Memory.Pages()
			dw kw_ltov, 2, var_probediscs_p
			dw fn_memory_pages, for60_l
			dw kw_forupv_n, var_probediscs_p, for60_l, for60_e
for60_t:

			; Main.bas 690: If Memory.PageType(p) = Memory.TypeFree Then
			dw fn_memory_pagetype, var_probediscs_p, var_memory_pagetype_pagetype
			dw kw_vtov, var_memory_pagetype_pagetype, tmp0
			dw kw_cpeqvl, tmp0, 45
			dw kw_goto_iffalse_n, if61_1

			; Main.bas 691: r = Memory.SelectPage(p)
			dw fn_memory_selectpage, var_probediscs_p, var_probediscs_r

			; Main.bas 692: If Peek(&H7F00) = 67 And Peek(&H7F01) = 89 And Peek(&H7F02) = 66 And Peek(&H7F03) = 68 And Peek(&H7F04) = &H5A And Peek(&H7F05) = &HCB Then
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

			; Main.bas 693: su = 0
			dw kw_ztov, var_probediscs_su

			; Main.bas 694: For j = &H5400 To &H59FF
			dw kw_ltov, 21504, var_probediscs_j
for63_t:

			; Main.bas 695: su = (su + Peek(j)) And &HFFFF
			dw kw_vptrtov8, var_probediscs_j, tmp1
			dw kw_add, var_probediscs_su, tmp1, tmp0
			dw kw_vtov, tmp0, var_probediscs_su

			; Main.bas 696: Next
			dw kw_next1l_n, var_probediscs_j, 23039, for63_t
for63_e:

			; Main.bas 697: If su = Peek(&H7F06) + Peek(&H7F07) * 256 Then
			dw kw_lptrtov8, 32518, tmp1
			dw kw_lptrtov8, 32519, tmp2
			dw kw_mulvl, tmp2, 256, tmp2
			dw kw_add, tmp1, tmp2, tmp1
			dw kw_cpeqvv, var_probediscs_su, tmp1
			dw kw_goto_iffalse_n, if64_1

			; Main.bas 698: dp = Hyp.ClaimPage(p)
			dw p_hyp_claimpage_c, var_probediscs_p
			dw kw_vtov, var_hyp_claimpage_claimpage, var_dp

			; Main.bas 699: For j = 0 To 255                       ' the pages D_POOL lists (owner <> 0) back too
			dw kw_ztov, var_probediscs_j
for65_t:

			; Main.bas 700: a = &H5400 + j * 6
			dw kw_mulvl, var_probediscs_j, 6, tmp1
			dw kw_addl, tmp1, 21504, var_probediscs_a

			; Main.bas 701: If Peek(a) <> 0 Then
			dw kw_vptrtov8, var_probediscs_a, tmp0
			dw kw_cpnevl, tmp0, 0
			dw kw_goto_iffalse_n, if66_1

			; Main.bas 702: pg = Peek(a + 2) + Peek(a + 3) * 256
			dw kw_addl, var_probediscs_a, 2, tmp0
			dw kw_vptrtov8, tmp0, tmp0
			dw kw_addl, var_probediscs_a, 3, tmp1
			dw kw_vptrtov8, tmp1, tmp1
			dw kw_mulvl, tmp1, 256, tmp1
			dw kw_add, tmp0, tmp1, var_probediscs_pg

			; Main.bas 703: r = Hyp.ClaimPage(pg)
			dw p_hyp_claimpage_c, var_probediscs_pg
			dw kw_vtov, var_hyp_claimpage_claimpage, var_probediscs_r

			; Main.bas 704: End If
if66_1:

			; Main.bas 705: Next
			dw kw_next1l_n, var_probediscs_j, 255, for65_t
for65_e:

			; Main.bas 706: r = Memory.SelectPage(dp)
			dw fn_memory_selectpage, var_dp, var_probediscs_r

			; Main.bas 707: Hyp.UseDriver VarPtr(rb)
			dw p_hyp_usedriver_c, vp_arr_rb

			; Main.bas 708: ProbeDiscs = -1
			dw kw_ltov, -1, var_probediscs_probediscs

			; Main.bas 709: Exit Function
			dw p_probediscs_r

			; Main.bas 710: End If
if64_1:

			; Main.bas 711: End If
if62_1:

			; Main.bas 712: End If
if61_1:

			; Main.bas 713: Next
			dw kw_next1v_n, var_probediscs_p, for60_l, for60_t
for60_e:
			dw p_probediscs_r

ntc_rg10_e:
			IF ($ < 32768) && (ntc_rg11_e - ntc_rg11 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg11:
; ============================================================
; function nearp (normal mode)
; ============================================================

p_nearp:

			; Main.bas 719: NearP = CLng(p)
			dw kw_l_itol, var_nearp_p, var_nearp_nearp

			; Main.bas 720: If p < 0 Then NearP = NearP + 65536
			dw kw_scpltvl, var_nearp_p, 0
			dw kw_goto_iffalse_n, if67_1
			dw kw_l_add, var_nearp_nearp, llit_65536, var_nearp_nearp
if67_1:
			dw p_nearp_r

ntc_rg11_e:
			IF ($ < 32768) && (ntc_rg12_e - ntc_rg12 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg12:
; ============================================================
; function far (normal mode)
; ============================================================

p_far:

			; Main.bas 727: #asm
			dw asm_0_727_n
			dw p_far_r

ntc_rg12_e:
			IF ($ < 32768) && (ntc_rg13_e - ntc_rg13 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg13:
; ============================================================
; sub install (normal mode)
; ============================================================

p_install:

			; Main.bas 757: Dim p As Integer, n As Integer

			; Main.bas 758: p = Hyp.Info(0) : n = Hyp.Info(1)             ' (one Info result each: it is one variable)
			dw fn_hyp_info, lit_0, var_install_p
			dw fn_hyp_info, lit_1, var_install_n

			; Main.bas 759: Memory.Copy Hyp.FarPtr(hp, p), Far(t, 0), n   ' (from the hypervisor's page)
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_0
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 760: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_install_p
			dw fn_hyp_info, lit_3, var_install_n

			; Main.bas 761: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.STUB), n
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m4352
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 762: Memory.Copy Hyp.FarPtr(hp, Hyp.HFONT), Far(t, Hyp.FONT), 768   ' the font (Con draws from it)
			dw fn_hyp_farptr, var_hp, lit_4096, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m3328
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, lit_768, var_memory_copy_copy

			; Main.bas 764: p = Hyp.Info(5) : n = Hyp.Info(6)
			dw fn_hyp_info, lit_5, var_install_p
			dw fn_hyp_info, lit_6, var_install_n

			; Main.bas 765: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.HISW), n   ' the switch both ways (sb_hin, sb_hout), below #FFFE
			dw fn_hyp_farptr, var_hp, var_install_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_install_t, lit_m48
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_install_n, var_memory_copy_copy

			; Main.bas 766: For n = 0 To 2                                  ' its immediates: the bank's segments, the hypervisor's
			dw kw_ztov, var_install_n
for68_t:

			; Main.bas 767: Memory.WriteByte Far(t, Hyp.HISW + 1 + n * 4), Hyp.Seg((sg(t) And &HFFF8) Or (4 + n))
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

			; Main.bas 768: Memory.WriteByte Far(t, Hyp.HISW + 27 + n * 4), Hyp.Seg(n)
			dw kw_4x, var_install_n, tmp2
			dw kw_addl, tmp2, -21, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_seg, var_install_n, var_hyp_seg_seg
			dw kw_vtov, var_hyp_seg_seg, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 769: Next
			dw kw_next1l_n, var_install_n, 2, for68_t
for68_e:

			; Main.bas 771: Memory.WriteByte Far(t, Hyp.OBUF + 128), 0      ' no characters collected
			dw p_far_c, var_install_t, lit_m2432
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 772: Memory.WriteByte Far(t, Hyp.KEY), 0             ' no key waiting
			dw p_far_c, var_install_t, lit_m2431
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 773: For n = 0 To 31                                 ' no store yet
			dw kw_ztov, var_install_n
for69_t:

			; Main.bas 774: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_install_n, -256, tmp1
			dw p_far_c, var_install_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 775: Next
			dw kw_next1l_n, var_install_n, 31, for69_t
for69_e:
			dw p_install_r

ntc_rg13_e:
			IF ($ < 32768) && (ntc_rg14_e - ntc_rg14 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg14:
; ============================================================
; sub slotkeep (normal mode)
; ============================================================

p_slotkeep:

			; Main.bas 782: Dim n As Integer

			; Main.bas 783: For n = 0 To 7
			dw kw_ztov, var_slotkeep_n
for70_t:

			; Main.bas 784: pk(t * 8 + n) = Memory.ReadByte(Far(t, &HFF20 + n))
ntc_rf8:
			dw kw_mulvl, 0, 8, tmp0
			dw kw_add, tmp0, var_slotkeep_n, tmp0
			dw kw_addl, var_slotkeep_n, -224, tmp2
ntc_rf9:
			dw p_far_c, 0, tmp2
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_aset8, arr_pk, tmp0, var_memory_readbyte_readbyte

			; Main.bas 785: Next
			dw kw_next1l_n, var_slotkeep_n, 7, for70_t
for70_e:
			dw p_slotkeep_r

ntc_rg14_e:
			IF ($ < 32768) && (ntc_rg15_e - ntc_rg15 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg15:
; ============================================================
; sub slotback (normal mode)
; ============================================================

p_slotback:

			; Main.bas 789: Dim n As Integer, p As Integer

			; Main.bas 790: For n = 0 To 7
			dw kw_ztov, var_slotback_n
for71_t:

			; Main.bas 791: Memory.WriteByte Far(t, &HFF20 + n), pk(t * 8 + n)
			dw kw_addl, var_slotback_n, -224, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw kw_mulvl, var_slotback_t, 8, tmp1
			dw kw_add, tmp1, var_slotback_n, tmp1
			dw kw_aget8, arr_pk, tmp1, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 792: Next
			dw kw_next1l_n, var_slotback_n, 7, for71_t
for71_e:

			; Main.bas 793: For n = 0 To 31
			dw kw_ztov, var_slotback_n
for72_t:

			; Main.bas 794: Memory.WriteByte Far(t, STORE + n), 0
			dw kw_addl, var_slotback_n, -256, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 795: Next
			dw kw_next1l_n, var_slotback_n, 31, for72_t
for72_e:

			; Main.bas 797: p = Hyp.Info(5) : n = Hyp.Info(6)                ' the switch both ways below #FFFE, its own immediates
			dw fn_hyp_info, lit_5, var_slotback_p
			dw fn_hyp_info, lit_6, var_slotback_n

			; Main.bas 798: Memory.Copy Hyp.FarPtr(hp, p), Far(t, Hyp.HISW), n
			dw fn_hyp_farptr, var_hp, var_slotback_p, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp0
			dw p_far_c, var_slotback_t, lit_m48
			dw kw_l_mov, var_far_far, ltmp1
			dw fn_memory_copy, ltmp0, ltmp1, var_slotback_n, var_memory_copy_copy

			; Main.bas 799: For n = 0 To 2
			dw kw_ztov, var_slotback_n
for73_t:

			; Main.bas 800: Memory.WriteByte Far(t, Hyp.HISW + 1 + n * 4), Hyp.Seg((sg(t) And &HFFF8) Or (4 + n))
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

			; Main.bas 801: Memory.WriteByte Far(t, Hyp.HISW + 27 + n * 4), Hyp.Seg(n)
			dw kw_4x, var_slotback_n, tmp2
			dw kw_addl, tmp2, -21, tmp1
			dw p_far_c, var_slotback_t, tmp1
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_seg, var_slotback_n, var_hyp_seg_seg
			dw kw_vtov, var_hyp_seg_seg, tmp1
			dw fn_memory_writebyte, ltmp0, tmp1

			; Main.bas 802: Next
			dw kw_next1l_n, var_slotback_n, 2, for73_t
for73_e:
			dw p_slotback_r

ntc_rg15_e:
			IF ($ < 32768) && (ntc_rg16_e - ntc_rg16 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg16:
; ============================================================
; function bankstamp (normal mode)
; ============================================================

p_bankstamp:

			; Main.bas 809: Dim p As Integer, n As Integer, i As Integer, s As Integer

			; Main.bas 810: s = 5381
			dw kw_ltov, 5381, var_bankstamp_s

			; Main.bas 811: p = Hyp.Info(0) : n = Hyp.Info(1)
			dw fn_hyp_info, lit_0, var_bankstamp_p
			dw fn_hyp_info, lit_1, var_bankstamp_n

			; Main.bas 812: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for74_l
			dw kw_forupv_n, var_bankstamp_i, for74_l, for74_e
for74_t:

			; Main.bas 813: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 814: Next
			dw kw_next1v_n, var_bankstamp_i, for74_l, for74_t
for74_e:

			; Main.bas 815: p = Hyp.Info(2) : n = Hyp.Info(3)
			dw fn_hyp_info, lit_2, var_bankstamp_p
			dw fn_hyp_info, lit_3, var_bankstamp_n

			; Main.bas 816: For i = 0 To n - 1
			dw kw_ztov, var_bankstamp_i
			dw kw_addl, var_bankstamp_n, -1, for75_l
			dw kw_forupv_n, var_bankstamp_i, for75_l, for75_e
for75_t:

			; Main.bas 817: s = (s * 33) Xor Memory.ReadByte(Hyp.FarPtr(hp, p + i))
			dw kw_mulvl, var_bankstamp_s, 33, tmp0
			dw kw_add, var_bankstamp_p, var_bankstamp_i, tmp2
			dw fn_hyp_farptr, var_hp, tmp2, var_hyp_farptr_farptr
			dw kw_l_mov, var_hyp_farptr_farptr, ltmp1
			dw fn_memory_readbyte, ltmp1, var_memory_readbyte_readbyte
			dw kw_vtov, var_memory_readbyte_readbyte, tmp1
			dw kw_xorvv, tmp0, tmp1, var_bankstamp_s

			; Main.bas 818: Next
			dw kw_next1v_n, var_bankstamp_i, for75_l, for75_t
for75_e:

			; Main.bas 819: BankStamp = s
			dw kw_vtov, var_bankstamp_s, var_bankstamp_bankstamp
			dw p_bankstamp_r

ntc_rg16_e:
			IF ($ < 32768) && (ntc_rg17_e - ntc_rg17 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg17:
; ============================================================
; sub launch (normal mode)
; ============================================================

p_launch:

			; Main.bas 826: dm(s) = &H80                                   ' CP/M's record buffer to start with
			dw kw_asetl, arr_dm, var_launch_s, 128

			; Main.bas 827: Memory.WriteByte Far(s, &HF685), 0             ' no escape sequence rest half done (its console)
			dw p_far_c, var_launch_s, lit_m2427
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writebyte, ltmp0, lit_0

			; Main.bas 828: Memory.WriteWord Far(s, &HF2FC), Hyp.Info(4)
			dw p_far_c, var_launch_s, lit_m3332
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_hyp_info, lit_4, var_hyp_info_info
			dw kw_vtov, var_hyp_info_info, tmp1
			dw fn_memory_writeword, ltmp0, tmp1

			; Main.bas 829: Memory.WriteWord Far(s, &HF2FE), 0
			dw p_far_c, var_launch_s, lit_m3330
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_0

			; Main.bas 830: Memory.WriteWord Far(s, &HFFFE), &HF2FC
			dw p_far_c, var_launch_s, lit_m2
			dw kw_l_mov, var_far_far, ltmp0
			dw fn_memory_writeword, ltmp0, lit_m3332
			dw p_launch_r

ntc_rg17_e:
			IF ($ < 32768) && (ntc_rg18_e - ntc_rg18 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg18:
; ============================================================
; sub usedriver (normal mode)
; ============================================================

p_hyp_usedriver:

			; Hyp.cls 69: dxb = b
			dw kw_vtov, var_hyp_usedriver_b, var_hyp_dxb

			; Hyp.cls 70: #asm
			dw asm_1_70_n
			dw p_hyp_usedriver_r

ntc_rg18_e:
			IF ($ < 32768) && (ntc_rg19_e - ntc_rg19 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg19:
; ============================================================
; function claimpage (normal mode)
; ============================================================

p_hyp_claimpage:

			; Hyp.cls 80: #asm
			dw asm_1_80_n
			dw p_hyp_claimpage_r

ntc_rg19_e:
			IF ($ < 32768) && (ntc_rg20_e - ntc_rg20 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg20:
; ============================================================
; function shiftdown (normal mode)
; ============================================================

p_hyp_shiftdown:

			; Hyp.cls 127: #asm
			dw asm_1_127_n
			dw p_hyp_shiftdown_r

ntc_rg20_e:
			IF ($ < 32768) && (ntc_rg21_e - ntc_rg21 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg21:
; ============================================================
; sub con (normal mode)
; ============================================================

p_hyp_con:

			; Hyp.cls 324: #asm
			dw asm_1_324_n
			dw p_hyp_con_r

ntc_rg21_e:
			IF ($ < 32768) && (ntc_rg22_e - ntc_rg22 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg22:
; ============================================================
; sub say (normal mode)
; ============================================================

p_hyp_say:

			; Hyp.cls 1703: #asm
			dw asm_1_1703_n
			dw p_hyp_say_r

ntc_rg22_e:
			IF ($ < 32768) && (ntc_rg23_e - ntc_rg23 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg23:
; ============================================================
; function scr (normal mode)
; ============================================================

p_hyp_scr:

			; Hyp.cls 1851: #asm
			dw asm_1_1851_n
			dw p_hyp_scr_r

ntc_rg23_e:
			IF ($ < 32768) && (ntc_rg24_e - ntc_rg24 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg24:
; ============================================================
; sub inks (normal mode)
; ============================================================

p_hyp_inks:

			; Hyp.cls 1977: #asm
			dw asm_1_1977_n
			dw p_hyp_inks_r

ntc_rg24_e:
			IF ($ < 32768) && (ntc_rg25_e - ntc_rg25 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg25:
; ============================================================
; sub keyrep (normal mode)
; ============================================================

p_hyp_keyrep:

			; Hyp.cls 2039: #asm
			dw asm_1_2039_n
			dw p_hyp_keyrep_r

ntc_rg25_e:
			IF ($ < 32768) && (ntc_rg26_e - ntc_rg26 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg26:
; ============================================================
; sub reply (normal mode)
; ============================================================

p_hyp_reply:

			; Hyp.cls 2089: ra = a : rhl = hl
			dw kw_vtov, var_hyp_reply_a, var_hyp_ra
			dw kw_vtov, var_hyp_reply_hl, var_hyp_rhl
			dw p_hyp_reply_r

ntc_rg26_e:
			IF ($ < 32768) && (ntc_rg27_e - ntc_rg27 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg27:
; ============================================================
; function fn (normal mode)
; ============================================================

p_hyp_fn:

			; Hyp.cls 2093: Fn = rfn And 255
			dw kw_andvl, var_hyp_rfn, 255, var_hyp_fn_fn
			dw p_hyp_fn_r

ntc_rg27_e:
			IF ($ < 32768) && (ntc_rg28_e - ntc_rg28 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg28:
; ============================================================
; function arg (normal mode)
; ============================================================

p_hyp_arg:

			; Hyp.cls 2097: Arg = rde
			dw kw_vtov, var_hyp_rde, var_hyp_arg_arg
			dw p_hyp_arg_r

ntc_rg28_e:
			IF ($ < 32768) && (ntc_rg29_e - ntc_rg29 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg29:
; ============================================================
; function count (normal mode)
; ============================================================

p_hyp_count:

			; Hyp.cls 2102: Count = rcnt
			dw kw_vtov, var_hyp_rcnt, var_hyp_count_count
			dw p_hyp_count_r

ntc_rg29_e:
			IF ($ < 32768) && (ntc_rg30_e - ntc_rg30 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg30:
; ============================================================
; function run (normal mode)
; ============================================================

p_hyp_run:

			; Hyp.cls 2107: #asm
			dw asm_1_2107_n
			dw p_hyp_run_r

ntc_rg30_e:
			IF ($ < 32768) && (ntc_rg31_e - ntc_rg31 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg31:
; ============================================================
; function t300 (normal mode)
; ============================================================

p_hyp_t300:

			; Hyp.cls 2224: #asm
			dw asm_1_2224_n
			dw p_hyp_t300_r

ntc_rg31_e:
			IF ($ < 32768) && (ntc_rg32_e - ntc_rg32 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg32:
; ============================================================
; sub vdu (normal mode)
; ============================================================

p_hyp_vdu:

			; Hyp.cls 3871: #asm
			dw asm_1_3871_n
			dw p_hyp_vdu_r

ntc_rg32_e:
			IF ($ < 32768) && (ntc_rg33_e - ntc_rg33 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg33:
; ============================================================
; function filecall (normal mode)
; ============================================================

p_hyp_filecall:

			; Hyp.cls 3931: #asm
			dw asm_1_3931_n
			dw p_hyp_filecall_r

ntc_rg33_e:
			IF ($ < 32768) && (ntc_rg34_e - ntc_rg34 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg34:
; ============================================================
; function fileowns (normal mode)
; ============================================================

p_hyp_fileowns:

			; Hyp.cls 5975: FileOwns = (fin = slot) Or (fout = slot)
ntc_rf10:
			dw kw_cpeqvv, var_hyp_fin, 0
			dw kw_ftov, tmp0
ntc_rf11:
			dw kw_cpeqvv, var_hyp_fout, 0
			dw kw_ftov, tmp1
			dw kw_orvv, tmp0, tmp1, var_hyp_fileowns_fileowns
			dw p_hyp_fileowns_r

ntc_rg34_e:
			IF ($ < 32768) && (ntc_rg35_e - ntc_rg35 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg35:
; ============================================================
; sub fileshut (normal mode)
; ============================================================

p_hyp_fileshut:

			; Hyp.cls 5980: #asm
			dw asm_1_5980_n
			dw p_hyp_fileshut_r

ntc_rg35_e:
			IF ($ < 32768) && (ntc_rg36_e - ntc_rg36 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg36:
; ============================================================
; sub svcvars (normal mode)
; ============================================================

p_hyp_svcvars:

			; Hyp.cls 6058: svst = vst : svsg = vsg : svns = vns : svfr = vfr : svdp = vdp
			dw kw_vtov, var_hyp_svcvars_vst, var_hyp_svst
			dw kw_vtov, var_hyp_svcvars_vsg, var_hyp_svsg
			dw kw_vtov, var_hyp_svcvars_vns, var_hyp_svns
			dw kw_vtov, var_hyp_svcvars_vfr, var_hyp_svfr
			dw kw_vtov, var_hyp_svcvars_vdp, var_hyp_svdp
			dw p_hyp_svcvars_r

ntc_rg36_e:
			IF ($ < 32768) && (ntc_rg37_e - ntc_rg37 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg37:
; ============================================================
; sub bootdrive (normal mode)
; ============================================================

p_hyp_bootdrive:

			; Hyp.cls 6063: svbd = d : svdv = vdv                         ' (and the slots' drives, dv(): 20/7)
ntc_rf12:
			dw kw_vtov, 0, var_hyp_svbd
			dw kw_vtov, var_hyp_bootdrive_vdv, var_hyp_svdv
			dw p_hyp_bootdrive_r

ntc_rg37_e:
			IF ($ < 32768) && (ntc_rg38_e - ntc_rg38 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg38:
; ============================================================
; function svc (normal mode)
; ============================================================

p_hyp_svc:

			; Hyp.cls 6070: #asm
			dw asm_1_6070_n
			dw p_hyp_svc_r

ntc_rg38_e:
			IF ($ < 32768) && (ntc_rg39_e - ntc_rg39 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg39:
; ============================================================
; function drive (normal mode)
; ============================================================

p_hyp_drive:

			; Hyp.cls 9253: #asm
			dw asm_1_9253_n
			dw p_hyp_drive_r

ntc_rg39_e:
			IF ($ < 32768) && (ntc_rg40_e - ntc_rg40 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg40:
; ============================================================
; sub speed (normal mode)
; ============================================================

p_hot_speed:

			; Hot.cls 20: If f < 1 Then f = 1
			dw kw_scpltvl, var_hot_speed_f, 1
			dw kw_goto_iffalse_n, if76_1
			dw kw_ltov, 1, var_hot_speed_f
if76_1:

			; Hot.cls 21: If f > 40 Then f = 40
			dw kw_scpgtvl, var_hot_speed_f, 40
			dw kw_goto_iffalse_n, if77_1
			dw kw_ltov, 40, var_hot_speed_f
if77_1:

			; Hot.cls 22: dbl = DOUBLE * f
			dw kw_mulvl, var_hot_speed_f, 15, var_hot_dbl
			dw p_hot_speed_r

ntc_rg40_e:
			IF ($ < 32768) && (ntc_rg41_e - ntc_rg41 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg41:
; ============================================================
; sub slots (normal mode)
; ============================================================

p_hot_slots:

			; Hot.cls 26: ns = n
ntc_rf13:
			dw kw_vtov, 0, var_hot_ns
			dw p_hot_slots_r

ntc_rg41_e:
			IF ($ < 32768) && (ntc_rg42_e - ntc_rg42 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg42:
; ============================================================
; sub tick (normal mode)
; ============================================================

p_hot_tick:

			; Hot.cls 30: Dim k As Integer

			; Hot.cls 32: Dim i As Integer, j As Integer

			; Hot.cls 37: ctl = ((Row(6) And 2) = 0)
			dw fn_hot_row, lit_6, var_hot_row_row
			dw kw_vtov, var_hot_row_row, tmp6
			dw kw_andvl, tmp6, 2, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_ftov, var_hot_ctl

			; Hot.cls 38: If ctl Then
			dw kw_goto_ifzero_n, var_hot_ctl, if78_1

			; Hot.cls 39: i = Row(0)
			dw fn_hot_row, lit_0, var_hot_tick_i

			; Hot.cls 40: j = 2
			dw kw_ltov, 2, var_hot_tick_j

			; Hot.cls 41: For k = 1 To 7
			dw kw_ltov, 1, var_hot_tick_k
for79_t:

			; Hot.cls 42: If (i And j) = 0 Then Exit For
			dw kw_andvv, var_hot_tick_i, var_hot_tick_j, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if80_1
			dw for79_e_go
if80_1:

			; Hot.cls 43: j = j * 2
			dw kw_2x, var_hot_tick_j, var_hot_tick_j

			; Hot.cls 44: Next
			dw kw_next1l_n, var_hot_tick_k, 7, for79_t
for79_e:

			; Hot.cls 45: If k > 7 Then k = 0
			dw kw_scpgtvl, var_hot_tick_k, 7
			dw kw_goto_iffalse_n, if81_1
			dw kw_ztov, var_hot_tick_k
if81_1:

			; Hot.cls 46: If (i And 1) = 0 Then k = 10
			dw kw_andvl, var_hot_tick_i, 1, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if82_1
			dw kw_ltov, 10, var_hot_tick_k
if82_1:

			; Hot.cls 47: i = Row(1)
			dw fn_hot_row, lit_1, var_hot_tick_i

			; Hot.cls 48: If (i And 1) = 0 Then k = 8
			dw kw_andvl, var_hot_tick_i, 1, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if83_1
			dw kw_ltov, 8, var_hot_tick_k
if83_1:

			; Hot.cls 49: If (i And 2) = 0 Then k = 9
			dw kw_andvl, var_hot_tick_i, 2, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if84_1
			dw kw_ltov, 9, var_hot_tick_k
if84_1:

			; Hot.cls 50: If (Row(7) And 4) = 0 Then k = TOPKEY
			dw fn_hot_row, lit_7, var_hot_row_row
			dw kw_vtov, var_hot_row_row, tmp6
			dw kw_andvl, tmp6, 4, tmp6
			dw kw_cpeqvl, tmp6, 0
			dw kw_goto_iffalse_n, if85_1
			dw kw_ltov, 99, var_hot_tick_k
if85_1:

			; Hot.cls 51: End If
if78_1:

			; Hot.cls 68: If k <> 0 And k <> last Then
			dw kw_cpnevl, var_hot_tick_k, 0
			dw kw_ftov, tmp6
			dw kw_cpnevv, var_hot_tick_k, var_hot_last
			dw kw_ftov, tmp7
			dw kw_andvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if86_1

			; Hot.cls 69: If k = TOPKEY Or ns <= 10 Then
			dw kw_cpeqvl, var_hot_tick_k, 99
			dw kw_ftov, tmp6
			dw kw_scplevl, var_hot_ns, 10
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if87_1

			; Hot.cls 70: If one <> 0 Then one = 0
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if88_1
			dw kw_ztov, var_hot_one
if88_1:

			; Hot.cls 71: pend = k                          ' at once (no double taps to wait for)
			dw kw_vtov, var_hot_tick_k, var_hot_pend

			; Hot.cls 72: ElseIf one = k Then
			dw if87_e_go
if87_1:
			dw kw_cpeqvv, var_hot_one, var_hot_tick_k
			dw kw_goto_iffalse_n, if87_2

			; Hot.cls 73: one = 0
			dw kw_ztov, var_hot_one

			; Hot.cls 74: If k + 10 <= ns Then pend = k + 10 Else pend = k  ' the second press: slot 11-20
			dw kw_addl, var_hot_tick_k, 10, tmp6
			dw kw_scplevv, tmp6, var_hot_ns
			dw kw_goto_iffalse_n, if89_1
			dw kw_addl, var_hot_tick_k, 10, var_hot_pend
			dw if87_e_go
if89_1:
			dw kw_vtov, var_hot_tick_k, var_hot_pend
if89_e:

			; Hot.cls 75: Else
			dw if87_e_go
if87_2:

			; Hot.cls 76: If one <> 0 Then pend = one       ' another number: the waiting one counts now
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if90_1
			dw kw_vtov, var_hot_one, var_hot_pend
if90_1:

			; Hot.cls 77: one = k : age = 0
			dw kw_vtov, var_hot_tick_k, var_hot_one
			dw kw_ztov, var_hot_age

			; Hot.cls 78: End If
if87_e:

			; Hot.cls 79: End If
if86_1:

			; Hot.cls 80: If one <> 0 Then
			dw kw_cpnevl, var_hot_one, 0
			dw kw_goto_iffalse_n, if91_1

			; Hot.cls 81: age = age + 1
			dw kw_inc, var_hot_age

			; Hot.cls 82: If dbl = 0 Then dbl = DOUBLE
			dw kw_cpeqvl, var_hot_dbl, 0
			dw kw_goto_iffalse_n, if92_1
			dw kw_ltov, 15, var_hot_dbl
if92_1:

			; Hot.cls 83: If age > dbl Or ctl = 0 Then pend = one : one = 0       ' no second press (or Control let go)
			dw kw_scpgtvv, var_hot_age, var_hot_dbl
			dw kw_ftov, tmp6
			dw kw_cpeqvl, var_hot_ctl, 0
			dw kw_ftov, tmp7
			dw kw_orvv, tmp6, tmp7, tmp6
			dw kw_goto_ifzero_n, tmp6, if93_1
			dw kw_vtov, var_hot_one, var_hot_pend
			dw kw_ztov, var_hot_one
if93_1:

			; Hot.cls 84: End If
if91_1:

			; Hot.cls 85: last = k
			dw kw_vtov, var_hot_tick_k, var_hot_last
			dw p_hot_tick_r

ntc_rg42_e:
			IF ($ < 32768) && (ntc_rg43_e - ntc_rg43 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg43:
; ============================================================
; function take (normal mode)
; ============================================================

p_hot_take:

			; Hot.cls 109: Take = pend
			dw kw_vtov, var_hot_pend, var_hot_take_take

			; Hot.cls 110: pend = 0
			dw kw_ztov, var_hot_pend
			dw p_hot_take_r

ntc_rg43_e:
			IF ($ < 32768) && (ntc_rg44_e - ntc_rg44 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg44:
; ============================================================
; function control (normal mode)
; ============================================================

p_hot_control:

			; Hot.cls 115: Control = ctl
			dw kw_vtov, var_hot_ctl, var_hot_control_control
			dw p_hot_control_r

ntc_rg44_e:
			IF ($ < 32768) && (ntc_rg45_e - ntc_rg45 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg45:
; ============================================================
; function held (normal mode)
; ============================================================

p_hot_held:

			; Hot.cls 121: Held = last
			dw kw_vtov, var_hot_last, var_hot_held_held
			dw p_hot_held_r

ntc_rg45_e:
			IF ($ < 32768) && (ntc_rg46_e - ntc_rg46 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg46:
; ============================================================
; function probe (normal mode)
; ============================================================

p_v9_probe:

			; V9.cls 30: #asm
			dw asm_5_30_n
			dw p_v9_probe_r

ntc_rg46_e:
			IF ($ < 32768) && (ntc_rg47_e - ntc_rg47 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg47:
; ============================================================
; sub init (normal mode)
; ============================================================

p_v9_init:

			; V9.cls 68: #asm
			dw asm_5_68_n
			dw p_v9_init_r

ntc_rg47_e:
			IF ($ < 32768) && (ntc_rg48_e - ntc_rg48 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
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
			IF ($ < 32768) && (ntc_rg49_e - ntc_rg49 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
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
			ld (ntc_rf10 + 4), hl		; (by reference: var_hyp_fileowns_slot)
			ld (ntc_rf11 + 4), hl		; (by reference: var_hyp_fileowns_slot)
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
			ld (ntc_rf12 + 2), hl		; (by reference: var_hyp_bootdrive_d)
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
			ld (ntc_rf13 + 2), hl		; (by reference: var_hot_slots_n)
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
			IF ($ < 32768) && (ntc_rg50_e - ntc_rg50 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg50:
; ============================================================
; Inline assembly (#asm ... #endasm)
; ============================================================

asm_0_79_n:		; #asm, Main.bas line 79 (normal)
    IFDEF NTC_MSXDOS		; Main.bas 80
            ; MSX: the screen TEXT 2 (80 columns) on the V9938 straight (not the BIOS's: its
            ; name table a ring of 32 rows for the vertical scroll, Hyp's msx_vrow), the font from
            ; the main ROM's (CGTABL, through RDSLT: the DOS's page 0) into its pattern table
            ld (ntc_ip), sp		; Main.bas 84
            ld sp, (ntc_csp)		; Main.bas 85
            di		; Main.bas 86
            ld hl, asm_0_79_n_vdp_regs		; Main.bas 87
asm_0_79_n_vdp_rl:     ld a, (hl)		; Main.bas 88
            inc hl		; Main.bas 89
            cp #FF		; Main.bas 90
            jr z, asm_0_79_n_vdp_rd		; Main.bas 91
            out (#99), a		; Main.bas 92
            ld a, (hl)		; Main.bas 93
            inc hl		; Main.bas 94
            out (#99), a		; Main.bas 95
            jr asm_0_79_n_vdp_rl		; Main.bas 96
asm_0_79_n_vdp_rd:     ld a, (#FFE8)          ; R#9: 212 lines (26.5 rows), the PAL / NTSC bit as the BIOS had it [97]
            and #02		; Main.bas 98
            or #80		; Main.bas 99
            out (#99), a		; Main.bas 100
            ld a, #80 + 9		; Main.bas 101
            out (#99), a		; Main.bas 102
            ld hl, #0A00           ; the blink table: none [103]
            call msx_vwa		; Main.bas 104
            ld b, 0		; Main.bas 105
            xor a		; Main.bas 106
asm_0_79_n_vdp_bl:     out (#98), a		; Main.bas 107
            djnz asm_0_79_n_vdp_bl		; Main.bas 108
            call msx_vclr		; Main.bas 109
            ld a, (#FCC1)          ; EXPTBL: the main ROM's slot [110]
            ld hl, 4               ; CGTABL: where its font is [111]
            push af		; Main.bas 112
            call #000C             ; RDSLT [113]
            ld e, a		; Main.bas 114
            pop af		; Main.bas 115
            push af		; Main.bas 116
            inc hl		; Main.bas 117
            call #000C		; Main.bas 118
            ld d, a		; Main.bas 119
            pop af		; Main.bas 120
            ex de, hl              ; HL = the font [121]
            push af		; Main.bas 122
            push hl		; Main.bas 123
            ld hl, #1000           ; the pattern table [124]
            call msx_vwa		; Main.bas 125
            pop hl		; Main.bas 126
            pop af		; Main.bas 127
            ld bc, #0008           ; 2048 bytes: B 0 (256), C 8 [128]
asm_0_79_n_vdp_fl:     push af		; Main.bas 129
            push bc		; Main.bas 130
            call #000C             ; (interrupts off after it) [131]
            out (#98), a		; Main.bas 132
            pop bc		; Main.bas 133
            pop af		; Main.bas 134
            inc hl		; Main.bas 135
            djnz asm_0_79_n_vdp_fl		; Main.bas 136
            dec c		; Main.bas 137
            jr nz, asm_0_79_n_vdp_fl		; Main.bas 138
            di		; Main.bas 139
            ld sp, (ntc_ip)		; Main.bas 140
            jr asm_0_79_n_vdp_end		; Main.bas 141
; R#0 TEXT 2, R#1 on + the frame interrupt + text, R#2 the name table #0000, R#3 / R#10 the blink
; table #0A00, R#4 the patterns #1000, R#7 light yellow on dark blue (the CPC's colours), R#8 as
; the BIOS's, R#12 / R#13 no blink, R#14 0, R#23 0 (the scroll)
asm_0_79_n_vdp_regs:   db #04, #80, #70, #81, #03, #82, #2F, #83, #00, #8A, #02, #84, #B4, #87, #08, #88		; Main.bas 145
            db #00, #8C, #00, #8D, #00, #8E, #00, #97, #FF		; Main.bas 146
asm_0_79_n_vdp_end:		; Main.bas 147
    ENDIF		; Main.bas 148
			ret			; end of #asm

fn_kin:		; sub kin (asm keyword), Main.bas line 447
            ld (var_ksp), sp          ; (the real stack: the Next's window is a call) [448]
            ld sp, (ntc_csp)		; Main.bas 449
            ld bc, (var_kwp)          ; the kernel's page 3 in the window: its #EE00 at #6E00 [450]
    IFDEF NTC_MSXDOS		; Main.bas 451
            call msx_win		; Main.bas 452
    ELSE		; Main.bas 453
            out (c), c		; Main.bas 454
    ENDIF		; Main.bas 455
            ld hl, 60928 - #8000		; Main.bas 456
            ld de, arr_kw		; Main.bas 457
            ld bc, 32		; Main.bas 458
            ldir		; Main.bas 459
            ld bc, (ntc_rampt)      ; the page that was in the window back [460]
    IFDEF NTC_MSXDOS		; Main.bas 461
            call msx_win		; Main.bas 462
    ELSE		; Main.bas 463
            out (c), c		; Main.bas 464
    ENDIF		; Main.bas 465
            ld sp, (var_ksp)		; Main.bas 466
			ret			; end of #asm

fn_kout:		; sub kout (asm keyword), Main.bas line 472
            ld (var_ksp), sp		; Main.bas 473
            ld sp, (ntc_csp)		; Main.bas 474
            ld bc, (var_kwp)		; Main.bas 475
    IFDEF NTC_MSXDOS		; Main.bas 476
            call msx_win		; Main.bas 477
    ELSE		; Main.bas 478
            out (c), c		; Main.bas 479
    ENDIF		; Main.bas 480
            ld hl, arr_kw + 16		; Main.bas 481
            ld de, 60928 - #8000 + 16		; Main.bas 482
            ld bc, 16		; Main.bas 483
            ldir		; Main.bas 484
            ld bc, (ntc_rampt)		; Main.bas 485
    IFDEF NTC_MSXDOS		; Main.bas 486
            call msx_win		; Main.bas 487
    ELSE		; Main.bas 488
            out (c), c		; Main.bas 489
    ENDIF		; Main.bas 490
            ld sp, (var_ksp)		; Main.bas 491
			ret			; end of #asm

asm_0_497_n:		; #asm, Main.bas line 497 (normal)
            ld (var_ksp), sp		; Main.bas 498
            ld sp, (ntc_csp)		; Main.bas 499
            ld bc, (var_kwp)		; Main.bas 500
    IFDEF NTC_MSXDOS		; Main.bas 501
            call msx_win		; Main.bas 502
    ELSE		; Main.bas 503
            out (c), c		; Main.bas 504
    ENDIF		; Main.bas 505
            ld hl, 60928 - #8000 + 32		; Main.bas 506
            ld de, (var_kdin_p)		; Main.bas 507
            ld bc, (var_kdin_n)		; Main.bas 508
            ld a, b		; Main.bas 509
            or c		; Main.bas 510
            jr z, asm_0_497_n_kdi_none		; Main.bas 511
            ldir		; Main.bas 512
asm_0_497_n_kdi_none:		; Main.bas 513
            xor a		; Main.bas 514
            ld (de), a		; Main.bas 515
            ld bc, (ntc_rampt)		; Main.bas 516
    IFDEF NTC_MSXDOS		; Main.bas 517
            call msx_win		; Main.bas 518
    ELSE		; Main.bas 519
            out (c), c		; Main.bas 520
    ENDIF		; Main.bas 521
            ld sp, (var_ksp)		; Main.bas 522
			ret			; end of #asm

asm_0_528_n:		; #asm, Main.bas line 528 (normal)
            ld (var_ksp), sp		; Main.bas 529
            ld sp, (ntc_csp)		; Main.bas 530
            ld bc, (var_kwp)		; Main.bas 531
    IFDEF NTC_MSXDOS		; Main.bas 532
            call msx_win		; Main.bas 533
    ELSE		; Main.bas 534
            out (c), c		; Main.bas 535
    ENDIF		; Main.bas 536
            ld hl, (var_kdout_p)		; Main.bas 537
            ld de, 60928 - #8000 + 32		; Main.bas 538
            ld bc, (var_kdout_n)		; Main.bas 539
            ld a, b		; Main.bas 540
            or c		; Main.bas 541
            jr z, asm_0_528_n_kdo_none		; Main.bas 542
            ldir		; Main.bas 543
asm_0_528_n_kdo_none:		; Main.bas 544
            ld bc, (ntc_rampt)		; Main.bas 545
    IFDEF NTC_MSXDOS		; Main.bas 546
            call msx_win		; Main.bas 547
    ELSE		; Main.bas 548
            out (c), c		; Main.bas 549
    ENDIF		; Main.bas 550
            ld sp, (var_ksp)		; Main.bas 551
			ret			; end of #asm

asm_0_727_n:		; #asm, Main.bas line 727 (normal)
            ld a, (var_far_t)		; Main.bas 728
            add a, a		; Main.bas 729
            add a, a                ; t * 4 [730]
            ld e, a		; Main.bas 731
            ld a, (var_far_a + 1)		; Main.bas 732
            rlca		; Main.bas 733
            rlca		; Main.bas 734
            and 3                   ; + the address's 16K page [735]
            add a, e		; Main.bas 736
            ld e, a		; Main.bas 737
            ld d, 0		; Main.bas 738
            ld hl, arr_bpg		; Main.bas 739
            add hl, de		; Main.bas 740
            add hl, de		; Main.bas 741
            ld c, (hl)		; Main.bas 742
            inc hl		; Main.bas 743
            ld b, (hl)              ; BC = the page [744]
            ld hl, (var_far_a)		; Main.bas 745
            ld a, h		; Main.bas 746
            and #3F		; Main.bas 747
            or #40		; Main.bas 748
            ld h, a                 ; HL = #4000 + the low 14 bits [749]
            ld (var_far_far), hl		; Main.bas 750
            ld (var_far_far + 2), bc		; Main.bas 751
			ret			; end of #asm

fn_hyp_usepage:		; sub usepage (asm keyword), Hyp.cls line 60
            ld hl, (ntc_rampt)		; Hyp.cls 61
            ld (var_hyp_hps), hl		; Hyp.cls 62
			ret			; end of #asm

asm_1_70_n:		; #asm, Hyp.cls line 70 (normal)
            ld hl, (ntc_rampt)		; Hyp.cls 71
            ld (var_hyp_drs), hl		; Hyp.cls 72
			ret			; end of #asm

asm_1_80_n:		; #asm, Hyp.cls line 80 (normal)
            ld hl, (var_hyp_claimpage_page)		; Hyp.cls 81
            ld a, h		; Hyp.cls 82
            or l		; Hyp.cls 83
            jr z, asm_1_80_n_cp_no		; Hyp.cls 84
            ld de, (mem_count)		; Hyp.cls 85
            ex de, hl		; Hyp.cls 86
            or a		; Hyp.cls 87
            sbc hl, de              ; page - count: carry means page > count [88]
            jr c, asm_1_80_n_cp_no		; Hyp.cls 89
            ld hl, (var_hyp_claimpage_page)         ; the RAT byte: (mem_ttype) + page - 1 [90]
            ld de, (mem_ttype)		; Hyp.cls 91
            add hl, de		; Hyp.cls 92
            dec hl		; Hyp.cls 93
            ld a, (hl)		; Hyp.cls 94
            cp "-"                  ; free? [95]
            jr nz, asm_1_80_n_cp_no		; Hyp.cls 96
            ld (hl), "U"            ; TypeUser [97]
            ld hl, (var_hyp_claimpage_page)		; Hyp.cls 98
            jr asm_1_80_n_cp_done		; Hyp.cls 99
asm_1_80_n_cp_no:		; Hyp.cls 100
            ld hl, 0		; Hyp.cls 101
asm_1_80_n_cp_done:		; Hyp.cls 102
            ld (var_hyp_claimpage_claimpage), hl		; Hyp.cls 103
			ret			; end of #asm

fn_hyp_setting:		; function setting (asm keyword), Hyp.cls line 108
            ld de, (ntc_rampt)      ; (zxn: the Next's setting is shaped as the CPC's - B = ZXN_SETB, C = the [109]
            ld a, e                 ; 64K bank's ordinal * 8 + 4 + page - so this arithmetic holds there too) [110]
            and #F8		; Hyp.cls 111
            or 2		; Hyp.cls 112
            ld e, a		; Hyp.cls 113
            pop hl		; Hyp.cls 114
            ld (hl), e		; Hyp.cls 115
            inc hl		; Hyp.cls 116
            ld (hl), d		; Hyp.cls 117
			ret			; end of #asm

asm_1_127_n:		; #asm, Hyp.cls line 127 (normal)
            in a, (#AA)		; Hyp.cls 128
            and #F0		; Hyp.cls 129
            or 6		; Hyp.cls 130
            out (#AA), a		; Hyp.cls 131
            in a, (#A9)		; Hyp.cls 132
            and 1		; Hyp.cls 133
            xor 1		; Hyp.cls 134
            ld l, a		; Hyp.cls 135
            ld h, 0		; Hyp.cls 136
            ld (var_hyp_shiftdown_shiftdown), hl		; Hyp.cls 137
			ret			; end of #asm

fn_hyp_farptr:		; function farptr (asm keyword), Hyp.cls line 142
            pop hl		; Hyp.cls 143
            ld c, (hl)		; Hyp.cls 144
            inc hl		; Hyp.cls 145
            ld b, (hl)              ; BC = page [146]
            pop hl		; Hyp.cls 147
            ld e, (hl)		; Hyp.cls 148
            inc hl		; Hyp.cls 149
            ld a, (hl)		; Hyp.cls 150
            and #3F		; Hyp.cls 151
            or #40		; Hyp.cls 152
            ld d, a                 ; DE = #4000 + the address's low 14 bits [153]
            pop hl		; Hyp.cls 154
            ld (hl), e		; Hyp.cls 155
            inc hl		; Hyp.cls 156
            ld (hl), d		; Hyp.cls 157
            inc hl		; Hyp.cls 158
            ld (hl), c		; Hyp.cls 159
            inc hl		; Hyp.cls 160
            ld (hl), b		; Hyp.cls 161
			ret			; end of #asm

fn_hyp_fontinit:		; sub fontinit (asm keyword), Hyp.cls line 195
    IFDEF NTC_MSXDOS		; Hyp.cls 196
            ret                     ; ZX Next: the tilemap renders char codes via its own tiles; [197]
                                    ; no CPC font needed, and #F300 would clobber the tiles
    ELSE		; Hyp.cls 199
            ld (var_hyp_hsp), sp		; Hyp.cls 200
            ld sp, (ntc_csp)		; Hyp.cls 201
            ld bc, (var_hyp_hps)		; Hyp.cls 202
            out (c), c		; Hyp.cls 203
            ld de, 32               ; D = 0: a table, E = its first character [204]
            ld hl, #4000 + 4096		; Hyp.cls 205
            call #BBAB              ; TXT SET M TABLE (the matrices from 32 on, copied there) [206]
            di		; Hyp.cls 207
            ld de, #FF00            ; D <> 0: no table of its own any more [208]
            call #BBAB		; Hyp.cls 209
            di		; Hyp.cls 210
            ld bc, (ntc_rampt)		; Hyp.cls 211
            out (c), c		; Hyp.cls 212
            ld sp, (var_hyp_hsp)		; Hyp.cls 213
    ENDIF		; Hyp.cls 214
			ret			; end of #asm

asm_1_324_n:		; #asm, Hyp.cls line 324 (normal)
; CN_SB 1: the scrollback (Shift + Up / Down: 48 rows a slot, kept in a 16K page Main gives - #If
; SCROLLBACK in Main.bas, set the two together). Off for now: 526 bytes of main RAM (2026-10-16)
asm_1_324_n_CN_SB:      equ 0		; Hyp.cls 327
            ld (var_hyp_hsp), sp		; Hyp.cls 328
            ld sp, (ntc_csp)		; Hyp.cls 329
            ld bc, (var_hyp_con_pg)		; Hyp.cls 330
    IFNDEF NTC_MSXDOS		; Hyp.cls 331
            out (c), c              ; the slot's page 3 at #4000: OBUF #7600, state #7682, page #7700 [332]
    ELSE		; Hyp.cls 333
            call msx_win            ; zxn: the slot's page 3 (its setting or 7, as the CPC's) into the window via the MMU [334]
    ENDIF		; Hyp.cls 335
            IF asm_1_324_n_CN_SB		; Hyp.cls 336
            ld (asm_1_324_n_cn_pg), bc		; Hyp.cls 337
            ENDIF		; Hyp.cls 338
            xor a		; Hyp.cls 339
            ld (asm_1_324_n_cn_pv), a		; Hyp.cls 340
            ld a, (var_hyp_con_front)		; Hyp.cls 341
            ld (asm_1_324_n_cn_front), a		; Hyp.cls 342
            ld a, (#7687)           ; its columns and rows (MODE) [343]
            ld (asm_1_324_n_cn_c), a		; Hyp.cls 344
            ld a, (#7688)		; Hyp.cls 345
            ld (asm_1_324_n_cn_r), a		; Hyp.cls 346
            ld a, (var_hyp_ccu)           ; the cursor off first, whatever comes (it was on: cn_was) [347]
            ld (asm_1_324_n_cn_was), a		; Hyp.cls 348
            or a		; Hyp.cls 349
            call nz, asm_1_324_n_cn_cuxor		; Hyp.cls 350
            ld hl, (var_hyp_con_n)		; Hyp.cls 351
            bit 7, h		; Hyp.cls 352
            jp nz, asm_1_324_n_cn_neg		; Hyp.cls 353
            ld (asm_1_324_n_cn_left), hl		; Hyp.cls 354
            IF asm_1_324_n_CN_SB		; Hyp.cls 355
            ld a, (asm_1_324_n_cn_front)        ; in front and looking back (scrollback): the page again first [356]
            or a		; Hyp.cls 357
            jr z, asm_1_324_n_cn_live		; Hyp.cls 358
            ld a, (#7F26)		; Hyp.cls 359
            or a		; Hyp.cls 360
            jr z, asm_1_324_n_cn_live		; Hyp.cls 361
            xor a		; Hyp.cls 362
            ld (#7F26), a		; Hyp.cls 363
            call asm_1_324_n_cn_cls		; Hyp.cls 364
            call asm_1_324_n_cn_strip		; Hyp.cls 365
            call asm_1_324_n_cn_draw		; Hyp.cls 366
            ld hl, (asm_1_324_n_cn_left)		; Hyp.cls 367
asm_1_324_n_cn_live:		; Hyp.cls 368
            ENDIF		; Hyp.cls 369
            ld hl, (var_hyp_con_src)		; Hyp.cls 370
            ld a, h		; Hyp.cls 371
            or l		; Hyp.cls 372
            jr nz, asm_1_324_n_cn_src		; Hyp.cls 373
            ld hl, #7600            ; src 0: the characters the program collected (OBUF) [374]
asm_1_324_n_cn_src:		; Hyp.cls 375
            ld (asm_1_324_n_cn_ptr), hl		; Hyp.cls 376
asm_1_324_n_cn_lp:		; Hyp.cls 377
            ld hl, (asm_1_324_n_cn_left)		; Hyp.cls 378
            ld a, h		; Hyp.cls 379
            or l		; Hyp.cls 380
            jr z, asm_1_324_n_cn_done		; Hyp.cls 381
            dec hl		; Hyp.cls 382
            ld (asm_1_324_n_cn_left), hl		; Hyp.cls 383
            ld hl, (asm_1_324_n_cn_ptr)		; Hyp.cls 384
            ld a, (hl)		; Hyp.cls 385
            inc hl		; Hyp.cls 386
            ld (asm_1_324_n_cn_ptr), hl		; Hyp.cls 387
            call asm_1_324_n_cn_char		; Hyp.cls 388
            jr asm_1_324_n_cn_lp		; Hyp.cls 389
asm_1_324_n_cn_done:		; Hyp.cls 390
            ld bc, (ntc_rampt)      ; the window's page back [391]
    IFDEF NTC_MSXDOS		; Hyp.cls 392
            call msx_win		; Hyp.cls 393
    ELSE		; Hyp.cls 394
            out (c), c		; Hyp.cls 395
    ENDIF		; Hyp.cls 396
            ld sp, (var_hyp_hsp)		; Hyp.cls 397
            jp asm_1_324_n_cn_end		; Hyp.cls 398

; n < 0: -1 the whole page to the screen (it was cleared: Show), not looking back any more; -2
; the scrollback (src: the key - #F4 Shift + Up a screen back, #F5 Shift + Down one on), drawn
asm_1_324_n_cn_neg:		; Hyp.cls 402
            ld a, l		; Hyp.cls 403
            cp #FD                  ; -3: the cursor flashes - on (it was off), an underline XORed [404]
            jr nz, asm_1_324_n_cn_neg1          ; where the next character goes; off (it was on: done above) [405]
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 406
            or a		; Hyp.cls 407
            jr z, asm_1_324_n_cn_done		; Hyp.cls 408
            ld a, (var_hyp_nta)           ; the network blink: advance it (0.5s) while there's traffic [409]
            or a		; Hyp.cls 410
            jr z, asm_1_324_n_cn_nt1		; Hyp.cls 411
            dec a		; Hyp.cls 412
            ld (var_hyp_nta), a		; Hyp.cls 413
            ld a, (var_hyp_ntb)		; Hyp.cls 414
            xor 1		; Hyp.cls 415
            ld (var_hyp_ntb), a		; Hyp.cls 416
asm_1_324_n_cn_nt1:		; Hyp.cls 417
            call asm_1_324_n_cn_net		; Hyp.cls 418
            ld a, (asm_1_324_n_cn_was)		; Hyp.cls 419
            or a		; Hyp.cls 420
            jr nz, asm_1_324_n_cn_done		; Hyp.cls 421
            ld a, (#7682)		; Hyp.cls 422
            ld d, a		; Hyp.cls 423
            ld a, (#7683)		; Hyp.cls 424
            ld e, a		; Hyp.cls 425
            call asm_1_324_n_cn_scr		; Hyp.cls 426
    IFNDEF NTC_MSXDOS		; Hyp.cls 427
            ld a, h		; Hyp.cls 428
            add a, #38              ; (its cell's last pixel line) [429]
            ld h, a		; Hyp.cls 430
    ENDIF		; Hyp.cls 431
            ld (asm_1_324_n_cn_ca), hl          ; zxn: cn_ca = the logical cell address as is [432]
            call asm_1_324_n_cn_cuxor		; Hyp.cls 433
            jr asm_1_324_n_cn_done		; Hyp.cls 434
asm_1_324_n_cn_neg1:		; Hyp.cls 435
            IF asm_1_324_n_CN_SB		; Hyp.cls 436
            inc hl		; Hyp.cls 437
            ld a, h		; Hyp.cls 438
            or l		; Hyp.cls 439
            jr nz, asm_1_324_n_cn_view		; Hyp.cls 440
            ld (#7F26), a		; Hyp.cls 441
            ENDIF		; Hyp.cls 442
asm_1_324_n_cn_show:		; Hyp.cls 443
            call asm_1_324_n_cn_strip		; Hyp.cls 444
            call asm_1_324_n_cn_draw		; Hyp.cls 445
            jr asm_1_324_n_cn_done		; Hyp.cls 446
            IF asm_1_324_n_CN_SB		; Hyp.cls 447
asm_1_324_n_cn_view:		; Hyp.cls 448
            ld a, (#7F21)           ; (no history page: nothing) [449]
            or a		; Hyp.cls 450
            jr z, asm_1_324_n_cn_done		; Hyp.cls 451
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 452
            dec a		; Hyp.cls 453
            ld b, a                 ; a screen: its rows - 1 [454]
            ld a, (var_hyp_con_src)		; Hyp.cls 455
            cp #F4		; Hyp.cls 456
            ld a, (#7F26)		; Hyp.cls 457
            jr nz, asm_1_324_n_cn_vw_dn		; Hyp.cls 458
            add a, b		; Hyp.cls 459
            ld hl, #7F25		; Hyp.cls 460
            cp (hl)		; Hyp.cls 461
            jr c, asm_1_324_n_cn_vw_set		; Hyp.cls 462
            ld a, (hl)              ; (not past the oldest row kept) [463]
            jr asm_1_324_n_cn_vw_set		; Hyp.cls 464
asm_1_324_n_cn_vw_dn:		; Hyp.cls 465
            sub b		; Hyp.cls 466
            jr nc, asm_1_324_n_cn_vw_set		; Hyp.cls 467
            xor a		; Hyp.cls 468
asm_1_324_n_cn_vw_set:		; Hyp.cls 469
            ld hl, #7F26		; Hyp.cls 470
            cp (hl)		; Hyp.cls 471
            jr z, asm_1_324_n_cn_done		; Hyp.cls 472
            ld (hl), a		; Hyp.cls 473
            call asm_1_324_n_cn_cls		; Hyp.cls 474
            jr asm_1_324_n_cn_show		; Hyp.cls 475

            ENDIF		; Hyp.cls 477

; the screen's rows: the page's - or, looking back (#FF26 rows), the history's first, then the
; page's. Row e shows line count + e - back of history + page (count the rows kept, #FF25)
asm_1_324_n_cn_draw:		; Hyp.cls 481
            ld e, 0		; Hyp.cls 482
            IF asm_1_324_n_CN_SB		; Hyp.cls 483
asm_1_324_n_cn_dr_row:		; Hyp.cls 484
            push de		; Hyp.cls 485
            ld a, (#7F25)		; Hyp.cls 486
            add a, e		; Hyp.cls 487
            ld hl, #7F26		; Hyp.cls 488
            sub (hl)                ; the line: count + e - back [489]
            ld hl, #7F25		; Hyp.cls 490
            sub (hl)		; Hyp.cls 491
            jr c, asm_1_324_n_cn_dr_h		; Hyp.cls 492
            call asm_1_324_n_cn_rowa            ; HL = row (line - count) of the page [493]
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 494
            jr asm_1_324_n_cn_dr_go		; Hyp.cls 495
asm_1_324_n_cn_dr_h:		; Hyp.cls 496
            add a, (hl)		; Hyp.cls 497
            call asm_1_324_n_cn_hget            ; HL = the history's row (copied in), 80 characters at most [498]
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 499
            cp asm_1_324_n_HW		; Hyp.cls 500
            jr c, asm_1_324_n_cn_dr_go		; Hyp.cls 501
            ld a, asm_1_324_n_HW		; Hyp.cls 502
asm_1_324_n_cn_dr_go:		; Hyp.cls 503
            ld b, a		; Hyp.cls 504
            pop de		; Hyp.cls 505
            push de		; Hyp.cls 506
            ld d, 0		; Hyp.cls 507
asm_1_324_n_cn_dr_col:		; Hyp.cls 508
            ld a, (hl)		; Hyp.cls 509
            inc hl		; Hyp.cls 510
            cp 33		; Hyp.cls 511
            jr c, asm_1_324_n_cn_dr_sk		; Hyp.cls 512
            push hl		; Hyp.cls 513
            push de		; Hyp.cls 514
            push bc		; Hyp.cls 515
            call asm_1_324_n_cn_glyph		; Hyp.cls 516
            pop bc		; Hyp.cls 517
            pop de		; Hyp.cls 518
            pop hl		; Hyp.cls 519
asm_1_324_n_cn_dr_sk:		; Hyp.cls 520
            inc d		; Hyp.cls 521
            djnz asm_1_324_n_cn_dr_col		; Hyp.cls 522
            pop de		; Hyp.cls 523
            inc e		; Hyp.cls 524
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 525
            dec a		; Hyp.cls 526
            cp e		; Hyp.cls 527
            jr nc, asm_1_324_n_cn_dr_row		; Hyp.cls 528
            ret		; Hyp.cls 529
            ELSE		; Hyp.cls 530
asm_1_324_n_cn_sh_row:                          ; (no scrollback: the page's rows as they are) [531]
            push de		; Hyp.cls 532
            ld a, e		; Hyp.cls 533
            call asm_1_324_n_cn_rowa            ; HL = row e of the page [534]
            pop de		; Hyp.cls 535
            ld d, 0		; Hyp.cls 536
asm_1_324_n_cn_sh_col:		; Hyp.cls 537
            ld a, (hl)		; Hyp.cls 538
            inc hl		; Hyp.cls 539
            cp 33		; Hyp.cls 540
            jr c, asm_1_324_n_cn_sh_skip		; Hyp.cls 541
            push hl		; Hyp.cls 542
            push de		; Hyp.cls 543
            call asm_1_324_n_cn_glyph		; Hyp.cls 544
            pop de		; Hyp.cls 545
            pop hl		; Hyp.cls 546
asm_1_324_n_cn_sh_skip:		; Hyp.cls 547
            inc d		; Hyp.cls 548
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 549
            dec a		; Hyp.cls 550
            cp d		; Hyp.cls 551
            jr nc, asm_1_324_n_cn_sh_col		; Hyp.cls 552
            inc e		; Hyp.cls 553
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 554
            dec a		; Hyp.cls 555
            cp e		; Hyp.cls 556
            jr nc, asm_1_324_n_cn_sh_row		; Hyp.cls 557
            ret		; Hyp.cls 558
            ENDIF		; Hyp.cls 559

            IF asm_1_324_n_CN_SB		; Hyp.cls 561
; the scrollback: each row that scrolls off the top of the page - its first HW characters - goes
; to the slot's history: HROWS rows (a ring) in a 16K page of its own that Main gave it (#FF20:
; its RAM setting, 0 none; #FF22 where in it; #FF24 the next row written, #FF25 how many, #FF26
; how far back the screen looks). Copied 8 bytes at a time through the stack - only the window
; changes, so no main RAM for a buffer
asm_1_324_n_HW:         equ 80		; Hyp.cls 567
asm_1_324_n_HROWS:      equ 48		; Hyp.cls 568
asm_1_324_n_cn_hput:                            ; HL = the row going (the page) [569]
            ld a, (#7F21)		; Hyp.cls 570
            or a		; Hyp.cls 571
            ret z		; Hyp.cls 572
            ld (asm_1_324_n_cn_hs), hl		; Hyp.cls 573
            ld hl, (asm_1_324_n_cn_pg)		; Hyp.cls 574
            ld (asm_1_324_n_cn_h1), hl		; Hyp.cls 575
            ld hl, (#7F20)		; Hyp.cls 576
            ld (asm_1_324_n_cn_h2), hl		; Hyp.cls 577
            ld a, (#7F24)		; Hyp.cls 578
            call asm_1_324_n_cn_haddr		; Hyp.cls 579
            ld (asm_1_324_n_cn_hd), hl		; Hyp.cls 580
            ld hl, #7F24            ; the next row on, one more kept [581]
            ld a, (hl)		; Hyp.cls 582
            inc a		; Hyp.cls 583
            cp asm_1_324_n_HROWS		; Hyp.cls 584
            jr c, asm_1_324_n_cn_hp_h		; Hyp.cls 585
            xor a		; Hyp.cls 586
asm_1_324_n_cn_hp_h:		; Hyp.cls 587
            ld (hl), a		; Hyp.cls 588
            inc hl		; Hyp.cls 589
            ld a, (hl)		; Hyp.cls 590
            cp asm_1_324_n_HROWS		; Hyp.cls 591
            jr nc, asm_1_324_n_cn_hcp		; Hyp.cls 592
            inc (hl)		; Hyp.cls 593
; cn_hcp: HW bytes from cn_hs in RAM setting cn_h1 to cn_hd in cn_h2, then the slot's page back
asm_1_324_n_cn_hcp:		; Hyp.cls 595
            ld a, asm_1_324_n_HW / 8		; Hyp.cls 596
asm_1_324_n_cn_hc_lp:		; Hyp.cls 597
            ld (asm_1_324_n_cn_hn), a		; Hyp.cls 598
            ld bc, (asm_1_324_n_cn_h1)		; Hyp.cls 599
    IFDEF NTC_MSXDOS		; Hyp.cls 600
            call msx_win		; Hyp.cls 601
    ELSE		; Hyp.cls 602
            out (c), c		; Hyp.cls 603
    ENDIF		; Hyp.cls 604
            ld hl, (asm_1_324_n_cn_hs)		; Hyp.cls 605
            ld b, 4		; Hyp.cls 606
asm_1_324_n_cn_hc_in:		; Hyp.cls 607
            ld e, (hl)		; Hyp.cls 608
            inc hl		; Hyp.cls 609
            ld d, (hl)		; Hyp.cls 610
            inc hl		; Hyp.cls 611
            push de		; Hyp.cls 612
            djnz asm_1_324_n_cn_hc_in		; Hyp.cls 613
            ld (asm_1_324_n_cn_hs), hl		; Hyp.cls 614
            ld bc, (asm_1_324_n_cn_h2)		; Hyp.cls 615
    IFDEF NTC_MSXDOS		; Hyp.cls 616
            call msx_win		; Hyp.cls 617
    ELSE		; Hyp.cls 618
            out (c), c		; Hyp.cls 619
    ENDIF		; Hyp.cls 620
            ld hl, (asm_1_324_n_cn_hd)		; Hyp.cls 621
            ld de, 8		; Hyp.cls 622
            add hl, de		; Hyp.cls 623
            ld (asm_1_324_n_cn_hd), hl		; Hyp.cls 624
            ld b, 4		; Hyp.cls 625
asm_1_324_n_cn_hc_out:		; Hyp.cls 626
            pop de		; Hyp.cls 627
            dec hl		; Hyp.cls 628
            ld (hl), d		; Hyp.cls 629
            dec hl		; Hyp.cls 630
            ld (hl), e		; Hyp.cls 631
            djnz asm_1_324_n_cn_hc_out		; Hyp.cls 632
            ld a, (asm_1_324_n_cn_hn)		; Hyp.cls 633
            dec a		; Hyp.cls 634
            jr nz, asm_1_324_n_cn_hc_lp		; Hyp.cls 635
            ld bc, (asm_1_324_n_cn_pg)		; Hyp.cls 636
    IFDEF NTC_MSXDOS		; Hyp.cls 637
            call msx_win		; Hyp.cls 638
    ELSE		; Hyp.cls 639
            out (c), c		; Hyp.cls 640
    ENDIF		; Hyp.cls 641
            ret		; Hyp.cls 642
asm_1_324_n_cn_hget:                            ; A = a line of the history (0 the oldest kept): copied to [643]
            ld hl, #7F24            ; #FF30 in the slot's page (HL) [644]
            add a, (hl)		; Hyp.cls 645
            inc hl		; Hyp.cls 646
            sub (hl)		; Hyp.cls 647
            jr nc, asm_1_324_n_cn_hg_r		; Hyp.cls 648
            add a, asm_1_324_n_HROWS		; Hyp.cls 649
asm_1_324_n_cn_hg_r:		; Hyp.cls 650
            call asm_1_324_n_cn_haddr		; Hyp.cls 651
            ld (asm_1_324_n_cn_hs), hl		; Hyp.cls 652
            ld hl, (#7F20)		; Hyp.cls 653
            ld (asm_1_324_n_cn_h1), hl		; Hyp.cls 654
            ld hl, (asm_1_324_n_cn_pg)		; Hyp.cls 655
            ld (asm_1_324_n_cn_h2), hl		; Hyp.cls 656
            ld hl, #7F30		; Hyp.cls 657
            ld (asm_1_324_n_cn_hd), hl		; Hyp.cls 658
            call asm_1_324_n_cn_hcp		; Hyp.cls 659
            ld hl, #7F30		; Hyp.cls 660
            ret		; Hyp.cls 661
asm_1_324_n_cn_haddr:                           ; A = a history row: HL = its address in the history page [662]
            ld e, a		; Hyp.cls 663
            ld a, asm_1_324_n_HW		; Hyp.cls 664
            call asm_1_324_n_cn_mul		; Hyp.cls 665
            ld de, (#7F22)		; Hyp.cls 666
            add hl, de		; Hyp.cls 667
            ret		; Hyp.cls 668
; cn_cls: the screen cleared (written only: the Library: ROM build's keyword ROM may be over it)
asm_1_324_n_cn_cls:		; Hyp.cls 670
    IFDEF NTC_MSXDOS		; Hyp.cls 671
            jp msx_vclr             ; MSX: the name table (32 rows) all spaces [672]
    ENDIF		; Hyp.cls 673
            ld hl, #C000		; Hyp.cls 674
            ld bc, #4000		; Hyp.cls 675
asm_1_324_n_cn_cl_lp:		; Hyp.cls 676
            ld (hl), 0		; Hyp.cls 677
            inc hl		; Hyp.cls 678
            dec bc		; Hyp.cls 679
            ld a, b		; Hyp.cls 680
            or c		; Hyp.cls 681
            jr nz, asm_1_324_n_cn_cl_lp		; Hyp.cls 682
            ret		; Hyp.cls 683
            ENDIF		; Hyp.cls 684

; cn_char: A = one character
asm_1_324_n_cn_char:		; Hyp.cls 687
            ld b, a		; Hyp.cls 688
            ld a, (#7685)           ; in an escape sequence? [689]
            or a		; Hyp.cls 690
            jr nz, asm_1_324_n_cn_esc0		; Hyp.cls 691
            ld a, b		; Hyp.cls 692
            cp 32		; Hyp.cls 693
            jp nc, asm_1_324_n_cn_print		; Hyp.cls 694
            ld hl, asm_1_324_n_cn_pv            ; a control code: the cursor may move (the pointers redone) [695]
            ld (hl), 0		; Hyp.cls 696
            cp 27		; Hyp.cls 697
            jr z, asm_1_324_n_cn_setesc		; Hyp.cls 698
            cp 13		; Hyp.cls 699
            jr z, asm_1_324_n_cn_cr		; Hyp.cls 700
            cp 10		; Hyp.cls 701
            jp z, asm_1_324_n_cn_nl		; Hyp.cls 702
            cp 9		; Hyp.cls 703
            jr z, asm_1_324_n_cn_tab		; Hyp.cls 704
            cp 8		; Hyp.cls 705
            ret nz                  ; other control codes: nothing [706]
            ld a, (#7682)           ; BS: back one (not past the start of the row) [707]
            or a		; Hyp.cls 708
            ret z		; Hyp.cls 709
            dec a		; Hyp.cls 710
            ld (#7682), a		; Hyp.cls 711
            ret		; Hyp.cls 712
asm_1_324_n_cn_tab:                             ; TAB: spaces to the next column of 8 [713]
            ld b, ' '		; Hyp.cls 714
            call asm_1_324_n_cn_print		; Hyp.cls 715
            ld a, (#7682)		; Hyp.cls 716
            and 7		; Hyp.cls 717
            jr nz, asm_1_324_n_cn_tab		; Hyp.cls 718
            ret		; Hyp.cls 719
asm_1_324_n_cn_setesc:		; Hyp.cls 720
            ld a, 1		; Hyp.cls 721
            ld (#7685), a		; Hyp.cls 722
            ret		; Hyp.cls 723
asm_1_324_n_cn_cr:		; Hyp.cls 724
            xor a		; Hyp.cls 725
            ld (#7682), a		; Hyp.cls 726
            ret		; Hyp.cls 727
asm_1_324_n_cn_esc0:		; Hyp.cls 728
            ld hl, asm_1_324_n_cn_pv		; Hyp.cls 729
            ld (hl), 0		; Hyp.cls 730
asm_1_324_n_cn_esc:		; Hyp.cls 731
            cp 1		; Hyp.cls 732
            jr nz, asm_1_324_n_cn_esc2		; Hyp.cls 733
            xor a                   ; ESC x [734]
            ld (#7685), a		; Hyp.cls 735
            ld a, b		; Hyp.cls 736
            cp 'E'		; Hyp.cls 737
            jp z, asm_1_324_n_cn_clear		; Hyp.cls 738
            cp 'H'		; Hyp.cls 739
            jr z, asm_1_324_n_cn_home		; Hyp.cls 740
            cp 'I'		; Hyp.cls 741
            jp z, asm_1_324_n_cn_rev		; Hyp.cls 742
            cp 'Y'		; Hyp.cls 743
            jr z, asm_1_324_n_cn_sety		; Hyp.cls 744
            cp 'A'		; Hyp.cls 745
            jr z, asm_1_324_n_cn_up		; Hyp.cls 746
            cp 'B'		; Hyp.cls 747
            jr z, asm_1_324_n_cn_down		; Hyp.cls 748
            cp 'C'		; Hyp.cls 749
            jr z, asm_1_324_n_cn_right		; Hyp.cls 750
            cp 'D'		; Hyp.cls 751
            jr z, asm_1_324_n_cn_lft		; Hyp.cls 752
            cp 'K'		; Hyp.cls 753
            jp z, asm_1_324_n_cn_eol		; Hyp.cls 754
            cp 'J'		; Hyp.cls 755
            jp z, asm_1_324_n_cn_eos		; Hyp.cls 756
            cp 'l'		; Hyp.cls 757
            jp z, asm_1_324_n_cn_eln		; Hyp.cls 758
            cp 'o'		; Hyp.cls 759
            jp z, asm_1_324_n_cn_sol		; Hyp.cls 760
            cp 'd'		; Hyp.cls 761
            jp z, asm_1_324_n_cn_sos		; Hyp.cls 762
            cp 'M'		; Hyp.cls 763
            jp z, asm_1_324_n_cn_dell		; Hyp.cls 764
            cp 'L'		; Hyp.cls 765
            jp z, asm_1_324_n_cn_insl		; Hyp.cls 766
            ret                     ; (the rest - e f j k p q ...: nothing) [767]
asm_1_324_n_cn_sety:		; Hyp.cls 768
            ld a, 2		; Hyp.cls 769
            ld (#7685), a		; Hyp.cls 770
            ret		; Hyp.cls 771
asm_1_324_n_cn_up:                              ; ESC A, B, C, D: up, down, right, left (not past the edge) [772]
            ld hl, #7683		; Hyp.cls 773
            jr asm_1_324_n_cn_dec		; Hyp.cls 774
asm_1_324_n_cn_lft:		; Hyp.cls 775
            ld hl, #7682		; Hyp.cls 776
asm_1_324_n_cn_dec:		; Hyp.cls 777
            ld a, (hl)		; Hyp.cls 778
            or a		; Hyp.cls 779
            ret z		; Hyp.cls 780
            dec (hl)		; Hyp.cls 781
            ret		; Hyp.cls 782
asm_1_324_n_cn_down:		; Hyp.cls 783
            ld de, #7683		; Hyp.cls 784
            ld hl, asm_1_324_n_cn_r		; Hyp.cls 785
            jr asm_1_324_n_cn_inc		; Hyp.cls 786
asm_1_324_n_cn_right:		; Hyp.cls 787
            ld de, #7682		; Hyp.cls 788
            ld hl, asm_1_324_n_cn_c		; Hyp.cls 789
asm_1_324_n_cn_inc:		; Hyp.cls 790
            ld a, (de)		; Hyp.cls 791
            inc a		; Hyp.cls 792
            cp (hl)		; Hyp.cls 793
            ret nc		; Hyp.cls 794
            ld (de), a		; Hyp.cls 795
            ret		; Hyp.cls 796
asm_1_324_n_cn_home:		; Hyp.cls 797
            xor a		; Hyp.cls 798
            ld (#7682), a		; Hyp.cls 799
            ld (#7683), a		; Hyp.cls 800
            ret		; Hyp.cls 801
asm_1_324_n_cn_esc2:		; Hyp.cls 802
            cp 2		; Hyp.cls 803
            jr nz, asm_1_324_n_cn_esc3		; Hyp.cls 804
            ld a, b                 ; ESC Y row [805]
            sub 32		; Hyp.cls 806
            ld (#7686), a		; Hyp.cls 807
            ld a, 3		; Hyp.cls 808
            ld (#7685), a		; Hyp.cls 809
            ret		; Hyp.cls 810
asm_1_324_n_cn_esc3:		; Hyp.cls 811
            xor a                   ; ESC Y row col [812]
            ld (#7685), a		; Hyp.cls 813
            ld a, b		; Hyp.cls 814
            sub 32		; Hyp.cls 815
            ld hl, asm_1_324_n_cn_c		; Hyp.cls 816
            cp (hl)		; Hyp.cls 817
            jr c, asm_1_324_n_cn_e3_col		; Hyp.cls 818
            xor a		; Hyp.cls 819
asm_1_324_n_cn_e3_col:		; Hyp.cls 820
            ld (#7682), a		; Hyp.cls 821
            ld a, (#7686)		; Hyp.cls 822
            ld hl, asm_1_324_n_cn_r		; Hyp.cls 823
            cp (hl)		; Hyp.cls 824
            jr c, asm_1_324_n_cn_e3_row		; Hyp.cls 825
            xor a		; Hyp.cls 826
asm_1_324_n_cn_e3_row:		; Hyp.cls 827
            ld (#7683), a		; Hyp.cls 828
            ret		; Hyp.cls 829

; a printable character (B): into the page, on the screen if in front, the column on. The page
; and screen pointers are worked out at the first character after the cursor moved (cn_pv 0),
; then just stepped on - a run of characters costs the 8 screen bytes each, not a sum each
asm_1_324_n_cn_print:		; Hyp.cls 834
            ld a, (asm_1_324_n_cn_pv)		; Hyp.cls 835
            or a		; Hyp.cls 836
            jr nz, asm_1_324_n_cn_pr_have		; Hyp.cls 837
            ld a, (#7683)		; Hyp.cls 838
            call asm_1_324_n_cn_rowa		; Hyp.cls 839
            ld a, (#7682)		; Hyp.cls 840
            ld e, a		; Hyp.cls 841
            ld d, 0		; Hyp.cls 842
            add hl, de		; Hyp.cls 843
            ld (asm_1_324_n_cn_pp), hl		; Hyp.cls 844
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 845
            or a		; Hyp.cls 846
            jr z, asm_1_324_n_cn_pr_set		; Hyp.cls 847
            ld a, (#7682)		; Hyp.cls 848
            ld d, a		; Hyp.cls 849
            ld a, (#7683)		; Hyp.cls 850
            ld e, a		; Hyp.cls 851
            push bc                 ; (B: the character) [852]
            call asm_1_324_n_cn_scr		; Hyp.cls 853
            pop bc		; Hyp.cls 854
            ld (asm_1_324_n_cn_sp), hl		; Hyp.cls 855
asm_1_324_n_cn_pr_set:		; Hyp.cls 856
            ld a, 1		; Hyp.cls 857
            ld (asm_1_324_n_cn_pv), a		; Hyp.cls 858
asm_1_324_n_cn_pr_have:		; Hyp.cls 859
            ld hl, (asm_1_324_n_cn_pp)          ; the page [860]
            ld (hl), b		; Hyp.cls 861
            inc hl		; Hyp.cls 862
            ld (asm_1_324_n_cn_pp), hl		; Hyp.cls 863
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 864
            or a		; Hyp.cls 865
            jr z, asm_1_324_n_cn_pr_adv		; Hyp.cls 866
            ld hl, (asm_1_324_n_cn_sp)          ; the screen [867]
            push hl		; Hyp.cls 868
            ld a, b		; Hyp.cls 869
            call asm_1_324_n_cn_glyph8		; Hyp.cls 870
            pop hl		; Hyp.cls 871
            call asm_1_324_n_cn_next		; Hyp.cls 872
            ld (asm_1_324_n_cn_sp), hl		; Hyp.cls 873
asm_1_324_n_cn_pr_adv:		; Hyp.cls 874
            ld hl, #7682		; Hyp.cls 875
            inc (hl)		; Hyp.cls 876
            ld a, (hl)		; Hyp.cls 877
            ld hl, asm_1_324_n_cn_c		; Hyp.cls 878
            cp (hl)		; Hyp.cls 879
            ret c		; Hyp.cls 880
            xor a                   ; past the last column: the next row [881]
            ld (#7682), a		; Hyp.cls 882
            ld (asm_1_324_n_cn_pv), a		; Hyp.cls 883
; a line feed: the next row, or the page (and the screen) scroll
asm_1_324_n_cn_nl:		; Hyp.cls 885
            ld a, (#7683)		; Hyp.cls 886
            inc a		; Hyp.cls 887
            ld hl, asm_1_324_n_cn_r		; Hyp.cls 888
            cp (hl)		; Hyp.cls 889
            jr nc, asm_1_324_n_cn_scroll		; Hyp.cls 890
            ld (#7683), a		; Hyp.cls 891
            ret		; Hyp.cls 892
asm_1_324_n_cn_scroll:		; Hyp.cls 893
            ld a, (#7684)           ; the ring's top row moves on (no copy) [894]
            inc a		; Hyp.cls 895
            cp (hl)		; Hyp.cls 896
            jr c, asm_1_324_n_cn_sc_top		; Hyp.cls 897
            xor a		; Hyp.cls 898
asm_1_324_n_cn_sc_top:		; Hyp.cls 899
            ld (#7684), a		; Hyp.cls 900
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 901
            dec a		; Hyp.cls 902
            call asm_1_324_n_cn_rowa            ; the new last row cleared (the old top row: kept first) [903]
            IF asm_1_324_n_CN_SB		; Hyp.cls 904
            push hl		; Hyp.cls 905
            call asm_1_324_n_cn_hput		; Hyp.cls 906
            pop hl		; Hyp.cls 907
            ENDIF		; Hyp.cls 908
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 909
            ld b, a		; Hyp.cls 910
asm_1_324_n_cn_sc_cl:		; Hyp.cls 911
            ld (hl), ' '		; Hyp.cls 912
            inc hl		; Hyp.cls 913
            djnz asm_1_324_n_cn_sc_cl		; Hyp.cls 914
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 915
            or a		; Hyp.cls 916
            ret z		; Hyp.cls 917
    IFDEF NTC_MSXDOS		; Hyp.cls 918
            ld a, (var_hyp_sco)           ; MSX: the screen's top row (of the name table's 32) a row on - the [919]
            inc a                   ; V9938's vertical scroll (R#23) -, the new last row cleared [920]
            and 31		; Hyp.cls 921
            ld (var_hyp_sco), a		; Hyp.cls 922
            call asm_1_324_n_cn_crtc		; Hyp.cls 923
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 924
            dec a		; Hyp.cls 925
            ld e, a		; Hyp.cls 926
            jp asm_1_324_n_cn_sc_clr		; Hyp.cls 927
    ENDIF		; Hyp.cls 928
            ld hl, (var_hyp_sco)          ; the screen: its start a row on (R12, R13), the new last row [929]
            ld de, (var_hyp_scc)          ; cleared, the status strip again (it went off the top) [930]
            add hl, de		; Hyp.cls 931
            ld a, h		; Hyp.cls 932
            and #07		; Hyp.cls 933
            ld h, a		; Hyp.cls 934
            ld (var_hyp_sco), hl		; Hyp.cls 935
            call asm_1_324_n_cn_crtc		; Hyp.cls 936
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 937
            dec a		; Hyp.cls 938
            ld e, a		; Hyp.cls 939
asm_1_324_n_cn_sc_clr:                          ; E = a screen row: cleared, then the status strip again [940]
    IFDEF NTC_MSXDOS		; Hyp.cls 941
            ld a, e                 ; MSX: that row, and the rows under the console down to the [942]
            call msx_vclrow         ; screen's last (26: TEXT 2's 26.5) - the scroll brings old [943]
            ld a, (asm_1_324_n_cn_r)            ; rows of the name table's ring in there [944]
asm_1_324_n_cn_sc_ms:		; Hyp.cls 945
            cp 27		; Hyp.cls 946
            jp nc, asm_1_324_n_cn_strip		; Hyp.cls 947
            push af		; Hyp.cls 948
            call msx_vclrow		; Hyp.cls 949
            pop af		; Hyp.cls 950
            inc a		; Hyp.cls 951
            jr asm_1_324_n_cn_sc_ms		; Hyp.cls 952
    ENDIF		; Hyp.cls 953
            ld d, 0		; Hyp.cls 954
            call asm_1_324_n_cn_scr		; Hyp.cls 955
            ld b, 8		; Hyp.cls 956
asm_1_324_n_cn_sc_ln:		; Hyp.cls 957
            push bc		; Hyp.cls 958
            push hl		; Hyp.cls 959
            ld a, (var_hyp_scc)		; Hyp.cls 960
            ld b, a		; Hyp.cls 961
asm_1_324_n_cn_sc_b:		; Hyp.cls 962
            ld (hl), 0		; Hyp.cls 963
            call asm_1_324_n_cn_next		; Hyp.cls 964
            djnz asm_1_324_n_cn_sc_b		; Hyp.cls 965
            pop hl		; Hyp.cls 966
            ld a, h		; Hyp.cls 967
            add a, 8		; Hyp.cls 968
            ld h, a		; Hyp.cls 969
            pop bc		; Hyp.cls 970
            djnz asm_1_324_n_cn_sc_ln		; Hyp.cls 971
            jp asm_1_324_n_cn_strip		; Hyp.cls 972

; ESC I (reverse line feed): the row before, or on the top row the page (and the screen) scroll
; back: the ring's top row a row back, the new top row cleared; on the screen its start a row
; back (R12, R13) and the new top row cleared - the line feed's scroll the other way
asm_1_324_n_cn_rev:		; Hyp.cls 977
            ld a, (#7683)		; Hyp.cls 978
            or a		; Hyp.cls 979
            jr z, asm_1_324_n_cn_rv_sc		; Hyp.cls 980
            dec a		; Hyp.cls 981
            ld (#7683), a		; Hyp.cls 982
            ret		; Hyp.cls 983
asm_1_324_n_cn_rv_sc:		; Hyp.cls 984
            ld a, (#7684)		; Hyp.cls 985
            or a		; Hyp.cls 986
            jr nz, asm_1_324_n_cn_rv_top		; Hyp.cls 987
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 988
asm_1_324_n_cn_rv_top:		; Hyp.cls 989
            dec a		; Hyp.cls 990
            ld (#7684), a		; Hyp.cls 991
            xor a		; Hyp.cls 992
            call asm_1_324_n_cn_rowa            ; (row 0 of the page now) [993]
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 994
            ld b, a		; Hyp.cls 995
asm_1_324_n_cn_rv_cl:		; Hyp.cls 996
            ld (hl), ' '		; Hyp.cls 997
            inc hl		; Hyp.cls 998
            djnz asm_1_324_n_cn_rv_cl		; Hyp.cls 999
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 1000
            or a		; Hyp.cls 1001
            ret z		; Hyp.cls 1002
    IFDEF NTC_MSXDOS		; Hyp.cls 1003
            ld a, (var_hyp_sco)           ; MSX: the top row a row back (R#23), the new top row cleared [1004]
            dec a		; Hyp.cls 1005
            and 31		; Hyp.cls 1006
            ld (var_hyp_sco), a		; Hyp.cls 1007
            call asm_1_324_n_cn_crtc		; Hyp.cls 1008
            ld e, 0		; Hyp.cls 1009
            jp asm_1_324_n_cn_sc_clr		; Hyp.cls 1010
    ENDIF		; Hyp.cls 1011
            ld hl, (var_hyp_sco)		; Hyp.cls 1012
            ld de, (var_hyp_scc)		; Hyp.cls 1013
            or a		; Hyp.cls 1014
            sbc hl, de		; Hyp.cls 1015
            ld a, h		; Hyp.cls 1016
            and #07		; Hyp.cls 1017
            ld h, a		; Hyp.cls 1018
            ld (var_hyp_sco), hl		; Hyp.cls 1019
            call asm_1_324_n_cn_crtc		; Hyp.cls 1020
            ld e, 0		; Hyp.cls 1021
            jp asm_1_324_n_cn_sc_clr		; Hyp.cls 1022

; ESC K the row from the cursor on cleared, J the rest of the page too, l the whole row, o the
; row up to the cursor, d the page up to it; M the cursor's row deleted (those below up a row, a
; blank one at the end), L a blank one put in (those below down, the last gone) - the column 0.
; The page changed first, then its rows drawn again on the screen when in front
asm_1_324_n_cn_eol:		; Hyp.cls 1028
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1029
            ld hl, #7682		; Hyp.cls 1030
            sub (hl)		; Hyp.cls 1031
            ld b, a		; Hyp.cls 1032
            ld d, (hl)		; Hyp.cls 1033
            ld a, (#7683)		; Hyp.cls 1034
            ld e, a		; Hyp.cls 1035
            jp asm_1_324_n_cn_wipen		; Hyp.cls 1036
asm_1_324_n_cn_eos:		; Hyp.cls 1037
            call asm_1_324_n_cn_eol		; Hyp.cls 1038
            ld a, (#7683)		; Hyp.cls 1039
asm_1_324_n_cn_eos_lp:		; Hyp.cls 1040
            inc a		; Hyp.cls 1041
            ld hl, asm_1_324_n_cn_r		; Hyp.cls 1042
            cp (hl)		; Hyp.cls 1043
            ret nc		; Hyp.cls 1044
            push af		; Hyp.cls 1045
            ld e, a		; Hyp.cls 1046
            call asm_1_324_n_cn_wrow		; Hyp.cls 1047
            pop af		; Hyp.cls 1048
            jr asm_1_324_n_cn_eos_lp		; Hyp.cls 1049
asm_1_324_n_cn_eln:		; Hyp.cls 1050
            ld a, (#7683)		; Hyp.cls 1051
            ld e, a		; Hyp.cls 1052
            jp asm_1_324_n_cn_wrow		; Hyp.cls 1053
asm_1_324_n_cn_sol:		; Hyp.cls 1054
            ld a, (#7682)		; Hyp.cls 1055
            inc a		; Hyp.cls 1056
            ld b, a		; Hyp.cls 1057
            ld d, 0		; Hyp.cls 1058
            ld a, (#7683)		; Hyp.cls 1059
            ld e, a		; Hyp.cls 1060
            jp asm_1_324_n_cn_wipen		; Hyp.cls 1061
asm_1_324_n_cn_sos:		; Hyp.cls 1062
            call asm_1_324_n_cn_sol		; Hyp.cls 1063
            ld a, (#7683)		; Hyp.cls 1064
asm_1_324_n_cn_sos_lp:		; Hyp.cls 1065
            or a		; Hyp.cls 1066
            ret z		; Hyp.cls 1067
            dec a		; Hyp.cls 1068
            push af		; Hyp.cls 1069
            ld e, a		; Hyp.cls 1070
            call asm_1_324_n_cn_wrow		; Hyp.cls 1071
            pop af		; Hyp.cls 1072
            jr asm_1_324_n_cn_sos_lp		; Hyp.cls 1073
asm_1_324_n_cn_dell:		; Hyp.cls 1074
            xor a		; Hyp.cls 1075
            ld (#7682), a		; Hyp.cls 1076
            ld a, (#7683)		; Hyp.cls 1077
            ld b, a                 ; B: the row filled from the one below [1078]
asm_1_324_n_cn_dl_lp:		; Hyp.cls 1079
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 1080
            dec a		; Hyp.cls 1081
            cp b		; Hyp.cls 1082
            jr z, asm_1_324_n_cn_dl_end		; Hyp.cls 1083
            ld c, b		; Hyp.cls 1084
            inc c		; Hyp.cls 1085
            ld a, b		; Hyp.cls 1086
            push bc		; Hyp.cls 1087
            call asm_1_324_n_cn_cpr		; Hyp.cls 1088
            pop bc		; Hyp.cls 1089
            inc b		; Hyp.cls 1090
            jr asm_1_324_n_cn_dl_lp		; Hyp.cls 1091
asm_1_324_n_cn_dl_end:		; Hyp.cls 1092
            ld e, b		; Hyp.cls 1093
            call asm_1_324_n_cn_wrow            ; the last row blank [1094]
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 1095
            dec a		; Hyp.cls 1096
            ld c, a		; Hyp.cls 1097
            ld a, (#7683)		; Hyp.cls 1098
            jr asm_1_324_n_cn_redr		; Hyp.cls 1099
asm_1_324_n_cn_insl:		; Hyp.cls 1100
            xor a		; Hyp.cls 1101
            ld (#7682), a		; Hyp.cls 1102
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 1103
            dec a		; Hyp.cls 1104
            ld b, a                 ; B: the row filled from the one above [1105]
asm_1_324_n_cn_il_lp:		; Hyp.cls 1106
            ld a, (#7683)		; Hyp.cls 1107
            cp b		; Hyp.cls 1108
            jr z, asm_1_324_n_cn_il_end		; Hyp.cls 1109
            ld c, b		; Hyp.cls 1110
            dec c		; Hyp.cls 1111
            ld a, b		; Hyp.cls 1112
            push bc		; Hyp.cls 1113
            call asm_1_324_n_cn_cpr		; Hyp.cls 1114
            pop bc		; Hyp.cls 1115
            dec b		; Hyp.cls 1116
            jr asm_1_324_n_cn_il_lp		; Hyp.cls 1117
asm_1_324_n_cn_il_end:		; Hyp.cls 1118
            ld e, b		; Hyp.cls 1119
            call asm_1_324_n_cn_wrow            ; the cursor's row blank [1120]
            ld a, (asm_1_324_n_cn_r)		; Hyp.cls 1121
            ld c, a		; Hyp.cls 1122
            ld a, (#7683)		; Hyp.cls 1123
            inc a		; Hyp.cls 1124
; cn_redr: rows A to C - 1 drawn again from the page
asm_1_324_n_cn_redr:		; Hyp.cls 1126
            cp c		; Hyp.cls 1127
            ret nc		; Hyp.cls 1128
            push af		; Hyp.cls 1129
            push bc		; Hyp.cls 1130
            ld e, a		; Hyp.cls 1131
            ld d, 0		; Hyp.cls 1132
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1133
            ld b, a		; Hyp.cls 1134
            call asm_1_324_n_cn_drwn		; Hyp.cls 1135
            pop bc		; Hyp.cls 1136
            pop af		; Hyp.cls 1137
            inc a		; Hyp.cls 1138
            jr asm_1_324_n_cn_redr		; Hyp.cls 1139
; cn_cpr: the page's row C copied to its row A
asm_1_324_n_cn_cpr:		; Hyp.cls 1141
            push af		; Hyp.cls 1142
            ld a, c		; Hyp.cls 1143
            call asm_1_324_n_cn_rowa		; Hyp.cls 1144
            pop af		; Hyp.cls 1145
            push hl		; Hyp.cls 1146
            call asm_1_324_n_cn_rowa		; Hyp.cls 1147
            ex de, hl		; Hyp.cls 1148
            pop hl		; Hyp.cls 1149
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1150
            ld c, a		; Hyp.cls 1151
            ld b, 0		; Hyp.cls 1152
            ldir		; Hyp.cls 1153
            ret		; Hyp.cls 1154
; cn_wrow: row E blank; cn_wipen: B characters of row E from column D blank (B > 0) - in the page,
; then drawn (cn_drwn: B characters of row E from column D, from the page, when in front)
asm_1_324_n_cn_wrow:		; Hyp.cls 1157
            ld d, 0		; Hyp.cls 1158
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1159
            ld b, a		; Hyp.cls 1160
asm_1_324_n_cn_wipen:		; Hyp.cls 1161
            push de		; Hyp.cls 1162
            push bc		; Hyp.cls 1163
            ld a, e		; Hyp.cls 1164
            call asm_1_324_n_cn_rowa		; Hyp.cls 1165
            pop bc		; Hyp.cls 1166
            pop de		; Hyp.cls 1167
            push bc		; Hyp.cls 1168
            ld a, l		; Hyp.cls 1169
            add a, d		; Hyp.cls 1170
            ld l, a		; Hyp.cls 1171
            jr nc, asm_1_324_n_cn_wn_lp		; Hyp.cls 1172
            inc h		; Hyp.cls 1173
asm_1_324_n_cn_wn_lp:		; Hyp.cls 1174
            ld (hl), ' '		; Hyp.cls 1175
            inc hl		; Hyp.cls 1176
            djnz asm_1_324_n_cn_wn_lp		; Hyp.cls 1177
            pop bc		; Hyp.cls 1178
asm_1_324_n_cn_drwn:		; Hyp.cls 1179
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 1180
            or a		; Hyp.cls 1181
            ret z		; Hyp.cls 1182
            push de		; Hyp.cls 1183
            push bc		; Hyp.cls 1184
            ld a, e		; Hyp.cls 1185
            call asm_1_324_n_cn_rowa		; Hyp.cls 1186
            pop bc		; Hyp.cls 1187
            pop de		; Hyp.cls 1188
            ld a, l		; Hyp.cls 1189
            add a, d		; Hyp.cls 1190
            ld l, a		; Hyp.cls 1191
            jr nc, asm_1_324_n_cn_dw_p		; Hyp.cls 1192
            inc h		; Hyp.cls 1193
asm_1_324_n_cn_dw_p:                            ; the screen address worked out once, then stepped on (as [1194]
            push hl                 ; cn_print: a sum each character was a fifth of the time [1195]
            push bc                 ; a screen of text took - ESC K's) [1196]
            call asm_1_324_n_cn_scr		; Hyp.cls 1197
            pop bc		; Hyp.cls 1198
            pop de                  ; DE: the page's characters, HL the screen [1199]
asm_1_324_n_cn_dw_lp:		; Hyp.cls 1200
            ld a, (de)		; Hyp.cls 1201
            inc de		; Hyp.cls 1202
            push hl		; Hyp.cls 1203
            push de		; Hyp.cls 1204
            push bc		; Hyp.cls 1205
            call asm_1_324_n_cn_glyph8		; Hyp.cls 1206
            pop bc		; Hyp.cls 1207
            pop de		; Hyp.cls 1208
            pop hl		; Hyp.cls 1209
            call asm_1_324_n_cn_next		; Hyp.cls 1210
            djnz asm_1_324_n_cn_dw_lp		; Hyp.cls 1211
            ret		; Hyp.cls 1212

; ESC E: the page cleared, column, row and ring back to 0; the screen too if in front (written,
; not copied: the Library: ROM build may have the keyword ROM over it for reads)
asm_1_324_n_cn_clear:		; Hyp.cls 1216
            ld hl, #7700		; Hyp.cls 1217
            ld de, #7701		; Hyp.cls 1218
            ld (hl), ' '		; Hyp.cls 1219
            ld bc, 2047		; Hyp.cls 1220
            ldir		; Hyp.cls 1221
            xor a		; Hyp.cls 1222
            ld (#7682), a		; Hyp.cls 1223
            ld (#7683), a		; Hyp.cls 1224
            ld (#7684), a		; Hyp.cls 1225
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 1226
            or a		; Hyp.cls 1227
            ret z		; Hyp.cls 1228
            ld hl, 0		; Hyp.cls 1229
            ld (var_hyp_sco), hl		; Hyp.cls 1230
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1231]
            call asm_1_324_n_cn_crtc		; Hyp.cls 1232
    IFDEF NTC_MSXDOS		; Hyp.cls 1233
            call msx_vclr           ; MSX: the name table all spaces (sco 0, R#23 0: above) [1234]
    ELSE		; Hyp.cls 1235
            xor a		; Hyp.cls 1236
            ld hl, #C000		; Hyp.cls 1237
            ld c, #40		; Hyp.cls 1238
asm_1_324_n_cn_cl_l:		; Hyp.cls 1239
            ld b, 0		; Hyp.cls 1240
asm_1_324_n_cn_cl_b:		; Hyp.cls 1241
            ld (hl), a		; Hyp.cls 1242
            inc hl		; Hyp.cls 1243
            djnz asm_1_324_n_cn_cl_b		; Hyp.cls 1244
            dec c		; Hyp.cls 1245
            jr nz, asm_1_324_n_cn_cl_l		; Hyp.cls 1246
    ENDIF		; Hyp.cls 1247
; cn_strip: MODE S (the screen wider than the console): the status strip's 4 characters (#F68A)
; at the top of the columns right of the console
asm_1_324_n_cn_strip:		; Hyp.cls 1250
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 1251
            or a		; Hyp.cls 1252
            ret z		; Hyp.cls 1253
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1254
            ld d, a		; Hyp.cls 1255
            ld a, (var_hyp_scc)		; Hyp.cls 1256
            cp d		; Hyp.cls 1257
            ret z		; Hyp.cls 1258
            ret c		; Hyp.cls 1259
            ld e, 0		; Hyp.cls 1260
            ld hl, #768A		; Hyp.cls 1261
            ld b, 4		; Hyp.cls 1262
asm_1_324_n_cn_st_lp:		; Hyp.cls 1263
            ld a, (hl)		; Hyp.cls 1264
            push hl		; Hyp.cls 1265
            push de		; Hyp.cls 1266
            push bc		; Hyp.cls 1267
            call asm_1_324_n_cn_glyph		; Hyp.cls 1268
            pop bc		; Hyp.cls 1269
            pop de		; Hyp.cls 1270
            pop hl		; Hyp.cls 1271
            inc hl		; Hyp.cls 1272
            inc d		; Hyp.cls 1273
            djnz asm_1_324_n_cn_st_lp		; Hyp.cls 1274
            jp asm_1_324_n_cn_net                       ; then the network indicator, two rows down [1275]

; cn_net: the network indicator - the status strip's row 2 (row 1 left blank under [1]). 'N' when
; the network's up and idle; it blinks N / blank while there's traffic (nta, counted down by the
; 0.5s cursor-flash tick); the cell is left BLANK when the network's off, so nothing shows until a
; network is turned on (the screen is unchanged from before this feature). The cell is system-wide
; (not a slot's), so its state is in class vars (ntu / nta / ntb), reachable from the NET service
asm_1_324_n_cn_net:		; Hyp.cls 1282
            ld a, (asm_1_324_n_cn_front)		; Hyp.cls 1283
            or a		; Hyp.cls 1284
            ret z		; Hyp.cls 1285
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1286
            ld d, a		; Hyp.cls 1287
            ld a, (var_hyp_scc)		; Hyp.cls 1288
            cp d		; Hyp.cls 1289
            ret z		; Hyp.cls 1290
            ret c		; Hyp.cls 1291
            ld hl, asm_1_324_n_cn_nblk                  ; the network's off: a blank cell (nothing shown) [1292]
            ld a, (var_hyp_ntu)		; Hyp.cls 1293
            or a		; Hyp.cls 1294
            jr z, asm_1_324_n_cn_net_draw		; Hyp.cls 1295
            ld a, (var_hyp_nta)                   ; up: steady 'N', or blank on the odd blink while busy [1296]
            or a		; Hyp.cls 1297
            ld a, 78		; Hyp.cls 1298
            jr z, asm_1_324_n_cn_net_put		; Hyp.cls 1299
            ld a, (var_hyp_ntb)		; Hyp.cls 1300
            and 1		; Hyp.cls 1301
            ld a, 78		; Hyp.cls 1302
            jr z, asm_1_324_n_cn_net_put		; Hyp.cls 1303
            ld a, 32		; Hyp.cls 1304
asm_1_324_n_cn_net_put:		; Hyp.cls 1305
            ld (asm_1_324_n_cn_nbuf + 1), a		; Hyp.cls 1306
            ld hl, asm_1_324_n_cn_nbuf		; Hyp.cls 1307
asm_1_324_n_cn_net_draw:		; Hyp.cls 1308
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1309
            ld d, a                         ; the first strip column [1310]
            ld e, 2                         ; row 2 (row 1 blank, under [1] at row 0) [1311]
            ld b, 4		; Hyp.cls 1312
asm_1_324_n_cn_net_lp:		; Hyp.cls 1313
            ld a, (hl)		; Hyp.cls 1314
            push hl		; Hyp.cls 1315
            push de		; Hyp.cls 1316
            push bc		; Hyp.cls 1317
            call asm_1_324_n_cn_glyph		; Hyp.cls 1318
            pop bc		; Hyp.cls 1319
            pop de		; Hyp.cls 1320
            pop hl		; Hyp.cls 1321
            inc hl		; Hyp.cls 1322
            inc d		; Hyp.cls 1323
            djnz asm_1_324_n_cn_net_lp		; Hyp.cls 1324
            ret		; Hyp.cls 1325
asm_1_324_n_cn_nbuf:    db 91, 78, 93, 32               ; "[N] " when up; +1 overwritten with N / blank (blink) [1326]
asm_1_324_n_cn_nblk:    db 32, 32, 32, 32               ; a blank cell (network off: nothing shown) [1327]

; cn_crtc: the screen's start (sco, bytes) to the CRTC: R12 = #30 + its words' high 2 bits, R13
; the low 8 (#C000, MA10 / MA11 clear: kept within 2K, never the carry into the next 16K)
asm_1_324_n_cn_crtc:		; Hyp.cls 1331
    IFDEF NTC_MSXDOS		; Hyp.cls 1332
            jp msx_vr23             ; MSX: R#23 = the top row * 8 [1333]
    ENDIF		; Hyp.cls 1334
            ld hl, (var_hyp_sco)		; Hyp.cls 1335
            srl h		; Hyp.cls 1336
            rr l		; Hyp.cls 1337
            ld a, h		; Hyp.cls 1338
            and 3		; Hyp.cls 1339
            or #30		; Hyp.cls 1340
            ld bc, #BC0C		; Hyp.cls 1341
            out (c), c		; Hyp.cls 1342
            inc b		; Hyp.cls 1343
            out (c), a		; Hyp.cls 1344
            ld bc, #BC0D		; Hyp.cls 1345
            out (c), c		; Hyp.cls 1346
            inc b		; Hyp.cls 1347
            out (c), l		; Hyp.cls 1348
            ret		; Hyp.cls 1349

; cn_rowa: A = row of the screen -> HL = its row in the page ring (#7700 + ((top + A) mod rows)
; * columns)
asm_1_324_n_cn_rowa:		; Hyp.cls 1353
            ld hl, #7684		; Hyp.cls 1354
            add a, (hl)		; Hyp.cls 1355
            ld hl, asm_1_324_n_cn_r		; Hyp.cls 1356
            cp (hl)		; Hyp.cls 1357
            jr c, asm_1_324_n_cn_ra_in		; Hyp.cls 1358
            sub (hl)		; Hyp.cls 1359
asm_1_324_n_cn_ra_in:		; Hyp.cls 1360
            ld e, a		; Hyp.cls 1361
            ld a, (asm_1_324_n_cn_c)		; Hyp.cls 1362
            call asm_1_324_n_cn_mul		; Hyp.cls 1363
            ld de, #7700		; Hyp.cls 1364
            add hl, de		; Hyp.cls 1365
            ret		; Hyp.cls 1366

; cn_mul: HL = A * E (BC kept; D = 0 after)
asm_1_324_n_cn_mul:		; Hyp.cls 1369
            push bc		; Hyp.cls 1370
            ld hl, 0		; Hyp.cls 1371
            ld d, 0		; Hyp.cls 1372
            ld b, 8		; Hyp.cls 1373
asm_1_324_n_cn_mu_lp:		; Hyp.cls 1374
            add hl, hl		; Hyp.cls 1375
            rlca		; Hyp.cls 1376
            jr nc, asm_1_324_n_cn_mu_n		; Hyp.cls 1377
            add hl, de		; Hyp.cls 1378
asm_1_324_n_cn_mu_n:		; Hyp.cls 1379
            djnz asm_1_324_n_cn_mu_lp		; Hyp.cls 1380
            pop bc		; Hyp.cls 1381
            ret		; Hyp.cls 1382

; cn_next: HL = the next screen byte: + 1 within its 2K line block (BC kept)
asm_1_324_n_cn_next:		; Hyp.cls 1385
    IFDEF NTC_MSXDOS		; Hyp.cls 1386
            inc l                   ; ZX Next: the tilemap is linear - plain 16-bit increment [1387]
            ret nz		; Hyp.cls 1388
            inc h		; Hyp.cls 1389
            ret		; Hyp.cls 1390
    ENDIF		; Hyp.cls 1391
            inc l		; Hyp.cls 1392
            ret nz		; Hyp.cls 1393
            ld a, h		; Hyp.cls 1394
            inc a		; Hyp.cls 1395
            and #07		; Hyp.cls 1396
            push bc		; Hyp.cls 1397
            ld c, a		; Hyp.cls 1398
            ld a, h		; Hyp.cls 1399
            and #F8		; Hyp.cls 1400
            or c		; Hyp.cls 1401
            ld h, a		; Hyp.cls 1402
            pop bc		; Hyp.cls 1403
            ret		; Hyp.cls 1404

; cn_glyph: A = character, D = column, E = row: drawn (cn_show)
asm_1_324_n_cn_glyph:		; Hyp.cls 1407
            push af		; Hyp.cls 1408
            call asm_1_324_n_cn_scr		; Hyp.cls 1409
            pop af		; Hyp.cls 1410
; cn_glyph8: A = character, HL = its screen address: its 8 bytes into screen memory (mode 2, pen
; 1 on paper 0), one per pixel line (#800 apart; unrolled)
asm_1_324_n_cn_glyph8:		; Hyp.cls 1413
    IFDEF NTC_MSXDOS		; Hyp.cls 1414
            ld c, a                 ; (the V9990: H the ring's row, L the column - V9.cls) [1415]
            ld a, (v9_on)		; Hyp.cls 1416
            or a		; Hyp.cls 1417
            ld a, c		; Hyp.cls 1418
            jp nz, v9_cell		; Hyp.cls 1419
            ; MSX: the character into its cell of the name table (HL: cn_scr's VRAM address)
            ld a, l		; Hyp.cls 1421
            out (#99), a		; Hyp.cls 1422
            ld a, h		; Hyp.cls 1423
            or #40		; Hyp.cls 1424
            out (#99), a		; Hyp.cls 1425
            ld a, c		; Hyp.cls 1426
            out (#98), a		; Hyp.cls 1427
            ret		; Hyp.cls 1428
    ENDIF		; Hyp.cls 1429
            sub 32		; Hyp.cls 1430
            cp 96		; Hyp.cls 1431
            jr c, asm_1_324_n_cn_gl_ok		; Hyp.cls 1432
            ld a, '?' - 32		; Hyp.cls 1433
asm_1_324_n_cn_gl_ok:		; Hyp.cls 1434
            push hl		; Hyp.cls 1435
            ld l, a		; Hyp.cls 1436
            ld h, 0		; Hyp.cls 1437
            add hl, hl		; Hyp.cls 1438
            add hl, hl		; Hyp.cls 1439
            add hl, hl		; Hyp.cls 1440
            ld de, 62208 - #8000   ; (the bank's page 3 in the window: FONT - #C000 + #4000) [1441]
            add hl, de		; Hyp.cls 1442
            ex de, hl               ; DE = its matrix [1443]
            pop hl		; Hyp.cls 1444
            ld a, (de)		; Hyp.cls 1445
            ld (hl), a		; Hyp.cls 1446
            inc de		; Hyp.cls 1447
            ld a, h		; Hyp.cls 1448
            add a, 8		; Hyp.cls 1449
            ld h, a		; Hyp.cls 1450
            ld a, (de)		; Hyp.cls 1451
            ld (hl), a		; Hyp.cls 1452
            inc de		; Hyp.cls 1453
            ld a, h		; Hyp.cls 1454
            add a, 8		; Hyp.cls 1455
            ld h, a		; Hyp.cls 1456
            ld a, (de)		; Hyp.cls 1457
            ld (hl), a		; Hyp.cls 1458
            inc de		; Hyp.cls 1459
            ld a, h		; Hyp.cls 1460
            add a, 8		; Hyp.cls 1461
            ld h, a		; Hyp.cls 1462
            ld a, (de)		; Hyp.cls 1463
            ld (hl), a		; Hyp.cls 1464
            inc de		; Hyp.cls 1465
            ld a, h		; Hyp.cls 1466
            add a, 8		; Hyp.cls 1467
            ld h, a		; Hyp.cls 1468
            ld a, (de)		; Hyp.cls 1469
            ld (hl), a		; Hyp.cls 1470
            inc de		; Hyp.cls 1471
            ld a, h		; Hyp.cls 1472
            add a, 8		; Hyp.cls 1473
            ld h, a		; Hyp.cls 1474
            ld a, (de)		; Hyp.cls 1475
            ld (hl), a		; Hyp.cls 1476
            inc de		; Hyp.cls 1477
            ld a, h		; Hyp.cls 1478
            add a, 8		; Hyp.cls 1479
            ld h, a		; Hyp.cls 1480
            ld a, (de)		; Hyp.cls 1481
            ld (hl), a		; Hyp.cls 1482
            inc de		; Hyp.cls 1483
            ld a, h		; Hyp.cls 1484
            add a, 8		; Hyp.cls 1485
            ld h, a		; Hyp.cls 1486
            ld a, (de)		; Hyp.cls 1487
            ld (hl), a		; Hyp.cls 1488
            ret		; Hyp.cls 1489
; cn_scr: D = column, E = row -> HL = the screen address: the screen's start (sco) + row *
; columns (scc) + column, within each 2K line block, at #C000
asm_1_324_n_cn_scr:		; Hyp.cls 1492
    IFDEF NTC_MSXDOS		; Hyp.cls 1493
            ld a, e                 ; MSX: the name table's row (the top row sco on, of 32) * 80 + [1494]
            push de                 ; the column (80 a row whatever the console's width) [1495]
            call msx_vrow		; Hyp.cls 1496
            pop de		; Hyp.cls 1497
            ld c, d		; Hyp.cls 1498
            ld b, 0		; Hyp.cls 1499
            add hl, bc		; Hyp.cls 1500
            ret		; Hyp.cls 1501
    ENDIF		; Hyp.cls 1502
            push de		; Hyp.cls 1503
            ld a, (var_hyp_scc)		; Hyp.cls 1504
            call asm_1_324_n_cn_mul		; Hyp.cls 1505
            pop de		; Hyp.cls 1506
            ld c, d		; Hyp.cls 1507
            ld b, 0		; Hyp.cls 1508
            add hl, bc		; Hyp.cls 1509
    IFDEF NTC_MSXDOS		; Hyp.cls 1510
            ret                     ; (MSX: not reached - cn_scr's own above) [1511]
    ENDIF		; Hyp.cls 1512
            ld bc, (var_hyp_sco)		; Hyp.cls 1513
            add hl, bc		; Hyp.cls 1514
            ld a, h		; Hyp.cls 1515
            and #07		; Hyp.cls 1516
            or #C0		; Hyp.cls 1517
            ld h, a		; Hyp.cls 1518
            ret		; Hyp.cls 1519
asm_1_324_n_cn_cuxor:                           ; the cursor's underline XORed at cn_ca, on <-> off [1520]
    IFDEF NTC_MSXDOS		; Hyp.cls 1521
            ld hl, (asm_1_324_n_cn_ca)          ; MSX: the cell - on: the character there kept (cn_cuch), an [1522]
            ld a, (var_hyp_ccu)           ; underline shown; off: the character back [1523]
            xor 1		; Hyp.cls 1524
            ld (var_hyp_ccu), a		; Hyp.cls 1525
            ld a, (v9_on)           ; (the V9990: the underline XORed - on and off the same) [1526]
            or a		; Hyp.cls 1527
            jp nz, v9_xcur		; Hyp.cls 1528
            ld a, (var_hyp_ccu)		; Hyp.cls 1529
            or a		; Hyp.cls 1530
            jr z, asm_1_324_n_cn_cuoff		; Hyp.cls 1531
            ld a, l		; Hyp.cls 1532
            out (#99), a		; Hyp.cls 1533
            ld a, h		; Hyp.cls 1534
            and #3F		; Hyp.cls 1535
            out (#99), a		; Hyp.cls 1536
            nop		; Hyp.cls 1537
            in a, (#98)		; Hyp.cls 1538
            ld (asm_1_324_n_cn_cuch), a		; Hyp.cls 1539
            ld a, '_'		; Hyp.cls 1540
            jp asm_1_324_n_cn_glyph8		; Hyp.cls 1541
asm_1_324_n_cn_cuoff:   ld a, (asm_1_324_n_cn_cuch)		; Hyp.cls 1542
            jp asm_1_324_n_cn_glyph8		; Hyp.cls 1543
asm_1_324_n_cn_cuch:    db ' '		; Hyp.cls 1544
; ---- the MSX's screen: TEXT 2 (80 columns) on the V9938, its name table at #0000 a ring of 32
; rows (2560 bytes), the screen's top row sco of them (R#23 = sco * 8: the vertical scroll), 26.5
; rows shown (the blink table at #0A00, out of the ring's way). Interrupts off throughout (the
; BIOS's handler reads the status: a half set address lost)
@msx_vrow:                          ; A = a screen row -> HL = its name table address. BC kept [1549]
            ld hl, var_hyp_sco		; Hyp.cls 1550
            add a, (hl)		; Hyp.cls 1551
            and 31		; Hyp.cls 1552
            ld l, a		; Hyp.cls 1553
            ld a, (v9_on)           ; (the V9990: H = the ring's row, L = 0 - the column added on) [1554]
            or a		; Hyp.cls 1555
            jr z, asm_1_324_n_msx_vr_v		; Hyp.cls 1556
            ld h, l		; Hyp.cls 1557
            ld l, 0		; Hyp.cls 1558
            ret		; Hyp.cls 1559
asm_1_324_n_msx_vr_v:		; Hyp.cls 1560
            ld h, 0		; Hyp.cls 1561
            add hl, hl		; Hyp.cls 1562
            add hl, hl		; Hyp.cls 1563
            add hl, hl		; Hyp.cls 1564
            add hl, hl              ; * 16 [1565]
            ld e, l		; Hyp.cls 1566
            ld d, h		; Hyp.cls 1567
            add hl, hl		; Hyp.cls 1568
            add hl, hl              ; * 64 [1569]
            add hl, de              ; * 80 [1570]
            ret		; Hyp.cls 1571
@msx_vwa:                           ; the VDP's address for writing = HL. A used [1572]
            ld a, l		; Hyp.cls 1573
            out (#99), a		; Hyp.cls 1574
            ld a, h		; Hyp.cls 1575
            and #3F		; Hyp.cls 1576
            or #40		; Hyp.cls 1577
            out (#99), a		; Hyp.cls 1578
            ret		; Hyp.cls 1579
@msx_vclrow:                        ; A = a screen row: all spaces. BC, DE, HL used [1580]
            ld e, a		; Hyp.cls 1581
            ld a, (v9_on)		; Hyp.cls 1582
            or a		; Hyp.cls 1583
            ld a, e		; Hyp.cls 1584
            jr z, asm_1_324_n_msx_vcr_v		; Hyp.cls 1585
            ld hl, var_hyp_sco            ; (the V9990: the ring's row cleared) [1586]
            add a, (hl)		; Hyp.cls 1587
            jp v9_clrow		; Hyp.cls 1588
asm_1_324_n_msx_vcr_v:		; Hyp.cls 1589
            call msx_vrow		; Hyp.cls 1590
            call msx_vwa		; Hyp.cls 1591
            ld b, 80		; Hyp.cls 1592
            ld a, ' '		; Hyp.cls 1593
asm_1_324_n_msx_vcr_lp:		; Hyp.cls 1594
            out (#98), a		; Hyp.cls 1595
            djnz asm_1_324_n_msx_vcr_lp		; Hyp.cls 1596
            ret		; Hyp.cls 1597
@msx_vclr:                          ; the whole name table spaces (sco, R#23 as they are) [1598]
            ld a, (v9_on)		; Hyp.cls 1599
            or a		; Hyp.cls 1600
            jp nz, v9_clrall        ; (the V9990: its ring) [1601]
            ld hl, 0		; Hyp.cls 1602
            call msx_vwa		; Hyp.cls 1603
            ld bc, 10               ; 2560: B 0 (256), C 10 [1604]
            ld a, ' '		; Hyp.cls 1605
asm_1_324_n_msx_vcl_lp:		; Hyp.cls 1606
            out (#98), a		; Hyp.cls 1607
            djnz asm_1_324_n_msx_vcl_lp		; Hyp.cls 1608
            dec c		; Hyp.cls 1609
            jr nz, asm_1_324_n_msx_vcl_lp		; Hyp.cls 1610
            ret		; Hyp.cls 1611
; msx_t300 - HL = the clock at 300 a second, as the CPC's (the kernel's, the services'): JIFFY
; (the frames) * 6 at 50 Hz, * 5 at 60 (R#9's PAL bit, as the BIOS keeps it), + a tick for each
; look within the frame (up to its last: never past the next frame's first). DE used
@msx_t300:		; Hyp.cls 1615
            ld hl, (#FC9E)		; Hyp.cls 1616
            ld de, (asm_1_324_n_msx_tj)		; Hyp.cls 1617
            ld (asm_1_324_n_msx_tj), hl		; Hyp.cls 1618
            or a		; Hyp.cls 1619
            sbc hl, de		; Hyp.cls 1620
            add hl, de		; Hyp.cls 1621
            ld a, 0		; Hyp.cls 1622
            jr nz, asm_1_324_n_msx_t3_new       ; (a new frame: its first tick) [1623]
            ld a, (asm_1_324_n_msx_ts)		; Hyp.cls 1624
            inc a		; Hyp.cls 1625
asm_1_324_n_msx_t3_new:		; Hyp.cls 1626
            ld e, l		; Hyp.cls 1627
            ld d, h		; Hyp.cls 1628
            add hl, hl		; Hyp.cls 1629
            add hl, hl		; Hyp.cls 1630
            add hl, de              ; * 5 [1631]
            ld e, a		; Hyp.cls 1632
            ld a, (#FFE8)		; Hyp.cls 1633
            and 2		; Hyp.cls 1634
            jr z, asm_1_324_n_msx_t3_60		; Hyp.cls 1635
            add hl, de              ; * 6 (50 Hz) [1636]
            ld a, e		; Hyp.cls 1637
            cp 6		; Hyp.cls 1638
            jr asm_1_324_n_msx_t3_sub		; Hyp.cls 1639
asm_1_324_n_msx_t3_60:		; Hyp.cls 1640
            ld a, e		; Hyp.cls 1641
            cp 5		; Hyp.cls 1642
asm_1_324_n_msx_t3_sub:		; Hyp.cls 1643
            jr c, asm_1_324_n_msx_t3_ok		; Hyp.cls 1644
            dec e                   ; (no further than the frame's last tick) [1645]
asm_1_324_n_msx_t3_ok:		; Hyp.cls 1646
            ld a, e		; Hyp.cls 1647
            ld (asm_1_324_n_msx_ts), a		; Hyp.cls 1648
            ld d, 0		; Hyp.cls 1649
            add hl, de              ; + the ticks seen within the frame [1650]
            ret		; Hyp.cls 1651
asm_1_324_n_msx_tj:     dw 0                    ; JIFFY when msx_t300 looked last [1652]
asm_1_324_n_msx_ts:     db 0                    ; the ticks given within that frame (0 - 5): each look moves the [1653]
                                    ; clock on one, so a slot asleep for a tick (the kernel's wk) runs
                                    ; again at its next pass, not a frame later
@msx_vr23:                          ; R#23 = sco * 8 [1656]
            ld a, (v9_on)		; Hyp.cls 1657
            or a		; Hyp.cls 1658
            ld a, (var_hyp_sco)		; Hyp.cls 1659
            jp nz, v9_top           ; (the V9990: its scroll) [1660]
            add a, a		; Hyp.cls 1661
            add a, a		; Hyp.cls 1662
            add a, a		; Hyp.cls 1663
            out (#99), a		; Hyp.cls 1664
            ld a, #80 + 23		; Hyp.cls 1665
            out (#99), a		; Hyp.cls 1666
            ret		; Hyp.cls 1667
    ENDIF		; Hyp.cls 1668
            ld hl, (asm_1_324_n_cn_ca)		; Hyp.cls 1669
            ld a, (hl)		; Hyp.cls 1670
            cpl		; Hyp.cls 1671
            ld (hl), a		; Hyp.cls 1672
            ld a, (var_hyp_ccu)		; Hyp.cls 1673
            xor 1		; Hyp.cls 1674
            ld (var_hyp_ccu), a		; Hyp.cls 1675
            ret		; Hyp.cls 1676
asm_1_324_n_cn_was:     db 0		; Hyp.cls 1677
asm_1_324_n_cn_ca:      dw 0		; Hyp.cls 1678
asm_1_324_n_cn_front:   db 0		; Hyp.cls 1679
asm_1_324_n_cn_c:       db 80                   ; the slot's columns, rows [1680]
asm_1_324_n_cn_r:       db 25		; Hyp.cls 1681
asm_1_324_n_cn_pv:      db 0                    ; cn_pp / cn_sp valid (0: the cursor moved) [1682]
asm_1_324_n_cn_pp:      dw 0                    ; the page byte for the next character [1683]
asm_1_324_n_cn_sp:      dw 0                    ; its screen address [1684]
asm_1_324_n_cn_left:    dw 0		; Hyp.cls 1685
asm_1_324_n_cn_ptr:     dw 0		; Hyp.cls 1686
            IF asm_1_324_n_CN_SB		; Hyp.cls 1687
asm_1_324_n_cn_pg:      dw 0                    ; the slot's page 3 setting (pg) [1688]
asm_1_324_n_cn_h1:      dw 0                    ; cn_hcp: from (its setting, address), to, 8-byte runs left [1689]
asm_1_324_n_cn_hs:      dw 0		; Hyp.cls 1690
asm_1_324_n_cn_h2:      dw 0		; Hyp.cls 1691
asm_1_324_n_cn_hd:      dw 0		; Hyp.cls 1692
asm_1_324_n_cn_hn:      db 0		; Hyp.cls 1693
            ENDIF		; Hyp.cls 1694
asm_1_324_n_cn_end:		; Hyp.cls 1695
			ret			; end of #asm

asm_1_1703_n:		; #asm, Hyp.cls line 1703 (normal)
    IFDEF NTC_MSXDOS		; Hyp.cls 1704
            ; MSX: straight into the name table, row, col on (msx_vrow: the scroll's top row)
            ld (var_hyp_hsp), sp		; Hyp.cls 1706
            ld sp, (ntc_csp)		; Hyp.cls 1707
            ld a, (var_hyp_say_n)		; Hyp.cls 1708
            or a		; Hyp.cls 1709
            jr z, asm_1_1703_n_sy_zdone		; Hyp.cls 1710
            ld b, a		; Hyp.cls 1711
            ld a, (var_hyp_say_row)		; Hyp.cls 1712
            call msx_vrow		; Hyp.cls 1713
            ld a, (var_hyp_say_col)		; Hyp.cls 1714
            ld e, a		; Hyp.cls 1715
            ld d, 0		; Hyp.cls 1716
            add hl, de		; Hyp.cls 1717
            ld a, (v9_on)		; Hyp.cls 1718
            or a		; Hyp.cls 1719
            jr nz, asm_1_1703_n_sy_v9		; Hyp.cls 1720
            call msx_vwa		; Hyp.cls 1721
            ld hl, (var_hyp_say_p)		; Hyp.cls 1722
            ld a, (var_hyp_say_col)		; Hyp.cls 1723
            ld c, a		; Hyp.cls 1724
asm_1_1703_n_sy_zlp:		; Hyp.cls 1725
            ld a, c		; Hyp.cls 1726
            cp 80		; Hyp.cls 1727
            jr nc, asm_1_1703_n_sy_zdone		; Hyp.cls 1728
            ld a, (hl)		; Hyp.cls 1729
            out (#98), a		; Hyp.cls 1730
            inc hl		; Hyp.cls 1731
            inc c		; Hyp.cls 1732
            djnz asm_1_1703_n_sy_zlp		; Hyp.cls 1733
asm_1_1703_n_sy_zdone:		; Hyp.cls 1734
            ld sp, (var_hyp_hsp)		; Hyp.cls 1735
            jp asm_1_1703_n_sy_end		; Hyp.cls 1736
asm_1_1703_n_sy_v9:                              ; the V9990: a cell at a time (H the ring's row, L the column) [1737]
            ex de, hl		; Hyp.cls 1738
            ld hl, (var_hyp_say_p)		; Hyp.cls 1739
asm_1_1703_n_sy_v9lp:		; Hyp.cls 1740
            ld a, e		; Hyp.cls 1741
            cp 80		; Hyp.cls 1742
            jr nc, asm_1_1703_n_sy_zdone		; Hyp.cls 1743
            ld a, (hl)		; Hyp.cls 1744
            inc hl		; Hyp.cls 1745
            push hl		; Hyp.cls 1746
            push de		; Hyp.cls 1747
            push bc		; Hyp.cls 1748
            ex de, hl		; Hyp.cls 1749
            call v9_cell		; Hyp.cls 1750
            pop bc		; Hyp.cls 1751
            pop de		; Hyp.cls 1752
            pop hl		; Hyp.cls 1753
            inc e		; Hyp.cls 1754
            djnz asm_1_1703_n_sy_v9lp		; Hyp.cls 1755
            jr asm_1_1703_n_sy_zdone		; Hyp.cls 1756
    ENDIF		; Hyp.cls 1757
            ld (var_hyp_hsp), sp		; Hyp.cls 1758
            ld sp, (ntc_csp)		; Hyp.cls 1759
            ld bc, (var_hyp_hps)          ; the hypervisor's page in the window: the font [1760]
            out (c), c		; Hyp.cls 1761
            ld hl, (var_hyp_sco)          ; the screen's start (TOP is shown in MODE 2: 80 columns) [1762]
            ld (asm_1_1703_n_sy_off), hl		; Hyp.cls 1763
            ld hl, (var_hyp_say_p)		; Hyp.cls 1764
            ld a, (var_hyp_say_n)		; Hyp.cls 1765
            ld b, a		; Hyp.cls 1766
            ld a, (var_hyp_say_col)		; Hyp.cls 1767
            ld d, a		; Hyp.cls 1768
            ld a, (var_hyp_say_row)		; Hyp.cls 1769
            ld e, a		; Hyp.cls 1770
            inc b		; Hyp.cls 1771
asm_1_1703_n_sy_lp:		; Hyp.cls 1772
            dec b		; Hyp.cls 1773
            jr z, asm_1_1703_n_sy_done		; Hyp.cls 1774
            ld a, d		; Hyp.cls 1775
            cp 80		; Hyp.cls 1776
            jr nc, asm_1_1703_n_sy_done		; Hyp.cls 1777
            ld a, (hl)		; Hyp.cls 1778
            inc hl		; Hyp.cls 1779
            push hl		; Hyp.cls 1780
            push bc		; Hyp.cls 1781
            push de		; Hyp.cls 1782
            sub 32                  ; the character's matrix [1783]
            cp 96		; Hyp.cls 1784
            jr c, asm_1_1703_n_sy_ok		; Hyp.cls 1785
            ld a, '?' - 32		; Hyp.cls 1786
asm_1_1703_n_sy_ok:		; Hyp.cls 1787
            ld l, a		; Hyp.cls 1788
            ld h, 0		; Hyp.cls 1789
            add hl, hl		; Hyp.cls 1790
            add hl, hl		; Hyp.cls 1791
            add hl, hl		; Hyp.cls 1792
            ld bc, #4000 + 4096  ; (the hypervisor's page in the window) [1793]
            add hl, bc		; Hyp.cls 1794
            push hl		; Hyp.cls 1795
            ld l, e                 ; its screen address: start + row * 80 + column, in 2K [1796]
            ld h, 0		; Hyp.cls 1797
            add hl, hl		; Hyp.cls 1798
            add hl, hl		; Hyp.cls 1799
            add hl, hl		; Hyp.cls 1800
            add hl, hl		; Hyp.cls 1801
            push hl		; Hyp.cls 1802
            add hl, hl		; Hyp.cls 1803
            add hl, hl		; Hyp.cls 1804
            pop bc		; Hyp.cls 1805
            add hl, bc		; Hyp.cls 1806
            ld c, d		; Hyp.cls 1807
            ld b, 0		; Hyp.cls 1808
            add hl, bc		; Hyp.cls 1809
            ld bc, (asm_1_1703_n_sy_off)		; Hyp.cls 1810
            add hl, bc		; Hyp.cls 1811
            ld a, h		; Hyp.cls 1812
            and #07		; Hyp.cls 1813
            or #C0		; Hyp.cls 1814
            ld h, a		; Hyp.cls 1815
            pop de		; Hyp.cls 1816
            ld b, 8		; Hyp.cls 1817
asm_1_1703_n_sy_ln:		; Hyp.cls 1818
            ld a, (de)		; Hyp.cls 1819
            ld (hl), a		; Hyp.cls 1820
            inc de		; Hyp.cls 1821
            ld a, h		; Hyp.cls 1822
            add a, 8		; Hyp.cls 1823
            ld h, a		; Hyp.cls 1824
            djnz asm_1_1703_n_sy_ln		; Hyp.cls 1825
            pop de		; Hyp.cls 1826
            pop bc		; Hyp.cls 1827
            pop hl		; Hyp.cls 1828
            inc d		; Hyp.cls 1829
            jr asm_1_1703_n_sy_lp		; Hyp.cls 1830
asm_1_1703_n_sy_done:		; Hyp.cls 1831
            ld bc, (ntc_rampt)		; Hyp.cls 1832
            out (c), c		; Hyp.cls 1833
            ld sp, (var_hyp_hsp)		; Hyp.cls 1834
            jr asm_1_1703_n_sy_end		; Hyp.cls 1835
asm_1_1703_n_sy_off:     dw 0		; Hyp.cls 1836
asm_1_1703_n_sy_end:		; Hyp.cls 1837
			ret			; end of #asm

asm_1_1851_n:		; #asm, Hyp.cls line 1851 (normal)
            ld (var_hyp_hsp), sp          ; (the real stack: SP is the thread) [1852]
            ld sp, (ntc_csp)		; Hyp.cls 1853
            xor a		; Hyp.cls 1854
            ld (var_hyp_ccu), a           ; (the screen cleared: no cursor on it) [1855]
            ld a, (var_hyp_scr_m)		; Hyp.cls 1856
            cp 6		; Hyp.cls 1857
            jr c, asm_1_1851_n_sm_ok		; Hyp.cls 1858
            xor a		; Hyp.cls 1859
asm_1_1851_n_sm_ok:		; Hyp.cls 1860
            ld l, a                 ; the mode's row of the table (6 bytes) [1861]
            add a, a		; Hyp.cls 1862
            add a, l		; Hyp.cls 1863
            add a, a		; Hyp.cls 1864
            ld e, a		; Hyp.cls 1865
            ld d, 0		; Hyp.cls 1866
            ld hl, asm_1_1851_n_sm_tab		; Hyp.cls 1867
    IFDEF NTC_MSXDOS		; Hyp.cls 1868
            ld hl, asm_1_1851_n_zxn_sm_tab       ; MSX: TEXT 2's modes (80 columns at most) [1869]
    ENDIF		; Hyp.cls 1870
            add hl, de		; Hyp.cls 1871
            ld a, (var_hyp_scr_k)		; Hyp.cls 1872
            or a		; Hyp.cls 1873
            jr z, asm_1_1851_n_sm_cols		; Hyp.cls 1874
            dec a		; Hyp.cls 1875
            jr z, asm_1_1851_n_sm_rows		; Hyp.cls 1876
            push hl                 ; 2: the screen [1877]
            ld e, (hl)              ; its columns [1878]
            ld d, 0		; Hyp.cls 1879
            ld (var_hyp_scc), de		; Hyp.cls 1880
            srl e		; Hyp.cls 1881
            ld (var_hyp_scw), de		; Hyp.cls 1882
            ld hl, 0		; Hyp.cls 1883
            ld (var_hyp_sco), hl		; Hyp.cls 1884
            ld (var_hyp_pon), hl          ; (no pointer on the cleared screen) [1885]
            pop hl		; Hyp.cls 1886
    IFNDEF NTC_MSXDOS		; Hyp.cls 1887
            inc hl		; Hyp.cls 1888
            inc hl                  ; R1, R2, R6, R7 [1889]
            di		; Hyp.cls 1890
            ld d, 1		; Hyp.cls 1891
            call asm_1_1851_n_sm_crtc		; Hyp.cls 1892
            ld d, 2		; Hyp.cls 1893
            call asm_1_1851_n_sm_crtc		; Hyp.cls 1894
            ld d, 6		; Hyp.cls 1895
            call asm_1_1851_n_sm_crtc		; Hyp.cls 1896
            ld d, 7		; Hyp.cls 1897
            call asm_1_1851_n_sm_crtc		; Hyp.cls 1898
            ld hl, asm_1_1851_n_sm_start         ; R12, R13: #C000 [1899]
            ld d, 12		; Hyp.cls 1900
            call asm_1_1851_n_sm_crtc		; Hyp.cls 1901
            ld d, 13		; Hyp.cls 1902
            call asm_1_1851_n_sm_crtc		; Hyp.cls 1903
            xor a                   ; cleared (written, not copied: the Library: ROM build may [1904]
            ld hl, #C000            ; have the keyword ROM over it for reads) [1905]
            ld c, #40		; Hyp.cls 1906
asm_1_1851_n_sm_cl:		; Hyp.cls 1907
            ld b, 0		; Hyp.cls 1908
asm_1_1851_n_sm_cl1:		; Hyp.cls 1909
            ld (hl), a		; Hyp.cls 1910
            inc hl		; Hyp.cls 1911
            djnz asm_1_1851_n_sm_cl1		; Hyp.cls 1912
            dec c		; Hyp.cls 1913
            jr nz, asm_1_1851_n_sm_cl		; Hyp.cls 1914
    ELSE                            ; MSX: no CRTC; the name table cleared, its top row 0 (R#23) [1915]
            ld a, (v9_on)           ; (the V9990: the text in the middle of its 512) [1916]
            or a		; Hyp.cls 1917
            ld a, (var_hyp_scc)		; Hyp.cls 1918
            call nz, v9_cols		; Hyp.cls 1919
            call msx_vclr		; Hyp.cls 1920
            call msx_vr23		; Hyp.cls 1921
    ENDIF		; Hyp.cls 1922
            ld hl, 0		; Hyp.cls 1923
            jr asm_1_1851_n_sm_res		; Hyp.cls 1924
asm_1_1851_n_sm_cols:		; Hyp.cls 1925
            ld a, (hl)              ; the console's: the screen's, less the status strip's 4 (S) [1926]
            inc hl		; Hyp.cls 1927
            sub (hl)		; Hyp.cls 1928
            jr asm_1_1851_n_sm_a		; Hyp.cls 1929
asm_1_1851_n_sm_rows:		; Hyp.cls 1930
            inc hl		; Hyp.cls 1931
            inc hl		; Hyp.cls 1932
            inc hl		; Hyp.cls 1933
            inc hl		; Hyp.cls 1934
            ld a, (hl)		; Hyp.cls 1935
asm_1_1851_n_sm_a:		; Hyp.cls 1936
            ld l, a		; Hyp.cls 1937
            ld h, 0		; Hyp.cls 1938
asm_1_1851_n_sm_res:		; Hyp.cls 1939
            ld (var_hyp_scr_scr), hl		; Hyp.cls 1940
            ld sp, (var_hyp_hsp)		; Hyp.cls 1941
            ret                     ; (on with the thread) [1942]
asm_1_1851_n_sm_crtc:                            ; CRTC register D = (HL), HL on [1943]
            ld bc, #BC00		; Hyp.cls 1944
            out (c), d		; Hyp.cls 1945
            ld b, #BD		; Hyp.cls 1946
            ld a, (hl)		; Hyp.cls 1947
            out (c), a		; Hyp.cls 1948
            inc hl		; Hyp.cls 1949
            ret		; Hyp.cls 1950
asm_1_1851_n_sm_start:   db #30, 0		; Hyp.cls 1951
; columns, the status strip's, R1 (words a row), R2 (horizontal sync), R6 (rows), R7 (vertical sync)
asm_1_1851_n_sm_tab:     db 80, 0, 40, 46, 25, 30		; Hyp.cls 1953
            db 84, 4, 42, 47, 24, 30		; Hyp.cls 1954
            db 88, 0, 44, 48, 23, 29		; Hyp.cls 1955
            db 96, 0, 48, 50, 21, 28		; Hyp.cls 1956
            db 64, 0, 32, 42, 32, 34		; Hyp.cls 1957
            db 84, 0, 42, 47, 24, 30		; Hyp.cls 1958
    IFDEF NTC_MSXDOS		; Hyp.cls 1959
; MSX: TEXT 2, 80 x 26 at most (msx_vrow). cols (the status strip's in them), the strip's, (R1 R2
; unused), rows, (R7 unused). The CPC's wider modes (88, 96 columns) are 80 here
asm_1_1851_n_zxn_sm_tab: db 80, 0, 0, 0, 25, 0   ; MODE 2  80 x 25 [1962]
            db 80, 4, 0, 0, 24, 0   ; MODE S  console 76 + 4 status, 24 rows [1963]
            db 80, 0, 0, 0, 23, 0   ; MODE W  (88 x 23 on the CPC) [1964]
            db 80, 0, 0, 0, 21, 0   ; MODE UW (96 x 21) [1965]
            db 64, 0, 0, 0, 26, 0   ; MODE P  64 x 26 (TEXT 2 shows 26 rows; the CPC's 64 x 32) [1966]
            db 80, 0, 0, 0, 24, 0   ; MODE F  (84 x 24) [1967]
    ENDIF		; Hyp.cls 1968
			ret			; end of #asm

asm_1_1977_n:		; #asm, Hyp.cls line 1977 (normal)
    IFNDEF NTC_MSXDOS		; Hyp.cls 1978
            ld (var_hyp_hsp), sp		; Hyp.cls 1979
            ld sp, (ntc_csp)		; Hyp.cls 1980
            ld a, (var_hyp_inks_p)		; Hyp.cls 1981
            or a		; Hyp.cls 1982
            jr nz, asm_1_1977_n_ik_p		; Hyp.cls 1983
            ld a, 2                 ; (blue + 1) [1984]
asm_1_1977_n_ik_p:       dec a		; Hyp.cls 1985
            ld b, a		; Hyp.cls 1986
            ld c, a		; Hyp.cls 1987
            xor a                   ; ink 0 [1988]
            call #BC32              ; SCR SET INK [1989]
            di		; Hyp.cls 1990
            ld a, (var_hyp_inks_q)		; Hyp.cls 1991
            or a		; Hyp.cls 1992
            jr nz, asm_1_1977_n_ik_q		; Hyp.cls 1993
            ld a, 25                ; (bright yellow + 1) [1994]
asm_1_1977_n_ik_q:       dec a		; Hyp.cls 1995
            ld b, a		; Hyp.cls 1996
            ld c, a		; Hyp.cls 1997
            ld a, 1                 ; ink 1 [1998]
            call #BC32		; Hyp.cls 1999
            di		; Hyp.cls 2000
            ld a, (var_hyp_inks_b)		; Hyp.cls 2001
            or a		; Hyp.cls 2002
            jr nz, asm_1_1977_n_ik_b		; Hyp.cls 2003
            ld a, 2		; Hyp.cls 2004
asm_1_1977_n_ik_b:       dec a		; Hyp.cls 2005
            ld b, a		; Hyp.cls 2006
            ld c, a		; Hyp.cls 2007
            call #BC38              ; SCR SET BORDER [2008]
            di		; Hyp.cls 2009
            ld sp, (var_hyp_hsp)		; Hyp.cls 2010
    ELSE		; Hyp.cls 2011
            ld a, (v9_on)           ; MSX: on the V9990 its palette 0 and 1 (the border is palette 0 [2012]
            or a                    ; there); TEXT 2: nothing [2013]
            jr z, asm_1_1977_n_ik_msx		; Hyp.cls 2014
            ld (var_hyp_hsp), sp		; Hyp.cls 2015
            ld sp, (ntc_csp)		; Hyp.cls 2016
            ld a, (var_hyp_inks_p)		; Hyp.cls 2017
            or a		; Hyp.cls 2018
            jr nz, asm_1_1977_n_ik_mp		; Hyp.cls 2019
            ld a, 2                 ; (blue + 1) [2020]
asm_1_1977_n_ik_mp:      dec a		; Hyp.cls 2021
            ld d, a		; Hyp.cls 2022
            ld a, (var_hyp_inks_q)		; Hyp.cls 2023
            or a		; Hyp.cls 2024
            jr nz, asm_1_1977_n_ik_mq		; Hyp.cls 2025
            ld a, 25                ; (bright yellow + 1) [2026]
asm_1_1977_n_ik_mq:      dec a		; Hyp.cls 2027
            ld e, a		; Hyp.cls 2028
            call v9_pal		; Hyp.cls 2029
            ld sp, (var_hyp_hsp)		; Hyp.cls 2030
asm_1_1977_n_ik_msx:		; Hyp.cls 2031
    ENDIF		; Hyp.cls 2032
			ret			; end of #asm

asm_1_2039_n:		; #asm, Hyp.cls line 2039 (normal)
    IFDEF NTC_MSXDOS		; Hyp.cls 2040
            ret                     ; ZX Next: no CPC firmware key-repeat (platform-specific) [2041]
    ELSE		; Hyp.cls 2042
            ld (var_hyp_hsp), sp		; Hyp.cls 2043
            ld sp, (ntc_csp)		; Hyp.cls 2044
            call #BB42              ; KM GET DELAY: H the start delay, L the repeat [2045]
            di		; Hyp.cls 2046
            ld a, h		; Hyp.cls 2047
            call asm_1_2039_n_kr_mul		; Hyp.cls 2048
            ld h, a		; Hyp.cls 2049
            ld a, l		; Hyp.cls 2050
            call asm_1_2039_n_kr_mul		; Hyp.cls 2051
            ld l, a		; Hyp.cls 2052
            call #BB3F              ; KM SET DELAY [2053]
            di		; Hyp.cls 2054
            ld sp, (var_hyp_hsp)		; Hyp.cls 2055
            jr asm_1_2039_n_kr_end		; Hyp.cls 2056
asm_1_2039_n_kr_mul:                             ; A = A x f, 255 at most (0: 256 to the firmware - kept) [2057]
            or a		; Hyp.cls 2058
            ret z		; Hyp.cls 2059
            push hl		; Hyp.cls 2060
            ld e, a		; Hyp.cls 2061
            ld d, 0		; Hyp.cls 2062
            ld hl, 0		; Hyp.cls 2063
            ld a, (var_hyp_keyrep_f)		; Hyp.cls 2064
            ld b, a		; Hyp.cls 2065
asm_1_2039_n_kr_lp:		; Hyp.cls 2066
            add hl, de		; Hyp.cls 2067
            djnz asm_1_2039_n_kr_lp		; Hyp.cls 2068
            ld a, h		; Hyp.cls 2069
            or a		; Hyp.cls 2070
            ld a, l		; Hyp.cls 2071
            pop hl		; Hyp.cls 2072
            ret z		; Hyp.cls 2073
            ld a, 255		; Hyp.cls 2074
            ret		; Hyp.cls 2075
asm_1_2039_n_kr_end:		; Hyp.cls 2076
    ENDIF		; Hyp.cls 2077
			ret			; end of #asm

asm_1_2107_n:		; #asm, Hyp.cls line 2107 (normal)
            ld (var_hyp_sps), sp		; Hyp.cls 2108
            ld sp, (ntc_csp)		; Hyp.cls 2109
    IFNDEF NTC_MSXDOS		; Hyp.cls 2110
            call #B903              ; KL U ROM DISABLE: the task's top 16K, not a ROM (Library: [2111]
    ELSE		; Hyp.cls 2112
            xor a                   ; zxn: no ROMs to disable [2113]
    ENDIF		; Hyp.cls 2114
            di                      ; ROM has the keyword ROM on), while it runs [2115]
            ld (var_hyp_rrom), a		; Hyp.cls 2116
            ld a, 6		; Hyp.cls 2117
            ld (var_hyp_slc), a		; Hyp.cls 2118
            ld a, 1                 ; from BASIC: it has taken the characters (Collected) [2119]
            ld (var_hyp_rclr), a		; Hyp.cls 2120
asm_1_2107_n_rn_again:		; Hyp.cls 2121
            push ix                 ; IX, IY and [2122]
            push iy		; Hyp.cls 2123
            db #08                  ; ex af, af': the alternate registers kept - the [2124]
            exx                     ; firmware's (BC' = its ROM / mode setting); a task [2125]
            push af                 ; may use them [2126]
            push bc		; Hyp.cls 2127
            push de		; Hyp.cls 2128
            push hl		; Hyp.cls 2129
            exx		; Hyp.cls 2130
            db #08		; Hyp.cls 2131
            ld hl, asm_1_2107_n_rn_back		; Hyp.cls 2132
            push hl                 ; where main RAM carries on [2133]
            ld (ntc_bk_sp), sp		; Hyp.cls 2134
            ld a, (var_hyp_rclr)		; Hyp.cls 2135
            ld e, a                 ; E = 1: the bank empties its characters out (BASIC has them) [2136]
            ld a, (var_hyp_ra)		; Hyp.cls 2137
            ld hl, (var_hyp_rhl)		; Hyp.cls 2138
            ld bc, (var_hyp_run_setting)		; Hyp.cls 2139
    IFDEF NTC_MSXDOS		; Hyp.cls 2140
            ; hyp -> task: the task's page 3 first (out (#FF): this code is in pages 0-2, the
            ; hypervisor's stack in page 3 is gone from here on - no push, no call), ra / rclr /
            ; rhl into the task's SWAP, then its sb_hin (HISW) maps pages 0-2 and lands it
            ld a, c		; Hyp.cls 2144
            or 7                                ; its page 3's setting (C2 + 5 = ordinal * 8 + 7) [2145]
            ld c, a		; Hyp.cls 2146
            call msx_mem_bank                   ; A = its segment [2147]
            out (#FF), a		; Hyp.cls 2148
            ld a, (var_hyp_rclr)		; Hyp.cls 2149
            ld (63185 + 2), a		; Hyp.cls 2150
            ld hl, (var_hyp_rhl)		; Hyp.cls 2151
            ld (63185 + 3), hl		; Hyp.cls 2152
            ld a, (var_hyp_ra)		; Hyp.cls 2153
            ld (63185 + 1), a		; Hyp.cls 2154
            jp 65488		; Hyp.cls 2155
; msx_recv: task -> hyp, from the bank's sb_hout (pages 0-2 already the hypervisor's, A and its
; carry in AF'): page 3 back, the hypervisor's SP, ret to rn_back. DE, HL, IX as the task left them
@msx_recv:		; Hyp.cls 2158
            ld a, (msx_tpa + 3)		; Hyp.cls 2159
            out (#FF), a		; Hyp.cls 2160
            db #08		; Hyp.cls 2161
            ld sp, (ntc_bk_sp)		; Hyp.cls 2162
            ret		; Hyp.cls 2163
@ntc_bk_sp: dw 0                                ; the hypervisor's SP while a task runs [2164]
    ELSE		; Hyp.cls 2165
            jp ntc_bk_out           ; out (c), c: the task's bank; its #0046 lands it [2166]
    ENDIF		; Hyp.cls 2167
asm_1_2107_n_rn_back:		; Hyp.cls 2168
            ld (var_hyp_rcnt), ix         ; the characters it collected (the stubs put them in IX) [2169]
            db #08                  ; ex af, af' [2170]
            exx		; Hyp.cls 2171
            pop hl                  ; the alternate registers back [2172]
            pop de		; Hyp.cls 2173
            pop bc		; Hyp.cls 2174
            pop af		; Hyp.cls 2175
            exx		; Hyp.cls 2176
            db #08		; Hyp.cls 2177
            pop iy		; Hyp.cls 2178
            pop ix		; Hyp.cls 2179
            push af                 ; carry: a BDOS call (A = C, DE = DE) [2180]
            push bc		; Hyp.cls 2181
            ld bc, (ntc_rampt)      ; the window's page back [2182]
    IFDEF NTC_MSXDOS		; Hyp.cls 2183
            call msx_win		; Hyp.cls 2184
    ELSE		; Hyp.cls 2185
            out (c), c		; Hyp.cls 2186
    ENDIF		; Hyp.cls 2187
            pop bc		; Hyp.cls 2188
            pop af		; Hyp.cls 2189
            jr c, asm_1_2107_n_rn_far		; Hyp.cls 2190
            rst #38                 ; an interrupt stopped the task: the firmware's handler [2191]
            di		; Hyp.cls 2192
            ld hl, var_hyp_slc            ; a time slice is SLICE interrupts: until it is used up the [2193]
            dec (hl)                ; task carries on straight away (no trip through BASIC) [2194]
            jr z, asm_1_2107_n_rn_int		; Hyp.cls 2195
            ld a, (ntc_isldue)      ; ... unless an interrupt class (the system keys) is due [2196]
            or a		; Hyp.cls 2197
            jr nz, asm_1_2107_n_rn_int		; Hyp.cls 2198
            xor a                   ; its characters stay in its bank (and the count goes on) [2199]
            ld (var_hyp_rclr), a		; Hyp.cls 2200
            jp asm_1_2107_n_rn_again		; Hyp.cls 2201
asm_1_2107_n_rn_int:		; Hyp.cls 2202
            ld hl, 0		; Hyp.cls 2203
            jr asm_1_2107_n_rn_end		; Hyp.cls 2204
asm_1_2107_n_rn_far:		; Hyp.cls 2205
            ld (var_hyp_rfn), a		; Hyp.cls 2206
            ld (var_hyp_rde), de		; Hyp.cls 2207
            ld hl, 1		; Hyp.cls 2208
asm_1_2107_n_rn_end:		; Hyp.cls 2209
            ld (var_hyp_run_run), hl		; Hyp.cls 2210
            ld a, (var_hyp_rrom)		; Hyp.cls 2211
    IFNDEF NTC_MSXDOS		; Hyp.cls 2212
            call #B90C              ; KL ROM RESTORE [2213]
    ENDIF		; Hyp.cls 2214
            di		; Hyp.cls 2215
            ld sp, (var_hyp_sps)		; Hyp.cls 2216

			ret			; end of #asm

asm_1_2224_n:		; #asm, Hyp.cls line 2224 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 2225
            ld sp, (ntc_csp)		; Hyp.cls 2226
            call msx_t300		; Hyp.cls 2227
            ld (var_hyp_t300_t300), hl		; Hyp.cls 2228
            ld sp, (var_hyp_hsp)		; Hyp.cls 2229
			ret			; end of #asm

fn_hyp_seg:		; function seg (asm keyword), Hyp.cls line 2236
            pop hl		; Hyp.cls 2237
            ld c, (hl)		; Hyp.cls 2238
            inc hl		; Hyp.cls 2239
            ld b, (hl)		; Hyp.cls 2240
            ld a, b		; Hyp.cls 2241
            or a		; Hyp.cls 2242
            jr nz, fn_hyp_seg_sg_bank		; Hyp.cls 2243
            ld a, c		; Hyp.cls 2244
            cp 4		; Hyp.cls 2245
            jr nc, fn_hyp_seg_sg_bank		; Hyp.cls 2246
            ld e, a		; Hyp.cls 2247
            ld d, 0		; Hyp.cls 2248
            ld hl, msx_tpa		; Hyp.cls 2249
            add hl, de		; Hyp.cls 2250
            ld a, (hl)		; Hyp.cls 2251
            jr fn_hyp_seg_sg_e		; Hyp.cls 2252
fn_hyp_seg_sg_bank:		; Hyp.cls 2253
            ld (var_hyp_hsp), sp          ; (the real stack for the call: SP is the thread) [2254]
            ld sp, (ntc_csp)		; Hyp.cls 2255
            call msx_mem_bank		; Hyp.cls 2256
            ld sp, (var_hyp_hsp)		; Hyp.cls 2257
fn_hyp_seg_sg_e:		; Hyp.cls 2258
            pop hl		; Hyp.cls 2259
            ld (hl), a		; Hyp.cls 2260
            inc hl		; Hyp.cls 2261
            ld (hl), 0		; Hyp.cls 2262
            ret		; Hyp.cls 2263
			ret			; end of #asm

fn_hyp_info:		; function info (asm keyword), Hyp.cls line 2273
            pop hl		; Hyp.cls 2274
            ld a, (hl)		; Hyp.cls 2275
            ld hl, fn_hyp_info_hi_p0		; Hyp.cls 2276
            or a		; Hyp.cls 2277
            jr z, fn_hyp_info_in_e		; Hyp.cls 2278
            ld hl, fn_hyp_info_hi_p0e - fn_hyp_info_hi_p0		; Hyp.cls 2279
            dec a		; Hyp.cls 2280
            jr z, fn_hyp_info_in_e		; Hyp.cls 2281
            ld hl, fn_hyp_info_sb_img		; Hyp.cls 2282
            dec a		; Hyp.cls 2283
            jr z, fn_hyp_info_in_e		; Hyp.cls 2284
            ld hl, fn_hyp_info_sb_end - fn_hyp_info_sb_start		; Hyp.cls 2285
            dec a		; Hyp.cls 2286
            jr z, fn_hyp_info_in_e		; Hyp.cls 2287
            ld hl, fn_hyp_info_sb_init		; Hyp.cls 2288
    IFDEF NTC_MSXDOS		; Hyp.cls 2289
            dec a		; Hyp.cls 2290
            jr z, fn_hyp_info_in_e		; Hyp.cls 2291
            ld hl, fn_hyp_info_hi_sw                        ; 5: the switch-back receiver's source (window image) [2292]
            dec a		; Hyp.cls 2293
            jr z, fn_hyp_info_in_e		; Hyp.cls 2294
            ld hl, fn_hyp_info_hi_swe - fn_hyp_info_hi_sw               ; 6: its length (copied below #FFFE: HISW) [2295]
    ENDIF		; Hyp.cls 2296
            dec a		; Hyp.cls 2297
            jr z, fn_hyp_info_in_e		; Hyp.cls 2298
            ld hl, fn_hyp_info_sb_rest                      ; 7: an interrupt frame's resume point (SlotFrame) [2299]
            dec a		; Hyp.cls 2300
            jr z, fn_hyp_info_in_e		; Hyp.cls 2301
            ld hl, fn_hyp_info_sb_far                       ; 8: a call frame's [2302]
fn_hyp_info_in_e:		; Hyp.cls 2303
            ex de, hl		; Hyp.cls 2304
            pop hl		; Hyp.cls 2305
            ld (hl), e		; Hyp.cls 2306
            inc hl		; Hyp.cls 2307
            ld (hl), d		; Hyp.cls 2308
            ret		; Hyp.cls 2309

			ret			; end of #asm

asm_1_3871_n:		; #asm, Hyp.cls line 3871 (normal)
    IFDEF NTC_MSXDOS		; Hyp.cls 3872
            ld a, (var_hyp_vdu_on)            ; MSX: Vdu 1 - the DOS's screen back (the BIOS's INITXT through [3873]
            or a                    ; CALSLT, R#23 0 first: the BIOS doesn't know of the scroll); [3874]
            jr z, asm_1_3871_n_vd_msx            ; Vdu 0 - nothing (CyborgOS's screen is set at the start) [3875]
            ld (var_hyp_hsp), sp		; Hyp.cls 3876
            ld sp, (ntc_csp)		; Hyp.cls 3877
            ld a, (v9_on)           ; (the V9990's picture off) [3878]
            or a		; Hyp.cls 3879
            call nz, v9_off		; Hyp.cls 3880
            push ix		; Hyp.cls 3881
            push iy		; Hyp.cls 3882
            xor a		; Hyp.cls 3883
            out (#99), a		; Hyp.cls 3884
            ld a, #80 + 23		; Hyp.cls 3885
            out (#99), a		; Hyp.cls 3886
            ld a, (#FCC1)           ; EXPTBL: the main ROM's slot [3887]
            ld iyh, a		; Hyp.cls 3888
            ld ix, #006C            ; INITXT [3889]
            call #001C              ; CALSLT [3890]
            di		; Hyp.cls 3891
            ld bc, #7FC0            ; the program's own page 1 in the window again (MSX-DOS 2 frees [3892]
            call msx_win            ; the segments it gave at the end: none of them left in a page) [3893]
            pop iy		; Hyp.cls 3894
            pop ix		; Hyp.cls 3895
            ld sp, (var_hyp_hsp)		; Hyp.cls 3896
asm_1_3871_n_vd_msx:		; Hyp.cls 3897
    ELSE		; Hyp.cls 3898
            ld (var_hyp_hsp), sp		; Hyp.cls 3899
            ld sp, (ntc_csp)		; Hyp.cls 3900
            ld a, (var_hyp_vdu_on)		; Hyp.cls 3901
            or a		; Hyp.cls 3902
            jr z, asm_1_3871_n_vd_off		; Hyp.cls 3903
            call #BB54              ; TXT VDU ENABLE [3904]
            jr asm_1_3871_n_vd_done		; Hyp.cls 3905
asm_1_3871_n_vd_off:		; Hyp.cls 3906
            call #BB57              ; TXT VDU DISABLE [3907]
asm_1_3871_n_vd_done:		; Hyp.cls 3908
            di		; Hyp.cls 3909
            ld sp, (var_hyp_hsp)		; Hyp.cls 3910
    ENDIF		; Hyp.cls 3911
			ret			; end of #asm

asm_1_3931_n:		; #asm, Hyp.cls line 3931 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 3932
            ld sp, (ntc_csp)		; Hyp.cls 3933
            ld (asm_1_3931_n_fl_ix), ix		; Hyp.cls 3934
            ld (asm_1_3931_n_fl_iy), iy		; Hyp.cls 3935
            ld a, 255		; Hyp.cls 3936
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 3937
            ld a, (var_hyp_filecall_slot)		; Hyp.cls 3938
            ld (asm_1_3931_n_fl_slot), a		; Hyp.cls 3939
            ld a, (var_hyp_filecall_f)		; Hyp.cls 3940
            cp 99		; Hyp.cls 3941
            jp z, asm_1_3931_n_fl_inst		; Hyp.cls 3942
            IF NTC_ROMLIB = 0		; Hyp.cls 3943
; the RAM discs' driver (RAMDISC.CYB's, in a page of its own at #4000) sees the call first:
; carry - it was one of its drives' (HL the answer), else on to the disc ROM. It gets IX = the
; call (f, fcb, slot, setting, dma, drive, buf; 100-105: drive = the hypervisor's drive), at
; #4003 a jump to fl_dx (its copies: it runs in the window, so can't switch it itself), at
; #4006 its page's RAM setting
            ASSERT var_hyp_filecall_buf - var_hyp_filecall_f = 12, "FileCall's parameters, one after another"		; Hyp.cls 3949
            ld a, (var_hyp_drs + 1)		; Hyp.cls 3950
            or a		; Hyp.cls 3951
            jr z, asm_1_3931_n_fl_nodrv		; Hyp.cls 3952
            di		; Hyp.cls 3953
            ld a, (var_hyp_filecall_f)		; Hyp.cls 3954
            cp 100		; Hyp.cls 3955
            jr c, asm_1_3931_n_fl_dr_go		; Hyp.cls 3956
            cp 106		; Hyp.cls 3957
            jr nc, asm_1_3931_n_fl_dr_go		; Hyp.cls 3958
            ld hl, (var_hyp_hdr)		; Hyp.cls 3959
            ld (var_hyp_filecall_drive), hl		; Hyp.cls 3960
asm_1_3931_n_fl_dr_go:		; Hyp.cls 3961
            ld bc, (var_hyp_drs)		; Hyp.cls 3962
    IFDEF NTC_MSXDOS		; Hyp.cls 3963
            call msx_win		; Hyp.cls 3964
    ELSE		; Hyp.cls 3965
            out (c), c		; Hyp.cls 3966
    ENDIF		; Hyp.cls 3967
            ld hl, asm_1_3931_n_fl_dx		; Hyp.cls 3968
            ld (#4004), hl		; Hyp.cls 3969
            ld hl, (var_hyp_drs)		; Hyp.cls 3970
            ld (#4006), hl		; Hyp.cls 3971
            ld ix, var_hyp_filecall_f		; Hyp.cls 3972
            call #4000		; Hyp.cls 3973
            jr nc, asm_1_3931_n_fl_nodrv		; Hyp.cls 3974
            ld (asm_1_3931_n_fl_res16), hl		; Hyp.cls 3975
            ld a, 1		; Hyp.cls 3976
            ld (asm_1_3931_n_fl_r16), a		; Hyp.cls 3977
            jp asm_1_3931_n_fl_done		; Hyp.cls 3978
; fl_dx - A bytes (1-128) from HL to DE through dxb: IX = HL's RAM setting, IY = DE's (0:
; main RAM, no switch); the driver's page back in the window after. HL, DE on past them
asm_1_3931_n_fl_dx:		; Hyp.cls 3981
            ld (asm_1_3931_n_fl_dxn), a		; Hyp.cls 3982
            push de		; Hyp.cls 3983
            ld de, (var_hyp_dxb)		; Hyp.cls 3984
            push ix		; Hyp.cls 3985
            pop bc		; Hyp.cls 3986
            inc b		; Hyp.cls 3987
            dec b		; Hyp.cls 3988
            jr z, asm_1_3931_n_fl_dx1		; Hyp.cls 3989
    IFDEF NTC_MSXDOS		; Hyp.cls 3990
            call msx_win		; Hyp.cls 3991
    ELSE		; Hyp.cls 3992
            out (c), c		; Hyp.cls 3993
    ENDIF		; Hyp.cls 3994
asm_1_3931_n_fl_dx1:		; Hyp.cls 3995
            ld c, a		; Hyp.cls 3996
            ld b, 0		; Hyp.cls 3997
            ldir		; Hyp.cls 3998
            pop de		; Hyp.cls 3999
            push hl		; Hyp.cls 4000
            push iy		; Hyp.cls 4001
            pop bc		; Hyp.cls 4002
            inc b		; Hyp.cls 4003
            dec b		; Hyp.cls 4004
            jr z, asm_1_3931_n_fl_dx2		; Hyp.cls 4005
    IFDEF NTC_MSXDOS		; Hyp.cls 4006
            call msx_win		; Hyp.cls 4007
    ELSE		; Hyp.cls 4008
            out (c), c		; Hyp.cls 4009
    ENDIF		; Hyp.cls 4010
asm_1_3931_n_fl_dx2:		; Hyp.cls 4011
            ld hl, (var_hyp_dxb)		; Hyp.cls 4012
            ld a, (asm_1_3931_n_fl_dxn)		; Hyp.cls 4013
            ld c, a		; Hyp.cls 4014
            ld b, 0		; Hyp.cls 4015
            ldir		; Hyp.cls 4016
            pop hl		; Hyp.cls 4017
            ld bc, (var_hyp_drs)		; Hyp.cls 4018
    IFDEF NTC_MSXDOS		; Hyp.cls 4019
            call msx_win		; Hyp.cls 4020
    ELSE		; Hyp.cls 4021
            out (c), c		; Hyp.cls 4022
    ENDIF		; Hyp.cls 4023
            ret		; Hyp.cls 4024
asm_1_3931_n_fl_dxn:     db 0		; Hyp.cls 4025
asm_1_3931_n_fl_nodrv:		; Hyp.cls 4026
            ENDIF		; Hyp.cls 4027
            di		; Hyp.cls 4028
            ld bc, (var_hyp_hps)          ; the rest runs in the hypervisor's page (window data from [4029]
    IFDEF NTC_MSXDOS		; Hyp.cls 4030
            call msx_win  ; #5300: fp_go) [4031]
    ELSE		; Hyp.cls 4032
            out (c), c  ; #5300: fp_go) [4033]
    ENDIF		; Hyp.cls 4034
            call asm_1_3931_n_fp_go		; Hyp.cls 4035
            jp asm_1_3931_n_fl_done		; Hyp.cls 4036
; 99: the window data (#5300 to fp_end: the bank image, the page code) copied from main RAM's
; own #4000-#7FFF (where the file put it) into the hypervisor's page, through buf; once, at the
; start, before anything else uses main RAM's #4000-#7FFF
asm_1_3931_n_fl_inst:		; Hyp.cls 4040
    IFDEF NTC_MSXDOS		; Hyp.cls 4041
            ld hl, #4000            ; (zxn: the SD card's code is there) [4042]
    ELSE		; Hyp.cls 4043
            ld hl, #5300		; Hyp.cls 4044
    ENDIF		; Hyp.cls 4045
asm_1_3931_n_fl_in_lp:		; Hyp.cls 4046
            push hl		; Hyp.cls 4047
            ld bc, #7FC0            ; main RAM's own (zxn: bank 9 = the hypervisor's own pages 18, 19, holding the loaded image) [4048]
    IFDEF NTC_MSXDOS		; Hyp.cls 4049
            call asm_1_3931_n_fl_zxn_map		; Hyp.cls 4050
    ELSE		; Hyp.cls 4051
            out (c), c		; Hyp.cls 4052
    ENDIF		; Hyp.cls 4053
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4054
            ld bc, 128		; Hyp.cls 4055
            ldir		; Hyp.cls 4056
            ld bc, (var_hyp_hps)		; Hyp.cls 4057
    IFDEF NTC_MSXDOS		; Hyp.cls 4058
            call asm_1_3931_n_fl_zxn_map		; Hyp.cls 4059
    ELSE		; Hyp.cls 4060
            out (c), c		; Hyp.cls 4061
    ENDIF		; Hyp.cls 4062
            pop de		; Hyp.cls 4063
            push de		; Hyp.cls 4064
            ld hl, (var_hyp_filecall_buf)		; Hyp.cls 4065
            ld bc, 128		; Hyp.cls 4066
            ldir		; Hyp.cls 4067
            pop hl		; Hyp.cls 4068
            ld bc, 128		; Hyp.cls 4069
            add hl, bc		; Hyp.cls 4070
            ld de, asm_1_3931_n_fp_end		; Hyp.cls 4071
            or a		; Hyp.cls 4072
            sbc hl, de		; Hyp.cls 4073
            add hl, de		; Hyp.cls 4074
            jr c, asm_1_3931_n_fl_in_lp		; Hyp.cls 4075
            xor a		; Hyp.cls 4076
            ld (asm_1_3931_n_fl_res), a		; Hyp.cls 4077
    IFDEF NTC_MSXDOS		; Hyp.cls 4078
            ld hl, var_hyp_filecall_f              ; (the SD card: its drive set up, with where these are; then fl_done) [4079]
            ld de, var_hyp_fin		; Hyp.cls 4080
            ld bc, var_hyp_fout		; Hyp.cls 4081
            jp sd_h_init		; Hyp.cls 4082
    ELSE		; Hyp.cls 4083
            jp asm_1_3931_n_fl_done		; Hyp.cls 4084
    ENDIF		; Hyp.cls 4085
    IFDEF NTC_MSXDOS		; Hyp.cls 4086
; fl_zxn_map - BC = a RAM setting -> its 16K bank into the window (slots 2, 3) via the MMU
; (msx_win), noted in ntc_rampt as the Memory class's mem_se_out notes its. Keeps every register
asm_1_3931_n_fl_zxn_map:		; Hyp.cls 4089
            ld (ntc_rampt), bc		; Hyp.cls 4090
            jp msx_win		; Hyp.cls 4091
    ENDIF		; Hyp.cls 4092
; ---- what the page code can't do itself (it runs in the window): switch the window to a slot's
; page and back. Each puts the hypervisor's page back in the window
asm_1_3931_n_fl_sel:                             ; the slot's page holding HL in the window: HL = there [4095]
            push de		; Hyp.cls 4096
            ld a, h		; Hyp.cls 4097
            rlca		; Hyp.cls 4098
            rlca		; Hyp.cls 4099
            and 3		; Hyp.cls 4100
            add a, 4		; Hyp.cls 4101
            ld e, a		; Hyp.cls 4102
            ld bc, (var_hyp_filecall_setting)		; Hyp.cls 4103
            ld a, c		; Hyp.cls 4104
            and #F8		; Hyp.cls 4105
            or e		; Hyp.cls 4106
            ld c, a		; Hyp.cls 4107
    IFDEF NTC_MSXDOS		; Hyp.cls 4108
            call msx_win		; Hyp.cls 4109
    ELSE		; Hyp.cls 4110
            out (c), c		; Hyp.cls 4111
    ENDIF		; Hyp.cls 4112
            ld a, h		; Hyp.cls 4113
            and #3F		; Hyp.cls 4114
            or #40		; Hyp.cls 4115
            ld h, a		; Hyp.cls 4116
            pop de		; Hyp.cls 4117
            ret		; Hyp.cls 4118
asm_1_3931_n_fl_peek:                            ; A = the slot's byte at HL (BC, DE, HL kept) [4119]
            push bc		; Hyp.cls 4120
            push hl		; Hyp.cls 4121
            call asm_1_3931_n_fl_sel		; Hyp.cls 4122
            ld a, (hl)		; Hyp.cls 4123
asm_1_3931_n_fl_pk_back:		; Hyp.cls 4124
            ld bc, (var_hyp_hps)		; Hyp.cls 4125
    IFDEF NTC_MSXDOS		; Hyp.cls 4126
            call msx_win		; Hyp.cls 4127
    ELSE		; Hyp.cls 4128
            out (c), c		; Hyp.cls 4129
    ENDIF		; Hyp.cls 4130
            pop hl		; Hyp.cls 4131
            pop bc		; Hyp.cls 4132
            ret		; Hyp.cls 4133
asm_1_3931_n_fl_poke:                            ; the slot's byte at HL = A (BC, DE, HL kept) [4134]
            push bc		; Hyp.cls 4135
            push hl		; Hyp.cls 4136
            push af		; Hyp.cls 4137
            call asm_1_3931_n_fl_sel		; Hyp.cls 4138
            pop af		; Hyp.cls 4139
            ld (hl), a		; Hyp.cls 4140
            jr asm_1_3931_n_fl_pk_back		; Hyp.cls 4141
asm_1_3931_n_fl_toslot:                          ; BC bytes from DE (main RAM) to the slot's HL (all in one of [4142]
            push bc                 ; its pages: fl_fits) [4143]
            call asm_1_3931_n_fl_sel		; Hyp.cls 4144
            pop bc		; Hyp.cls 4145
            ex de, hl		; Hyp.cls 4146
            ldir		; Hyp.cls 4147
            jr asm_1_3931_n_fl_blk_back		; Hyp.cls 4148
asm_1_3931_n_fl_fromslot:                        ; BC bytes from the slot's HL (in one page) to DE (main RAM) [4149]
            push bc		; Hyp.cls 4150
            call asm_1_3931_n_fl_sel		; Hyp.cls 4151
            pop bc		; Hyp.cls 4152
            ldir		; Hyp.cls 4153
asm_1_3931_n_fl_blk_back:		; Hyp.cls 4154
            ld bc, (var_hyp_hps)		; Hyp.cls 4155
    IFDEF NTC_MSXDOS		; Hyp.cls 4156
            call msx_win		; Hyp.cls 4157
    ELSE		; Hyp.cls 4158
            out (c), c		; Hyp.cls 4159
    ENDIF		; Hyp.cls 4160
            ret		; Hyp.cls 4161
asm_1_3931_n_fl_done:		; Hyp.cls 4162
            di		; Hyp.cls 4163
            ld bc, (ntc_rampt)      ; the page that was in the window back [4164]
    IFDEF NTC_MSXDOS		; Hyp.cls 4165
            call msx_win		; Hyp.cls 4166
    ELSE		; Hyp.cls 4167
            out (c), c		; Hyp.cls 4168
    ENDIF		; Hyp.cls 4169
            ld a, (asm_1_3931_n_fl_res)		; Hyp.cls 4170
            ld l, a		; Hyp.cls 4171
            ld h, 0		; Hyp.cls 4172
            ld a, (asm_1_3931_n_fl_r16)		; Hyp.cls 4173
            or a		; Hyp.cls 4174
            jr z, asm_1_3931_n_fl_d8		; Hyp.cls 4175
            ld hl, (asm_1_3931_n_fl_res16)		; Hyp.cls 4176
            xor a		; Hyp.cls 4177
            ld (asm_1_3931_n_fl_r16), a		; Hyp.cls 4178
asm_1_3931_n_fl_d8:		; Hyp.cls 4179
            ld (var_hyp_filecall_filecall), hl		; Hyp.cls 4180
            ld ix, (asm_1_3931_n_fl_ix)		; Hyp.cls 4181
            ld iy, (asm_1_3931_n_fl_iy)		; Hyp.cls 4182
            ld sp, (var_hyp_hsp)		; Hyp.cls 4183
            jp asm_1_3931_n_fl_exit		; Hyp.cls 4184
asm_1_3931_n_fl_ix:      dw 0		; Hyp.cls 4185
asm_1_3931_n_fl_iy:      dw 0		; Hyp.cls 4186
asm_1_3931_n_fl_res:     db 0		; Hyp.cls 4187
asm_1_3931_n_fl_r16:     db 0                    ; 1: the result is fl_res16 [4188]
asm_1_3931_n_fl_res16:   dw 0		; Hyp.cls 4189
asm_1_3931_n_fl_slot:    db 0		; Hyp.cls 4190
; (main RAM: the page code calls them - no room left in the page)
asm_1_3931_n_fl_isin:                            ; Z: the file being read is this slot's, this FCB [4192]
            ld a, (var_hyp_fin)		; Hyp.cls 4193
            ld hl, asm_1_3931_n_fl_infcb		; Hyp.cls 4194
            jr asm_1_3931_n_fl_is		; Hyp.cls 4195
asm_1_3931_n_fl_isout:		; Hyp.cls 4196
            ld a, (var_hyp_fout)		; Hyp.cls 4197
            ld hl, asm_1_3931_n_fl_outfcb		; Hyp.cls 4198
asm_1_3931_n_fl_is:                              ; (its FCB: the one it was opened with - or, the first [4199]
            ld b, a                 ; call after with another, that one: a program's own copy [4200]
            ld a, (asm_1_3931_n_fl_slot)         ; of it, BBC BASIC's channels) [4201]
            cp b		; Hyp.cls 4202
            ret nz		; Hyp.cls 4203
            ld e, (hl)		; Hyp.cls 4204
            inc hl		; Hyp.cls 4205
            ld d, (hl)		; Hyp.cls 4206
            inc hl		; Hyp.cls 4207
            push hl		; Hyp.cls 4208
            call asm_1_3931_n_fl_cmpf		; Hyp.cls 4209
            pop de		; Hyp.cls 4210
            ret z		; Hyp.cls 4211
            ld a, (de)              ; (the open's FCB still: this one from now on - unless it [4212]
            xor 1                   ; is the other file's: a program reading the record it [4213]
            ret nz                  ; writes, through that file's FCB) [4214]
            push de		; Hyp.cls 4215
            ld a, (var_hyp_fin)		; Hyp.cls 4216
            ld de, (asm_1_3931_n_fl_infcb)		; Hyp.cls 4217
            call asm_1_3931_n_fl_oth		; Hyp.cls 4218
            jr z, asm_1_3931_n_fl_is_no		; Hyp.cls 4219
            ld a, (var_hyp_fout)		; Hyp.cls 4220
            ld de, (asm_1_3931_n_fl_outfcb)		; Hyp.cls 4221
            call asm_1_3931_n_fl_oth		; Hyp.cls 4222
asm_1_3931_n_fl_is_no:		; Hyp.cls 4223
            pop de		; Hyp.cls 4224
            jr nz, asm_1_3931_n_fl_is_re		; Hyp.cls 4225
            inc a                   ; (NZ: not this one) [4226]
            ret		; Hyp.cls 4227
asm_1_3931_n_fl_is_re:		; Hyp.cls 4228
            xor a		; Hyp.cls 4229
            ld (de), a		; Hyp.cls 4230
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4231
            ex de, hl		; Hyp.cls 4232
            dec hl		; Hyp.cls 4233
            ld (hl), d		; Hyp.cls 4234
            dec hl		; Hyp.cls 4235
            ld (hl), e		; Hyp.cls 4236
            ret		; Hyp.cls 4237
asm_1_3931_n_fl_oth:                             ; Z: the slot's file (A: fin / fout), its FCB DE the call's [4238]
            ld b, a		; Hyp.cls 4239
            ld a, (asm_1_3931_n_fl_slot)		; Hyp.cls 4240
            cp b		; Hyp.cls 4241
            ret nz		; Hyp.cls 4242
asm_1_3931_n_fl_cmpf:                            ; Z: the call's FCB is DE [4243]
            ld hl, (var_hyp_filecall_fcb)		; Hyp.cls 4244
            or a		; Hyp.cls 4245
            sbc hl, de		; Hyp.cls 4246
            ret		; Hyp.cls 4247
    IFDEF NTC_MSXDOS		; Hyp.cls 4248
; ---- zxn: the boot archive is the drive here - the NEX's data pages (Option SaveNex in Main.bas,
; made by tools/nexarc/nexarc.py): block 0 the directory ("CARC", the entries as a word at 4, then
; from 16 an entry of 16 bytes each: the name 8 + 3, the length 3 bytes, the first record 2 bytes -
; 128 byte records from the archive's start), then the files. Read only, as the CPC's CAS IN:
; a file opened by name, read a record at a time. A record's page is mapped into slot 6 (#C000-
; #DFFF: page 10 there otherwise, nothing of the hypervisor's) while it is copied. In main RAM (not
; the window data: the page code calls it here - room below #6000 there)
asm_1_3931_n_fl_aopen:   db 0                    ; 1: a file is open [4256]
asm_1_3931_n_fl_arec:    dw 0                    ; its record being read (from the archive's start) [4257]
asm_1_3931_n_fl_aoff:    db 0                    ; where in that record the next byte is (0-127) [4258]
asm_1_3931_n_fl_aleft:   dw 0                    ; bytes left in it (65535 at most: a file is read to its end) [4259]
asm_1_3931_n_fl_aname:   ds 11                   ; the name looked for, 8 + 3 (spaces, capitals) [4260]
; fl_arc_pg - HL = a record number: its page into slot 6, HL = the record's address there (#C000-
; #DF80). Keeps BC, DE
asm_1_3931_n_fl_arc_pg:                          ; MSX: no boot archive - an empty directory (no entries) [4263]
            ld hl, asm_1_3931_n_fl_arc_none		; Hyp.cls 4264
            ret		; Hyp.cls 4265
asm_1_3931_n_fl_arc_none: ds 8		; Hyp.cls 4266
asm_1_3931_n_fl_arc_off:		; Hyp.cls 4267
            ret		; Hyp.cls 4268
; fl_arc_nm - fl_aname = fl_name_s's NAME.EXT as 8 + 3 (a drive "X:" in front skipped; no paths)
asm_1_3931_n_fl_arc_nm:		; Hyp.cls 4270
            ld hl, asm_1_3931_n_fl_aname		; Hyp.cls 4271
            ld b, 11		; Hyp.cls 4272
asm_1_3931_n_fl_an_sp:		; Hyp.cls 4273
            ld (hl), ' '		; Hyp.cls 4274
            inc hl		; Hyp.cls 4275
            djnz asm_1_3931_n_fl_an_sp		; Hyp.cls 4276
            ld hl, asm_1_3931_n_fl_name_s		; Hyp.cls 4277
            ld a, (hl)		; Hyp.cls 4278
            or a		; Hyp.cls 4279
            ret z		; Hyp.cls 4280
            ld b, a		; Hyp.cls 4281
            inc hl		; Hyp.cls 4282
            ld a, b		; Hyp.cls 4283
            cp 2		; Hyp.cls 4284
            jr c, asm_1_3931_n_fl_an_go		; Hyp.cls 4285
            inc hl		; Hyp.cls 4286
            ld a, (hl)		; Hyp.cls 4287
            dec hl		; Hyp.cls 4288
            cp ':'		; Hyp.cls 4289
            jr nz, asm_1_3931_n_fl_an_go		; Hyp.cls 4290
            inc hl                  ; "X:" skipped [4291]
            inc hl		; Hyp.cls 4292
            dec b		; Hyp.cls 4293
            dec b		; Hyp.cls 4294
            ret z		; Hyp.cls 4295
asm_1_3931_n_fl_an_go:		; Hyp.cls 4296
            ld de, asm_1_3931_n_fl_aname		; Hyp.cls 4297
            ld c, 8                 ; characters left in this part [4298]
asm_1_3931_n_fl_an_lp:		; Hyp.cls 4299
            ld a, (hl)		; Hyp.cls 4300
            inc hl		; Hyp.cls 4301
            cp '.'		; Hyp.cls 4302
            jr nz, asm_1_3931_n_fl_an_c		; Hyp.cls 4303
            ld de, asm_1_3931_n_fl_aname + 8     ; the extension [4304]
            ld c, 3		; Hyp.cls 4305
            jr asm_1_3931_n_fl_an_nx		; Hyp.cls 4306
asm_1_3931_n_fl_an_c:                            ; (capitals already: an FCB's, or Main's command line) [4307]
            inc c		; Hyp.cls 4308
            dec c		; Hyp.cls 4309
            jr z, asm_1_3931_n_fl_an_nx          ; (a part longer than its 8 / 3: the rest dropped) [4310]
            ld (de), a		; Hyp.cls 4311
            inc de		; Hyp.cls 4312
            dec c		; Hyp.cls 4313
asm_1_3931_n_fl_an_nx:		; Hyp.cls 4314
            djnz asm_1_3931_n_fl_an_lp		; Hyp.cls 4315
            ret		; Hyp.cls 4316
; (fl_inopen, fl_rdrec, fl_inclose are the SD card's sd_h_* here, which come to these - the
; archive's - for a name with no path)
asm_1_3931_n_fl_inopen: EQU sd_h_inopen		; Hyp.cls 4319
asm_1_3931_n_fl_rdrec: EQU sd_h_rdrec		; Hyp.cls 4320
asm_1_3931_n_fl_inclose: EQU sd_h_inclose		; Hyp.cls 4321
asm_1_3931_n_fl_inopen_a:                        ; open fl_name_s to read: carry = done [4322]
            call asm_1_3931_n_fl_arc_nm		; Hyp.cls 4323
            ld hl, 0		; Hyp.cls 4324
            call asm_1_3931_n_fl_arc_pg          ; the directory: HL = #C000 [4325]
            ld de, 4		; Hyp.cls 4326
            add hl, de		; Hyp.cls 4327
            ld e, (hl)		; Hyp.cls 4328
            inc hl		; Hyp.cls 4329
            ld d, (hl)              ; DE = the entries [4330]
            ld bc, 0                ; BC = this entry [4331]
asm_1_3931_n_fl_ao_lp:		; Hyp.cls 4332
            ld a, c		; Hyp.cls 4333
            cp e		; Hyp.cls 4334
            ld a, b		; Hyp.cls 4335
            sbc a, d		; Hyp.cls 4336
            jr nc, asm_1_3931_n_fl_ao_no         ; (BC = DE: all seen) [4337]
            push bc		; Hyp.cls 4338
            push de		; Hyp.cls 4339
            inc bc                  ; the entry's record: (16 + 16 * n) / 128 = (n + 1) / 8 [4340]
            ld h, b		; Hyp.cls 4341
            ld l, c		; Hyp.cls 4342
            srl h		; Hyp.cls 4343
            rr l		; Hyp.cls 4344
            srl h		; Hyp.cls 4345
            rr l		; Hyp.cls 4346
            srl h		; Hyp.cls 4347
            rr l		; Hyp.cls 4348
            call asm_1_3931_n_fl_arc_pg		; Hyp.cls 4349
            ld a, c                 ; in it: ((n + 1) and 7) * 16 [4350]
            and 7		; Hyp.cls 4351
            add a, a		; Hyp.cls 4352
            add a, a		; Hyp.cls 4353
            add a, a		; Hyp.cls 4354
            add a, a		; Hyp.cls 4355
            add a, l		; Hyp.cls 4356
            ld l, a		; Hyp.cls 4357
            ld de, asm_1_3931_n_fl_aname		; Hyp.cls 4358
            ld b, 11		; Hyp.cls 4359
asm_1_3931_n_fl_ao_cmp:		; Hyp.cls 4360
            ld a, (de)		; Hyp.cls 4361
            cp (hl)		; Hyp.cls 4362
            jr nz, asm_1_3931_n_fl_ao_nx		; Hyp.cls 4363
            inc hl		; Hyp.cls 4364
            inc de		; Hyp.cls 4365
            djnz asm_1_3931_n_fl_ao_cmp		; Hyp.cls 4366
            ld e, (hl)              ; found: the length (its third byte: 65535 at most here) [4367]
            inc hl		; Hyp.cls 4368
            ld d, (hl)		; Hyp.cls 4369
            inc hl		; Hyp.cls 4370
            ld a, (hl)		; Hyp.cls 4371
            inc hl		; Hyp.cls 4372
            or a		; Hyp.cls 4373
            jr z, asm_1_3931_n_fl_ao_ln		; Hyp.cls 4374
            ld de, 65535		; Hyp.cls 4375
asm_1_3931_n_fl_ao_ln:		; Hyp.cls 4376
            ld (asm_1_3931_n_fl_aleft), de		; Hyp.cls 4377
            ld e, (hl)		; Hyp.cls 4378
            inc hl		; Hyp.cls 4379
            ld d, (hl)		; Hyp.cls 4380
            ld (asm_1_3931_n_fl_arec), de        ; its first record [4381]
            xor a		; Hyp.cls 4382
            ld (asm_1_3931_n_fl_aoff), a		; Hyp.cls 4383
            inc a		; Hyp.cls 4384
            ld (asm_1_3931_n_fl_aopen), a		; Hyp.cls 4385
            pop de		; Hyp.cls 4386
            pop bc		; Hyp.cls 4387
            call asm_1_3931_n_fl_arc_off         ; (fl_hdr not set: BDOS 30 #C7 isn't answered here) [4388]
            call sd_h_ahdr          ; an AMSDOS header read past (as AMSDOS does on the CPC) [4389]
            scf		; Hyp.cls 4390
            ret		; Hyp.cls 4391
asm_1_3931_n_fl_ao_nx:		; Hyp.cls 4392
            pop de		; Hyp.cls 4393
            pop bc		; Hyp.cls 4394
            inc bc		; Hyp.cls 4395
            jr asm_1_3931_n_fl_ao_lp		; Hyp.cls 4396
asm_1_3931_n_fl_ao_no:		; Hyp.cls 4397
            call asm_1_3931_n_fl_arc_off		; Hyp.cls 4398
            or a		; Hyp.cls 4399
            ret		; Hyp.cls 4400
asm_1_3931_n_fl_inclose_a:		; Hyp.cls 4401
            xor a		; Hyp.cls 4402
            ld (var_hyp_fin), a		; Hyp.cls 4403
            ld (asm_1_3931_n_fl_aopen), a		; Hyp.cls 4404
            ret		; Hyp.cls 4405
asm_1_3931_n_fl_rdrec_a:                         ; read up to fl_n bytes (128) into buf: A = how many (Z [4406]
            ld a, (asm_1_3931_n_fl_aopen)        ; none), HL past them [4407]
            or a		; Hyp.cls 4408
            jr z, asm_1_3931_n_fl_rr_none		; Hyp.cls 4409
            ld a, (asm_1_3931_n_fl_n)		; Hyp.cls 4410
            ld b, a                 ; B = wanted [4411]
            ld a, (asm_1_3931_n_fl_aoff)		; Hyp.cls 4412
            ld c, a		; Hyp.cls 4413
            ld a, 128		; Hyp.cls 4414
            sub c                   ; what is left of this record [4415]
            cp b		; Hyp.cls 4416
            jr nc, asm_1_3931_n_fl_rr_w1		; Hyp.cls 4417
            ld b, a                 ; (fewer: to its end) [4418]
asm_1_3931_n_fl_rr_w1:		; Hyp.cls 4419
            ld de, (asm_1_3931_n_fl_aleft)		; Hyp.cls 4420
            ld a, d		; Hyp.cls 4421
            or a		; Hyp.cls 4422
            jr nz, asm_1_3931_n_fl_rr_w2		; Hyp.cls 4423
            ld a, e		; Hyp.cls 4424
            cp b		; Hyp.cls 4425
            jr nc, asm_1_3931_n_fl_rr_w2		; Hyp.cls 4426
            ld b, e                 ; (fewer: to the file's end) [4427]
asm_1_3931_n_fl_rr_w2:		; Hyp.cls 4428
            ld a, b		; Hyp.cls 4429
            or a		; Hyp.cls 4430
            jr z, asm_1_3931_n_fl_rr_none		; Hyp.cls 4431
            ld a, e                 ; left - B [4432]
            sub b		; Hyp.cls 4433
            ld e, a		; Hyp.cls 4434
            ld a, d		; Hyp.cls 4435
            sbc a, 0		; Hyp.cls 4436
            ld d, a		; Hyp.cls 4437
            ld (asm_1_3931_n_fl_aleft), de		; Hyp.cls 4438
            push bc		; Hyp.cls 4439
            ld hl, (asm_1_3931_n_fl_arec)		; Hyp.cls 4440
            call asm_1_3931_n_fl_arc_pg          ; HL = the record in slot 6 [4441]
            ld a, (asm_1_3931_n_fl_aoff)		; Hyp.cls 4442
            add a, l		; Hyp.cls 4443
            ld l, a                 ; (+ 0-127: no carry out of the record's 128) [4444]
            ld de, (var_hyp_filecall_buf)		; Hyp.cls 4445
            pop bc		; Hyp.cls 4446
            ld a, c                 ; the offset on: 128 = the next record [4447]
            add a, b		; Hyp.cls 4448
            ld c, b		; Hyp.cls 4449
            ld b, 0		; Hyp.cls 4450
            push bc		; Hyp.cls 4451
            ldir		; Hyp.cls 4452
            pop bc		; Hyp.cls 4453
            ex de, hl               ; HL = buf past the bytes (the caller pads from there) [4454]
            cp 128		; Hyp.cls 4455
            jr c, asm_1_3931_n_fl_rr_off		; Hyp.cls 4456
            push hl		; Hyp.cls 4457
            ld hl, (asm_1_3931_n_fl_arec)		; Hyp.cls 4458
            inc hl		; Hyp.cls 4459
            ld (asm_1_3931_n_fl_arec), hl		; Hyp.cls 4460
            pop hl		; Hyp.cls 4461
            xor a		; Hyp.cls 4462
asm_1_3931_n_fl_rr_off:		; Hyp.cls 4463
            ld (asm_1_3931_n_fl_aoff), a		; Hyp.cls 4464
            call asm_1_3931_n_fl_arc_off		; Hyp.cls 4465
            ld a, 128		; Hyp.cls 4466
            ld (asm_1_3931_n_fl_n), a            ; (128 again for the next) [4467]
            ld a, c		; Hyp.cls 4468
            or a		; Hyp.cls 4469
            ret		; Hyp.cls 4470
asm_1_3931_n_fl_rr_none:		; Hyp.cls 4471
            ld a, 128		; Hyp.cls 4472
            ld (asm_1_3931_n_fl_n), a		; Hyp.cls 4473
            xor a		; Hyp.cls 4474
            ret		; Hyp.cls 4475
    ENDIF		; Hyp.cls 4476
asm_1_3931_n_fl_exit:		; Hyp.cls 5968
			ret			; end of #asm

asm_1_5980_n:		; #asm, Hyp.cls line 5980 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 5981
            ld sp, (ntc_csp)		; Hyp.cls 5982
            ld bc, (var_hyp_hps)          ; (the buffers: the hypervisor's page) [5983]
    IFDEF NTC_MSXDOS		; Hyp.cls 5984
            call msx_win		; Hyp.cls 5985
    ELSE		; Hyp.cls 5986
            out (c), c		; Hyp.cls 5987
    ENDIF		; Hyp.cls 5988
            ld a, (var_hyp_fileshut_slot)		; Hyp.cls 5989
            ld b, a		; Hyp.cls 5990
            ld a, (var_hyp_fin)		; Hyp.cls 5991
            cp b		; Hyp.cls 5992
            jr nz, asm_1_5980_n_fs_out		; Hyp.cls 5993
            xor a		; Hyp.cls 5994
            ld (var_hyp_fin), a		; Hyp.cls 5995
    IFDEF NTC_MSXDOS		; Hyp.cls 5996
            push bc		; Hyp.cls 5997
            call sd_shut_in         ; (the SD card's file, when it is one) [5998]
            pop bc		; Hyp.cls 5999
    ELSE		; Hyp.cls 6000
            push bc		; Hyp.cls 6001
            call #BC7A              ; CAS IN CLOSE [6002]
            di		; Hyp.cls 6003
            pop bc		; Hyp.cls 6004
    ENDIF		; Hyp.cls 6005
asm_1_5980_n_fs_out:		; Hyp.cls 6006
            ld a, (var_hyp_fout)		; Hyp.cls 6007
            cp b		; Hyp.cls 6008
            jr nz, asm_1_5980_n_fs_done		; Hyp.cls 6009
            xor a		; Hyp.cls 6010
            ld (var_hyp_fout), a		; Hyp.cls 6011
    IFDEF NTC_MSXDOS		; Hyp.cls 6012
            call sd_shut_out		; Hyp.cls 6013
    ELSE		; Hyp.cls 6014
            call #BC8F              ; CAS OUT CLOSE [6015]
            di		; Hyp.cls 6016
    ENDIF		; Hyp.cls 6017
asm_1_5980_n_fs_done:		; Hyp.cls 6018
            ld bc, (ntc_rampt)		; Hyp.cls 6019
    IFDEF NTC_MSXDOS		; Hyp.cls 6020
            call msx_win		; Hyp.cls 6021
    ELSE		; Hyp.cls 6022
            out (c), c		; Hyp.cls 6023
    ENDIF		; Hyp.cls 6024
            ld sp, (var_hyp_hsp)		; Hyp.cls 6025
			ret			; end of #asm

fn_hyp_usesvc:		; sub usesvc (asm keyword), Hyp.cls line 6051
            ld hl, (ntc_rampt)		; Hyp.cls 6052
            ld (var_hyp_svp), hl		; Hyp.cls 6053
			ret			; end of #asm

asm_1_6070_n:		; #asm, Hyp.cls line 6070 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 6071
            ld sp, (ntc_csp)		; Hyp.cls 6072
            ld (asm_1_6070_n_sv_ix), ix		; Hyp.cls 6073
            ld (asm_1_6070_n_sv_iy), iy		; Hyp.cls 6074
            di		; Hyp.cls 6075
            ld a, (var_hyp_svc_t)		; Hyp.cls 6076
            or a		; Hyp.cls 6077
            jr z, asm_1_6070_n_sv_inst		; Hyp.cls 6078
            ld bc, (var_hyp_svp)		; Hyp.cls 6079
    IFDEF NTC_MSXDOS		; Hyp.cls 6080
            call msx_win		; Hyp.cls 6081
    ELSE		; Hyp.cls 6082
            out (c), c		; Hyp.cls 6083
    ENDIF		; Hyp.cls 6084
            call asm_1_6070_n_sv_go              ; (in the service page) A = the answer [6085]
asm_1_6070_n_sv_back:		; Hyp.cls 6086
            di		; Hyp.cls 6087
            ld l, a		; Hyp.cls 6088
            ld h, 0		; Hyp.cls 6089
            ld (var_hyp_svc_svc), hl		; Hyp.cls 6090
            ld bc, (ntc_rampt)      ; the page that was in the window back [6091]
    IFDEF NTC_MSXDOS		; Hyp.cls 6092
            call msx_win		; Hyp.cls 6093
    ELSE		; Hyp.cls 6094
            out (c), c		; Hyp.cls 6095
    ENDIF		; Hyp.cls 6096
            ld ix, (asm_1_6070_n_sv_ix)		; Hyp.cls 6097
            ld iy, (asm_1_6070_n_sv_iy)		; Hyp.cls 6098
            ld sp, (var_hyp_hsp)		; Hyp.cls 6099
            jp asm_1_6070_n_sv_exit		; Hyp.cls 6100
asm_1_6070_n_sv_inst:		; Hyp.cls 6101
            ld hl, #6000		; Hyp.cls 6102
asm_1_6070_n_sv_in_lp:		; Hyp.cls 6103
            push hl		; Hyp.cls 6104
            ld bc, #7FC0            ; main RAM's own [6105]
    IFDEF NTC_MSXDOS		; Hyp.cls 6106
            call msx_win		; Hyp.cls 6107
    ELSE		; Hyp.cls 6108
            out (c), c		; Hyp.cls 6109
    ENDIF		; Hyp.cls 6110
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6111
            ld bc, 128		; Hyp.cls 6112
            ldir		; Hyp.cls 6113
            ld bc, (var_hyp_svp)		; Hyp.cls 6114
    IFDEF NTC_MSXDOS		; Hyp.cls 6115
            call msx_win		; Hyp.cls 6116
    ELSE		; Hyp.cls 6117
            out (c), c		; Hyp.cls 6118
    ENDIF		; Hyp.cls 6119
            pop de		; Hyp.cls 6120
            push de		; Hyp.cls 6121
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6122
            ld bc, 128		; Hyp.cls 6123
            ldir		; Hyp.cls 6124
            pop hl		; Hyp.cls 6125
            ld bc, 128		; Hyp.cls 6126
            add hl, bc		; Hyp.cls 6127
            ld de, asm_1_6070_n_sv_end		; Hyp.cls 6128
            or a		; Hyp.cls 6129
            sbc hl, de		; Hyp.cls 6130
            add hl, de		; Hyp.cls 6131
            jr c, asm_1_6070_n_sv_in_lp		; Hyp.cls 6132
            xor a		; Hyp.cls 6133
            jr asm_1_6070_n_sv_back		; Hyp.cls 6134
asm_1_6070_n_sv_ix:      dw 0		; Hyp.cls 6135
asm_1_6070_n_sv_iy:      dw 0		; Hyp.cls 6136
; sv_dx - A bytes (1-128) from HL to DE through buf: IX = HL's RAM setting, IY = DE's (0: none -
; main RAM outside the window); the service page back in the window after. HL, DE on past them
asm_1_6070_n_sv_dx:		; Hyp.cls 6139
            ld (asm_1_6070_n_sv_dxn), a		; Hyp.cls 6140
            push de		; Hyp.cls 6141
            ld de, (var_hyp_svc_buf)		; Hyp.cls 6142
            push ix		; Hyp.cls 6143
            pop bc		; Hyp.cls 6144
            inc b		; Hyp.cls 6145
            dec b		; Hyp.cls 6146
            jr z, asm_1_6070_n_sv_dx1		; Hyp.cls 6147
    IFDEF NTC_MSXDOS		; Hyp.cls 6148
            call msx_win		; Hyp.cls 6149
    ELSE		; Hyp.cls 6150
            out (c), c		; Hyp.cls 6151
    ENDIF		; Hyp.cls 6152
asm_1_6070_n_sv_dx1:		; Hyp.cls 6153
            ld c, a		; Hyp.cls 6154
            ld b, 0		; Hyp.cls 6155
            ldir		; Hyp.cls 6156
            pop de		; Hyp.cls 6157
            push hl		; Hyp.cls 6158
            push iy		; Hyp.cls 6159
            pop bc		; Hyp.cls 6160
            inc b		; Hyp.cls 6161
            dec b		; Hyp.cls 6162
            jr z, asm_1_6070_n_sv_dx2		; Hyp.cls 6163
    IFDEF NTC_MSXDOS		; Hyp.cls 6164
            call msx_win		; Hyp.cls 6165
    ELSE		; Hyp.cls 6166
            out (c), c		; Hyp.cls 6167
    ENDIF		; Hyp.cls 6168
asm_1_6070_n_sv_dx2:		; Hyp.cls 6169
            ld hl, (var_hyp_svc_buf)		; Hyp.cls 6170
            ld a, (asm_1_6070_n_sv_dxn)		; Hyp.cls 6171
            ld c, a		; Hyp.cls 6172
            ld b, 0		; Hyp.cls 6173
            ldir		; Hyp.cls 6174
            pop hl		; Hyp.cls 6175
            ld bc, (var_hyp_svp)		; Hyp.cls 6176
    IFDEF NTC_MSXDOS		; Hyp.cls 6177
            call msx_win		; Hyp.cls 6178
    ELSE		; Hyp.cls 6179
            out (c), c		; Hyp.cls 6180
    ENDIF		; Hyp.cls 6181
            ret		; Hyp.cls 6182
asm_1_6070_n_sv_dxn:     db 0		; Hyp.cls 6183
asm_1_6070_n_sv_exit:		; Hyp.cls 9241
			ret			; end of #asm

asm_1_9253_n:		; #asm, Hyp.cls line 9253 (normal)
            ld (var_hyp_hsp), sp		; Hyp.cls 9254
            ld sp, (ntc_csp)		; Hyp.cls 9255
            ld (asm_1_9253_n_dv_ix), ix		; Hyp.cls 9256
            ld (asm_1_9253_n_dv_iy), iy		; Hyp.cls 9257
            ld hl, 0		; Hyp.cls 9258
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9259
            ld hl, (var_hyp_drive_letter)		; Hyp.cls 9260
            ld (var_hyp_hdr), hl		; Hyp.cls 9261
            IF NTC_ROMLIB = 0		; Hyp.cls 9262
            ld a, (var_hyp_drs + 1)		; Hyp.cls 9263
            or a		; Hyp.cls 9264
            jr z, asm_1_9253_n_dv_rsx		; Hyp.cls 9265
            ld (asm_1_9253_n_dv_blk + 2), hl		; Hyp.cls 9266
            di		; Hyp.cls 9267
            ld bc, (var_hyp_drs)		; Hyp.cls 9268
    IFDEF NTC_MSXDOS		; Hyp.cls 9269
            call msx_win		; Hyp.cls 9270
    ELSE		; Hyp.cls 9271
            out (c), c		; Hyp.cls 9272
    ENDIF		; Hyp.cls 9273
            ld ix, asm_1_9253_n_dv_blk		; Hyp.cls 9274
            call #4000		; Hyp.cls 9275
            ld bc, (ntc_rampt)		; Hyp.cls 9276
    IFDEF NTC_MSXDOS		; Hyp.cls 9277
            call msx_win		; Hyp.cls 9278
    ELSE		; Hyp.cls 9279
            out (c), c		; Hyp.cls 9280
    ENDIF		; Hyp.cls 9281
            jr nc, asm_1_9253_n_dv_rsx		; Hyp.cls 9282
            ld hl, -1		; Hyp.cls 9283
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9284
            jr asm_1_9253_n_dv_done		; Hyp.cls 9285
asm_1_9253_n_dv_blk:     dw 114, 0, 0, 0, 0, 0, 0		; Hyp.cls 9286
            ENDIF		; Hyp.cls 9287
asm_1_9253_n_dv_rsx:		; Hyp.cls 9288
    IFDEF NTC_MSXDOS		; Hyp.cls 9289
            jr asm_1_9253_n_dv_done              ; zxn: no ROM commands (KL FIND COMMAND): False [9290]
    ENDIF		; Hyp.cls 9291
            ld a, (var_hyp_drive_letter)		; Hyp.cls 9292
            or #80                  ; a one letter command name: its last letter + #80 [9293]
            ld (asm_1_9253_n_dv_nm), a		; Hyp.cls 9294
            ld hl, asm_1_9253_n_dv_nm		; Hyp.cls 9295
            call #BCD4              ; KL FIND COMMAND: carry = found, C = its ROM, HL = its address [9296]
            di		; Hyp.cls 9297
            jr nc, asm_1_9253_n_dv_done		; Hyp.cls 9298
            xor a                   ; no parameters [9299]
            call #001B              ; KL FAR PCALL [9300]
            di		; Hyp.cls 9301
            ld hl, -1		; Hyp.cls 9302
            ld (var_hyp_drive_drive), hl		; Hyp.cls 9303
            jr asm_1_9253_n_dv_done		; Hyp.cls 9304
asm_1_9253_n_dv_nm:      db 0		; Hyp.cls 9305
asm_1_9253_n_dv_ix:      dw 0		; Hyp.cls 9306
asm_1_9253_n_dv_iy:      dw 0		; Hyp.cls 9307
asm_1_9253_n_dv_done:		; Hyp.cls 9308
            ld ix, (asm_1_9253_n_dv_ix)		; Hyp.cls 9309
            ld iy, (asm_1_9253_n_dv_iy)		; Hyp.cls 9310
            ld sp, (var_hyp_hsp)		; Hyp.cls 9311
			ret			; end of #asm

fn_hot_row:		; function row (asm keyword), Hot.cls line 92
            pop hl                  ; r [93]
            ld e, (hl)		; Hot.cls 94
            in a, (#AA)		; Hot.cls 95
            and #F0		; Hot.cls 96
            or e		; Hot.cls 97
            out (#AA), a		; Hot.cls 98
            in a, (#A9)		; Hot.cls 99
            pop hl                  ; the result [100]
            ld (hl), a		; Hot.cls 101
            inc hl		; Hot.cls 102
            ld (hl), 0		; Hot.cls 103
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
			IF ($ < 32768) && (ntc_rg51_e - ntc_rg51 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg51:
; ============================================================
; Variables
; ============================================================

ntc_rg51_e:
			IF ($ < 32768) && (ntc_rg52_e - ntc_rg52 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg52:
var_i:			dw 0
ntc_rg52_e:
			IF ($ < 32768) && (ntc_rg53_e - ntc_rg53 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg53:
for1_l:			dw 0
ntc_rg53_e:
			IF ($ < 32768) && (ntc_rg54_e - ntc_rg54 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg54:
			db 72			; capacity
var_tl:			ds 73
ntc_rg54_e:
			IF ($ < 32768) && (ntc_rg55_e - ntc_rg55 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg55:
var_v9_probe_probe:			dw 0
ntc_rg55_e:
			IF ($ < 32768) && (ntc_rg56_e - ntc_rg56 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg56:
var_k:			dw 0
ntc_rg56_e:
			IF ($ < 32768) && (ntc_rg57_e - ntc_rg57 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg57:
var_ns:			dw 0
ntc_rg57_e:
			IF ($ < 32768) && (ntc_rg58_e - ntc_rg58 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg58:
var_hp:			dw 0
ntc_rg58_e:
			IF ($ < 32768) && (ntc_rg59_e - ntc_rg59 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg59:
var_memory_selectpage_selectpage:			dw 0
ntc_rg59_e:
			IF ($ < 32768) && (ntc_rg60_e - ntc_rg60 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg60:
var_front:			dw 0
ntc_rg60_e:
			IF ($ < 32768) && (ntc_rg61_e - ntc_rg61 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg61:
var_dp:			dw 0
ntc_rg61_e:
			IF ($ < 32768) && (ntc_rg62_e - ntc_rg62 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg62:
var_bz:			dw 0
ntc_rg62_e:
			IF ($ < 32768) && (ntc_rg63_e - ntc_rg63 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg63:
var_hyp_filecall_filecall:			dw 0
ntc_rg63_e:
			IF ($ < 32768) && (ntc_rg64_e - ntc_rg64 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg64:
var_hyp_svc_svc:			dw 0
ntc_rg64_e:
			IF ($ < 32768) && (ntc_rg65_e - ntc_rg65 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg65:
for7_l:			dw 0
ntc_rg65_e:
			IF ($ < 32768) && (ntc_rg66_e - ntc_rg66 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg66:
var_memory_allocbank_allocbank:			dw 0
ntc_rg66_e:
			IF ($ < 32768) && (ntc_rg67_e - ntc_rg67 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg67:
var_memory_bankpage_bankpage:			dw 0
ntc_rg67_e:
			IF ($ < 32768) && (ntc_rg68_e - ntc_rg68 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg68:
var_hyp_setting_setting:			dw 0
ntc_rg68_e:
			IF ($ < 32768) && (ntc_rg69_e - ntc_rg69 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg69:
var_kwp:			dw 0
ntc_rg69_e:
			IF ($ < 32768) && (ntc_rg70_e - ntc_rg70 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg70:
			db 72			; capacity
var_a:			ds 73
ntc_rg70_e:
			IF ($ < 32768) && (ntc_rg71_e - ntc_rg71 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg71:
var_bd:			dw 0
ntc_rg71_e:
			IF ($ < 32768) && (ntc_rg72_e - ntc_rg72 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg72:
var_mz:			dw 0
ntc_rg72_e:
			IF ($ < 32768) && (ntc_rg73_e - ntc_rg73 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg73:
var_nz:			dw 0
ntc_rg73_e:
			IF ($ < 32768) && (ntc_rg74_e - ntc_rg74 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg74:
var_probediscs_probediscs:			dw 0
ntc_rg74_e:
			IF ($ < 32768) && (ntc_rg75_e - ntc_rg75 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg75:
var_hyp_drive_drive:			dw 0
ntc_rg75_e:
			IF ($ < 32768) && (ntc_rg76_e - ntc_rg76 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg76:
			db 16			; capacity
var_dn:			ds 17
ntc_rg76_e:
			IF ($ < 32768) && (ntc_rg77_e - ntc_rg77 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg77:
var_stamp:			dw 0
ntc_rg77_e:
			IF ($ < 32768) && (ntc_rg78_e - ntc_rg78 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg78:
var_bankstamp_bankstamp:			dw 0
ntc_rg78_e:
			IF ($ < 32768) && (ntc_rg79_e - ntc_rg79 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg79:
var_far_far:			dw 0, 0
ntc_rg79_e:
			IF ($ < 32768) && (ntc_rg80_e - ntc_rg80 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg80:
var_kra:			dw 0
ntc_rg80_e:
			IF ($ < 32768) && (ntc_rg81_e - ntc_rg81 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg81:
var_hyp_run_run:			dw 0
ntc_rg81_e:
			IF ($ < 32768) && (ntc_rg82_e - ntc_rg82 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg82:
var_hyp_count_count:			dw 0
ntc_rg82_e:
			IF ($ < 32768) && (ntc_rg83_e - ntc_rg83 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg83:
var_hyp_fn_fn:			dw 0
ntc_rg83_e:
			IF ($ < 32768) && (ntc_rg84_e - ntc_rg84 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg84:
p_serve_rs:			dw 0
ntc_rg84_e:
			IF ($ < 32768) && (ntc_rg85_e - ntc_rg85 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg85:
var_serve_t:			dw 0
ntc_rg85_e:
			IF ($ < 32768) && (ntc_rg86_e - ntc_rg86 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg86:
var_serve_c:			dw 0
ntc_rg86_e:
			IF ($ < 32768) && (ntc_rg87_e - ntc_rg87 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg87:
var_serve___sel21:			dw 0
ntc_rg87_e:
			IF ($ < 32768) && (ntc_rg88_e - ntc_rg88 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg88:
var_cw:			dw 0
ntc_rg88_e:
			IF ($ < 32768) && (ntc_rg89_e - ntc_rg89 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg89:
var_hyp_arg_arg:			dw 0
ntc_rg89_e:
			IF ($ < 32768) && (ntc_rg90_e - ntc_rg90 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg90:
var_ca:			dw 0
ntc_rg90_e:
			IF ($ < 32768) && (ntc_rg91_e - ntc_rg91 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg91:
var_hot_take_take:			dw 0
ntc_rg91_e:
			IF ($ < 32768) && (ntc_rg92_e - ntc_rg92 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg92:
var_hot_control_control:			dw 0
ntc_rg92_e:
			IF ($ < 32768) && (ntc_rg93_e - ntc_rg93 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg93:
var_hot_held_held:			dw 0
ntc_rg93_e:
			IF ($ < 32768) && (ntc_rg94_e - ntc_rg94 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg94:
var_nearp_nearp:			dw 0, 0
ntc_rg94_e:
			IF ($ < 32768) && (ntc_rg95_e - ntc_rg95 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg95:
var_memory_copy_copy:			dw 0
ntc_rg95_e:
			IF ($ < 32768) && (ntc_rg96_e - ntc_rg96 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg96:
var_hyp_scr_scr:			dw 0
ntc_rg96_e:
			IF ($ < 32768) && (ntc_rg97_e - ntc_rg97 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg97:
var_ramdisc_ramdisc:			dw 0
ntc_rg97_e:
			IF ($ < 32768) && (ntc_rg98_e - ntc_rg98 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg98:
var_storesize_storesize:			dw 0
ntc_rg98_e:
			IF ($ < 32768) && (ntc_rg99_e - ntc_rg99 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg99:
var_hyp_farptr_farptr:			dw 0, 0
ntc_rg99_e:
			IF ($ < 32768) && (ntc_rg100_e - ntc_rg100 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg100:
			db 60			; capacity
var_en:			ds 61
ntc_rg100_e:
			IF ($ < 32768) && (ntc_rg101_e - ntc_rg101 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg101:
			db 72			; capacity
var_memory_map_map:			ds 73
ntc_rg101_e:
			IF ($ < 32768) && (ntc_rg102_e - ntc_rg102 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg102:
var_hyp_shiftdown_shiftdown:			dw 0
ntc_rg102_e:
			IF ($ < 32768) && (ntc_rg103_e - ntc_rg103 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg103:
var_hyp_fileowns_fileowns:			dw 0
ntc_rg103_e:
			IF ($ < 32768) && (ntc_rg104_e - ntc_rg104 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg104:
var_hyp_t300_t300:			dw 0
ntc_rg104_e:
			IF ($ < 32768) && (ntc_rg105_e - ntc_rg105 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg105:
var_ksp:			dw 0
ntc_rg105_e:
			IF ($ < 32768) && (ntc_rg106_e - ntc_rg106 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg106:
p_kdin_rs:			dw 0
ntc_rg106_e:
			IF ($ < 32768) && (ntc_rg107_e - ntc_rg107 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg107:
var_kdin_p:			dw 0, 0		; parameters, one block
ntc_rg107_e:
			IF ($ < 32768) && (ntc_rg108_e - ntc_rg108 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg108:
p_kdout_rs:			dw 0
ntc_rg108_e:
			IF ($ < 32768) && (ntc_rg109_e - ntc_rg109 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg109:
var_kdout_p:			dw 0, 0		; parameters, one block
ntc_rg109_e:
			IF ($ < 32768) && (ntc_rg110_e - ntc_rg110 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg110:
p_kshow_rs:			dw 0
ntc_rg110_e:
			IF ($ < 32768) && (ntc_rg111_e - ntc_rg111 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg111:
var_kshow_t:			dw 0
ntc_rg111_e:
			IF ($ < 32768) && (ntc_rg112_e - ntc_rg112 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg112:
p_quit_rs:			dw 0
ntc_rg112_e:
			IF ($ < 32768) && (ntc_rg113_e - ntc_rg113 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg113:
p_owncall_rs:			dw 0
ntc_rg113_e:
			IF ($ < 32768) && (ntc_rg114_e - ntc_rg114 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg114:
var_owncall_t:			dw 0
ntc_rg114_e:
			IF ($ < 32768) && (ntc_rg115_e - ntc_rg115 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg115:
var_owncall_f:			dw 0
ntc_rg115_e:
			IF ($ < 32768) && (ntc_rg116_e - ntc_rg116 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg116:
var_owncall_e:			dw 0
ntc_rg116_e:
			IF ($ < 32768) && (ntc_rg117_e - ntc_rg117 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg117:
var_owncall_j:			dw 0
ntc_rg117_e:
			IF ($ < 32768) && (ntc_rg118_e - ntc_rg118 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg118:
var_owncall_o:			dw 0
ntc_rg118_e:
			IF ($ < 32768) && (ntc_rg119_e - ntc_rg119 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg119:
var_owncall___sel43:			dw 0
ntc_rg119_e:
			IF ($ < 32768) && (ntc_rg120_e - ntc_rg120 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg120:
for46_l:			dw 0
ntc_rg120_e:
			IF ($ < 32768) && (ntc_rg121_e - ntc_rg121 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg121:
var_hyp_info_info:			dw 0
ntc_rg121_e:
			IF ($ < 32768) && (ntc_rg122_e - ntc_rg122 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg122:
var_memory_readword_readword:			dw 0
ntc_rg122_e:
			IF ($ < 32768) && (ntc_rg123_e - ntc_rg123 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg123:
p_ramdisc_rs:			dw 0
ntc_rg123_e:
			IF ($ < 32768) && (ntc_rg124_e - ntc_rg124 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg124:
var_ramdisc_t:			dw 0, 0		; parameters, one block
ntc_rg124_e:
			IF ($ < 32768) && (ntc_rg125_e - ntc_rg125 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg125:
var_ramdisc_g:			dw 0
ntc_rg125_e:
			IF ($ < 32768) && (ntc_rg126_e - ntc_rg126 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg126:
var_ramdisc_o:			dw 0
ntc_rg126_e:
			IF ($ < 32768) && (ntc_rg127_e - ntc_rg127 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg127:
var_ramdisc_f:			dw 0, 0
ntc_rg127_e:
			IF ($ < 32768) && (ntc_rg128_e - ntc_rg128 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg128:
p_storesize_rs:			dw 0
ntc_rg128_e:
			IF ($ < 32768) && (ntc_rg129_e - ntc_rg129 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg129:
var_storesize_kb:			dw 0
ntc_rg129_e:
			IF ($ < 32768) && (ntc_rg130_e - ntc_rg130 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg130:
var_storesize_n:			dw 0
ntc_rg130_e:
			IF ($ < 32768) && (ntc_rg131_e - ntc_rg131 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg131:
var_storesize_j:			dw 0
ntc_rg131_e:
			IF ($ < 32768) && (ntc_rg132_e - ntc_rg132 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg132:
var_storesize_g:			dw 0
ntc_rg132_e:
			IF ($ < 32768) && (ntc_rg133_e - ntc_rg133 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg133:
var_memory_freepage_freepage:			dw 0
ntc_rg133_e:
			IF ($ < 32768) && (ntc_rg134_e - ntc_rg134 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg134:
p_probediscs_rs:			dw 0
ntc_rg134_e:
			IF ($ < 32768) && (ntc_rg135_e - ntc_rg135 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg135:
var_probediscs_p:			dw 0
ntc_rg135_e:
			IF ($ < 32768) && (ntc_rg136_e - ntc_rg136 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg136:
var_probediscs_su:			dw 0
ntc_rg136_e:
			IF ($ < 32768) && (ntc_rg137_e - ntc_rg137 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg137:
var_probediscs_j:			dw 0
ntc_rg137_e:
			IF ($ < 32768) && (ntc_rg138_e - ntc_rg138 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg138:
var_probediscs_a:			dw 0
ntc_rg138_e:
			IF ($ < 32768) && (ntc_rg139_e - ntc_rg139 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg139:
var_probediscs_pg:			dw 0
ntc_rg139_e:
			IF ($ < 32768) && (ntc_rg140_e - ntc_rg140 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg140:
var_probediscs_r:			dw 0
ntc_rg140_e:
			IF ($ < 32768) && (ntc_rg141_e - ntc_rg141 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg141:
for60_l:			dw 0
ntc_rg141_e:
			IF ($ < 32768) && (ntc_rg142_e - ntc_rg142 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg142:
var_memory_pagetype_pagetype:			dw 0
ntc_rg142_e:
			IF ($ < 32768) && (ntc_rg143_e - ntc_rg143 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg143:
var_hyp_claimpage_claimpage:			dw 0
ntc_rg143_e:
			IF ($ < 32768) && (ntc_rg144_e - ntc_rg144 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg144:
p_nearp_rs:			dw 0
ntc_rg144_e:
			IF ($ < 32768) && (ntc_rg145_e - ntc_rg145 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg145:
var_nearp_p:			dw 0
ntc_rg145_e:
			IF ($ < 32768) && (ntc_rg146_e - ntc_rg146 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg146:
p_far_rs:			dw 0
ntc_rg146_e:
			IF ($ < 32768) && (ntc_rg147_e - ntc_rg147 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg147:
var_far_t:			dw 0, 0		; parameters, one block
ntc_rg147_e:
			IF ($ < 32768) && (ntc_rg148_e - ntc_rg148 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg148:
p_install_rs:			dw 0
ntc_rg148_e:
			IF ($ < 32768) && (ntc_rg149_e - ntc_rg149 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg149:
var_install_t:			dw 0
ntc_rg149_e:
			IF ($ < 32768) && (ntc_rg150_e - ntc_rg150 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg150:
var_install_p:			dw 0
ntc_rg150_e:
			IF ($ < 32768) && (ntc_rg151_e - ntc_rg151 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg151:
var_install_n:			dw 0
ntc_rg151_e:
			IF ($ < 32768) && (ntc_rg152_e - ntc_rg152 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg152:
var_hyp_seg_seg:			dw 0
ntc_rg152_e:
			IF ($ < 32768) && (ntc_rg153_e - ntc_rg153 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg153:
p_slotkeep_rs:			dw 0
ntc_rg153_e:
			IF ($ < 32768) && (ntc_rg154_e - ntc_rg154 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg154:
var_slotkeep_n:			dw 0
ntc_rg154_e:
			IF ($ < 32768) && (ntc_rg155_e - ntc_rg155 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg155:
var_memory_readbyte_readbyte:			dw 0
ntc_rg155_e:
			IF ($ < 32768) && (ntc_rg156_e - ntc_rg156 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg156:
p_slotback_rs:			dw 0
ntc_rg156_e:
			IF ($ < 32768) && (ntc_rg157_e - ntc_rg157 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg157:
var_slotback_t:			dw 0
ntc_rg157_e:
			IF ($ < 32768) && (ntc_rg158_e - ntc_rg158 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg158:
var_slotback_n:			dw 0
ntc_rg158_e:
			IF ($ < 32768) && (ntc_rg159_e - ntc_rg159 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg159:
var_slotback_p:			dw 0
ntc_rg159_e:
			IF ($ < 32768) && (ntc_rg160_e - ntc_rg160 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg160:
p_bankstamp_rs:			dw 0
ntc_rg160_e:
			IF ($ < 32768) && (ntc_rg161_e - ntc_rg161 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg161:
var_bankstamp_p:			dw 0
ntc_rg161_e:
			IF ($ < 32768) && (ntc_rg162_e - ntc_rg162 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg162:
var_bankstamp_n:			dw 0
ntc_rg162_e:
			IF ($ < 32768) && (ntc_rg163_e - ntc_rg163 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg163:
var_bankstamp_i:			dw 0
ntc_rg163_e:
			IF ($ < 32768) && (ntc_rg164_e - ntc_rg164 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg164:
var_bankstamp_s:			dw 0
ntc_rg164_e:
			IF ($ < 32768) && (ntc_rg165_e - ntc_rg165 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg165:
for74_l:			dw 0
ntc_rg165_e:
			IF ($ < 32768) && (ntc_rg166_e - ntc_rg166 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg166:
for75_l:			dw 0
ntc_rg166_e:
			IF ($ < 32768) && (ntc_rg167_e - ntc_rg167 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg167:
p_launch_rs:			dw 0
ntc_rg167_e:
			IF ($ < 32768) && (ntc_rg168_e - ntc_rg168 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg168:
var_launch_s:			dw 0
ntc_rg168_e:
			IF ($ < 32768) && (ntc_rg169_e - ntc_rg169 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg169:
var_hyp_hps:			dw 0
ntc_rg169_e:
			IF ($ < 32768) && (ntc_rg170_e - ntc_rg170 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg170:
p_hyp_usedriver_rs:			dw 0
ntc_rg170_e:
			IF ($ < 32768) && (ntc_rg171_e - ntc_rg171 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg171:
var_hyp_usedriver_b:			dw 0
ntc_rg171_e:
			IF ($ < 32768) && (ntc_rg172_e - ntc_rg172 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg172:
var_hyp_dxb:			dw 0
ntc_rg172_e:
			IF ($ < 32768) && (ntc_rg173_e - ntc_rg173 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg173:
var_hyp_drs:			dw 0
ntc_rg173_e:
			IF ($ < 32768) && (ntc_rg174_e - ntc_rg174 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg174:
p_hyp_claimpage_rs:			dw 0
ntc_rg174_e:
			IF ($ < 32768) && (ntc_rg175_e - ntc_rg175 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg175:
var_hyp_claimpage_page:			dw 0
ntc_rg175_e:
			IF ($ < 32768) && (ntc_rg176_e - ntc_rg176 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg176:
p_hyp_shiftdown_rs:			dw 0
ntc_rg176_e:
			IF ($ < 32768) && (ntc_rg177_e - ntc_rg177 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg177:
var_hyp_hsp:			dw 0
ntc_rg177_e:
			IF ($ < 32768) && (ntc_rg178_e - ntc_rg178 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg178:
p_hyp_con_rs:			dw 0
ntc_rg178_e:
			IF ($ < 32768) && (ntc_rg179_e - ntc_rg179 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg179:
var_hyp_con_pg:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg179_e:
			IF ($ < 32768) && (ntc_rg180_e - ntc_rg180 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg180:
var_hyp_ccu:			dw 0
ntc_rg180_e:
			IF ($ < 32768) && (ntc_rg181_e - ntc_rg181 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg181:
var_hyp_nta:			dw 0
ntc_rg181_e:
			IF ($ < 32768) && (ntc_rg182_e - ntc_rg182 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg182:
var_hyp_ntb:			dw 0
ntc_rg182_e:
			IF ($ < 32768) && (ntc_rg183_e - ntc_rg183 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg183:
var_hyp_sco:			dw 0
ntc_rg183_e:
			IF ($ < 32768) && (ntc_rg184_e - ntc_rg184 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg184:
var_hyp_scc:			dw 0
ntc_rg184_e:
			IF ($ < 32768) && (ntc_rg185_e - ntc_rg185 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg185:
var_hyp_pon:			dw 0
ntc_rg185_e:
			IF ($ < 32768) && (ntc_rg186_e - ntc_rg186 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg186:
var_hyp_ntu:			dw 0
ntc_rg186_e:
			IF ($ < 32768) && (ntc_rg187_e - ntc_rg187 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg187:
p_hyp_say_rs:			dw 0
ntc_rg187_e:
			IF ($ < 32768) && (ntc_rg188_e - ntc_rg188 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg188:
var_hyp_say_p:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg188_e:
			IF ($ < 32768) && (ntc_rg189_e - ntc_rg189 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg189:
p_hyp_scr_rs:			dw 0
ntc_rg189_e:
			IF ($ < 32768) && (ntc_rg190_e - ntc_rg190 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg190:
var_hyp_scr_m:			dw 0, 0		; parameters, one block
ntc_rg190_e:
			IF ($ < 32768) && (ntc_rg191_e - ntc_rg191 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg191:
var_hyp_scw:			dw 0
ntc_rg191_e:
			IF ($ < 32768) && (ntc_rg192_e - ntc_rg192 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg192:
p_hyp_inks_rs:			dw 0
ntc_rg192_e:
			IF ($ < 32768) && (ntc_rg193_e - ntc_rg193 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg193:
var_hyp_inks_p:			dw 0, 0, 0		; parameters, one block
ntc_rg193_e:
			IF ($ < 32768) && (ntc_rg194_e - ntc_rg194 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg194:
p_hyp_keyrep_rs:			dw 0
ntc_rg194_e:
			IF ($ < 32768) && (ntc_rg195_e - ntc_rg195 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg195:
var_hyp_keyrep_f:			dw 0
ntc_rg195_e:
			IF ($ < 32768) && (ntc_rg196_e - ntc_rg196 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg196:
p_hyp_reply_rs:			dw 0
ntc_rg196_e:
			IF ($ < 32768) && (ntc_rg197_e - ntc_rg197 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg197:
var_hyp_reply_a:			dw 0, 0		; parameters, one block
ntc_rg197_e:
			IF ($ < 32768) && (ntc_rg198_e - ntc_rg198 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg198:
var_hyp_ra:			dw 0
ntc_rg198_e:
			IF ($ < 32768) && (ntc_rg199_e - ntc_rg199 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg199:
var_hyp_rhl:			dw 0
ntc_rg199_e:
			IF ($ < 32768) && (ntc_rg200_e - ntc_rg200 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg200:
p_hyp_fn_rs:			dw 0
ntc_rg200_e:
			IF ($ < 32768) && (ntc_rg201_e - ntc_rg201 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg201:
var_hyp_rfn:			dw 0
ntc_rg201_e:
			IF ($ < 32768) && (ntc_rg202_e - ntc_rg202 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg202:
p_hyp_arg_rs:			dw 0
ntc_rg202_e:
			IF ($ < 32768) && (ntc_rg203_e - ntc_rg203 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg203:
var_hyp_rde:			dw 0
ntc_rg203_e:
			IF ($ < 32768) && (ntc_rg204_e - ntc_rg204 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg204:
p_hyp_count_rs:			dw 0
ntc_rg204_e:
			IF ($ < 32768) && (ntc_rg205_e - ntc_rg205 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg205:
var_hyp_rcnt:			dw 0
ntc_rg205_e:
			IF ($ < 32768) && (ntc_rg206_e - ntc_rg206 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg206:
p_hyp_run_rs:			dw 0
ntc_rg206_e:
			IF ($ < 32768) && (ntc_rg207_e - ntc_rg207 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg207:
var_hyp_run_setting:			dw 0
ntc_rg207_e:
			IF ($ < 32768) && (ntc_rg208_e - ntc_rg208 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg208:
var_hyp_sps:			dw 0
ntc_rg208_e:
			IF ($ < 32768) && (ntc_rg209_e - ntc_rg209 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg209:
var_hyp_rrom:			dw 0
ntc_rg209_e:
			IF ($ < 32768) && (ntc_rg210_e - ntc_rg210 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg210:
var_hyp_slc:			dw 0
ntc_rg210_e:
			IF ($ < 32768) && (ntc_rg211_e - ntc_rg211 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg211:
var_hyp_rclr:			dw 0
ntc_rg211_e:
			IF ($ < 32768) && (ntc_rg212_e - ntc_rg212 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg212:
p_hyp_t300_rs:			dw 0
ntc_rg212_e:
			IF ($ < 32768) && (ntc_rg213_e - ntc_rg213 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg213:
p_hyp_vdu_rs:			dw 0
ntc_rg213_e:
			IF ($ < 32768) && (ntc_rg214_e - ntc_rg214 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg214:
var_hyp_vdu_on:			dw 0
ntc_rg214_e:
			IF ($ < 32768) && (ntc_rg215_e - ntc_rg215 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg215:
p_hyp_filecall_rs:			dw 0
ntc_rg215_e:
			IF ($ < 32768) && (ntc_rg216_e - ntc_rg216 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg216:
var_hyp_filecall_f:			dw 0, 0, 0, 0, 0, 0, 0		; parameters, one block
ntc_rg216_e:
			IF ($ < 32768) && (ntc_rg217_e - ntc_rg217 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg217:
var_hyp_hdr:			dw 0
ntc_rg217_e:
			IF ($ < 32768) && (ntc_rg218_e - ntc_rg218 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg218:
var_hyp_fin:			dw 0
ntc_rg218_e:
			IF ($ < 32768) && (ntc_rg219_e - ntc_rg219 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg219:
var_hyp_fout:			dw 0
ntc_rg219_e:
			IF ($ < 32768) && (ntc_rg220_e - ntc_rg220 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg220:
p_hyp_fileowns_rs:			dw 0
ntc_rg220_e:
			IF ($ < 32768) && (ntc_rg221_e - ntc_rg221 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg221:
p_hyp_fileshut_rs:			dw 0
ntc_rg221_e:
			IF ($ < 32768) && (ntc_rg222_e - ntc_rg222 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg222:
var_hyp_fileshut_slot:			dw 0
ntc_rg222_e:
			IF ($ < 32768) && (ntc_rg223_e - ntc_rg223 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg223:
var_hyp_svp:			dw 0
ntc_rg223_e:
			IF ($ < 32768) && (ntc_rg224_e - ntc_rg224 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg224:
p_hyp_svcvars_rs:			dw 0
ntc_rg224_e:
			IF ($ < 32768) && (ntc_rg225_e - ntc_rg225 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg225:
var_hyp_svcvars_vst:			dw 0, 0, 0, 0, 0		; parameters, one block
ntc_rg225_e:
			IF ($ < 32768) && (ntc_rg226_e - ntc_rg226 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg226:
var_hyp_svst:			dw 0
ntc_rg226_e:
			IF ($ < 32768) && (ntc_rg227_e - ntc_rg227 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg227:
var_hyp_svsg:			dw 0
ntc_rg227_e:
			IF ($ < 32768) && (ntc_rg228_e - ntc_rg228 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg228:
var_hyp_svns:			dw 0
ntc_rg228_e:
			IF ($ < 32768) && (ntc_rg229_e - ntc_rg229 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg229:
var_hyp_svfr:			dw 0
ntc_rg229_e:
			IF ($ < 32768) && (ntc_rg230_e - ntc_rg230 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg230:
var_hyp_svdp:			dw 0
ntc_rg230_e:
			IF ($ < 32768) && (ntc_rg231_e - ntc_rg231 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg231:
p_hyp_bootdrive_rs:			dw 0
ntc_rg231_e:
			IF ($ < 32768) && (ntc_rg232_e - ntc_rg232 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg232:
var_hyp_bootdrive_vdv:			dw 0
ntc_rg232_e:
			IF ($ < 32768) && (ntc_rg233_e - ntc_rg233 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg233:
var_hyp_svbd:			dw 0
ntc_rg233_e:
			IF ($ < 32768) && (ntc_rg234_e - ntc_rg234 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg234:
var_hyp_svdv:			dw 0
ntc_rg234_e:
			IF ($ < 32768) && (ntc_rg235_e - ntc_rg235 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg235:
p_hyp_svc_rs:			dw 0
ntc_rg235_e:
			IF ($ < 32768) && (ntc_rg236_e - ntc_rg236 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg236:
var_hyp_svc_t:			dw 0, 0, 0, 0		; parameters, one block
ntc_rg236_e:
			IF ($ < 32768) && (ntc_rg237_e - ntc_rg237 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg237:
var_hyp_pox:			dw 0
ntc_rg237_e:
			IF ($ < 32768) && (ntc_rg238_e - ntc_rg238 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg238:
var_hyp_poy:			dw 0
ntc_rg238_e:
			IF ($ < 32768) && (ntc_rg239_e - ntc_rg239 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg239:
p_hyp_drive_rs:			dw 0
ntc_rg239_e:
			IF ($ < 32768) && (ntc_rg240_e - ntc_rg240 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg240:
var_hyp_drive_letter:			dw 0
ntc_rg240_e:
			IF ($ < 32768) && (ntc_rg241_e - ntc_rg241 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg241:
p_hot_speed_rs:			dw 0
ntc_rg241_e:
			IF ($ < 32768) && (ntc_rg242_e - ntc_rg242 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg242:
var_hot_speed_f:			dw 0
ntc_rg242_e:
			IF ($ < 32768) && (ntc_rg243_e - ntc_rg243 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg243:
var_hot_dbl:			dw 0
ntc_rg243_e:
			IF ($ < 32768) && (ntc_rg244_e - ntc_rg244 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg244:
p_hot_slots_rs:			dw 0
ntc_rg244_e:
			IF ($ < 32768) && (ntc_rg245_e - ntc_rg245 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg245:
var_hot_ns:			dw 0
ntc_rg245_e:
			IF ($ < 32768) && (ntc_rg246_e - ntc_rg246 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg246:
p_hot_tick_rs:			dw 0
ntc_rg246_e:
			IF ($ < 32768) && (ntc_rg247_e - ntc_rg247 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg247:
var_hot_tick_k:			dw 0
ntc_rg247_e:
			IF ($ < 32768) && (ntc_rg248_e - ntc_rg248 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg248:
var_hot_tick_i:			dw 0
ntc_rg248_e:
			IF ($ < 32768) && (ntc_rg249_e - ntc_rg249 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg249:
var_hot_tick_j:			dw 0
ntc_rg249_e:
			IF ($ < 32768) && (ntc_rg250_e - ntc_rg250 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg250:
var_hot_ctl:			dw 0
ntc_rg250_e:
			IF ($ < 32768) && (ntc_rg251_e - ntc_rg251 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg251:
var_hot_row_row:			dw 0
ntc_rg251_e:
			IF ($ < 32768) && (ntc_rg252_e - ntc_rg252 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg252:
var_hot_last:			dw 0
ntc_rg252_e:
			IF ($ < 32768) && (ntc_rg253_e - ntc_rg253 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg253:
var_hot_one:			dw 0
ntc_rg253_e:
			IF ($ < 32768) && (ntc_rg254_e - ntc_rg254 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg254:
var_hot_pend:			dw 0
ntc_rg254_e:
			IF ($ < 32768) && (ntc_rg255_e - ntc_rg255 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg255:
var_hot_age:			dw 0
ntc_rg255_e:
			IF ($ < 32768) && (ntc_rg256_e - ntc_rg256 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg256:
p_hot_take_rs:			dw 0
ntc_rg256_e:
			IF ($ < 32768) && (ntc_rg257_e - ntc_rg257 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg257:
p_hot_control_rs:			dw 0
ntc_rg257_e:
			IF ($ < 32768) && (ntc_rg258_e - ntc_rg258 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg258:
p_hot_held_rs:			dw 0
ntc_rg258_e:
			IF ($ < 32768) && (ntc_rg259_e - ntc_rg259 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg259:
p_v9_probe_rs:			dw 0
ntc_rg259_e:
			IF ($ < 32768) && (ntc_rg260_e - ntc_rg260 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg260:
var_v9_vsp:			dw 0
ntc_rg260_e:
			IF ($ < 32768) && (ntc_rg261_e - ntc_rg261 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg261:
p_v9_init_rs:			dw 0
ntc_rg261_e:
			IF ($ < 32768) && (ntc_rg262_e - ntc_rg262 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg262:
var_v9_init_pal:			dw 0
ntc_rg262_e:
			IF ($ < 32768) && (ntc_rg263_e - ntc_rg263 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg263:
p_memory_bankpage_rs:			dw 0
ntc_rg263_e:
			IF ($ < 32768) && (ntc_rg264_e - ntc_rg264 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg264:
var_memory_bankpage_bank:			dw 0, 0		; parameters, one block
ntc_rg264_e:
			IF ($ < 32768) && (ntc_rg265_e - ntc_rg265 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg265:
tmp0:			dw 0
ntc_rg265_e:
			IF ($ < 32768) && (ntc_rg266_e - ntc_rg266 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg266:
tmp1:			dw 0
ntc_rg266_e:
			IF ($ < 32768) && (ntc_rg267_e - ntc_rg267 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg267:
tmp2:			dw 0
ntc_rg267_e:
			IF ($ < 32768) && (ntc_rg268_e - ntc_rg268 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg268:
tmp3:			dw 0
ntc_rg268_e:
			IF ($ < 32768) && (ntc_rg269_e - ntc_rg269 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg269:
tmp4:			dw 0
ntc_rg269_e:
			IF ($ < 32768) && (ntc_rg270_e - ntc_rg270 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg270:
tmp5:			dw 0
ntc_rg270_e:
			IF ($ < 32768) && (ntc_rg271_e - ntc_rg271 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg271:
tmp6:			dw 0
ntc_rg271_e:
			IF ($ < 32768) && (ntc_rg272_e - ntc_rg272 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg272:
tmp7:			dw 0
ntc_rg272_e:
			IF ($ < 32768) && (ntc_rg273_e - ntc_rg273 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg273:
			db 72			; capacity
stmp0:			ds 73
ntc_rg273_e:
			IF ($ < 32768) && (ntc_rg274_e - ntc_rg274 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg274:
			db 72			; capacity
stmp1:			ds 73
ntc_rg274_e:
			IF ($ < 32768) && (ntc_rg275_e - ntc_rg275 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg275:
ltmp0:			dw 0, 0
ntc_rg275_e:
			IF ($ < 32768) && (ntc_rg276_e - ntc_rg276 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg276:
ltmp1:			dw 0, 0
ntc_rg276_e:
			IF ($ < 32768) && (ntc_rg277_e - ntc_rg277 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg277:
ltmp2:			dw 0, 0

; numbers passed by address (read only)
ntc_rg277_e:
			IF ($ < 32768) && (ntc_rg278_e - ntc_rg278 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg278:
lit_1:			dw 1
ntc_rg278_e:
			IF ($ < 32768) && (ntc_rg279_e - ntc_rg279 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg279:
lit_0:			dw 0
ntc_rg279_e:
			IF ($ < 32768) && (ntc_rg280_e - ntc_rg280 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg280:
lit_85:			dw 85
ntc_rg280_e:
			IF ($ < 32768) && (ntc_rg281_e - ntc_rg281 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg281:
vp_arr_st:			dw arr_st
ntc_rg281_e:
			IF ($ < 32768) && (ntc_rg282_e - ntc_rg282 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg282:
vp_arr_sg:			dw arr_sg
ntc_rg282_e:
			IF ($ < 32768) && (ntc_rg283_e - ntc_rg283 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg283:
vp_var_ns:			dw var_ns
ntc_rg283_e:
			IF ($ < 32768) && (ntc_rg284_e - ntc_rg284 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg284:
vp_var_front:			dw var_front
ntc_rg284_e:
			IF ($ < 32768) && (ntc_rg285_e - ntc_rg285 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg285:
vp_var_dp:			dw var_dp
ntc_rg285_e:
			IF ($ < 32768) && (ntc_rg286_e - ntc_rg286 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg286:
vp_arr_rb:			dw arr_rb
ntc_rg286_e:
			IF ($ < 32768) && (ntc_rg287_e - ntc_rg287 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg287:
lit_99:			dw 99
ntc_rg287_e:
			IF ($ < 32768) && (ntc_rg288_e - ntc_rg288 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg288:
lit_255:			dw 255
ntc_rg288_e:
			IF ($ < 32768) && (ntc_rg289_e - ntc_rg289 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg289:
vp_var_dn:			dw var_dn
ntc_rg289_e:
			IF ($ < 32768) && (ntc_rg290_e - ntc_rg290 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg290:
lit_100:			dw 100
ntc_rg290_e:
			IF ($ < 32768) && (ntc_rg291_e - ntc_rg291 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg291:
lit_103:			dw 103
ntc_rg291_e:
			IF ($ < 32768) && (ntc_rg292_e - ntc_rg292 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg292:
lit_m4864:			dw -4864
ntc_rg292_e:
			IF ($ < 32768) && (ntc_rg293_e - ntc_rg293 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg293:
lit_256:			dw 256
ntc_rg293_e:
			IF ($ < 32768) && (ntc_rg294_e - ntc_rg294 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg294:
lit_102:			dw 102
ntc_rg294_e:
			IF ($ < 32768) && (ntc_rg295_e - ntc_rg295 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg295:
lit_128:			dw 128
ntc_rg295_e:
			IF ($ < 32768) && (ntc_rg296_e - ntc_rg296 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg296:
lit_m1:			dw -1
ntc_rg296_e:
			IF ($ < 32768) && (ntc_rg297_e - ntc_rg297 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg297:
lit_m2431:			dw -2431
ntc_rg297_e:
			IF ($ < 32768) && (ntc_rg298_e - ntc_rg298 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg298:
vp_arr_kd:			dw arr_kd
ntc_rg298_e:
			IF ($ < 32768) && (ntc_rg299_e - ntc_rg299 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg299:
lit_32:			dw 32
ntc_rg299_e:
			IF ($ < 32768) && (ntc_rg300_e - ntc_rg300 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg300:
vp_var_en:			dw var_en
ntc_rg300_e:
			IF ($ < 32768) && (ntc_rg301_e - ntc_rg301 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg301:
vp_arr_dv:			dw arr_dv
ntc_rg301_e:
			IF ($ < 32768) && (ntc_rg302_e - ntc_rg302 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg302:
lit_m2560:			dw -2560
ntc_rg302_e:
			IF ($ < 32768) && (ntc_rg303_e - ntc_rg303 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg303:
lit_2:			dw 2
ntc_rg303_e:
			IF ($ < 32768) && (ntc_rg304_e - ntc_rg304 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg304:
lit_7:			dw 7
ntc_rg304_e:
			IF ($ < 32768) && (ntc_rg305_e - ntc_rg305 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg305:
lit_8:			dw 8
ntc_rg305_e:
			IF ($ < 32768) && (ntc_rg306_e - ntc_rg306 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg306:
lit_34:			dw 34
ntc_rg306_e:
			IF ($ < 32768) && (ntc_rg307_e - ntc_rg307 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg307:
lit_110:			dw 110
ntc_rg307_e:
			IF ($ < 32768) && (ntc_rg308_e - ntc_rg308 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg308:
lit_116:			dw 116
ntc_rg308_e:
			IF ($ < 32768) && (ntc_rg309_e - ntc_rg309 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg309:
llit_65536:			dw 0, 1
ntc_rg309_e:
			IF ($ < 32768) && (ntc_rg310_e - ntc_rg310 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg310:
lit_3:			dw 3
ntc_rg310_e:
			IF ($ < 32768) && (ntc_rg311_e - ntc_rg311 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg311:
lit_m4352:			dw -4352
ntc_rg311_e:
			IF ($ < 32768) && (ntc_rg312_e - ntc_rg312 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg312:
lit_4096:			dw 4096
ntc_rg312_e:
			IF ($ < 32768) && (ntc_rg313_e - ntc_rg313 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg313:
lit_m3328:			dw -3328
ntc_rg313_e:
			IF ($ < 32768) && (ntc_rg314_e - ntc_rg314 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg314:
lit_768:			dw 768
ntc_rg314_e:
			IF ($ < 32768) && (ntc_rg315_e - ntc_rg315 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg315:
lit_5:			dw 5
ntc_rg315_e:
			IF ($ < 32768) && (ntc_rg316_e - ntc_rg316 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg316:
lit_6:			dw 6
ntc_rg316_e:
			IF ($ < 32768) && (ntc_rg317_e - ntc_rg317 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg317:
lit_m48:			dw -48
ntc_rg317_e:
			IF ($ < 32768) && (ntc_rg318_e - ntc_rg318 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg318:
lit_m2432:			dw -2432
ntc_rg318_e:
			IF ($ < 32768) && (ntc_rg319_e - ntc_rg319 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg319:
lit_m2427:			dw -2427
ntc_rg319_e:
			IF ($ < 32768) && (ntc_rg320_e - ntc_rg320 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg320:
lit_m3332:			dw -3332
ntc_rg320_e:
			IF ($ < 32768) && (ntc_rg321_e - ntc_rg321 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg321:
lit_4:			dw 4
ntc_rg321_e:
			IF ($ < 32768) && (ntc_rg322_e - ntc_rg322 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg322:
lit_m3330:			dw -3330
ntc_rg322_e:
			IF ($ < 32768) && (ntc_rg323_e - ntc_rg323 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg323:
lit_m2:			dw -2
ntc_rg323_e:
			IF ($ < 32768) && (ntc_rg324_e - ntc_rg324 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg324:
vp_arr_cybsys_b:			dw arr_cybsys_b
ntc_rg324_e:
			IF ($ < 32768) && (ntc_rg325_e - ntc_rg325 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg325:
lit_131:			dw 131
ntc_rg325_e:
			IF ($ < 32768) && (ntc_rg326_e - ntc_rg326 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg326:
vp_arr_cybsys_rn:			dw arr_cybsys_rn
ntc_rg326_e:
			IF ($ < 32768) && (ntc_rg327_e - ntc_rg327 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg327:
lit_35:			dw 35
ntc_rg327_e:
			IF ($ < 32768) && (ntc_rg328_e - ntc_rg328 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg328:
lit_36:			dw 36
ntc_rg328_e:
			IF ($ < 32768) && (ntc_rg329_e - ntc_rg329 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg329:
lit_20:			dw 20
ntc_rg329_e:
			IF ($ < 32768) && (ntc_rg330_e - ntc_rg330 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg330:
lit_41:			dw 41
ntc_rg330_e:
			IF ($ < 32768) && (ntc_rg331_e - ntc_rg331 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg331:
llit_256:			dw 256, 0
ntc_rg331_e:
			IF ($ < 32768) && (ntc_rg332_e - ntc_rg332 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg332:
lit_16:			dw 16
ntc_rg332_e:
			IF ($ < 32768) && (ntc_rg333_e - ntc_rg333 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg333:
lit_17:			dw 17
ntc_rg333_e:
			IF ($ < 32768) && (ntc_rg334_e - ntc_rg334 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg334:
lit_18:			dw 18
ntc_rg334_e:
			IF ($ < 32768) && (ntc_rg335_e - ntc_rg335 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg335:
lit_19:			dw 19
ntc_rg335_e:
			IF ($ < 32768) && (ntc_rg336_e - ntc_rg336 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg336:
lit_28:			dw 28
ntc_rg336_e:
			IF ($ < 32768) && (ntc_rg337_e - ntc_rg337 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg337:
lit_29:			dw 29
ntc_rg337_e:
			IF ($ < 32768) && (ntc_rg338_e - ntc_rg338 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg338:
lit_30:			dw 30
ntc_rg338_e:
			IF ($ < 32768) && (ntc_rg339_e - ntc_rg339 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg339:
lit_31:			dw 31
ntc_rg339_e:
			IF ($ < 32768) && (ntc_rg340_e - ntc_rg340 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg340:
lit_33:			dw 33
ntc_rg340_e:
			IF ($ < 32768) && (ntc_rg341_e - ntc_rg341 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg341:
vp_arr_cybsys_pm:			dw arr_cybsys_pm

ntc_rg341_e:
			IF ($ < 32768) && (ntc_rg342_e - ntc_rg342 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg342:
; ============================================================
; Strings
; ============================================================

ntc_rg342_e:
			IF ($ < 32768) && (ntc_rg343_e - ntc_rg343 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg343:
str0:			db "NOV9990", 0
ntc_rg343_e:
			IF ($ < 32768) && (ntc_rg344_e - ntc_rg344 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg344:
str1:			db "CyborgOS needs 320K", 0
ntc_rg344_e:
			IF ($ < 32768) && (ntc_rg345_e - ntc_rg345 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg345:
str2:			db "Press a key", 0
ntc_rg345_e:
			IF ($ < 32768) && (ntc_rg346_e - ntc_rg346 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg346:
str3:			db 0
ntc_rg346_e:
			IF ($ < 32768) && (ntc_rg347_e - ntc_rg347 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg347:
str4:			db " KEYREP ", 0
ntc_rg347_e:
			IF ($ < 32768) && (ntc_rg348_e - ntc_rg348 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg348:
str5:			db "KERNEL.CYB", 0
ntc_rg348_e:
			IF ($ < 32768) && (ntc_rg349_e - ntc_rg349 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg349:
str6:			db "CyborgOS: no KERNEL.CYB", 0
ntc_rg349_e:
			IF ($ < 32768) && (ntc_rg350_e - ntc_rg350 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg350:
str7:			db "CyborgOS: the kernel ended", 0
ntc_rg350_e:
			IF ($ < 32768) && (ntc_rg351_e - ntc_rg351 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg351:
str8:			db "CyborgOS ended, ", 0
ntc_rg351_e:
			IF ($ < 32768) && (ntc_rg352_e - ntc_rg352 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg352:
str9:			db " programs ran", 0
ntc_rg352_e:
			IF ($ < 32768) && (ntc_rg353_e - ntc_rg353 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg353:
str10:			db "esxDOS", 0
ntc_rg353_e:
			IF ($ < 32768) && (ntc_rg354_e - ntc_rg354 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg354:
str11:			db "UniDOS", 0

ntc_rg354_e:
			IF ($ < 32768) && (ntc_rg355_e - ntc_rg355 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg355:
; ============================================================
; Keyword library (used)
; ============================================================

ntc_rg355_e:
			IF ($ < 32768) && (ntc_rg356_e - ntc_rg356 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg356:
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

ntc_rg356_e:
			IF ($ < 32768) && (ntc_rg357_e - ntc_rg357 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg357:
;## ntc_d_gnlo @data
ntc_gnlo:		db 0			; ntc_getn: low byte

ntc_rg357_e:
			IF ($ < 32768) && (ntc_rg358_e - ntc_rg358 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg358:
;## ntc_d_nmode @data
ntc_nmode:		db 0			; 1 = running in normal mode (waits let interrupts in)

ntc_rg358_e:
			IF ($ < 32768) && (ntc_rg359_e - ntc_rg359 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg359:
;## ntc_d_div @data
ntc_mode:		db 0			; div mode 0=quotient 1=remainder
ntc_sgnq:		db 0			; quotient sign (bit 7)
ntc_sgnr:		db 0			; remainder sign (bit 7)

ntc_rg359_e:
			IF ($ < 32768) && (ntc_rg360_e - ntc_rg360 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg360:
;## ntc_d_lead @data
ntc_lead:		db 0			; printint: digit seen

ntc_rg360_e:
			IF ($ < 32768) && (ntc_rg361_e - ntc_rg361 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg361:
;## ntc_d_sptr @data
ntc_sptr:		dw 0			; printbuf: text pointer

ntc_rg361_e:
			IF ($ < 32768) && (ntc_rg362_e - ntc_rg362 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg362:
;## ntc_d_iptr @data
ntc_iptr:		dw 0			; gets: buffer pointer
ntc_ilink:		dw 0			; gets: where to go when done

ntc_rg362_e:
			IF ($ < 32768) && (ntc_rg363_e - ntc_rg363 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg363:
;## ntc_d_ivar @data
ntc_ivar:		dw 0			; inputint / inkey: dest var

ntc_rg363_e:
			IF ($ < 32768) && (ntc_rg364_e - ntc_rg364 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg364:
;## ntc_d_aptr @data
ntc_aptr:		dw 0			; atoi: text pointer

ntc_rg364_e:
			IF ($ < 32768) && (ntc_rg365_e - ntc_rg365 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg365:
;## ntc_d_hook @data
ntc_hookon:		db 0			; 1 = the Interrupt hook may run (set, and not running now)
ntc_hookset:	db 0			; 1 = an Interrupt hook is set
ntc_hookpend:	db 0			; 1 = an interrupt came, the hook runs at the next safe point
ntc_hook:		dw 0			; the hook Sub's call stub

ntc_rg365_e:
			IF ($ < 32768) && (ntc_rg366_e - ntc_rg366 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg366:
;## ntc_d_hostix @data
ntc_hostix:		dw 0			; host platforms: IX kept over a firmware / BDOS call

ntc_rg366_e:
			IF ($ < 32768) && (ntc_rg367_e - ntc_rg367 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg367:
;## ntc_d_rampt @data
ntc_rampt:		dw #7FC0		; the gate array's RAM setting now (B = port, C = value): the
								; Memory class keeps it, Graphics puts it back after drawing

ntc_rg367_e:
			IF ($ < 32768) && (ntc_rg368_e - ntc_rg368 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg368:
;## ntc_d_numbuf @data
ntc_numbuf:		ds 14			; printint / long print: digits (+ spaces for Option VBPrint)

ntc_rg368_e:
			IF ($ < 32768) && (ntc_rg369_e - ntc_rg369 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg369:
;## ntc_d_inbuf @data
				db 40			; ntc_inbuf's capacity (as every string variable has)
ntc_inbuf:		ds 41			; inputint: typed text

ntc_rg369_e:
			IF ($ < 32768) && (ntc_rg370_e - ntc_rg370 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg370:
;## kw_stop ntc_data ntc_plat_exit @shared
kw_stop:
			ld ix, ntc_stop_back
			jp ntc_plat_exit
ntc_stop_back:
			ld sp, (ntc_csp)
			ei
			ret

ntc_rg370_e:
			IF ($ < 32768) && (ntc_rg371_e - ntc_rg371 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg371:
;## kw_waitkey ntc_data ntc_plat_key
; kw_waitkey - wait for a key (Option PressAnyKeyOnEnd, before kw_stop)
kw_waitkey:
			ld ix, ntc_next
			jp ntc_plat_getkey

ntc_rg371_e:
			IF ($ < 32768) && (ntc_rg372_e - ntc_rg372 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg372:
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

ntc_rg372_e:
			IF ($ < 32768) && (ntc_rg373_e - ntc_rg373 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg373:
;## kw_goto_iffalse (normal mode copy)
;kw_goto_iffalse, <label>  - branch if NZ (false)
kw_goto_iffalse_n:
			pop hl
			jp z, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg373_e:
			IF ($ < 32768) && (ntc_rg374_e - ntc_rg374 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg374:
;## kw_goto_iftrue (normal mode copy)
;kw_goto_iftrue, <label>  - branch if Z (true)
kw_goto_iftrue_n:
			pop hl
			jp nz, ntc_xn
			ld sp, hl
			jp ntc_xn

ntc_rg374_e:
			IF ($ < 32768) && (ntc_rg375_e - ntc_rg375 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg375:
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

ntc_rg375_e:
			IF ($ < 32768) && (ntc_rg376_e - ntc_rg376 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg376:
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

ntc_rg376_e:
			IF ($ < 32768) && (ntc_rg377_e - ntc_rg377 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg377:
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

ntc_rg377_e:
			IF ($ < 32768) && (ntc_rg378_e - ntc_rg378 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg378:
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

ntc_rg378_e:
			IF ($ < 32768) && (ntc_rg379_e - ntc_rg379 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg379:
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

ntc_rg379_e:
			IF ($ < 32768) && (ntc_rg380_e - ntc_rg380 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg380:
;## kw_ltov
;kw_ltov, <literal>, <destvar>
kw_ltov:
			pop de
			pop hl
			ld (hl), e
			inc hl
			ld (hl), d
			ret

ntc_rg380_e:
			IF ($ < 32768) && (ntc_rg381_e - ntc_rg381 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg381:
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

ntc_rg381_e:
			IF ($ < 32768) && (ntc_rg382_e - ntc_rg382 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg382:
;## kw_ztov
;kw_ztov, <destvar>
kw_ztov:
			xor a
			pop hl
			ld (hl), a
			inc hl
			ld (hl), a
			ret

ntc_rg382_e:
			IF ($ < 32768) && (ntc_rg383_e - ntc_rg383 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg383:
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

ntc_rg383_e:
			IF ($ < 32768) && (ntc_rg384_e - ntc_rg384 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg384:
;## kw_inc
;kw_inc, <var>
kw_inc:
			pop hl
			inc (hl)
			ret nz
			inc hl
			inc (hl)
			ret

ntc_rg384_e:
			IF ($ < 32768) && (ntc_rg385_e - ntc_rg385 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg385:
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

ntc_rg385_e:
			IF ($ < 32768) && (ntc_rg386_e - ntc_rg386 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg386:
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

ntc_rg386_e:
			IF ($ < 32768) && (ntc_rg387_e - ntc_rg387 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg387:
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

ntc_rg387_e:
			IF ($ < 32768) && (ntc_rg388_e - ntc_rg388 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg388:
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

ntc_rg388_e:
			IF ($ < 32768) && (ntc_rg389_e - ntc_rg389 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg389:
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

ntc_rg389_e:
			IF ($ < 32768) && (ntc_rg390_e - ntc_rg390 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg390:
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

ntc_rg390_e:
			IF ($ < 32768) && (ntc_rg391_e - ntc_rg391 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg391:
;## kw_mulvl ntc_mul
;kw_mulvl, <var>, <literal>, <destvar>
kw_mulvl:
			pop hl
			ld c, (hl)
			inc hl
			ld b, (hl)
			pop de
			jp ntc_mul

ntc_rg391_e:
			IF ($ < 32768) && (ntc_rg392_e - ntc_rg392 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg392:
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

ntc_rg392_e:
			IF ($ < 32768) && (ntc_rg393_e - ntc_rg393 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg393:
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

ntc_rg393_e:
			IF ($ < 32768) && (ntc_rg394_e - ntc_rg394 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg394:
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

ntc_rg394_e:
			IF ($ < 32768) && (ntc_rg395_e - ntc_rg395 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg395:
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

ntc_rg395_e:
			IF ($ < 32768) && (ntc_rg396_e - ntc_rg396 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg396:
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

ntc_rg396_e:
			IF ($ < 32768) && (ntc_rg397_e - ntc_rg397 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg397:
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

ntc_rg397_e:
			IF ($ < 32768) && (ntc_rg398_e - ntc_rg398 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg398:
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

ntc_rg398_e:
			IF ($ < 32768) && (ntc_rg399_e - ntc_rg399 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg399:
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

ntc_rg399_e:
			IF ($ < 32768) && (ntc_rg400_e - ntc_rg400 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg400:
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

ntc_rg400_e:
			IF ($ < 32768) && (ntc_rg401_e - ntc_rg401 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg401:
;## kw_scpltvl ntc_cmp
;kw_scpltvl, <var>, <literal>
kw_scpltvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_slt

ntc_rg401_e:
			IF ($ < 32768) && (ntc_rg402_e - ntc_rg402 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg402:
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

ntc_rg402_e:
			IF ($ < 32768) && (ntc_rg403_e - ntc_rg403 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg403:
;## kw_scplevl ntc_cmp
kw_scplevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sle

ntc_rg403_e:
			IF ($ < 32768) && (ntc_rg404_e - ntc_rg404 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg404:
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

ntc_rg404_e:
			IF ($ < 32768) && (ntc_rg405_e - ntc_rg405 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg405:
;## kw_scpgtvl ntc_cmp
kw_scpgtvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sgt

ntc_rg405_e:
			IF ($ < 32768) && (ntc_rg406_e - ntc_rg406 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg406:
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

ntc_rg406_e:
			IF ($ < 32768) && (ntc_rg407_e - ntc_rg407 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg407:
;## kw_scpgevl ntc_cmp
kw_scpgevl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_sge

ntc_rg407_e:
			IF ($ < 32768) && (ntc_rg408_e - ntc_rg408 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg408:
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

ntc_rg408_e:
			IF ($ < 32768) && (ntc_rg409_e - ntc_rg409 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg409:
;## kw_cpeqvl ntc_cmp
kw_cpeqvl:
			pop hl
			ld e, (hl)
			inc hl
			ld d, (hl)
			pop hl
			jp ntc_cmp_eq

ntc_rg409_e:
			IF ($ < 32768) && (ntc_rg410_e - ntc_rg410 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg410:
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

ntc_rg410_e:
			IF ($ < 32768) && (ntc_rg411_e - ntc_rg411 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg411:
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

ntc_rg411_e:
			IF ($ < 32768) && (ntc_rg412_e - ntc_rg412 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg412:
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

ntc_rg412_e:
			IF ($ < 32768) && (ntc_rg413_e - ntc_rg413 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg413:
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

ntc_rg413_e:
			IF ($ < 32768) && (ntc_rg414_e - ntc_rg414 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg414:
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

ntc_rg414_e:
			IF ($ < 32768) && (ntc_rg415_e - ntc_rg415 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg415:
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

ntc_rg415_e:
			IF ($ < 32768) && (ntc_rg416_e - ntc_rg416 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg416:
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

ntc_rg416_e:
			IF ($ < 32768) && (ntc_rg417_e - ntc_rg417 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg417:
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

ntc_rg417_e:
			IF ($ < 32768) && (ntc_rg418_e - ntc_rg418 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg418:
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

ntc_rg418_e:
			IF ($ < 32768) && (ntc_rg419_e - ntc_rg419 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg419:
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

ntc_rg419_e:
			IF ($ < 32768) && (ntc_rg420_e - ntc_rg420 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg420:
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

ntc_rg420_e:
			IF ($ < 32768) && (ntc_rg421_e - ntc_rg421 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg421:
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

ntc_rg421_e:
			IF ($ < 32768) && (ntc_rg422_e - ntc_rg422 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg422:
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

ntc_rg422_e:
			IF ($ < 32768) && (ntc_rg423_e - ntc_rg423 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg423:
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

ntc_rg423_e:
			IF ($ < 32768) && (ntc_rg424_e - ntc_rg424 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg424:
;## kw_printstrvar ntc_printbuf
;kw_printstrvar, <straddr>
kw_printstrvar:
			pop hl
			ld (ntc_sptr), hl
			jp ntc_printbuf

ntc_rg424_e:
			IF ($ < 32768) && (ntc_rg425_e - ntc_rg425 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg425:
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

ntc_rg425_e:
			IF ($ < 32768) && (ntc_rg426_e - ntc_rg426 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg426:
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

ntc_rg426_e:
			IF ($ < 32768) && (ntc_rg427_e - ntc_rg427 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg427:
;## kw_printnl0 ntc_data ntc_plat_screen
;kw_printnl0  - new line unless the cursor is at the start of a line
kw_printnl0:
			ld a, (ntc_curx)
			or a
			ret z
			ld ix, ntc_next
			jp ntc_plat_newline

ntc_rg427_e:
			IF ($ < 32768) && (ntc_rg428_e - ntc_rg428 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg428:
;## kw_printnl ntc_data ntc_plat_screen
;kw_printnl
kw_printnl:
			ld ix, ntc_next
			jp ntc_plat_newline

ntc_rg428_e:
			IF ($ < 32768) && (ntc_rg429_e - ntc_rg429 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg429:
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

ntc_rg429_e:
			IF ($ < 32768) && (ntc_rg430_e - ntc_rg430 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg430:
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

ntc_rg430_e:
			IF ($ < 32768) && (ntc_rg431_e - ntc_rg431 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg431:
;## kw_model ntc_data ntc_plat_screen
;kw_model, <literal>  - 0, 1 or 2, clears the screen
kw_model:
			pop hl
			ld a, l
			ld ix, ntc_next
			jp ntc_plat_mode

ntc_rg431_e:
			IF ($ < 32768) && (ntc_rg432_e - ntc_rg432 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg432:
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

ntc_rg432_e:
			IF ($ < 32768) && (ntc_rg433_e - ntc_rg433 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg433:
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

ntc_rg433_e:
			IF ($ < 32768) && (ntc_rg434_e - ntc_rg434 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg434:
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

ntc_rg434_e:
			IF ($ < 32768) && (ntc_rg435_e - ntc_rg435 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg435:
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

ntc_rg435_e:
			IF ($ < 32768) && (ntc_rg436_e - ntc_rg436 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg436:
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

ntc_rg436_e:
			IF ($ < 32768) && (ntc_rg437_e - ntc_rg437 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg437:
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

ntc_rg437_e:
			IF ($ < 32768) && (ntc_rg438_e - ntc_rg438 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg438:
;## kw_strval ntc_atoi
;kw_strval, <src>, <destvar>  - Val(src): decimal or &H hex
kw_strval:
			pop hl
			pop de
			ld (ntc_ivar), de
			jp ntc_atoi_hl

ntc_rg438_e:
			IF ($ < 32768) && (ntc_rg439_e - ntc_rg439 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg439:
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

ntc_rg439_e:
			IF ($ < 32768) && (ntc_rg440_e - ntc_rg440 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg440:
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

ntc_rg440_e:
			IF ($ < 32768) && (ntc_rg441_e - ntc_rg441 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg441:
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

ntc_rg441_e:
			IF ($ < 32768) && (ntc_rg442_e - ntc_rg442 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg442:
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

ntc_rg442_e:
			IF ($ < 32768) && (ntc_rg443_e - ntc_rg443 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg443:
;## ntc_buf2k
ntc_buf	equ 16256		; Option Buffer: the buffer outside the program

ntc_rg443_e:
			IF ($ < 32768) && (ntc_rg444_e - ntc_rg444 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg444:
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

ntc_rg444_e:
			IF ($ < 32768) && (ntc_rg445_e - ntc_rg445 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg445:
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

ntc_rg445_e:
			IF ($ < 32768) && (ntc_rg446_e - ntc_rg446 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg446:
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

ntc_rg446_e:
			IF ($ < 32768) && (ntc_rg447_e - ntc_rg447 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg447:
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

ntc_rg447_e:
			IF ($ < 32768) && (ntc_rg448_e - ntc_rg448 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg448:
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

ntc_rg448_e:
			IF ($ < 32768) && (ntc_rg449_e - ntc_rg449 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg449:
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

ntc_rg449_e:
			IF ($ < 32768) && (ntc_rg450_e - ntc_rg450 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg450:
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

ntc_rg450_e:
			IF ($ < 32768) && (ntc_rg451_e - ntc_rg451 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg451:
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

ntc_rg451_e:
			IF ($ < 32768) && (ntc_rg452_e - ntc_rg452 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg452:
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

ntc_rg452_e:
			IF ($ < 32768) && (ntc_rg453_e - ntc_rg453 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg453:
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

ntc_rg453_e:
			IF ($ < 32768) && (ntc_rg454_e - ntc_rg454 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg454:
;## ntc_msx_data @shared
NTC_MSXIRQ	equ #C000		; the interrupt stub (page 3: what the BIOS can call)
ntc_irqv:		dw 0			; interrupt classes' counting (ntc_isl_tick), 0 = none
ntc_msxhk:		ds 5			; H.TIMI's 5 bytes as they were
ntc_msxiq:		db 0			; 1 = H.TIMI is normal mode's

ntc_rg454_e:
			IF ($ < 32768) && (ntc_rg455_e - ntc_rg455 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg455:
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

ntc_rg455_e:
			IF ($ < 32768) && (ntc_rg456_e - ntc_rg456 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg456:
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

ntc_rg456_e:
			IF ($ < 32768) && (ntc_rg457_e - ntc_rg457 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg457:
;## ntc_plat_memtop ntc_plat_data
; ntc_plat_memtop - HL = the first byte the Memory class's Small heap must not
; use: the real stack's 512 bytes under #C000. Called with call / ret
ntc_plat_memtop:
			ld hl, #C000 - 512
			ret

ntc_rg457_e:
			IF ($ < 32768) && (ntc_rg458_e - ntc_rg458 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg458:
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
; compiler: 0 none, 1 VT52, 2 ANSI, 3 ADM-3A, 4 Televideo; StdIO.SetTerminal
; changes it while the program runs). Mode does nothing. 80
; columns are counted for Tab; the terminal does its own wrapping.
; ============================================================
; ============================================================

ntc_rg458_e:
			IF ($ < 32768) && (ntc_rg459_e - ntc_rg459 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg459:
;## ntc_plat_data
ntc_curx:		db 0			; column (0 based) - counted for Tab
ntc_cury:		db 0			; not used (a stream has no rows)
ntc_scols:		db 80			; columns
ntc_bdosa:		db 0			; ntc_bdos: A on return
ntc_smode:		db 2			; screen mode (Graphics on an Amstrad CPC: CP/M's console is mode 2)
ntc_cpmtop:		dw #FFFF		; the heap's top if lower than the BDOS (Graphics on CP/M Plus: GFH_AT)
									; the arrays after them (ntc_bssfrom)

ntc_rg459_e:
			IF ($ < 32768) && (ntc_rg460_e - ntc_rg460 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg460:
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

ntc_rg460_e:
			IF ($ < 32768) && (ntc_rg461_e - ntc_rg461 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg461:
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

ntc_rg461_e:
			IF ($ < 32768) && (ntc_rg462_e - ntc_rg462 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg462:
;## ntc_plat_mode @unit ntc_plat_screen ntc_plat_bdos ntc_plat_data ntc_data
; ntc_plat_mode - nothing on a terminal
ntc_plat_mode:
			jp (ix)

ntc_rg462_e:
			IF ($ < 32768) && (ntc_rg463_e - ntc_rg463 + $ > 16256)	; fwdref-ok
			ds #4000 - $		; the window data (; @window), from #4000
			ntc_windata
			ASSERT $ <= 32768, "the window data (; @window) must fit in the window"
			ds 32768 - $		; Option Memory Reserved #3F80-#7FFF: round it
			ENDIF
ntc_rg463:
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


ntc_rg463_e:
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
			DISPLAY "NTC memory: Reserved #3F80-#3FFF (Option Buffer)"
			DISPLAY "NTC memory: Paged #4000-#7FFF from bank 1 - Reserved too: nothing under it"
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
			ASSERT (ntc_free <= 16384) || (ntc_bss >= 32768), "the program (or its arrays) reaches into Option Memory Reserved #4000-#7FFF (Main.bas line 28)"
			ASSERT (ntc_free <= 16256) || (ntc_bss >= 16384), "the program (or its arrays) reaches into Option Memory Reserved #3F80-#3FFF (Main.bas line 29)"
; Option Memory Paged: the arrays (data) must stay out of these
			ASSERT (ntc_free <= ntc_bss) || (ntc_free <= 16384) || (ntc_bss >= 32768), "the arrays reach into Option Memory Paged #4000-#7FFF (Main.bas line 27)"