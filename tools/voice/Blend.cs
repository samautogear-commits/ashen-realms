// Makes the cast: 99 different people blended from the free Kokoro voices.  Blend.exe <kokoro folder> <output folder>
// A style has two halves: how somebody's throat sounds, and how they speak. The second half always comes from the best speakers, mostly British ones.
using System;using System.IO;using System.Linq;using System.Text;using System.Collections.Generic;
static class B{
  const int N=510*256;
  static string[] names="af_alloy,af_aoede,af_bella,af_heart,af_jessica,af_kore,af_nicole,af_nova,af_river,af_sarah,af_sky,am_adam,am_echo,am_eric,am_fenrir,am_liam,am_michael,am_onyx,am_puck,am_santa,bf_alice,bf_emma,bf_isabella,bf_lily,bm_daniel,bm_fable,bm_george,bm_lewis".Split(',');
  static float[][] V;static List<float[]> cast=new List<float[]>();static List<string> what=new List<string>();
  static int I(string n){int i=Array.IndexOf(names,n);if(i<0)throw new Exception(n);return i;}
  static void Add(string a,string b,double w,string p,string q,double u){var x=V[I(a)];var y=V[I(b)];var s=V[I(p)];var t=V[I(q)];var o=new float[N];
    for(int i=0;i<N;i++){bool throat=i%256<128;o[i]=(float)(throat?x[i]*w+y[i]*(1-w):s[i]*u+t[i]*(1-u));}cast.Add(o);what.Add((cast.Count-1)+" "+a+"/"+b+" "+w.ToString("0.00")+" says it like "+p+"/"+q+" "+u.ToString("0.00"));}
  static void Main(string[] a){
    var raw=File.ReadAllBytes(a[0]+"/voices.bin");V=new float[names.Length][];for(int i=0;i<names.Length;i++){V[i]=new float[N];Buffer.BlockCopy(raw,i*N*4,V[i],0,N*4);}
    string[] ft="bf_emma,bf_isabella,af_heart,af_bella,bf_alice,af_sarah,bf_lily,af_kore,af_aoede,af_nova,af_alloy,af_river,af_sky,af_jessica".Split(','),fp="bf_emma,bf_isabella,af_heart,af_bella".Split(',');
    string[] mt="bm_george,bm_fable,am_michael,am_fenrir,bm_lewis,am_puck,bm_daniel,am_onyx,am_eric,am_echo,am_liam,am_adam".Split(','),mp="bm_george,bm_fable,am_michael,am_fenrir,am_puck".Split(',');
    // 0-46 women, 47-98 men. The first of each are the purest, for the people of the story.
    int k=0;foreach(var t in new[]{"bf_emma","bf_isabella","af_heart","af_bella","bf_alice","af_sarah","bf_lily","af_kore"})Add(t,"bf_emma",k++<2?1:.72,"bf_emma",k%2==0?"bf_isabella":"af_heart",.65);
    for(int i=0;cast.Count<47;i++){int x=i%ft.Length,y=(x+1+i/ft.Length*2+i%3)%ft.Length;if(x==y)y=(y+1)%ft.Length;Add(ft[x],ft[y],.5+.1*(i%4),fp[i%2],fp[(i/2)%4],.55+.1*(i%3));}
    k=0;foreach(var t in new[]{"bm_george","bm_fable","am_michael","am_fenrir","bm_lewis","am_puck","bm_daniel","am_onyx","am_santa"})Add(t,"bm_george",k++<2?1:.74,"bm_george",k%2==0?"bm_fable":"am_michael",.65);
    for(int i=0;cast.Count<99;i++){int x=i%mt.Length,y=(x+1+i/mt.Length*2+i%3)%mt.Length;if(x==y)y=(y+1)%mt.Length;Add(mt[x],mt[y],.5+.1*(i%4),mp[i%2],mp[(i/2)%5],.55+.1*(i%3));}
    Directory.CreateDirectory(a[1]);using(var f=File.Create(a[1]+"/voices.bin"))foreach(var c in cast){var b=new byte[N*4];Buffer.BlockCopy(c,0,b,0,b.Length);f.Write(b,0,b.Length);}
    File.WriteAllLines(a[1]+"/cast.txt",what);
    var m=File.ReadAllBytes(a[0]+"/model.onnx");var key=Encoding.ASCII.GetBytes("n_speakers\x12\x02"+"54");int hit=-1,cnt=0;for(int i=0;i<m.Length-key.Length;i++){int j=0;while(j<key.Length&&m[i+j]==key[j])j++;if(j==key.Length){hit=i;cnt++;}}
    if(cnt!=1)throw new Exception("speaker count found "+cnt+" times");m[hit+key.Length-2]=m[hit+key.Length-1]=(byte)'9';File.WriteAllBytes(a[1]+"/model.onnx",m);
    foreach(var n in new[]{"tokens.txt","lexicon-gb-en.txt","LICENSE"})File.Copy(a[0]+"/"+n,a[1]+"/"+n,true);Console.WriteLine(cast.Count+" people");}
}
