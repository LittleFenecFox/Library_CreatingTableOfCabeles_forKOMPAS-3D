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
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);

  private
    { Private declarations }
  public
    procedure createTcxTree(list: TList<structCabel>);
  end;
var
  listOfCabeles: TList<structCabel>;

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
  I: Integer;
  Node: TcxTreeListNode;
begin
  cxtrlstNameLength.Clear;
  for I := 0 to list.Count - 1 do
  begin
    Node := cxtrlstNameLength.Add;
    Node.Values[0] := list[I].nameOfCabel;
    Node.Values[1] := list[I].lengthOfCabel;
    Node.Values[2] := list[I].lengthOfCabel;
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
