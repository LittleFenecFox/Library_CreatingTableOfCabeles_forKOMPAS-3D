unit UForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, System.Generics.Collections, System.Generics.Defaults,
  System.Math, Vcl.StdCtrls, Vcl.Graphics,ksApi7,dxCore, cxTL,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, cxGraphics, UMain, cxControls,
  cxLookAndFeels, cxLookAndFeelPainters, cxCustomData, cxStyles,
  cxTLdxBarBuiltInMenu, dxSkinsCore, dxSkinBlack, dxSkinBlue, dxSkinBlueprint,
  dxSkinCaramel, dxSkinCoffee, dxSkinDarkRoom, dxSkinDarkSide,
  dxSkinDevExpressDarkStyle, dxSkinDevExpressStyle, dxSkinFoggy,
  dxSkinGlassOceans, dxSkinHighContrast, dxSkiniMaginary, dxSkinLilian,
  dxSkinLiquidSky, dxSkinLondonLiquidSky, dxSkinMcSkin, dxSkinMetropolis,
  dxSkinMetropolisDark, dxSkinMoneyTwins, dxSkinOffice2007Black,
  dxSkinOffice2007Blue, dxSkinOffice2007Green, dxSkinOffice2007Pink,
  dxSkinOffice2007Silver, dxSkinOffice2010Black, dxSkinOffice2010Blue,
  dxSkinOffice2010Silver, dxSkinOffice2013DarkGray, dxSkinOffice2013LightGray,
  dxSkinOffice2013White, dxSkinOffice2016Colorful, dxSkinOffice2016Dark,
  dxSkinPumpkin, dxSkinSeven, dxSkinSevenClassic, dxSkinSharp, dxSkinSharpPlus,
  dxSkinSilver, dxSkinSpringTime, dxSkinStardust, dxSkinSummer2008,
  dxSkinTheAsphaltWorld, dxSkinsDefaultPainters, dxSkinValentine,
  dxSkinVisualStudio2013Blue, dxSkinVisualStudio2013Dark,
  dxSkinVisualStudio2013Light, dxSkinVS2010, dxSkinWhiteprint,
  dxSkinXmas2008Blue, cxInplaceContainer, cxTextEdit;
type
  TFKompasInt = class(TForm)
    cxtrlstNameLength: TcxTreeList;
    btnScheme: TButton;
    clmnName: TcxTreeListColumn;
    clmnLengths: TcxTreeListColumn;
    clmnSumOfLengths: TcxTreeListColumn;
    procedure btnSchemeClick(Sender: TObject);

    procedure Sorting(list: TList<structCabel>);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);

  private
    { Private declarations }
  public
    procedure createTcxTree(list: TList<structCabel>);
  end;
var
  listOfCabeles: TList<structCabel>;

type
  TCabelComparer = class(TComparer<UMain.structCabel>)
  public
    function Compare(const Left, Right: UMain.structCabel): integer; override;
  end;

var
  FKompasInt: TFKompasInt;
  listOfColumnsN: TStringList;
  column1, column2: TcxTreeListColumn;
  node, foundNode, childNode: TcxTreeListNode;
  FirstItem: structCabel;

  column3:TcxTreeListColumn;
  prevNode: TcxTreeListNode;
  prevText: string;


implementation

{$R *.dfm}


procedure TFKompasInt.btnSchemeClick(Sender: TObject);
begin
  createTcxTree(listOfCabeles);
end;

procedure TFKompasInt.createTcxTree(list: TList<structCabel>);
var
  I, K, genLength: Integer;
  Item: structCabel;
  ExistingNode, ParentNode, ChildNode, Node: TcxTreeListNode;
  sum: string;
  RootNode: TcxTreeListNode;
begin
  RootNode := cxtrlstNameLength.Root;

  for I := 0 to list.Count - 1 do
  begin
    ExistingNode := nil;
    Node := RootNode.GetFirstChild;
    while Node <> nil do
    begin
      if VarToStr(Node.Values[0]) = list[I].nameOfCabel then
      begin
        ExistingNode := Node;
        Break;
      end;
      Node := Node.GetNextSibling;
    end;

    if not Assigned(ExistingNode) then
    begin
      Node := cxtrlstNameLength.Add;
      Node.Values[0] := list[I].nameOfCabel;
      Node.Values[1] := list[I].lengthOfCabel;
      Node.Values[2] := list[I].lengthOfCabel;
    end
    else
    begin
      ParentNode := cxtrlstNameLength.Insert(ExistingNode);
      ParentNode.Values[0] := 'Ãð. ' + VarToStr(ExistingNode.Values[0]);
      ParentNode.Values[1] := ExistingNode.Values[1];
      ParentNode.Values[2] := ExistingNode.Values[1];

      ExistingNode.MoveTo(ParentNode, tlamAddChild);

      ChildNode := cxtrlstNameLength.AddChild(ParentNode);
      ChildNode.Values[0] := list[I].nameOfCabel;
      ChildNode.Values[1] := list[I].lengthOfCabel;
      ChildNode.Values[2] := list[I].lengthOfCabel;
    end;
  end;

  Node := cxtrlstNameLength.Root.GetFirstChild;
  while Node <> nil do
  begin
    genLength := 0;
    if Node.HasChildren then
    begin
      for K := 0 to Node.Count - 1 do
      begin
        ChildNode := Node[K];
        ChildNode.Values[2] := ChildNode.Values[1];
        genLength := genLength + StrToIntDef(VarToStr(ChildNode.Values[2]), 0);
      end;
      Node.Values[2] := genLength;
    end
    else
      Node.Values[2] := Node.Values[1];

    Node := Node.GetNext;
  end;

  listOfCabeles.Clear;
  Node := cxtrlstNameLength.Root.GetFirstChild;
  while Node <> nil do
  begin
    if VarToStr(Node.Values[0]).Contains('Ãð.') then
    begin
      sum := VarToStr(Node.Values[2]);
    end
    else
    begin
      Item := Default(structCabel);
      Item.nameOfCabel := VarToStr(Node.Values[0]);
      Item.lengthOfCabel := VarToStr(Node.Values[1]);

      if (Node.Parent <> nil) and VarToStr(Node.Parent.Values[0]).Contains('Ãð.') then
        Item.sumOfLengths := sum
      else
        Item.sumOfLengths := VarToStr(Node.Values[2]);
      listOfCabeles.Add(Item);
    end;
    Node := Node.GetNext;
  end;
end;


function TCabelComparer.Compare(const Left, Right: UMain.structCabel): integer;
begin
  Result := (StrToInt(Left.radiusOfCabel) - StrToInt(Right.radiusOfCabel));
end;

procedure TFKompasInt.Sorting(list: TList<structCabel>);
var
Comparer: TCabelComparer;
begin
  Comparer := TCabelComparer.Create;
  try
    listOfCabeles.Sort(Comparer);
  finally
    Comparer.Free;
  end;

end;

procedure TFKompasInt.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if Assigned(cxtrlstNameLength) then
    cxtrlstNameLength.Clear;
end;

procedure TFKompasInt.FormDestroy(Sender: TObject);
begin
  if Assigned(listOfCabeles) then
    FreeAndNil(listOfCabeles);
end;

end.
