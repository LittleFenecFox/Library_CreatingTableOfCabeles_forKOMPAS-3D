unit UMain;

interface
uses ksApi7,LibTool, Sysutils, ksAuto, System.Classes, System.Variants, System.Math, System.Generics.Defaults,
System.Generics.Collections, Winapi.ActiveX, Winapi.Windows;
// структура по данным кабеля
type
  structCabel = record
    nameOfCabel: string;
    lengthOfCabel: string;
    radiusOfCabel: string;
    sumOfLengths: string;
  end;

  procedure  LIBRARYENTRY( comm: UINT  ); stdcall;
  function   LIBRARYNAME : PAnsiChar;     Pascal;
  function LIBRARYID: Integer; stdcall;

  procedure getKompasApi(out disp: IDispatch; out kompasApp: IApplication; out doc: IKompasDocument3D; out docs: IDocuments);
  procedure threeGetCabeles(topPart: IPart7; doc: IKompasDocument3D);
  procedure createTable();

var
  table: Reference;
  listOfSortCblsChild: TList<structCabel>;
  listOfGroupsClmn: TStringList;
  oneCabel:  structCabel;

implementation
  uses UForm;

function LIBRARYID: Integer; stdcall;
begin
  Result:=1000;
end;

procedure LIBRARYENTRY( comm : UINT  );  stdcall;
var
  kompasApp: IApplication;
  doc: IKompasDocument3D;
  docs: IDocuments;
  disp: IDispatch;
  topPart: IPart7;
begin
  if Assigned(FKompasInt) then FreeAndNil(FKompasInt);
  if Assigned(listOfCabeles) then FreeAndNil(listOfCabeles);
  try
    case comm of
    101:
      begin
        listOfCabeles := TList<structCabel>.Create;
        getKompasApi(disp, kompasApp, doc, docs);
        if doc <> nil then
        begin
          topPart := doc.TopPart;
          FKompasInt := TFKompasInt.Create(nil);

          threeGetCabeles(topPart, doc);
          if listOfCabeles.Count>0 then
          begin
            FKompasInt.Sorting(listOfCabeles);
            FKompasInt.createTcxTree(listOfCabeles);
            FKompasInt.Show;
          end
          else
            ksMessage('Сборка не содержит кабелей');
        end;
      end;

    102:
      begin
        listOfCabeles := TList<structCabel>.Create;
        FKompasInt := TFKompasInt.Create(nil);

          getKompasApi(disp, kompasApp, doc, docs);
          if doc <> nil then
          begin
            topPart := doc.TopPart;
            threeGetCabeles(topPart, doc);
            if listOfCabeles.Count>0 then
            begin
              FKompasInt.Sorting(listOfCabeles);
              FKompasInt.createTcxTree(listOfCabeles);
              createTable();
            end
            else
              ksMessage('Сборка не содержит кабелей');
          end;
      end;
    end;

  finally
    FreeAndNil(FKompasInt);
    FreeAndNil(listOfCabeles);
  end;
end;

function LIBRARYNAME : PAnsiChar;  Pascal;
begin
  Result:='Таблица';
end;

procedure getKompasApi(out disp: IDispatch; out kompasApp: IApplication; out doc: IKompasDocument3D; out docs: IDocuments);
begin
  disp := IDispatch(CreateKompasApplication);
  if disp = nil then Exit;

  kompasApp := disp as IApplication;
  if not Supports(kompasApp.ActiveDocument, IKompasDocument3D, doc) then
  begin
    ksMessage('3D документ не открыт');
    doc := nil;
    Exit;
  end;

  docs := kompasApp.Documents;
end;

procedure threeGetCabeles(topPart: IPart7; doc: IKompasDocument3D);
var
  I, dashPos, secondSpacePos: Integer;
  indOle: OleVariant;
  name, num, radius: string;
  probCabel: IPart7;
  parts: IParts7;

  sourceParams: ISourcePart7Params;

begin
  parts:=topPart.Parts;
  for I := 0 to parts.Count-1 do
  begin
    indOle:=I;
    probCabel:=parts.Item[indOle] as IPart7;
    name:=probCabel.Name;

    if (Pos('кабел', name)<>0) or (Pos('Кабел', name)<>0) then
    begin
      if Supports(probCabel, ISourcePart7Params, sourceParams) then
      begin
        name:=sourceParams.sourceName;
      end
      else
        name:=probCabel.Name;

      dashPos:=LastDelimiter('-', name);
      num:= Copy(name, dashPos+1, Length(name)-1);

      secondSpacePos:=LastDelimiter(' ',name);
      radius:=Copy(name, 1, secondSpacePos-1);
      secondSpacePos:=LastDelimiter(' ',radius);
      radius:=Copy(radius, secondSpacePos+1, Length(radius)-1);

      oneCabel.nameOfCabel:=name;
      oneCabel.lengthOfCabel:=num;
      oneCabel.radiusOfCabel:=radius;
      listOfCabeles.Add(oneCabel);
    end;
    threeGetCabeles(probCabel, doc);
  end;

end;

procedure createTable();
var
  app: IApplication;
  disp: IDispatch;
  docs: IDocuments;
  scheme: IKompasDocument;
  scheme2d: IKompasDocument2D;
  views: IViews;
  indOle: OleVariant;
  actView: IView;
  symb2dCont: ISymbols2DContainer;
  tables: IDrawingTables;
  table: IDrawingTable;
  usTable: ITable;
  cell: ITableCell;
  txt: IText;
  line: ITextLine;

  I, K: Integer;

  Item: structCabel;

  cellsGroupsScheme: ITableRange;
begin
  disp:=IDispatch(CreateKompasApplication);
  app := disp as IApplication;
  if app = nil then Exit;
  docs := app.Documents;
  scheme:=docs.Add(2, True);
  scheme2d:=scheme as IKompasDocument2D;
  views:=scheme2d.ViewsAndLayersManager.Views;
  indOle:=0;
  actView:=views.view[indOle];

  if not Supports(actView, IID_ISymbols2DContainer, symb2dCont) then  Exit;

  tables:=symb2dCont.DrawingTables;
  table:=tables.Add(listOfCabeles.Count+1, 3, 30.0, 60.0, 2);
  if table = nil then
  begin
    ksMessage('Таблица не была создана');
    Exit;
  end;
  table.X := 0.0;
  table.Y := 0.0;
  table.Update;

  Item.nameOfCabel:='Название';
  Item.lengthOfCabel:='Длина';
  Item.sumOfLengths:='Общая длина';
  listOfCabeles.Insert(0,Item);
  if Supports(table, ITable, usTable) then
  begin
    if (usTable.RowsCount > 1) and (usTable.ColumnsCount > 0) then
    begin
      for I := 0 to usTable.ColumnsCount - 1 do
      begin
        for K := 0 to listOfCabeles.Count-1 do
        begin
          cell := usTable.Cell[K, I];
          if cell <> nil then
          begin
            disp := cell.Text;
            if disp <> nil then
            begin
              if disp.QueryInterface(IText, txt) = S_OK then
              begin
                line := txt.Add;
                case I of
                  0: line.Str := listOfCabeles[K].nameOfCabel;
                  1: line.Str := listOfCabeles[K].lengthOfCabel;
                  2: line.Str := listOfCabeles[K].sumOfLengths;
                end;
              end;
            end;
          end;
        end;
      end;
    end;
  end;
  listOfCabeles.Delete(0);
  table.Update;
