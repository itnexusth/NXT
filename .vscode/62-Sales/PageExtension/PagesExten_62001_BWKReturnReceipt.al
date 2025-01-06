pageextension 62001 "NXT Sales Return Receipt" extends "BWK Sales Return Receipt"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        // Add changes to page actions here
        addafter("BWK Print Return Order")
        {
            action("NXT Sales Return Order")
            {
                ApplicationArea = All;
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category10;
                trigger OnAction()
                var
                    RecSalesHeader: Record "Sales Header";
                    // SalesReturnOrder: Report "BWK Sales Return Order";
                    FunctionCenter2: Codeunit "BWK Function Center II";//Insert 20240820 by NM for ASB2408-0305
                begin
                    FunctionCenter2.CheckMandatorySales(Rec);//Insert 20240820 by NM for ASB2408-0305

                    RecSalesHeader.RESET;
                    RecSalesHeader.SetRange("Document Type", Rec."Document Type");
                    RecSalesHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"NXT Sales Return Order", TRUE, TRUE, RecSalesHeader);
                end;
            }
        }
    }

    var
        myInt: Integer;
}