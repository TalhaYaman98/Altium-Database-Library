{ ============================================================================
  CreateResistorLibs.pas  (DelphiScript)
  LibScripts.PrjScr projesini acin, File > Run Script >
    CreatePcbLib  : sadece Resistors.PcbLib
    CreateSchLib  : sadece Resistors.SchLib
    CreateAll     : ikisi birden
  Dosyalar  D:\AltiumLibrary\Altium_Lib_Admin\Lib\  altina yazilir (uzerine).
  ============================================================================ }

Var
  PcbLib;
  OX;
  OY;

Function LibDir;
Begin
  Result := 'D:\AltiumLibrary\Altium_Lib_Admin\Lib\';
End;

{ ---------------------------------------------------------------------------- }
{ SCHLIB                                                                       }
{ ---------------------------------------------------------------------------- }

Procedure AddSchRect(Comp, X1, Y1, X2, Y2);
Var
  R;
Begin
  R := SchServer.SchObjectFactory(eRectangle, eCreate_Default);
  If R = Nil Then Exit;
  R.Location  := Point(MilsToCoord(X1), MilsToCoord(Y1));
  R.Corner    := Point(MilsToCoord(X2), MilsToCoord(Y2));
  R.LineWidth := eSmall;
  R.IsSolid   := False;
  R.OwnerPartId          := Comp.CurrentPartID;
  R.OwnerPartDisplayMode := Comp.DisplayMode;
  Comp.AddSchObject(R);
End;

Procedure AddSchPin(Comp, Desig, X, Y, Orient);
Var
  P;
Begin
  P := SchServer.SchObjectFactory(ePin, eCreate_Default);
  If P = Nil Then Exit;
  P.Location    := Point(MilsToCoord(X), MilsToCoord(Y));
  P.Orientation := Orient;
  P.PinLength   := MilsToCoord(100);
  P.Designator  := Desig;
  P.Name        := Desig;
  P.Electrical  := eElectricPassive;
  P.ShowName    := False;
  P.ShowDesignator := False;
  P.OwnerPartId          := Comp.CurrentPartID;
  P.OwnerPartDisplayMode := Comp.DisplayMode;
  Comp.AddSchObject(P);
End;

Procedure CreateSchLib;
Var
  Doc;
  SchLib;
  Comp;
  Iter;
  Obj;
  OldComp;
Begin
  If SchServer = Nil Then Exit;
  Doc    := CreateNewDocumentFromDocumentKind('SCHLIB');
  SchLib := SchServer.GetCurrentSchDocument;
  If SchLib = Nil Then
  Begin
    ShowMessage('SchLib olusturulamadi.');
    Exit;
  End;

  OldComp := Nil;
  Iter := SchLib.SchLibIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eSchComponent));
  Obj := Iter.FirstSchObject;
  While Obj <> Nil Do
  Begin
    OldComp := Obj;
    Obj := Iter.NextSchObject;
  End;
  SchLib.SchIterator_Destroy(Iter);

  SchServer.ProcessControl.PreProcess(SchLib, '');

  Comp := SchServer.SchObjectFactory(eSchComponent, eCreate_Default);
  Comp.CurrentPartID := 1;
  Comp.DisplayMode   := 0;
  Comp.LibReference  := 'RES';
  Comp.ComponentDescription := 'Resistor';
  Comp.Designator.Text := 'R?';
  Comp.Comment.Text    := 'RES';
  SchLib.AddSchComponent(Comp);

  AddSchRect(Comp, -100, -40, 100, 40);
  AddSchPin(Comp, '1', -100, 0, eRotate180);
  AddSchPin(Comp, '2',  100, 0, eRotate0);

  If OldComp <> Nil Then
    SchLib.RemoveSchComponent(OldComp);

  SchLib.CurrentSchComponent := Comp;
  SchServer.ProcessControl.PostProcess(SchLib, '');
  SchLib.GraphicallyInvalidate;

  Doc.DoSafeChangeFileNameAndSave(LibDir + 'Resistors.SchLib', 'SCHLIB');
End;

{ ---------------------------------------------------------------------------- }
{ PCBLIB                                                                       }
{ ---------------------------------------------------------------------------- }

Procedure AddSmdPad(Comp, PadName, X, W, H);
Var
  Pad;
Begin
  Pad := PCBServer.PCBObjectFactory(ePadObject, eNoDimension, eCreate_Default);
  Pad.Mode      := ePadMode_Simple;
  Pad.Layer     := eTopLayer;
  Pad.HoleSize  := 0;
  Pad.X         := OX + MMsToCoord(X);
  Pad.Y         := OY;
  Pad.TopXSize  := MMsToCoord(W);
  Pad.TopYSize  := MMsToCoord(H);
  Pad.TopShape  := eRectangular;
  Pad.Name      := PadName;
  Comp.AddPCBObject(Pad);
  PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, Pad.I_ObjectAddress);
End;

Procedure AddLine(Comp, Layer, X1, Y1, X2, Y2, W);
Var
  T;
Begin
  T := PCBServer.PCBObjectFactory(eTrackObject, eNoDimension, eCreate_Default);
  T.X1 := OX + MMsToCoord(X1);
  T.Y1 := OY + MMsToCoord(Y1);
  T.X2 := OX + MMsToCoord(X2);
  T.Y2 := OY + MMsToCoord(Y2);
  T.Width := MMsToCoord(W);
  T.Layer := Layer;
  Comp.AddPCBObject(T);
  PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, T.I_ObjectAddress);
End;

Procedure AddBox(Comp, Layer, HX, HY, W);
Begin
  AddLine(Comp, Layer, -HX, -HY,  HX, -HY, W);
  AddLine(Comp, Layer,  HX, -HY,  HX,  HY, W);
  AddLine(Comp, Layer,  HX,  HY, -HX,  HY, W);
  AddLine(Comp, Layer, -HX,  HY, -HX, -HY, W);
End;

Function CountPrims(Comp);
Var
  It;
  Obj;
  N;
Begin
  N := 0;
  It := Comp.GroupIterator_Create;
  Obj := It.FirstPCBObject;
  While Obj <> Nil Do
  Begin
    N := N + 1;
    Obj := It.NextPCBObject;
  End;
  Comp.GroupIterator_Destroy(It);
  Result := N;
End;

{ Tum olculer mm (IPC-7351 nominal).
  PadX: ped merkezi, PadW/PadH: ped boyutu, SilkX/SilkY: silk cizgileri,
  CrtX/CrtY: courtyard yari boyut, BodyX/BodyY: govde yari boyut }
Function CreateChipFootprint(FpName, Descr, PadX, PadW, PadH, SilkX, SilkY, CrtX, CrtY, BodyX, BodyY, Hgt);
Var
  Comp;
Begin
  Comp := PCBServer.CreatePCBLibComp;
  Comp.Name        := FpName;
  Comp.Description := Descr;
  Comp.Height      := MMsToCoord(Hgt);
  PcbLib.RegisterComponent(Comp);
  { NOT: CurrentComponent burada degistirilmez. Aksi halde Altium bos
    tahtayi footprint icerigi sayip eklenen pedleri siliyor. }

  PCBServer.PreProcess;
  AddSmdPad(Comp, '1', -PadX, PadW, PadH);
  AddSmdPad(Comp, '2',  PadX, PadW, PadH);
  AddLine(Comp, eTopOverlay, -SilkX,  SilkY, SilkX,  SilkY, 0.12);
  AddLine(Comp, eTopOverlay, -SilkX, -SilkY, SilkX, -SilkY, 0.12);
  AddBox(Comp, eMechanical13, BodyX, BodyY, 0.1);
  AddBox(Comp, eMechanical15, CrtX,  CrtY,  0.05);
  PCBServer.PostProcess;
  Result := Comp;
End;

Procedure CreatePcbLib;
Var
  Doc;
  OldComp;
  C1;
  C2;
  C3;
  C4;
Begin
  If PCBServer = Nil Then Exit;
  Doc    := CreateNewDocumentFromDocumentKind('PCBLIB');
  PcbLib := PCBServer.GetCurrentPCBLibrary;
  If PcbLib = Nil Then
  Begin
    ShowMessage('PcbLib olusturulamadi.');
    Exit;
  End;
  OX := PcbLib.Board.XOrigin;
  OY := PcbLib.Board.YOrigin;

  OldComp := PcbLib.CurrentComponent;

  C1 := CreateChipFootprint('R0402', 'Chip resistor 0402 (1005 metric)', 0.51,   0.54,  0.64, 0.153, 0.38,   0.93, 0.47, 0.5, 0.25,  0.40);
  C2 := CreateChipFootprint('R0603', 'Chip resistor 0603 (1608 metric)', 0.825,  0.80,  0.95, 0.237, 0.5225, 1.48, 0.73, 0.8, 0.40,  0.50);
  C3 := CreateChipFootprint('R0805', 'Chip resistor 0805 (2012 metric)', 0.9125, 1.025, 1.40, 0.227, 0.735,  1.68, 0.95, 1.0, 0.625, 0.55);
  C4 := CreateChipFootprint('R1206', 'Chip resistor 1206 (3216 metric)', 1.4625, 1.125, 1.75, 0.727, 0.91,   2.28, 1.12, 1.6, 0.80,  0.60);

  { her footprint: 2 ped + 2 silk + 4 govde + 4 courtyard = 12 parca }
  ShowMessage('Parca sayilari (12 beklenir): R0402=' + IntToStr(CountPrims(C1)) +
              '  R0603=' + IntToStr(CountPrims(C2)) +
              '  R0805=' + IntToStr(CountPrims(C3)) +
              '  R1206=' + IntToStr(CountPrims(C4)));

  PcbLib.CurrentComponent := C1;
  If OldComp <> Nil Then
    PcbLib.RemoveComponent(OldComp);

  PcbLib.Board.ViewManager_FullUpdate;
  Doc.DoSafeChangeFileNameAndSave(LibDir + 'Resistors.PcbLib', 'PCBLIB');
End;

{ ---------------------------------------------------------------------------- }
Procedure CreateAll;
Begin
  CreateSchLib;
  CreatePcbLib;
  ShowMessage('Resistors.SchLib ve Resistors.PcbLib olusturuldu: ' + LibDir);
End;
