// xnbfont dump <contentdir> <outdir> <nome...>  : textura exata (PNG RGBA premultiplicado) + dados .txt
// xnbfont render <contentdir> <fonte> <saida.png> <texto utf8 arquivo> : desenha texto (teste)
using System; using System.IO; using System.Text; using System.Reflection; using System.Collections; using System.Windows.Forms;
using Microsoft.Xna.Framework; using Microsoft.Xna.Framework.Graphics; using Microsoft.Xna.Framework.Content;
class S : IServiceProvider, IGraphicsDeviceService { public GraphicsDevice GraphicsDevice{get;set;}
#pragma warning disable 67
 public event EventHandler<EventArgs> DeviceCreated, DeviceDisposing, DeviceReset, DeviceResetting;
#pragma warning restore 67
 public object GetService(Type t){ return t==typeof(IGraphicsDeviceService)?this:null; } }
class P {
 static void SavePng(GraphicsDevice gd, Texture2D tex, string path, bool opaque){
   var rt=new RenderTarget2D(gd,tex.Width,tex.Height,false,SurfaceFormat.Color,DepthFormat.None);
   gd.SetRenderTarget(rt); gd.Clear(Color.Transparent); var sb=new SpriteBatch(gd);
   sb.Begin(SpriteSortMode.Immediate, opaque?BlendState.Opaque:BlendState.AlphaBlend, SamplerState.PointClamp, null, null); sb.Draw(tex,Vector2.Zero,Color.White); sb.End();
   gd.SetRenderTarget(null); SaveRT(rt,path); }
 static void SaveRT(RenderTarget2D rt,string path){ var px=new Color[rt.Width*rt.Height]; rt.GetData(px);
   var bmp=new System.Drawing.Bitmap(rt.Width,rt.Height,System.Drawing.Imaging.PixelFormat.Format32bppArgb);
   var bd=bmp.LockBits(new System.Drawing.Rectangle(0,0,rt.Width,rt.Height),System.Drawing.Imaging.ImageLockMode.WriteOnly,System.Drawing.Imaging.PixelFormat.Format32bppArgb);
   var raw=new byte[px.Length*4]; for(int i=0;i<px.Length;i++){ raw[i*4]=px[i].B; raw[i*4+1]=px[i].G; raw[i*4+2]=px[i].R; raw[i*4+3]=px[i].A; }
   System.Runtime.InteropServices.Marshal.Copy(raw,0,bd.Scan0,raw.Length); bmp.UnlockBits(bd); bmp.Save(path); }
 [STAThread] static int Main(string[] a){
  var f=new Form(); var pp=new PresentationParameters{BackBufferWidth=64,BackBufferHeight=64,DeviceWindowHandle=f.Handle,IsFullScreen=false};
  var gd=new GraphicsDevice(GraphicsAdapter.DefaultAdapter,GraphicsProfile.HiDef,pp); var s=new S{GraphicsDevice=gd};
  var cm=new ContentManager(s,a[1]);
  if(a[0]=="dump"){ Directory.CreateDirectory(a[2]);
   for(int i=3;i<a.Length;i++){ var n=a[i]; var sf=cm.Load<SpriteFont>(n); var sb=new StringBuilder(); Texture2D tex=null;
    sb.Append("LineSpacing="+sf.LineSpacing+"\nSpacing="+sf.Spacing.ToString(System.Globalization.CultureInfo.InvariantCulture)+"\nDefault="+(sf.DefaultCharacter.HasValue?((int)sf.DefaultCharacter.Value).ToString():"none")+"\n");
    IList g=null,c=null,m=null,k=null;
    foreach(var fi in typeof(SpriteFont).GetFields(BindingFlags.NonPublic|BindingFlags.Instance)){ var v=fi.GetValue(sf);
      if(v is Texture2D) tex=(Texture2D)v; if(fi.Name=="glyphData") g=(IList)v; if(fi.Name=="croppingData") c=(IList)v; if(fi.Name=="characterMap") m=(IList)v; if(fi.Name=="kerning") k=(IList)v; }
    sb.Append("Format="+tex.Format+" "+tex.Width+"x"+tex.Height+" mips="+tex.LevelCount+"\n");
    for(int j=0;j<m.Count;j++){ var R=(Rectangle)g[j]; var C=(Rectangle)c[j]; var K=(Vector3)k[j];
      sb.Append(((int)(char)m[j])+"\t"+R.X+" "+R.Y+" "+R.Width+" "+R.Height+"\t"+C.X+" "+C.Y+" "+C.Width+" "+C.Height+"\t"+K.X.ToString("R",System.Globalization.CultureInfo.InvariantCulture)+" "+K.Y.ToString("R",System.Globalization.CultureInfo.InvariantCulture)+" "+K.Z.ToString("R",System.Globalization.CultureInfo.InvariantCulture)+"\n"); }
    File.WriteAllText(Path.Combine(a[2],n+".txt"),sb.ToString()); SavePng(gd,tex,Path.Combine(a[2],n+".png"),true); Console.WriteLine(n+" "+tex.Format+" "+tex.Width+"x"+tex.Height+" "+m.Count); }
   return 0; }
  if(a[0]=="tex"){ Directory.CreateDirectory(a[2]); // tex <contentdir> <outdir> <nome...> (nome com subpasta)
   for(int i=3;i<a.Length;i++){ try{ var t=cm.Load<Texture2D>(a[i]); var o=Path.Combine(a[2],a[i].Replace("/","__")+".png"); SavePng(gd,t,o,true); Console.WriteLine(a[i]+" "+t.Format+" "+t.Width+"x"+t.Height); } catch(Exception e){ Console.WriteLine(a[i]+" ERRO "+e.GetType().Name+": "+e.Message.Split('\n')[0]); } }
   return 0; }
  if(a[0]=="render"){ var sf=cm.Load<SpriteFont>(a[2]); var txt=File.ReadAllText(a[4],Encoding.UTF8).Replace("\r","");
   var sz=sf.MeasureString(txt); int W=(int)sz.X+40, H=(int)sz.Y+40; var rt=new RenderTarget2D(gd,W,H,false,SurfaceFormat.Color,DepthFormat.None);
   gd.SetRenderTarget(rt); gd.Clear(new Color(40,40,60)); var sb=new SpriteBatch(gd); sb.Begin(); sb.DrawString(sf,txt,new Vector2(20,20),Color.White); sb.End(); gd.SetRenderTarget(null); SaveRT(rt,a[3]); return 0; }
  return 1; } }
