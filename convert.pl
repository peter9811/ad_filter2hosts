#!/usr/bin/perl
#Source: https://newspaint.wordpress.com/2014/08/18/filtering-easylist-for-hosts-file-style-adblock/

#convert domains filters to hosts list with 0.0.0.0 IP
#Peter Cuevas. 4/04/2021
#Enhanced version

use strict;
use warnings;

# Valid hostname label: 1-63 chars, alphanumeric at both ends, hyphens allowed inside
my $label     = qr/[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?/;
# Domain: one or more labels plus a TLD (or punycode), anchored
my $domain_re = qr/\A(?:$label\.)+(?:[a-z]{2,63}|xn--[a-z0-9-]{2,59})\z/;

my %hosts = ();
while (<>) {
    s/\r$//;            # strip CR (Windows line endings)
    s/\s+#.*$//;        # strip trailing "# comment"
    $_ = lc $_;         # normalize case

    next if /^\s*$/;                # empty
    next if /^\s*[#!]/;             # comment (# or !)
    next if /^\s*\[/;               # [Adblock Plus 2.0] section header
    next if /^\s*@@/;               # allowlist rule, skip

    # AdBlock/uBlock: ||example.com^ / ||example.com / ||example.com$modifiers
    # Note: path-based rules (||example.com/ads/*) can't be expressed in a hosts file
    if ($_ =~ m{^\s*\|\|([a-z0-9.-]+)(?=[\^\$]|$)}) {
        my $d = $1;
        $hosts{$d} = 1 if $d =~ $domain_re;
        next;
    }

    # Existing hosts entry: 0.0.0.0 / 127.0.0.1 / ::1 / :: example.com
    if ($_ =~ m{^\s*(?:0\.0\.0\.0|127\.0\.0\.1|::1?)\s+([a-z0-9.-]+)\s*$}) {
        my $d = $1;
        $hosts{$d} = 1 if $d =~ $domain_re;
        next;
    }

    # Plain domain
    if ($_ =~ m{^\s*([a-z0-9.-]+)\s*$}) {
        my $d = $1;
        $hosts{$d} = 1 if $d =~ $domain_re;
        next;
    }
}

# Output in hosts file format
foreach my $host (sort keys %hosts) {
    print "0.0.0.0 $host\n";
}
