page 63107 "NXT Posted Dissect Order List"
{
    PageType = List;
    Caption = 'Posted Dissect Order List';
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "NXT Dissect Order Header";
    CardPageId = "NXT Posted Dissect Order Card";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    SourceTableView = where(Status = filter(Posted | Cancel));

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

                field("Location Code"; Rec."Location Code")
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

                field("Sum Posted Cons. Qty."; Rec."Sum Posted Cons. Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Cons. Amt."; Rec."Sum Posted Cons. Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Output Qty."; Rec."Sum Posted Output Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Output Amt."; Rec."Sum Posted Output Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Output Yield %"; Rec."Sum Posted Output Yield %")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Diff. Amt."; Rec."Sum Posted Diff. Amt.")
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

        }
    }

    var
        myInt: Integer;
}