page 63102 "NXT Dissect Order List"
{
    PageType = List;
    Caption = 'Dissect Order List';
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "NXT Dissect Order Header";
    CardPageId = "NXT Dissect Order Card";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    SourceTableView = where(Status = filter(Open | Release));
    Permissions = tabledata "Item Ledger Entry" = rm;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field("Gen. Bus. Posting Group"; Rec."Gen. Bus. Posting Group")
                {
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }

                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }

                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }

                field("Description 2"; Rec."Description 2")
                {
                    ApplicationArea = All;
                }

                field("Location Code Output"; Rec."Location Code Output")
                {
                    ApplicationArea = All;
                }
                field("Location Code Consumption"; Rec."Location Code Consumption")
                {
                    ApplicationArea = All;
                }
                field("Sale Order No."; Rec."Sale Order No.")
                {
                    ApplicationArea = All;
                }
                field("Sell-To Customer No."; Rec."Sell-To Customer No.")
                {
                    ApplicationArea = All;
                }
                field("Sell-To Customer Name"; Rec."Sell-To Customer Name")
                {
                    ApplicationArea = All;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                }
                field("Starting Date"; Rec."Starting Date")
                {
                    ApplicationArea = All;
                }
                field("Ending Date"; Rec."Ending Date")
                {
                    ApplicationArea = All;
                }
                field(Comment; Rec.Comment)
                {
                    ApplicationArea = All;
                }

                field("Sum Cons. Qty."; Rec."Sum Cons. Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Cons. Amt."; Rec."Sum Cons. Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Output Qty."; Rec."Sum Output Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Output Amt."; Rec."Sum Output Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Output Yield %"; Rec."Sum Output Yield %")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }

            }
        }
    }

    actions
    {
        area(Reporting)
        {
            // action("Monthly Fuel")
            // {
            //     Caption = 'ประหยัดน้ำมันประจำเดือน';
            //     ApplicationArea = All;
            //     Image = Report;
            //     Promoted = true;
            //     PromotedCategory = Report;
            //     trigger OnAction()
            //     var
            //         LogisticsHeader: Record "JRM Logistic Order Header";
            //     begin
            //         REPORT.RunModal(REPORT::"JRM Monthly Fuel", true, true, LogisticsHeader);
            //     end;
            // }

            // action(ActionName)
            // {
            //     trigger OnAction()
            //     var
            //         ItemLine: Record "Item Ledger Entry";
            //         d: Record "Item Ledger Entry";
            //         Line: Integer;
            //     begin
            //         d.Reset();
            //         d.SetCurrentKey("Entry No.");
            //         d.SetFilter("Entry No.", '%1..', 11);
            //         if d.FindFirst() then begin
            //             repeat
            //                 Line := 0;
            //                 ItemLine.Reset();
            //                 ItemLine.SetCurrentKey("Entry No.");
            //                 ItemLine.SetFilter("Document No.", '%1', d."Document No.");
            //                 ItemLine.SetFilter("Entry Type", '%1', ItemLine."Entry Type"::"Negative Adjmt.");
            //                 ItemLine.SetFilter("NXT Tab Document Line No.", '%1', 0);
            //                 if ItemLine.FindFirst() then begin
            //                     repeat
            //                         Line += 1;
            //                         ItemLine."NXT Tab Document Line No." := Line;
            //                         ItemLine.Modify;
            //                     until ItemLine.Next = 0;
            //                 end;

            //                 Line := 0;
            //                 ItemLine.Reset();
            //                 ItemLine.SetCurrentKey("Entry No.");
            //                 ItemLine.SetFilter("Document No.", '%1', d."Document No.");
            //                 ItemLine.SetFilter("Entry Type", '%1', ItemLine."Entry Type"::"Positive Adjmt.");
            //                 ItemLine.SetFilter("NXT Tab Document Line No.", '%1', 0);
            //                 if ItemLine.FindFirst() then begin
            //                     repeat
            //                         Line += 1;
            //                         ItemLine."NXT Tab Document Line No." := Line;
            //                         ItemLine.Modify;
            //                     until ItemLine.Next = 0;
            //                 end;
            //             until d.Next = 0;
            //         end;
            //     end;
            // }
        }
    }

    var
        myInt: Integer;
}