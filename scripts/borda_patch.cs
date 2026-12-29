// borda_patch: em DustAET.exe troca ToggleFullScreen/get_IsFullScreen/ApplyChanges do
// GraphicsDeviceManager por chamadas a DustBorda.dll. Uso: borda_patch exe_original DustBorda.dll exe_saida
using System; using System.Linq; using dnlib.DotNet; using dnlib.DotNet.Emit;
class P {
  static int Main(string[] a){
    var m = ModuleDefMD.Load(a[0]);
    var borda = ModuleDefMD.Load(a[1]);
    var tipo = borda.Types.First(t => t.Name == "DustBorda");
    var imp = new Importer(m);
    IMethod alternar = imp.Import(tipo.FindMethod("Alternar"));
    IMethod esta = imp.Import(tipo.FindMethod("EstaCheia"));
    IMethod aplicar = imp.Import(tipo.FindMethod("Aplicar"));
    int nT=0,nI=0,nA=0;
    foreach (var t in m.GetTypes()) foreach (var md in t.Methods) {
      if (!md.HasBody) continue;
      foreach (var ins in md.Body.Instructions) {
        var r = ins.Operand as IMethod;
        if (r == null || r.DeclaringType == null || r.DeclaringType.FullName != "Microsoft.Xna.Framework.GraphicsDeviceManager") continue;
        if (ins.OpCode.Code != Code.Callvirt && ins.OpCode.Code != Code.Call) continue;
        if (r.Name == "ToggleFullScreen") { ins.OpCode = OpCodes.Call; ins.Operand = alternar; nT++; }
        else if (r.Name == "get_IsFullScreen") { ins.OpCode = OpCodes.Call; ins.Operand = esta; nI++; }
        else if (r.Name == "ApplyChanges") { ins.OpCode = OpCodes.Call; ins.Operand = aplicar; nA++; }
      }
    }
    Console.WriteLine("ToggleFullScreen: "+nT+"  get_IsFullScreen: "+nI+"  ApplyChanges: "+nA);
    if (m.IsILOnly) m.Write(a[2]); else m.NativeWrite(a[2]);
    return 0;
  }
}
