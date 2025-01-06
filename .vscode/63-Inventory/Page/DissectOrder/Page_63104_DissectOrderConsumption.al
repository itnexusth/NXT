// namespace Microsoft.Inventory.Journal;

// using Microsoft.Finance.Dimension;
// using Microsoft.Foundation.Reporting;
// using Microsoft.Inventory.Availability;
// using Microsoft.Inventory.BOM;
// using Microsoft.Inventory.Item;
// using Microsoft.Inventory.Item.Catalog;
// using Microsoft.Inventory.Ledger;
// using Microsoft.Inventory.Location;
// using Microsoft.Inventory.Posting;
// using Microsoft.Inventory.Tracking;
// using Microsoft.Pricing.Calculation;
// using Microsoft.Warehouse.Journal;
// using Microsoft.Warehouse.Structure;
// using Microsoft.Utilities;
// using System.Environment;
// using System.Environment.Configuration;
// using System.Integration;


page 63104 "NXT Dissect Order Consumption"
{
    AutoSplitKey = true;
    Caption = 'Lines';
    DelayedInsert = true;
    LinksAllowed = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    MultipleNewLines = true;
    PageType = ListPart;
    SourceTable = "Item Journal Line";
    SourceTableView = where("Entry Type" = filter("Negative Adjmt."));

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("BWK Description 2"; Rec."BWK Description 2")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                    Editable = true;
                }

                field("Bin Code"; Rec."Bin Code")
                {
                    ApplicationArea = All;
                    // Editable = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = All;
                }
                field("Unit Cost"; Rec."Unit Cost")
                {
                    ApplicationArea = All;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            group("&Line")
            {
                Caption = '&Line';
                Image = Line;

                action(ItemTrackingLines)
                {
                    ApplicationArea = ItemTracking;
                    Caption = 'Item &Tracking Lines';
                    Image = ItemTrackingLines;
                    ShortCutKey = 'Ctrl+Alt+I';
                    ToolTip = 'View or edit serial numbers and lot numbers that are assigned to the item on the document or journal line.';

                    trigger OnAction()
                    begin
                        // if Rec.TrackingExists() then begin
                        //     Rec.CreateItemTrackingLines(false);
                        //     Commit();
                        // end;
                        Rec.OpenItemTrackingLines(false);
                        // Rec.UpdateItemTracking(Rec);
                    end;
                }

            }

        }
    }

    var
        myInt: Integer;
}