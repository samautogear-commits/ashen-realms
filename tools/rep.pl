# exact text replacements: rep.pl < patch ; blocks:  @@file \n old \n ==> \n new \n @@end   (old must occur exactly once)
local $/; my $t=<STDIN>; $t=~s/\r//g; my $bad=0; my $ok=0;
while($t=~/^\@\@(\S+)\n(.*?)\n==>\n(.*?)\n?^\@\@end$/msg){ my($f,$o,$n)=($1,$2,$3); open F,"<:raw",$f or die $f; my $s=<F>; close F; my $c=()=$s=~/\Q$o\E/g;
 if($c!=1){print "NOT APPLIED ($c matches) $f: ".substr($o,0,90)."\n";$bad++;next} my $i=index($s,$o); substr($s,$i,length $o)=$n; open F,">:raw",$f; print F $s; close F; $ok++;} print "$ok applied, $bad failed\n";
