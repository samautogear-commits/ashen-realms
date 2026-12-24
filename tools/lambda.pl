# finds lambdas that assign to a plain variable of the enclosing function (GDScript copies those, so the change is lost)
for my $f (@ARGV){ open F,$f; my @l=<F>; close F; my %loc; my @st;
 for my $i (0..$#l){ my $s=$l[$i]; my ($t)=$s=~/^(\t*)/; my $d=length $t; next if $s=~/^\s*$/;
  if($s=~/^(static )?func /){ %loc=(); @st=(); my ($a)=$s=~/\((.*?)\)\s*(->|:)/; $loc{$_}=1 for ($a//'')=~/(\w+)\s*(?::|,|=|$)/g; next }
  pop @st while @st && $d<=$st[-1]{d};
  my $body=$s; my $in=scalar @st;
  if($s=~/func\s*\((.*?)\)\s*(->\s*\w+)?\s*:(.*)$/){ my ($a,$r)=($1,$3); my %own=map{$_=>1} $a=~/(\w+)\s*(?::|,|=|$)/g;
    if($r=~/\S/){ my %o=(%own); $o{$1}=1 while $r=~/\bvar (\w+)/g; $o{$1}=1 while $r=~/\bfor (\w+)/g; while($r=~/(?:^|[;:]\s*|\s)(\w+)\s*(?:[-+*\/]?=)(?!=)/g){ print "$f:".($i+1).": $1 :: $s" if $loc{$1}&&!$o{$1} } }
    else { push @st,{d=>$d,own=>\%own} } next }
  if(@st){ $st[-1]{own}{$1}=1 while $s=~/\b(?:var|for) (\w+)/g; if($s=~/^\s*(?:if .*?: )?(\w+)\s*(?:[-+*\/]?=)(?!=)/){ my $v=$1; print "$f:".($i+1).": $v :: $s" if $loc{$v} && !grep{$_->{own}{$v}}@st } }
  else { $loc{$1}=1 while $s=~/\b(?:var|for) (\w+)/g } } }
