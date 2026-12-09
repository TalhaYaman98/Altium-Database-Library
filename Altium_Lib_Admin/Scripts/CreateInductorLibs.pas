{ ============================================================================
  CreateInductorLibs.pas  (DelphiScript)
  LibScripts.PrjScr projesini acin, File > Run Script >
    CreateIndAll     : ikisi birden
    CreateIndSchLib  : sadece Inductors.SchLib  (IND)
    CreateIndPcbLib  : sadece Inductors.PcbLib  (L0402, L0603, L0805, L1206)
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

Procedure AddSchArc(Comp, CX, CY, R, A1, A2);
Var
  A;
Begin
  A := SchServer.SchObjectFactory(eArc, eCreate_Default);
  If A = Nil Then Exit;
  A.Location   := Point(MilsToCoord(CX), MilsToCoord(CY));
  A.Radius     := MilsToCoord(R);
  A.StartAngle := A1;
  A.EndAngle   := A2;
  A.LineWidth  := eMedium;
  A.OwnerPartId          := Comp.CurrentPartID;
  A.OwnerPartDisplayMode := Comp.DisplayMode;
  Comp.AddSchObject(A);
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

Procedure CreateIndSchLib;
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
  Comp.LibReference  := 'IND';
  Comp.ComponentDescription := 'Inductor';
  Comp.Designator.Text := 'L?';
  Comp.Comment.Text    := 'IND';
  SchLib.AddSchComponent(Comp);

  { Uclar +-200 mil (100 mil grid). Govde: -100..100 arasi 4 yarim daire (r=25) }
  AddSchPin(Comp, '1', -100, 0, eRotate180);
  AddSchPin(Comp, '2',  100, 0, eRotate0);
  AddSchArc(Comp, -75, 0, 25, 0, 180);
  AddSchArc(Comp, -25, 0, 25, 0, 180);
  AddSchArc(Comp,  25, 0, 25, 0, 180);
  AddSchArc(Comp,  75, 0, 25, 0, 180);

  If OldComp <> Nil Then
    SchLib.RemoveSchComponent(OldComp);

  SchLib.CurrentSchComponent := Comp;
  SchServer.ProcessControl.PostProcess(SchLib, '');
  SchLib.GraphicallyInvalidate;

  Doc.DoSafeChangeFileNameAndSave(LibDir + 'Inductors.SchLib', 'SCHLIB');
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

{ Tum olculer mm (IPC-7351 nominal). }
Function CreateChipFootprint(FpName, Descr, PadX, PadW, PadH, SilkX, SilkY, CrtX, CrtY, BodyX, BodyY, Hgt);
Var
  Comp;
Begin
  Comp := PCBServer.CreatePCBLibComp;
  Comp.Name        := FpName;
  Comp.Description := Descr;
  Comp.Height      := MMsToCoord(Hgt);
  PcbLib.RegisterComponent(Comp);
  { CurrentComponent burada degistirilmez (pedler silinir). }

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

Procedure CreateIndPcbLib;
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

  //                          Ad       Aciklama                           PadX   PadW  PadH  SilkX  SilkY  CrtX CrtY  BodyX BodyY  Yuks.
  C1 := CreateChipFootprint('L0402', 'Chip inductor 0402 (1005 metric)', 0.48,  0.56, 0.62, 0.107, 0.36,  0.91, 0.46, 0.5, 0.25,  0.55);
  C2 := CreateChipFootprint('L0603', 'Chip inductor 0603 (1608 metric)', 0.775, 0.90, 0.95, 0.14,  0.51,  1.48, 0.73, 0.8, 0.40,  0.90);
  C3 := CreateChipFootprint('L0805', 'Chip inductor 0805 (2012 metric)', 0.95,  1.00, 1.45, 0.261, 0.735, 1.70, 0.98, 1.0, 0.625, 1.25);
  C4 := CreateChipFootprint('L1206', 'Chip inductor 1206 (3216 metric)', 1.475, 1.15, 1.80, 0.711, 0.91,  2.30, 1.15, 1.6, 0.80,  1.40);

  ShowMessage('Parca sayilari (12 beklenir): L0402=' + IntToStr(CountPrims(C1)) +
              '  L0603=' + IntToStr(CountPrims(C2)) +
              '  L0805=' + IntToStr(CountPrims(C3)) +
              '  L1206=' + IntToStr(CountPrims(C4)));

  PcbLib.CurrentComponent := C1;
  If OldComp <> Nil Then
    PcbLib.RemoveComponent(OldComp);

  PcbLib.Board.ViewManager_FullUpdate;
  Doc.DoSafeChangeFileNameAndSave(LibDir + 'Inductors.PcbLib', 'PCBLIB');
End;

{ ---------------------------------------------------------------------------- }
Procedure CreateIndAll;
Begin
  CreateIndSchLib;
  CreateIndPcbLib;
  ShowMessage('Inductors.SchLib ve Inductors.PcbLib olusturuldu: ' + LibDir);
End;
