#!/usr/bin/env perl
# Usage: perl benchmarks/bounded.pl SECONDS CMD...
# Runs CMD with a time limit and exits with its status (128 + signal if a signal ended it). Two layers, because one
# is not enough everywhere:
#   1. the child arms its own alarm before exec, which needs no permission to signal another process;
#   2. the parent kills the child one second later, for programs that ignore SIGALRM (Go binaries such as docker).
use strict;
use warnings;
use POSIX ();

my $seconds = shift @ARGV;
die "usage: bounded.pl SECONDS CMD...\n" unless defined $seconds && $seconds =~ /^\d+$/ && $seconds > 0 && @ARGV;

my $pid = fork();
die "bounded: fork: $!\n" unless defined $pid;
if (!$pid) {
    alarm $seconds;
    exec { $ARGV[0] } @ARGV;
    warn "bounded: cannot run $ARGV[0]: $!\n";
    POSIX::_exit(127);
}
$SIG{ALRM} = sub { kill 'KILL', $pid };
alarm $seconds + 1;
1 while waitpid($pid, 0) == -1 && $!{EINTR};
my $status = $?;
exit($status & 127 ? 128 + ($status & 127) : $status >> 8);
