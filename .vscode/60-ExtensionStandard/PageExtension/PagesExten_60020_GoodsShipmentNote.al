pageextension 60020 "NXT Shipment Order Card" extends "BWK Shipment Order Card"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        // Add changes to page actions here
        addafter("BWK Sales Order Shipment")
        {
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
            action("NXT Sales Order Shipment")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Order Shipment';
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category11;
                trigger OnAction()
                var
                    RecSalesHeader: Record "Sales Header";
                begin
                    RecSalesHeader.RESET;
                    RecSalesHeader.SetRange("Document Type", Rec."Document Type");
                    RecSalesHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"NXT - Report SO Shipment", TRUE, TRUE, RecSalesHeader);
                end;
            }
            action("NXT Sales Shipment")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Shipment';
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category11;
                trigger OnAction()
                var
                    RecSalesHeader: Record "Sales Shipment Header";
                begin
                    RecSalesHeader.RESET;
                    RecSalesHeader.SetCurrentKey("Order No.");
                    RecSalesHeader.SetFilter("No.", '%1', Rec."Last Shipping No.");
                    if RecSalesHeader.FindLast() then
                        Report.Run(Report::"NXT - Sales Shipment", TRUE, TRUE, RecSalesHeader);
                end;
            }
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
        }
    }

    var
        myInt: Integer;
}