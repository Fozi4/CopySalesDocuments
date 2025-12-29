report 50101 SalesDocumentsCopy
{
    Caption = 'Sales Documents Copy';
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(SalesHeader; "Sales Header")
        {
            DataItemTableView = sorting("No.");

            dataitem(SalesLine; "Sales Line")
            {
                DataItemLink = "Document No." = field("No.");

                trigger OnPreDataItem()
                begin
                    if not CopyAll then begin
                        SalesLine.FilterGroup(2);
                        SalesLine.SetRange(Type, LineType);
                        SalesLine.SetFilter("Shipment Date", '>=%1', ShipmentDateFrom);
                        SalesLine.FilterGroup(0);
                    end;
                end;

                trigger OnAfterGetRecord()
                begin
                    CopyLineToTargetDocument(SalesLine);
                end;
            }

            trigger OnPreDataItem()
            begin
                if not CheckTargetDocumentLines() then
                    CurrReport.Quit();
            end;
            // На цьому тригері не спрацьовують фільтри
            // trigger OnAfterGetRecord()
            // begin
            //     if not CopyAll then begin
            //         SalesLine.FilterGroup(2);
            //         SalesLine.SetRange(Type, LineType);
            //         SalesLine.SetFilter("Shipment Date", '>=%1', ShipmentDateFrom);
            //         SalesLine.FilterGroup(0);
            //     end;
            // end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group("Copy Sales")
                {
                    Caption = 'General';

                    field(FromHeader; FromHeaderNo)
                    {
                        ApplicationArea = All;
                        Caption = 'From Order No.';
                        ToolTip = 'Specifies the source Sales Order from which all lines will be copied.';
                        TableRelation = "Sales Header"."No.";
                        ShowMandatory = true;
                        NotBlank = true;

                        trigger OnValidate()
                        begin
                            SalesHeader.Reset();
                            SalesHeader.SetRange("No.", FromHeaderNo);
                        end;
                    }

                    field(ToHeader; ToHeaderNo)
                    {
                        ApplicationArea = All;
                        Caption = 'To Order No.';
                        ToolTip = 'Specifies the target Sales Order to which all lines will be copied.';
                        TableRelation = "Sales Header"."No." where("Document Type" = const(Order));
                        ShowMandatory = true;
                        Editable = false;
                    }

                    field("Copy All"; CopyAll)
                    {
                        ApplicationArea = All;
                        Caption = 'Copy all lines (ignore filters)';
                        ToolTip = 'If selected, all lines from the source order will be copied, ignoring filters.';

                        trigger OnValidate()
                        begin
                            if CopyAll then begin
                                Clear(LineType);
                                Clear(ShipmentDateFrom);
                            end;
                        end;
                    }

                    field(SalesLineType; LineType)
                    {
                        ApplicationArea = All;
                        Caption = 'Line Type';
                        ToolTip = 'Specifies the type of sales lines to be copied.';
                        Editable = not CopyAll;
                    }

                    field(ShipmentDateFrom; ShipmentDateFrom)
                    {
                        ApplicationArea = All;
                        Caption = 'Shipment Date From';
                        ToolTip = 'Specifies the earliest shipment date of lines to be copied.';
                        Editable = not CopyAll;

                        trigger OnValidate()
                        begin
                            if ShipmentDateFrom <> 0D then
                                ShipmentDateFrom := CalcDate('<-CM>', ShipmentDateFrom);
                        end;
                    }
                }
            }
        }
    }

    var
        FromHeaderNo: Code[20];
        ToHeaderNo: Code[20];
        ShipmentDateFrom: Date;
        LineType: Enum "Sales Line Type";
        CopyAll: Boolean;
        LineNo: Integer;
        ConfirmDeleteLinesQst: Label 'All lines from the target sales order will be deleted. Do you want to continue?';
        SourceHeaderErr: Label 'The Sales Order from which lines should be copied is not specified.';

    local procedure CopyLineToTargetDocument(FromLine: Record "Sales Line")
    var
        TargetLine: Record "Sales Line";
    begin
        if LineNo = 0 then
            LineNo := GetLastLineNo(ToHeaderNo);

        LineNo += 10000;
        TargetLine.Init();
        TargetLine.TransferFields(FromLine);
        TargetLine."Document Type" := TargetLine."Document Type"::Order;
        TargetLine."Document No." := ToHeaderNo;
        TargetLine."Line No." := LineNo;
        TargetLine.Insert(true);
    end;

    procedure SetHeaderNo(HeaderNo: Code[20])
    begin
        ToHeaderNo := HeaderNo;
    end;

    local procedure CheckTargetDocumentLines(): Boolean
    var
        CheckLine: Record "Sales Line";
        ConfirmMgt: Codeunit "Confirm Management";
    begin
        CheckLine.SetRange("Document No.", ToHeaderNo);

        if not ConfirmMgt.GetResponseOrDefault(ConfirmDeleteLinesQst, false) then
            exit(false)
        else
            CheckLine.DeleteAll(true);

        exit(true);
    end;

    local procedure GetLastLineNo(DocumentNo: Code[20]): Integer
    var
        Line: Record "Sales Line";
    begin
        Line.SetRange("Document Type", Line."Document Type"::Order);
        Line.SetRange("Document No.", DocumentNo);
        if Line.FindLast() then
            exit(Line."Line No.")
        else
            exit(0);
    end;
}
