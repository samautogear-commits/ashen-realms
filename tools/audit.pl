# unconditional return/break/continue directly in a loop body, and statements dedented right after an if that ends a one-line chain
for my $f (@ARGV){ open F,$f; my @l=<F>; my @st;
 for my $i (0..$#l){ my $x=$l[$i]; next if $x=~/^\s*$/; $x=~/^(\t*)(.*)/; my($d,$t)=(length $1,$2);
  pop @st while @st && $st[-1][0]>=$d;
  if($t=~/^(return\b.*|break|continue)\s*$/ && @st && $st[-1][1]=~/^(for|while)\b/){
    print "== $f:",$i+1,"\n"; my $s=$st[-1][2]; $s=$i-9 if $i-$s>9; print @l[$s..$i]; }
  push @st,[$d,$t,$i]; } }
