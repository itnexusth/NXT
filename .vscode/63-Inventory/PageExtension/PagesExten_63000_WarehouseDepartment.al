pageextension 63000 "NXT Warehouse Role Center" extends "BWK Warehouse Role Center"
{
    layout
    {
        // Add changes to page layout here
        // field()
        // {
        //     ApplicationArea = All;
        // }

    }

    actions
    {
        // Add changes to page actions here
        addlast(Warehouse)
        {
            //Customize BW.WW LEK Wannarat 19-12-2024 
            action("Assembly Order")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Assembly Orders";
            }
            action("NXT Inventory Receipt")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Invt. Receipts";
            }
            action("NXT Inventory Shipment")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Invt. Shipments";
            }
            //Customize BW.WW LEK Wannarat 20-01-2025 ASB2501-0275
            action("NXT Sales Order Shipment")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "NXT Sales Order Shipment";
            }
            //Customize BW.WW LEK Wannarat 20-01-2025 ASB2501-0275
        }
        addlast("Warehouse History")
        {
            action("Posted Assembly Order")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Posted Assembly Orders";
            }
            action("Posted Inventory Receipt")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Posted Invt. Receipts";
            }
            action("Posted Inventory Shipments")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Posted Invt. Shipments";
            }
        }
        addlast("BWK Report Not Show Cost")
        {
            action("NXT Assembly Packing-List")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = Report "NXT Assembly Packing-List";
            }
        }
        //Customize BW.WW LEK Wannarat 19-12-2024 
    }

    var
        myInt: Integer;
}