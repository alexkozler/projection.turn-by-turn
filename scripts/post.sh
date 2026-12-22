#!/system/bin/sh
# The switches the EPP app shows (enhanced.projection ADDONS.md). The patched apps read tbt=, tbt_units=, tbt_roundabouts=,
# tbt_round= and tbt_offset= from /data/nemesis/epp/settings once, when they start (epp/Gate, native/gate/Gate.java); no line means on,
# and the car's units.
D=/data/nemesis/epp
umask 022
mkdir -p $D/switches || exit 1
chmod 755 /data/nemesis $D $D/switches
# 1.4.0/1.4.1's trap-bar lease: its overlay blanked other apps' speed limits and is gone
rm -f $D/tbt/bar $D/tbt/bar.tmp
rmdir $D/tbt 2>/dev/null
# addsw <key> <text>
addsw() {
    print -r -- "$2" > $D/switches/$1.new || return 1
    [ -s $D/switches/$1.new ] || { rm -f $D/switches/$1.new; return 1; }
    chmod 644 $D/switches/$1.new
    mv $D/switches/$1.new $D/switches/$1
}
addsw tbt "name=Turn-by-Turn Navigation Projection
summary=Directions from CarPlay and Android Auto navigation on the cluster and the HUD.
default=1
package=projection.turn-by-turn
applies=restart" || exit 1
addsw tbt_units "name=Turn-by-Turn Navigation Units
summary=Distances on the cluster and the HUD. Choose Kilometres or Miles when they don't follow the car's unit setting, or the car has none.
default=0
choices=Follow the Car|Kilometres|Miles
package=projection.turn-by-turn
applies=restart" || exit 1
addsw tbt_roundabouts "name=Android Auto Roundabouts
summary=Which way roundabouts turn on the cluster. Choose Clockwise where cars drive on the left. Follow the Car uses Clockwise on Australian head units only.
default=0
choices=Follow the Car|Anticlockwise|Clockwise
package=projection.turn-by-turn
applies=restart" || exit 1
addsw tbt_round "name=Round Turn-by-Turn Distances
summary=Round the feet or metres shown on the cluster and HUD to the nearest 5 or 10 so the number changes less often.
default=0
choices=Off|Nearest 5|Nearest 10
package=projection.turn-by-turn
applies=restart" || exit 1
addsw tbt_offset "name=Turn Distance Offset
summary=Shift the cluster and HUD turn distance earlier or later by 25 or 50 feet without changing the phone's route.
default=0
choices=Off|-50 ft|-25 ft|+25 ft|+50 ft
package=projection.turn-by-turn
applies=restart" || exit 1
addsw tbt_sides "name=Draw Junction Roads
summary=Draw the junction roads CarPlay supplied around the turn arrow. Experimental; needs a visual check on this car.
default=0
choices=Off|On
package=projection.turn-by-turn
applies=restart" || exit 1
exit 0
