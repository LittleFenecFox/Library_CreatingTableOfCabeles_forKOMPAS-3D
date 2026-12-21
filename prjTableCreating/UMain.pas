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
  procedure cleaningLeaks();

var
// минимум глобальных переремнных для избежания утечек
  char: WideString;
  table: Reference;
  listOfSortCblsChild: TList<structCabel>;
  listOfGroupsClmn: TStringList;
  oneCabel:  structCabel;
  isCleanedUp: Boolean = False;

implementation
  uses UForm;

function LIBRARYID: Integer; stdcall;
begin
  Result:=1000;
end;
// Головная функция библиотеки
//---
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
    //Обработка нажатий на конкретные кнопки
    case comm of
    101: //собрать всё о кабелях
      begin
        // Защита от утечки при повторном нажатии кнопки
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

    102: //построить чертеж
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
    // Для избежания проблем с утечкой
    FreeAndNil(FKompasInt);
    FreeAndNil(listOfCabeles);
  end;


end;

//----------------------------------------------------------------------------------------
// Имя библиотеки
//---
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
  // получение дчоерних деталей из переданной детали
  parts:=topPart.Parts;
  for I := 0 to parts.Count-1 do
  begin
    indOle:=I;
    probCabel:=parts.Item[indOle] as IPart7;
    name:=probCabel.Name;

    // получение кабелей
    if (Pos('кабел', name)<>0) or (Pos('Кабел', name)<>0) then
    begin
      if Supports(probCabel, ISourcePart7Params, sourceParams) then
      begin
        name:=sourceParams.sourceName;   //получение имени из файла-источника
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
  startR, startC, endR, endC: Integer;

  Item: structCabel;

  cellsGroupsScheme: ITableRange;
begin
// прохождение по иерархии документа до вида
  disp:=IDispatch(CreateKompasApplication);
  app := disp as IApplication;
  if app = nil then Exit;
  docs := app.Documents;
  scheme:=docs.Add(2, True);
  scheme2d:=scheme as IKompasDocument2D;
  views:=scheme2d.ViewsAndLayersManager.Views;
  indOle:=0;
  actView:=views.view[indOle];

  // если выбран не тот вид, который не поддерживает ISymbols2DContainer
  if not Supports(actView, IID_ISymbols2DContainer, symb2dCont) then  Exit;

  // создание таблицы
  tables:=symb2dCont.DrawingTables;
  table:=tables.Add(listOfCabeles.Count+1, 3, 30.0, 60.0, 2); //+1 для названия и длины надписей
  if table = nil then
  begin
    ksMessage('Таблица не была создана');
    Exit;
  end;
  table.X := 0.0;
  table.Y := 0.0;
  table.Update;

  OutputDebugString('Метка: вставка');
  Item.nameOfCabel:='Название';
  Item.lengthOfCabel:='Длина';
  Item.sumOfLengths:='Общая длина';
  listOfCabeles.Insert(0,Item);
  // заполнение таблицы
  if Supports(table, ITable, usTable) then
  begin
    if (usTable.RowsCount > 1) and (usTable.ColumnsCount > 0) then
    begin
      for I := 0 to usTable.ColumnsCount - 1 do
      begin
        // 1. Инициализация границ объединения ячеек до цикла по стркам
        startR := 0;
        startC := I;
        endR := -1;
        endC := I;

        OutputDebugString('Метка: в цикле');
        for K := 0 to listOfCabeles.Count-1 do
        begin
          cell := usTable.Cell[K, I];
          if cell <> nil then
          begin
            disp := cell.Text; // получаем указатель и кладем в dispatch, т.к. даже нулевое значение необязательно IText
            if disp <> nil then
            begin
              if disp.QueryInterface(IText, txt) = S_OK then //получение ответа от универсального IDispatch, есть ли у него интерфейс IText и кладем его в txt
              begin
                line := txt.Add;
                OutputDebugString('Метка: заполнение чертежа');
                case I of
                  0: line.Str := listOfCabeles[K].nameOfCabel;
                  1: line.Str := listOfCabeles[K].lengthOfCabel;
                  // В 2-й столбец пишем текст только в первую строку группы, чтобы при слиянии он не дублировался
                  2:
                  begin
                  if (K = 0) or (listOfCabeles[K].lengthOfCabel <> listOfCabeles[K - 1].lengthOfCabel) then
                    line.Str := listOfCabeles[K].sumOfLengths;
                  end;
                end;
              end;
            end;
          end;

          // 2. Объединяем ячейки только где "общая длина"
          if (I = 2) and (K <> 0) then
          begin
          OutputDebugString('Метка: ячейки объединяются');
            if listOfCabeles[K].lengthOfCabel = listOfCabeles[K - 1].lengthOfCabel then
            begin
              endR := K;
              endC := I;

              if K = listOfCabeles.Count - 1 then
              begin
                cellsGroupsScheme := usTable.Range[startR, startC, endR, endC];
                if cellsGroupsScheme <> nil then
                  cellsGroupsScheme.CombineCells;
                endR := -1;
              end;
            end
            else
            begin
              if endR <> -1 then
              begin
                cellsGroupsScheme := usTable.Range[startR, startC, endR, endC];
                if cellsGroupsScheme <> nil then
                  cellsGroupsScheme.CombineCells;
                endR := -1;
              end;

              // переставка координат начала новой группы объединения
              startR := K;
              startC := I;
            end;
          end;
        end;
      end;
    end;
  end;
  OutputDebugString('Метка: удаление 1-ой строки шапки');
  listOfCabeles.Delete(0);
  table.Update;
  actView.Update;

end;
procedure cleaningLeaks();
begin
 OutputDebugString('Метка: внутри чистки');
  if isCleanedUp then
  begin
    OutputDebugString('Метка: чистка уже была, выходим');
    Exit;
  end;

  OutputDebugString('Метка: НАЧАЛО чистки');
  isCleanedUp := True;

  if Assigned(FKompasInt) then
  FreeAndNil(FKompasInt);

  // Очищаем только данные, которые не привязаны к окнам
  if Assigned(listOfCabeles) then
  begin
    FreeAndNil(listOfCabeles);
  end;
  OutputDebugString('Метка: КОНЕЦ чистки');
end;
initialization
finalization
begin
  cleaningLeaks();
end;
end.
