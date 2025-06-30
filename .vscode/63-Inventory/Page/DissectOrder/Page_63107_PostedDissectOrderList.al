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
                field("NXT Sum Cost Amount Act"; Rec."NXT Sum Cost Amount Act")
                {
                    ApplicationArea = All;
                }
                // field("Sum Posted Diff. Amt."; Rec."Sum Posted Diff. Amt.")
                // {
                //     ApplicationArea = All;
                //     Importance = Promoted;
                // }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Revalued)
            {
                Caption = 'Revalued';
                Image = Recalculate;
                Promoted = true;
                PromotedCategory = Process;
                ApplicationArea = All;

                trigger OnAction()
                var
                    lrecDissectHeader: Record "NXT Dissect Order Header";
                    Window: Dialog;
                    lrecItemJnlLine: Record "Item Journal Line";
                    RevaluedDissect: Codeunit "NXT Revalue Dissect Order";
                    lrecUserSetup: Record "User Setup";
                begin
                    CurrPage.SetSelectionFilter(lrecDissectHeader);
                    Window.OPEN(
                                'Being revalued...\\' +
                                'Document No :     #1#########\'
                                );

                    if lrecDissectHeader.FindSet() then begin
                        repeat
                            lrecUserSetup.Reset();
                            lrecUserSetup.SetFilter("User ID", '%1', UserId);
                            lrecUserSetup.SetFilter("Allow Posting From", '<%1', lrecDissectHeader."Posting Date");
                            lrecUserSetup.SetFilter("Allow FA Posting To", '>%1', lrecDissectHeader."Posting Date");
                            if not lrecUserSetup.FindFirst() then
                                Error('Can not revalued. Please check "Allow Posting" in User Setup. !!');

                            lrecItemJnlLine.Reset();
                            lrecItemJnlLine.SetRange("External Document No.", lrecDissectHeader."No.");
                            if not lrecItemJnlLine.FindFirst() then begin
                                Window.UPDATE(1, lrecDissectHeader."No.");
                                RevaluedDissect."NXT Revaluation Auto"(lrecDissectHeader, false);
                            end;
                        until lrecDissectHeader.Next = 0;
                    end;
                    Window.Close();
                end;
            }
        }
    }

    var
        myInt: Integer;

    // trigger OnAfterGetRecord()
    // var
    //     lRecItemLedg: Record "Item Ledger Entry";
    //     lRecCostAmount: Decimal;
    //     lRecValueEntry: Record "Value Entry";
    //     DocNo: Code[20];
    // begin
    //     Clear(lRecCostAmount);
    //     lRecItemLedg.Reset();
    //     lRecItemLedg.SetRange("Document No.", Rec."No.");
    //     if lRecItemLedg.FindFirst() then begin
    //         repeat
    //             lRecItemLedg.CalcFields("Cost Amount (Actual)");
    //             lRecCostAmount += lRecItemLedg."Cost Amount (Actual)";
    //         until lRecItemLedg.Next = 0;
    //         Rec."NXT Sum Cost Amount Act" := Abs(lRecCostAmount);
    //         Rec.Modify();
    //     end;
    // end;
}