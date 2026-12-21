LAB2 - Begayushchiy svetodiod (level 1)
========================================

1. Vivado -> Create Project -> RTL Project
2. Part: xc7a35tcpg236-1 (Basys3)
3. Add Sources -> Design: border_det.v, shift_reg.v, tick_gen.v,
   result_cnt.v, seg_driver.v, top_lab2.v
4. Add Sources -> Simulation: tb_*.v
5. Add Sources -> Constraints: basys3.xdc
6. Set top_lab2 as Top
7. Run Simulation -> Behavioral Simulation (each tb) -> TEST PASSED
8. Open Elaborated Design -> Schematic (screenshot)
9. Run Synthesis -> Open Synthesized Design -> Report Utilization
10. Run Implementation -> Generate Bitstream
11. Open Hardware Manager -> Auto Connect -> Program Device
12. Check on board:
    btnC = reset
    btnU = enable
    btnL = direction
    LED = position
    SSD = result