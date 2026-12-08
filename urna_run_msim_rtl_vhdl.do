transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/contador_voto.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/decodificador_seg7.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/detector_borda.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/binario_para_bcd.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/maquina_urna.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/validador.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/sincronizador_botao.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/registrador_voto.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/temporizador.vhd}
vcom -93 -work work {/home/joao/Downloads/blala/Lab-trabalho/LAB_Trabalho/urna.vhd}

