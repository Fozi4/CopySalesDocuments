pageextension 50101 SalesOrderCard extends "Sales Order"
{
    actions
    {
        addlast(Processing)
        {
            action(CopySalesDocuments)
            {
                Caption = 'Copy Sales Documents';
                ApplicationArea = All;
                Image = Copy;
                trigger OnAction()
                var
                    Copy: Report CopySalesDocuments; // mine
                    CopyDoc: Report SalesDocumentsCopy;
                begin
                    // Copy.SetHeaderNo(Rec."No.");
                    // Copy.RunModal();
                    CopyDoc.SetHeaderNo(Rec."No.");
                    CopyDoc.RunModal();
                    CurrPage.Update();
                end;
            }
        }
    }
}
