report 50100 CopySalesDocuments
{
    Caption = 'Copy Sales Documents';
    ProcessingOnly = true;
    requestpage
    {
        layout
        {
            area(Content)
            {
                field("Copy All"; CopyAll)
                {
                    Caption = 'Copy All Orders';
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Clear(LineType);
                        Clear(ShipmentDateFrom);
                    end;
                }
                field(SalesLineType; LineType)
                {
                    Caption = 'Type';
                    ApplicationArea = All;
                    Editable = not CopyAll;
                }
                field(ShipmentDateFrom; ShipmentDateFrom)
                {
                    Caption = 'Shipment Date From';
                    ApplicationArea = All;
                    Editable = not CopyAll;
                    trigger OnValidate()
                    begin
                        if ShipmentDateFrom <> 0D then
                            ShipmentDateFrom := CalcDate('<-CM>', ShipmentDateFrom);
                    end;
                }
                field(FromHeader; FromHeaderNo)
                {
                    Caption = 'From Header No.';
                    TableRelation = "Sales Header"."No.";
                    ApplicationArea = All;
                }
                field(ToHeader; ToHeaderNo)
                {
                    Caption = 'To Header No.';
                    TableRelation = "Sales Header"."No.";
                    ApplicationArea = All;
                    Editable = false;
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

    trigger OnPreReport()
    var
        ToLine: Record "Sales Line";
    begin
        ToLine.SetRange("Document No.", ToHeaderNo);
        if not ToLine.IsEmpty() then
            if not Confirm('This will delete all existing copied orders. Continue?', true) then
                CurrReport.Break();
        ToLine.DeleteAll(true);
        if FromHeaderNo = '' then
            Error('From Header No. must be specified.');
        if CopyAll then begin
            CopyAllFields();
            CurrReport.Break();
        end;
        CopyLines()
    end;

    local procedure CopyAllFields()
    var
        FromLine: Record "Sales Line";
        ToLine: Record "Sales Line";
    begin
        FromLine.SetRange("Document No.", FromHeaderNo);
        ToLine.SetRange("Document No.", ToHeaderNo);
        if FromLine.FindSet() then
            repeat
                LineNo += 1000;
                ToLine.Init();
                ToLine.TransferFields(FromLine);
                ToLine."Document Type" := ToLine."Document Type"::Order;
                ToLine."Document No." := ToHeaderNo;
                ToLine."Line No." := LineNo;
                ToLine.Insert(true);
            until FromLine.Next() = 0;
    end;

    local procedure CopyLines()
    var
        FromLine: Record "Sales Line";
        ToLine: Record "Sales Line";
    begin
        FromLine.SetRange("Document No.", FromHeaderNo);
        FromLine.SetRange(Type, LineType);
        FromLine.SetFilter("Shipment Date", '>=%1', ShipmentDateFrom);
        ToLine.SetRange("Document No.", ToHeaderNo);
        if FromLine.FindSet() then begin
            repeat
                LineNo += 1000;
                ToLine.Init();
                ToLine.TransferFields(FromLine);
                ToLine."Document Type" := ToLine."Document Type"::Order;
                ToLine."Document No." := ToHeaderNo;
                ToLine."Line No." := LineNo;
                ToLine.Insert(true);
            until FromLine.Next() = 0;
        end;
    end;

    procedure SetHeaderNo(HeaderNo: Code[20])
    begin
        ToHeaderNo := HeaderNo;
    end;
}
