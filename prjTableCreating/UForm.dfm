object FKompasInt: TFKompasInt
  Left = 0
  Top = 0
  Caption = #1057#1086#1079#1076#1072#1085#1080#1077' '#1090#1072#1073#1083#1080#1094#1099
  ClientHeight = 345
  ClientWidth = 641
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnClose = FormClose
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object cxtrlstNameLength: TcxTreeList
    Left = 48
    Top = 16
    Width = 545
    Height = 265
    Bands = <
      item
      end>
    Navigator.Buttons.CustomButtons = <>
    OptionsData.Editing = False
    OptionsView.ColumnAutoWidth = True
    OptionsView.GridLines = tlglBoth
    OptionsView.TreeLineStyle = tllsNone
    TabOrder = 0
    OnCustomDrawDataCell = cxtrlstNameLengthCustomDrawDataCell
    object clmnName: TcxTreeListColumn
      Caption.Text = #1053#1072#1079#1074#1072#1085#1080#1077
      DataBinding.ValueType = 'String'
      Position.ColIndex = 0
      Position.RowIndex = 0
      Position.BandIndex = 0
      Summary.FooterSummaryItems = <>
      Summary.GroupFooterSummaryItems = <>
    end
    object clmnLengths: TcxTreeListColumn
      Caption.Text = #1044#1083#1080#1085#1072
      DataBinding.ValueType = 'String'
      Position.ColIndex = 1
      Position.RowIndex = 0
      Position.BandIndex = 0
      Summary.FooterSummaryItems = <>
      Summary.GroupFooterSummaryItems = <>
    end
    object clmnSumOfLengths: TcxTreeListColumn
      Caption.Text = #1054#1073#1097#1072#1103' '#1076#1083#1080#1085#1072
      DataBinding.ValueType = 'String'
      Position.ColIndex = 2
      Position.RowIndex = 0
      Position.BandIndex = 0
      Summary.FooterSummaryItems = <>
      Summary.GroupFooterSummaryItems = <>
    end
  end
  object btnScheme: TButton
    Left = 456
    Top = 304
    Width = 137
    Height = 25
    Caption = #1042#1099#1074#1077#1089#1090#1080' '#1085#1072' '#1095#1077#1088#1090#1077#1078
    TabOrder = 1
    OnClick = btnSchemeClick
  end
end
