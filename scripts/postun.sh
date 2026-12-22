#!/system/bin/sh
# The switches go; tbt=, tbt_units=, tbt_roundabouts=, tbt_round= and tbt_offset= and tbt_sides= stay in /data/nemesis/epp/settings, so the choices come back with the package.
rm -f /data/nemesis/epp/switches/tbt /data/nemesis/epp/switches/tbt_units /data/nemesis/epp/switches/tbt_roundabouts /data/nemesis/epp/switches/tbt_round /data/nemesis/epp/switches/tbt_offset /data/nemesis/epp/switches/tbt_sides
# The trap-bar lease 1.4.0/1.4.1 created, if an upgrade left it.
rm -f /data/nemesis/epp/tbt/bar /data/nemesis/epp/tbt/bar.tmp
rmdir /data/nemesis/epp/tbt 2>/dev/null
exit 0
