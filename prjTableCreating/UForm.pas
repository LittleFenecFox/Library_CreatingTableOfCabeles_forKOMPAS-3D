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
    procedure cxtrlstNameLengthCustomDrawDataCell(Sender: TcxCustomTreeList;
      ACanvas: TcxCanvas; AViewInfo: TcxTreeListEditCellViewInfo;
      var ADone: Boolean);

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
  createTable();
end;

procedure TFKompasInt.createTcxTree(list: TList<structCabel>);
var
  I, K, genLength: Integer;
  Item: structCabel;
  ExistingNode, ParentNode, ChildNode, Node: TcxTreeListNode;
  sum: string;
  RootNode: TcxTreeListNode;
begin

  // прохождение и заполнение элементов в tcxTreeList с поиском дубликатов по имени
  RootNode := cxtrlstNameLength.Root;

  for I := 0 to list.Count - 1 do
  begin
    // 1. Ищем дубликат ТОЛЬКО среди прямых детей Root (исключая группы) чтобы не повторялсь и не вкладывались друг в друга
    ExistingNode := nil;
    Node := RootNode.GetFirstChild;
    while Node <> nil do
    begin
      // Ищем только те узлы, которые НЕ являются группами (даже уже созданными)
      if (not VarToStr(Node.Values[0]).StartsWith('Гр.')) and
         (VarToStr(Node.Values[0]) = list[I].nameOfCabel) then
      begin
        ExistingNode := Node;
        Break;
      end;
      Node := Node.GetNextSibling; // Идем только по корневому уровню
    end;

    // 2. Если дубликат не найден, добавляем как обычный корневой узел
    if not Assigned(ExistingNode) then
    begin
      Node := cxtrlstNameLength.Add; // Add добавляет в конец корневого уровня
      Node.Values[0] := list[I].nameOfCabel;
      Node.Values[1] := list[I].lengthOfCabel;
      Node.Values[2] := list[I].lengthOfCabel;

      OutputDebugString('Метка: заполнение tcxTreeList');
      // Синхронизируем с listOfCabeles
      if I < listOfCabeles.Count then
      begin
        Item := listOfCabeles[I];
        Item.sumOfLengths := VarToStr(Node.Values[2]);
        listOfCabeles[I] := Item;
      end;
    end
    else
    begin
      // 3. Если дубликат найден на корневом уровне

      // Проверяем: уже есть группа для этого кабеля?
      // (На корневом уровне не может быть группы с таким же именем,
      // т.к. мы искали только НЕ группы. Значит создаём новую)

      ParentNode := cxtrlstNameLength.Insert(ExistingNode); // Вставляет на корневом уровне
      ParentNode.Values[0] := 'Гр. ' + VarToStr(ExistingNode.Values[0]);
      ParentNode.Values[1] := ExistingNode.Values[1]; // Сумма пока равна первому элементу
      ParentNode.Values[2] := ExistingNode.Values[1];

      // Перемещаем существующий узел в группу
      ExistingNode.MoveTo(ParentNode, tlamAddChild);

      // Добавляем новый кабель как ребенка группы
      ChildNode := cxtrlstNameLength.AddChild(ParentNode);
      ChildNode.Values[0] := list[I].nameOfCabel;
      ChildNode.Values[1] := list[I].lengthOfCabel;
      ChildNode.Values[2] := list[I].lengthOfCabel;
    end;
  end;

  // --- ПЕРЕСЧЕТ СУММ ---
  Node := cxtrlstNameLength.Root.GetFirstChild;
  while Node <> nil do
  begin
    genLength := 0;
    if Node.HasChildren then
    begin
      for K := 0 to Node.Count - 1 do
      begin
        ChildNode := Node[K];
        // Проставляем сумму самому ребенку
        ChildNode.Values[2] := ChildNode.Values[1];
        // Прибавляем к родителю
        genLength := genLength + StrToIntDef(VarToStr(ChildNode.Values[2]), 0);
      end;
      Node.Values[2] := genLength;  //родителю группы (Гр.)
    end
    else
      Node.Values[2] := Node.Values[1];

    Node := Node.GetNext;
  end;

  // --- ЗАПОЛНЕНИЕ ИТОГОВОГО СПИСКА ---
  listOfCabeles.Clear;
  Node := cxtrlstNameLength.Root.GetFirstChild;
  while Node <> nil do
  begin
    if VarToStr(Node.Values[0]).Contains('Гр.') then
    begin
      // Запоминаем общую сумму группы
      sum := VarToStr(Node.Values[2]);
    end
    else
    begin
      // Заполняем структуру начисто
      Item := Default(structCabel);
      Item.nameOfCabel := VarToStr(Node.Values[0]);
      Item.lengthOfCabel := VarToStr(Node.Values[1]);

      // Проверяем, принадлежит ли кабель группе
      if (Node.Parent <> nil) and VarToStr(Node.Parent.Values[0]).Contains('Гр.') then
        Item.sumOfLengths := sum // Передаем сохраненную сумму группы
      else
        Item.sumOfLengths := VarToStr(Node.Values[2]);
      OutputDebugString('Метка: добавление элемента из tcxTreeList');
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
OutputDebugString('Метка: сортировка');
  Comparer := TCabelComparer.Create;
  try
    listOfCabeles.Sort(Comparer);
  finally
    Comparer.Free;
  end;

end;

//автоматическая красивая отрисовка для лишь визуального обозначения что объединены в группы
procedure TFKompasInt.cxtrlstNameLengthCustomDrawDataCell(
  Sender: TcxCustomTreeList; ACanvas: TcxCanvas;
  AViewInfo: TcxTreeListEditCellViewInfo; var ADone: Boolean);
var
  CurrNode, ParentNode: TcxTreeListNode;
  HideColIndex, CheckColIndex: Integer;
  SavedValue: Variant;
begin
  HideColIndex := 2;   // Индекс столбца, который нужно скрыть
  CheckColIndex := 1;  // Индекс столбца, используемого для определения группировки

  // 1. Сначала определяем: является ли текущая перерисовываемая ячейка столбцом, который нужно скрыть
  if AViewInfo.Column.ItemIndex <> HideColIndex then Exit;

  CurrNode := AViewInfo.Node;
  if CurrNode = nil then Exit;

  ParentNode := CurrNode.Parent;
  if ParentNode = nil then Exit;

  // 2. Определяем, выполнено ли условие группировки на основе значений в CheckColIndex
  if VarToStr(CurrNode.Values[CheckColIndex]) = VarToStr(ParentNode.Values[CheckColIndex]) then
  begin
    // Условие выполнено: скрываем ячейку текущего узла в HideColIndex
    ACanvas.Brush.Color := clWindow;
    SavedValue := AViewInfo.Node.Values[AViewInfo.Column.ItemIndex];
    ACanvas.FillRect(AViewInfo.BoundsRect); // Сначала стираем всё

    // Рисуем нижнюю границу
    ACanvas.Pen.Color := clBtnShadow; // Цвет линии сетки (подберите под ваш стиль)
    ACanvas.MoveTo(AViewInfo.BoundsRect.Left, AViewInfo.BoundsRect.Bottom - 1);
    ACanvas.LineTo(AViewInfo.BoundsRect.Right, AViewInfo.BoundsRect.Bottom - 1);

    // Рисуем правую границу
    ACanvas.MoveTo(AViewInfo.BoundsRect.Right - 1, AViewInfo.BoundsRect.Top);
    ACanvas.LineTo(AViewInfo.BoundsRect.Right - 1, AViewInfo.BoundsRect.Bottom);

    ADone := True;

  end;

  if (AViewInfo.Column.ItemIndex = 0) and (Pos('Гр. ', VarToStr(AViewInfo.Node.Values[1])) > 0) then
  begin
    ACanvas.Brush.Color := clSilver; // Задаем цвет заливки (или уберите эту строку, если цвет уже задан)
    ACanvas.FillRect(AViewInfo.BoundsRect);
    ADone := True; // Запрещаем стандартную отрисовку поверх нашей заливки
  end;

end;


procedure TFKompasInt.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // Очищаем дерево, пока окно еще существует
  if Assigned(cxtrlstNameLength) then
    cxtrlstNameLength.Clear;
end;

procedure TFKompasInt.FormDestroy(Sender: TObject);
begin
  // Форма уничтожается, очищаем данные
  if Assigned(listOfCabeles) then
    FreeAndNil(listOfCabeles);
end;

end.
