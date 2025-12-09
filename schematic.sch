# File saved with Nlview 6.8.5  2018-01-30 bk=1.4354 VDI=40 GEI=35 GUI=JA:1.6 non-TLS-threadsafe
# 
# non-default properties - (restore without -noprops)
property attrcolor #000000
property attrfontsize 8
property autobundle 1
property backgroundcolor #ffffff
property boxcolor0 #000000
property boxcolor1 #000000
property boxcolor2 #000000
property boxinstcolor #000000
property boxpincolor #000000
property buscolor #808080
property closeenough 5
property createnetattrdsp 2048
property decorate 1
property elidetext 40
property fillcolor1 #000000
property fillcolor2 #ff0000
property fillcolor3 #f0f0f0
property gatecellname 2
property instattrmax 30
property instdrag 15
property instorder 1
property marksize 12
property maxfontsize 12
property maxzoom 5
property netcolor #99cc00
property objecthighlight0 #ff00ff
property objecthighlight1 #ffff00
property objecthighlight2 #00ff00
property objecthighlight3 #ff6666
property objecthighlight4 #0000ff
property objecthighlight5 #ffc800
property objecthighlight7 #00ffff
property objecthighlight8 #ff00ff
property objecthighlight9 #ccccff
property objecthighlight10 #0ead00
property objecthighlight11 #cefc00
property objecthighlight12 #9e2dbe
property objecthighlight13 #ba6a29
property objecthighlight14 #fc0188
property objecthighlight15 #02f990
property objecthighlight16 #f1b0fb
property objecthighlight17 #fec004
property objecthighlight18 #149bff
property objecthighlight19 #eb591b
property overlapcolor #99cc00
property pbuscolor #000000
property pbusnamecolor #000000
property pinattrmax 20
property pinorder 2
property pinpermute 0
property portcolor #000000
property portnamecolor #000000
property ripindexfontsize 8
property rippercolor #000000
property rubberbandcolor #000000
property rubberbandfontsize 12
property selectattr 0
property selectionappearance 2
property selectioncolor #0000ff
property sheetheight 44
property sheetwidth 68
property showmarks 1
property shownetname 0
property showpagenumbers 1
property showripindex 4
property timelimit 1
#
module new heisenberg_packet_engine work:heisenberg_packet_engine:NOFILE -nosplit
load symbol heisenberg_compensator work:heisenberg_compensator:NOFILE HIERBOX pin clk input.left pin rst_n input.left pinBus actual_delta_p output.right [3:0] pinBus actual_delta_x output.right [3:0] pinBus observer_probe_mask input.left [11:0] pinBus quantum_state output.right [11:0] pinBus requested_delta_x input.left [3:0] boxcolor 1 fillcolor 2 minwidth 13%
load symbol heisenberg_gearbox work:heisenberg_gearbox:NOFILE HIERBOX pin clk input.left pin ready output.right pin rst_n input.left pin valid_in input.left pinBus data_in input.left [11:0] pinBus delta_x input.left [3:0] pinBus lane_out output.right [11:0] pinBus lane_valid output.right [11:0] boxcolor 1 fillcolor 2 minwidth 13%
load symbol heisenberg_scrambler work:heisenberg_scrambler:NOFILE HIERBOX pin clk input.left pin rst_n input.left pinBus data_in input.left [11:0] pinBus data_out output.right [11:0] pinBus delta_p input.left [3:0] boxcolor 1 fillcolor 2 minwidth 13%
load symbol OBUF hdi_primitives[11:8] BUF pinBus O output [11:8] pinBus I input [11:8] fillcolor 1 sandwich 3 prop @bundle 4
load port valid_in input -pg 1 -y 160
load port clk input -pg 1 -y 60
load port ready_out output -pg 1 -y 180
load port rst_n input -pg 1 -y 120
load portBus actual_delta_x_out output [3:0] -attr @name actual_delta_x_out[3:0] -pg 1 -y 240
load portBus observer_probe_mask input [11:0] -attr @name observer_probe_mask[11:0] -pg 1 -y 280
load portBus quantum_state_out output [11:0] -attr @name quantum_state_out[11:0] -pg 1 -y 300
load portBus requested_delta_x input [3:0] -attr @name requested_delta_x[3:0] -pg 1 -y 300
load portBus actual_delta_p_out output [3:0] -attr @name actual_delta_p_out[3:0] -pg 1 -y 220
load portBus payload_in input [11:0] -attr @name payload_in[11:0] -pg 1 -y 80
load portBus lane_valid output [11:0] -attr @name lane_valid[11:0] -pg 1 -y 200
load portBus lanes_out output [11:0] -attr @name lanes_out[11:0] -pg 1 -y 60
load inst compensator heisenberg_compensator work:heisenberg_compensator:NOFILE -autohide -attr @cell(#000000) heisenberg_compensator -pinAttr clk @attr SL=N/A -pinAttr rst_n @attr SL=N/A -pinBusAttr actual_delta_p @name actual_delta_p[3:0] -pinBusAttr actual_delta_p @attr SL=N/A -pinBusAttr actual_delta_x @name actual_delta_x[3:0] -pinBusAttr actual_delta_x @attr SL=N/A -pinBusAttr observer_probe_mask @name observer_probe_mask[11:0] -pinBusAttr observer_probe_mask @attr SL=N/A -pinBusAttr quantum_state @name quantum_state[11:0] -pinBusAttr quantum_state @attr SL=N/A -pinBusAttr requested_delta_x @name requested_delta_x[3:0] -pinBusAttr requested_delta_x @attr SL=N/A -pg 1 -lvl 2 -y 250
load inst lane_valid[11:8]_OBUF_inst OBUF hdi_primitives[11:8] -autohide -attr @cell(#000000) OBUF -pinBusAttr O @attr {FO=1, SL=N/A} -pinBusAttr I @attr {FO=37, SL=N/A} -pg 1 -lvl 3 -y 100
load inst scrambler heisenberg_scrambler work:heisenberg_scrambler:NOFILE -autohide -attr @cell(#000000) heisenberg_scrambler -pinAttr clk @attr SL=N/A -pinAttr rst_n @attr SL=N/A -pinBusAttr data_in @name data_in[11:0] -pinBusAttr data_in @attr SL=N/A -pinBusAttr data_out @name data_out[11:0] -pinBusAttr data_out @attr SL=N/A -pinBusAttr delta_p @name delta_p[3:0] -pinBusAttr delta_p @attr SL=N/A -pg 1 -lvl 1 -y 50
load inst gearbox heisenberg_gearbox work:heisenberg_gearbox:NOFILE -autohide -attr @cell(#000000) heisenberg_gearbox -pinAttr clk @attr SL=N/A -pinAttr ready @attr SL=N/A -pinAttr rst_n @attr SL=N/A -pinAttr valid_in @attr SL=N/A -pinBusAttr data_in @name data_in[11:0] -pinBusAttr data_in @attr SL=N/A -pinBusAttr delta_x @name delta_x[3:0] -pinBusAttr delta_x @attr SL=N/A -pinBusAttr lane_out @name lane_out[11:0] -pinBusAttr lane_out @attr SL=N/A -pinBusAttr lane_valid @name lane_valid[11:0] -pinBusAttr lane_valid @attr SL=N/A -pg 1 -lvl 2 -y 50
load net scrambled_data[1] -attr @rip data_out[1] -pin gearbox data_in[1] -pin scrambler data_out[1]
load net observer_probe_mask[0] -attr @rip observer_probe_mask[0] -pin compensator observer_probe_mask[0] -port observer_probe_mask[0]
load net lane_valid_OBUF[7] -attr @rip lane_valid[7] -pin gearbox lane_valid[7] -port lane_valid[7]
load net lanes_out[9] -attr @rip lane_out[9] -pin gearbox lane_out[9] -port lanes_out[9]
load net lanes_out[4] -attr @rip lane_out[4] -pin gearbox lane_out[4] -port lanes_out[4]
load net quantum_state_out[8] -attr @rip quantum_state[8] -pin compensator quantum_state[8] -port quantum_state_out[8]
load net lanes_out[11] -attr @rip lane_out[11] -pin gearbox lane_out[11] -port lanes_out[11]
load net requested_delta_x[0] -attr @rip requested_delta_x[0] -pin compensator requested_delta_x[0] -port requested_delta_x[0]
load net actual_delta_p_out[2] -attr @rip actual_delta_p[2] -port actual_delta_p_out[2] -pin compensator actual_delta_p[2] -pin scrambler delta_p[2]
load net lane_valid_OBUF[4] -attr @rip lane_valid[4] -pin gearbox lane_valid[4] -port lane_valid[4]
load net scrambled_data[11] -attr @rip data_out[11] -pin gearbox data_in[11] -pin scrambler data_out[11]
load net valid_in -pin gearbox valid_in -port valid_in
netloc valid_in 1 0 2 NJ 160 470J
load net actual_delta_x_out[2] -attr @rip actual_delta_x[2] -port actual_delta_x_out[2] -pin compensator actual_delta_x[2] -pin gearbox delta_x[2]
load net payload_in[7] -attr @rip payload_in[7] -port payload_in[7] -pin scrambler data_in[7]
load net quantum_state_out[5] -attr @rip quantum_state[5] -pin compensator quantum_state[5] -port quantum_state_out[5]
load net payload_in[1] -attr @rip payload_in[1] -port payload_in[1] -pin scrambler data_in[1]
load net observer_probe_mask[1] -attr @rip observer_probe_mask[1] -pin compensator observer_probe_mask[1] -port observer_probe_mask[1]
load net scrambled_data[4] -attr @rip data_out[4] -pin gearbox data_in[4] -pin scrambler data_out[4]
load net scrambled_data[9] -attr @rip data_out[9] -pin gearbox data_in[9] -pin scrambler data_out[9]
load net observer_probe_mask[10] -attr @rip observer_probe_mask[10] -pin compensator observer_probe_mask[10] -port observer_probe_mask[10]
load net lane_valid_OBUF[5] -attr @rip lane_valid[5] -pin gearbox lane_valid[5] -port lane_valid[5]
load net observer_probe_mask[8] -attr @rip observer_probe_mask[8] -pin compensator observer_probe_mask[8] -port observer_probe_mask[8]
load net lanes_out[2] -attr @rip lane_out[2] -pin gearbox lane_out[2] -port lanes_out[2]
load net lane_valid_OBUF[2] -attr @rip lane_valid[2] -pin gearbox lane_valid[2] -port lane_valid[2]
load net clk -port clk -pin compensator clk -pin gearbox clk -pin scrambler clk
netloc clk 1 0 2 40 220 430
load net lane_valid[9] -attr @rip 9 -port lane_valid[9] -pin lane_valid[11:8]_OBUF_inst O[9]
load net lanes_out[7] -attr @rip lane_out[7] -pin gearbox lane_out[7] -port lanes_out[7]
load net payload_in[0] -attr @rip payload_in[0] -port payload_in[0] -pin scrambler data_in[0]
load net quantum_state_out[10] -attr @rip quantum_state[10] -pin compensator quantum_state[10] -port quantum_state_out[10]
load net actual_delta_x_out[0] -attr @rip actual_delta_x[0] -port actual_delta_x_out[0] -pin compensator actual_delta_x[0] -pin gearbox delta_x[0]
load net lane_valid_OBUF[11] -attr @rip lane_valid[11] -pin gearbox lane_valid[11] -pin lane_valid[11:8]_OBUF_inst I[11]
load net observer_probe_mask[9] -attr @rip observer_probe_mask[9] -pin compensator observer_probe_mask[9] -port observer_probe_mask[9]
load net requested_delta_x[2] -attr @rip requested_delta_x[2] -pin compensator requested_delta_x[2] -port requested_delta_x[2]
load net payload_in[9] -attr @rip payload_in[9] -port payload_in[9] -pin scrambler data_in[9]
load net quantum_state_out[7] -attr @rip quantum_state[7] -pin compensator quantum_state[7] -port quantum_state_out[7]
load net ready_out -pin gearbox ready -port ready_out
netloc ready_out 1 2 2 1010J 180 NJ
load net scrambled_data[2] -attr @rip data_out[2] -pin gearbox data_in[2] -pin scrambler data_out[2]
load net observer_probe_mask[6] -attr @rip observer_probe_mask[6] -pin compensator observer_probe_mask[6] -port observer_probe_mask[6]
load net lanes_out[10] -attr @rip lane_out[10] -pin gearbox lane_out[10] -port lanes_out[10]
load net scrambled_data[7] -attr @rip data_out[7] -pin gearbox data_in[7] -pin scrambler data_out[7]
load net lanes_out[5] -attr @rip lane_out[5] -pin gearbox lane_out[5] -port lanes_out[5]
load net actual_delta_p_out[1] -attr @rip actual_delta_p[1] -port actual_delta_p_out[1] -pin compensator actual_delta_p[1] -pin scrambler delta_p[1]
load net lanes_out[0] -attr @rip lane_out[0] -pin gearbox lane_out[0] -port lanes_out[0]
load net lane_valid_OBUF[3] -attr @rip lane_valid[3] -pin gearbox lane_valid[3] -port lane_valid[3]
load net quantum_state_out[1] -attr @rip quantum_state[1] -pin compensator quantum_state[1] -port quantum_state_out[1]
load net payload_in[3] -attr @rip payload_in[3] -port payload_in[3] -pin scrambler data_in[3]
load net scrambled_data[10] -attr @rip data_out[10] -pin gearbox data_in[10] -pin scrambler data_out[10]
load net lane_valid_OBUF[0] -attr @rip lane_valid[0] -pin gearbox lane_valid[0] -port lane_valid[0]
load net payload_in[6] -attr @rip payload_in[6] -port payload_in[6] -pin scrambler data_in[6]
load net quantum_state_out[4] -attr @rip quantum_state[4] -pin compensator quantum_state[4] -port quantum_state_out[4]
load net quantum_state_out[0] -attr @rip quantum_state[0] -pin compensator quantum_state[0] -port quantum_state_out[0]
load net payload_in[2] -attr @rip payload_in[2] -port payload_in[2] -pin scrambler data_in[2]
load net rst_n -pin compensator rst_n -pin gearbox rst_n -port rst_n -pin scrambler rst_n
netloc rst_n 1 0 2 20 320 450
load net payload_in[11] -attr @rip payload_in[11] -port payload_in[11] -pin scrambler data_in[11]
load net observer_probe_mask[7] -attr @rip observer_probe_mask[7] -pin compensator observer_probe_mask[7] -port observer_probe_mask[7]
load net scrambled_data[5] -attr @rip data_out[5] -pin gearbox data_in[5] -pin scrambler data_out[5]
load net lane_valid_OBUF[1] -attr @rip lane_valid[1] -pin gearbox lane_valid[1] -port lane_valid[1]
load net scrambled_data[0] -attr @rip data_out[0] -pin gearbox data_in[0] -pin scrambler data_out[0]
load net observer_probe_mask[11] -attr @rip observer_probe_mask[11] -pin compensator observer_probe_mask[11] -port observer_probe_mask[11]
load net observer_probe_mask[4] -attr @rip observer_probe_mask[4] -pin compensator observer_probe_mask[4] -port observer_probe_mask[4]
load net lanes_out[8] -attr @rip lane_out[8] -pin gearbox lane_out[8] -port lanes_out[8]
load net lanes_out[3] -attr @rip lane_out[3] -pin gearbox lane_out[3] -port lanes_out[3]
load net lane_valid_OBUF[8] -attr @rip lane_valid[8] -pin gearbox lane_valid[8] -pin lane_valid[11:8]_OBUF_inst I[8]
load net requested_delta_x[3] -attr @rip requested_delta_x[3] -pin compensator requested_delta_x[3] -port requested_delta_x[3]
load net quantum_state_out[9] -attr @rip quantum_state[9] -pin compensator quantum_state[9] -port quantum_state_out[9]
load net requested_delta_x[1] -attr @rip requested_delta_x[1] -pin compensator requested_delta_x[1] -port requested_delta_x[1]
load net actual_delta_p_out[3] -attr @rip actual_delta_p[3] -port actual_delta_p_out[3] -pin compensator actual_delta_p[3] -pin scrambler delta_p[3]
load net actual_delta_x_out[3] -attr @rip actual_delta_x[3] -port actual_delta_x_out[3] -pin compensator actual_delta_x[3] -pin gearbox delta_x[3]
load net observer_probe_mask[5] -attr @rip observer_probe_mask[5] -pin compensator observer_probe_mask[5] -port observer_probe_mask[5]
load net payload_in[8] -attr @rip payload_in[8] -port payload_in[8] -pin scrambler data_in[8]
load net quantum_state_out[6] -attr @rip quantum_state[6] -pin compensator quantum_state[6] -port quantum_state_out[6]
load net actual_delta_p_out[0] -attr @rip actual_delta_p[0] -port actual_delta_p_out[0] -pin compensator actual_delta_p[0] -pin scrambler delta_p[0]
load net scrambled_data[3] -attr @rip data_out[3] -pin gearbox data_in[3] -pin scrambler data_out[3]
load net payload_in[5] -attr @rip payload_in[5] -port payload_in[5] -pin scrambler data_in[5]
load net lane_valid[10] -attr @rip 10 -port lane_valid[10] -pin lane_valid[11:8]_OBUF_inst O[10]
load net lane_valid_OBUF[9] -attr @rip lane_valid[9] -pin gearbox lane_valid[9] -pin lane_valid[11:8]_OBUF_inst I[9]
load net observer_probe_mask[2] -attr @rip observer_probe_mask[2] -pin compensator observer_probe_mask[2] -port observer_probe_mask[2]
load net quantum_state_out[3] -attr @rip quantum_state[3] -pin compensator quantum_state[3] -port quantum_state_out[3]
load net scrambled_data[8] -attr @rip data_out[8] -pin gearbox data_in[8] -pin scrambler data_out[8]
load net payload_in[4] -attr @rip payload_in[4] -port payload_in[4] -pin scrambler data_in[4]
load net lanes_out[6] -attr @rip lane_out[6] -pin gearbox lane_out[6] -port lanes_out[6]
load net lanes_out[1] -attr @rip lane_out[1] -pin gearbox lane_out[1] -port lanes_out[1]
load net quantum_state_out[2] -attr @rip quantum_state[2] -pin compensator quantum_state[2] -port quantum_state_out[2]
load net lane_valid[8] -attr @rip 8 -port lane_valid[8] -pin lane_valid[11:8]_OBUF_inst O[8]
load net lane_valid_OBUF[6] -attr @rip lane_valid[6] -pin gearbox lane_valid[6] -port lane_valid[6]
load net payload_in[10] -attr @rip payload_in[10] -port payload_in[10] -pin scrambler data_in[10]
load net quantum_state_out[11] -attr @rip quantum_state[11] -pin compensator quantum_state[11] -port quantum_state_out[11]
load net lane_valid_OBUF[10] -attr @rip lane_valid[10] -pin gearbox lane_valid[10] -pin lane_valid[11:8]_OBUF_inst I[10]
load net lane_valid[11] -attr @rip 11 -port lane_valid[11] -pin lane_valid[11:8]_OBUF_inst O[11]
load net actual_delta_x_out[1] -attr @rip actual_delta_x[1] -port actual_delta_x_out[1] -pin compensator actual_delta_x[1] -pin gearbox delta_x[1]
load net observer_probe_mask[3] -attr @rip observer_probe_mask[3] -pin compensator observer_probe_mask[3] -port observer_probe_mask[3]
load net scrambled_data[6] -attr @rip data_out[6] -pin gearbox data_in[6] -pin scrambler data_out[6]
load netBundle @quantum_state_out 12 quantum_state_out[11] quantum_state_out[10] quantum_state_out[9] quantum_state_out[8] quantum_state_out[7] quantum_state_out[6] quantum_state_out[5] quantum_state_out[4] quantum_state_out[3] quantum_state_out[2] quantum_state_out[1] quantum_state_out[0] -autobundled
netbloc @quantum_state_out 1 2 2 NJ 300 NJ
load netBundle @scrambled_data 12 scrambled_data[11] scrambled_data[10] scrambled_data[9] scrambled_data[8] scrambled_data[7] scrambled_data[6] scrambled_data[5] scrambled_data[4] scrambled_data[3] scrambled_data[2] scrambled_data[1] scrambled_data[0] -autobundled
netbloc @scrambled_data 1 1 1 N
load netBundle @lane_valid_OBUF,lane_valid 12 lane_valid[11] lane_valid[10] lane_valid[9] lane_valid[8] lane_valid_OBUF[7] lane_valid_OBUF[6] lane_valid_OBUF[5] lane_valid_OBUF[4] lane_valid_OBUF[3] lane_valid_OBUF[2] lane_valid_OBUF[1] lane_valid_OBUF[0] -autobundled
netbloc @lane_valid_OBUF,lane_valid 1 2 2 1030J 160 1390
load netBundle @actual_delta_p_out 4 actual_delta_p_out[3] actual_delta_p_out[2] actual_delta_p_out[1] actual_delta_p_out[0] -autobundled
netbloc @actual_delta_p_out 1 0 4 60 200 NJ 200 970 220 NJ
load netBundle @observer_probe_mask 12 observer_probe_mask[11] observer_probe_mask[10] observer_probe_mask[9] observer_probe_mask[8] observer_probe_mask[7] observer_probe_mask[6] observer_probe_mask[5] observer_probe_mask[4] observer_probe_mask[3] observer_probe_mask[2] observer_probe_mask[1] observer_probe_mask[0] -autobundled
netbloc @observer_probe_mask 1 0 2 NJ 280 NJ
load netBundle @payload_in 12 payload_in[11] payload_in[10] payload_in[9] payload_in[8] payload_in[7] payload_in[6] payload_in[5] payload_in[4] payload_in[3] payload_in[2] payload_in[1] payload_in[0] -autobundled
netbloc @payload_in 1 0 1 NJ
load netBundle @requested_delta_x 4 requested_delta_x[3] requested_delta_x[2] requested_delta_x[1] requested_delta_x[0] -autobundled
netbloc @requested_delta_x 1 0 2 NJ 300 NJ
load netBundle @actual_delta_x_out 4 actual_delta_x_out[3] actual_delta_x_out[2] actual_delta_x_out[1] actual_delta_x_out[0] -autobundled
netbloc @actual_delta_x_out 1 1 3 490 180 990 240 NJ
load netBundle @lane_valid_OBUF 4 lane_valid_OBUF[11] lane_valid_OBUF[10] lane_valid_OBUF[9] lane_valid_OBUF[8] -autobundled
netbloc @lane_valid_OBUF 1 2 1 1050J
load netBundle @lanes_out 12 lanes_out[11] lanes_out[10] lanes_out[9] lanes_out[8] lanes_out[7] lanes_out[6] lanes_out[5] lanes_out[4] lanes_out[3] lanes_out[2] lanes_out[1] lanes_out[0] -autobundled
netbloc @lanes_out 1 2 2 1050J 60 NJ
levelinfo -pg 1 0 210 720 1170 1410 -top 0 -bot 360
show
fullfit
#
# initialize ictrl to current module heisenberg_packet_engine work:heisenberg_packet_engine:NOFILE
ictrl init topinfo |
ictrl layer glayer install
ictrl layer glayer config ibundle 1
ictrl layer glayer config nbundle 0
ictrl layer glayer config pbundle 0
ictrl layer glayer config cache 1
