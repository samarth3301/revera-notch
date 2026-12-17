#!/usr/bin/perl
# macOS 15.4+ only answers MediaRemote queries from Apple-signed processes, so perl hosts the helper library.
use strict;
use warnings;
use DynaLoader;

my $path = shift @ARGV or die "usage: now-playing.pl <library>\n";
my $library = DynaLoader::dl_load_file($path, 0) or die DynaLoader::dl_error() . "\n";
my $symbol = DynaLoader::dl_find_symbol($library, "revera_now_playing_main") or die "entry point missing\n";
DynaLoader::dl_install_xsub("main::run", $symbol);
run();
