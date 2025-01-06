pageextension 63000 "NXT Warehouse Role Center" extends "BWK Warehouse Role Center"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        // Add changes to page actions here
        addlast(Warehouse)
        {
            action("Assembly Order")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Assembly Orders";
            }
            action("Inventory Receipt")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Invt. Receipts";
            }
            action("Inventory Shipment")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = List;
                RunObject = page "Invt. Shipments";
            }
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
    }

    var
        myInt: Integer;
}