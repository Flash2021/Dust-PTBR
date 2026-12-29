using System; using System.IO; using System.Text; using System.Collections; using System.Collections.Generic;
using System.Resources; using dnlib.DotNet; using dnlib.DotNet.Emit;
class P {
  static string Esc(string s){ return s.Replace("\\","\\\\").Replace("\t","\\t").Replace("\r","\\r").Replace("\n","\\n"); }
  static string Unesc(string s){ var b=new StringBuilder(); for(int i=0;i<s.Length;i++){ char c=s[i]; if(c=='\\'&&i+1<s.Length){ char d=s[++i]; if(d=='n')b.Append('\n'); else if(d=='r')b.Append('\r'); else if(d=='t')b.Append('\t'); else b.Append(d);} else b.Append(c);} return b.ToString(); }
  static int Main(string[] a){
    if(a[0]=="dump"){ // dump asm outdir
      var m=ModuleDefMD.Load(a[1]); Directory.CreateDirectory(a[2]);
      foreach(var r in m.Resources){ var er=r as EmbeddedResource; if(er==null) continue;
        var data=er.CreateReader().ToArray();
        if(!er.Name.String.EndsWith(".resources")){ File.WriteAllBytes(Path.Combine(a[2],er.Name),data); continue; }
        var sb=new StringBuilder();
        using(var rr=new ResourceReader(new MemoryStream(data))){ var e=rr.GetEnumerator(); var keys=new List<KeyValuePair<string,object>>();
          while(e.MoveNext()) keys.Add(new KeyValuePair<string,object>((string)e.Key,e.Value));
          foreach(var kv in keys){ if(kv.Value is string) sb.Append(kv.Key+"\t"+Esc((string)kv.Value)+"\n"); else sb.Append(kv.Key+"\t#NONSTRING "+(kv.Value==null?"null":kv.Value.GetType().FullName)+"\n"); } }
        File.WriteAllText(Path.Combine(a[2],er.Name.String.Replace(".resources",".tsv")),sb.ToString(),new UTF8Encoding(false));
      } return 0; }
    if(a[0]=="build"){ // build asm tsvdir out : replace string values of resources whose tsv exists
      var m=ModuleDefMD.Load(a[1]); int changed=0;
      for(int i=0;i<m.Resources.Count;i++){ var er=m.Resources[i] as EmbeddedResource; if(er==null||!er.Name.String.EndsWith(".resources")) continue;
        var tsv=Path.Combine(a[2],er.Name.String.Replace(".resources",".tsv")); if(!File.Exists(tsv)) continue;
        var tr=new Dictionary<string,string>();
        foreach(var line in File.ReadAllLines(tsv,Encoding.UTF8)){ if(line.Length==0) continue; int t=line.IndexOf('\t'); tr[line.Substring(0,t)]=Unesc(line.Substring(t+1)); }
        var data=er.CreateReader().ToArray(); var ms=new MemoryStream();
        using(var rr=new ResourceReader(new MemoryStream(data))){ var w=new ResourceWriter(ms); var e=rr.GetEnumerator();
          while(e.MoveNext()){ string k=(string)e.Key; object v=e.Value; if(v is string && tr.ContainsKey(k)){ v=tr[k]; } w.AddResource(k,v); }
          w.Generate(); var nd=ms.ToArray(); m.Resources[i]=new EmbeddedResource(er.Name,nd,er.Attributes); changed++; }
      }
      Console.WriteLine("recursos trocados: "+changed);
      if(m.IsILOnly) m.Write(a[3]); else m.NativeWrite(a[3]); return 0; }
    if(a[0]=="strs"){ // list user strings with method names
      var m=ModuleDefMD.Load(a[1]);
      foreach(var t in m.GetTypes()) foreach(var md in t.Methods){ if(!md.HasBody) continue; foreach(var ins in md.Body.Instructions) if(ins.OpCode==OpCodes.Ldstr) Console.WriteLine(t.FullName+"::"+md.Name+"\t"+Esc((string)ins.Operand)); }
      return 0; }
    if(a[0]=="sat"){ // sat <exe neutro> <satelite modelo> <pasta txt pt> <cultura> <saida>
      var m=ModuleDefMD.Load(a[1]); var sm=ModuleDefMD.Load(a[2]); string cul=a[4];
      sm.Assembly.Culture=cul; sm.Resources.Clear(); int n=0;
      foreach(var r in m.Resources){ var er=r as EmbeddedResource; if(er==null||!er.Name.String.StartsWith("Dust.Strings.")) continue;
        string bn=er.Name.String.Substring("Dust.Strings.".Length).Replace(".resources","");
        var txt=Path.Combine(a[3],bn+".txt"); if(!File.Exists(txt)) throw new Exception("falta "+txt);
        var tr=new Dictionary<string,string>();
        foreach(var line in File.ReadAllLines(txt,Encoding.UTF8)){ var l=line.TrimEnd('\r'); if(l.Trim().Length==0||l.StartsWith("#")) continue; int t=l.IndexOf('='); tr[l.Substring(0,t).Trim()]=Unesc(l.Substring(t+1)); }
        var ms=new MemoryStream(); var w=new ResourceWriter(ms);
        using(var rr=new ResourceReader(new MemoryStream(er.CreateReader().ToArray()))){ var e=rr.GetEnumerator();
          while(e.MoveNext()){ string k=(string)e.Key; if(!tr.ContainsKey(k)) throw new Exception("sem chave "+bn+" "+k); w.AddResource(k,tr[k]); } }
        w.Generate(); sm.Resources.Add(new EmbeddedResource("Dust.Strings."+bn+"."+cul+".resources",ms.ToArray(),ManifestResourceAttributes.Public)); n++; }
      Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(a[5]))); sm.Write(a[5]); Console.WriteLine("recursos: "+n); return 0; }
    if(a[0]=="il"){ var m=ModuleDefMD.Load(a[1]);
      foreach(var t in m.GetTypes()) foreach(var md in t.Methods){ if(!md.HasBody) continue; if((t.FullName+"::"+md.Name).Contains(a[2])){ Console.WriteLine("== "+t.FullName+"::"+md.Name); foreach(var ins in md.Body.Instructions) Console.WriteLine(ins.ToString()); } }
      return 0; }
    return 1; } }
