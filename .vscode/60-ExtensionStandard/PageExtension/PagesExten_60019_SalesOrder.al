pageextension 60019 "NXT Sales Order" extends "Sales Order"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        // Add changes to page actions here
        addafter("BWK Print_Sales_Order")
        {
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
            action("NXT Sales Order Shipment")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Order Shipment';
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Report;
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
                Caption = 'NXT Posted Sales Shipment';
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Report;
                trigger OnAction()
                var
                    RecSalesHeader: Record "Sales Shipment Header";
                begin
                    RecSalesHeader.RESET;
                    RecSalesHeader.SetCurrentKey("Order No.");
                    RecSalesHeader.SetRange("ORder No.", Rec."No.");
                    if RecSalesHeader.FindLast() then
                        Report.Run(Report::"NXT - Sales Shipment", TRUE, TRUE, RecSalesHeader);
                end;
            }
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
            //Customize Mongkol.T WCB2502-0043 ---------------------
            action("NXT Sales Order")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Order (TH)';
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Report;
                trigger OnAction()
                var
                    RecSalesHeader: Record "Sales Header";
                begin
                    RecSalesHeader.RESET;
                    RecSalesHeader.SetRange("Document Type", Rec."Document Type");
                    RecSalesHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"NXT - Report Sales Order", TRUE, TRUE, RecSalesHeader);
                end;
            }
            action("NXT Sales Order ENG")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Order (ENG)';
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Report;
                trigger OnAction()
                var
                    RecSalesHeader: Record "Sales Header";
                begin
                    RecSalesHeader.RESET;
                    RecSalesHeader.SetRange("Document Type", Rec."Document Type");
                    RecSalesHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"NXT - Report Sales Order ENG", TRUE, TRUE, RecSalesHeader);
                end;
            }
            //Customize Mongkol.T WCB2502-0043 ---------------------
        }
        //Customize Mongkol.T WCB2502-0043 ---------------------
        modify("BWK Print_Sales_Order")
        {
            Visible = false;
        }
        modify("BWK Print_Sales_Order_ENG")
        {
            Visible = false;
        }
        //Customize Mongkol.T WCB2502-0043 ---------------------
    }

    var
        myInt: Integer;
}