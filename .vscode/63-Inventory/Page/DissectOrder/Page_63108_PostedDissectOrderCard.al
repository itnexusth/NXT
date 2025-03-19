page 63108 "NXT Posted Dissect Order Card"
{
    PageType = Document;
    Caption = 'Posted Dissect Order';
    ApplicationArea = All;
    // UsageCategory = Administration;
    SourceTable = "NXT Dissect Order Header";
    DataCaptionExpression = Rec."No." + ' ' + Rec."Item No." + ' ' + Rec.Description + Rec."Description 2";
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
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
                    Importance = Promoted;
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
                    MultiLine = true;
                }

                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    // Editable = (Rec."Sale Order No." = '');
                    Importance = Promoted;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        lRecItem: Record Item;
                        lRecSalesLine: Record "Sales Line";
                    begin


                        If Rec."Sale Order No." = '' then begin
                            lRecItem.Reset();
                            lRecItem.SetFilter("Replenishment System", '%1', "Replenishment System"::Assembly);
                            if Page.RunModal(Page::"Item List", lRecItem) = Action::LookupOK then begin
                                rec."Item No." := lRecItem."No.";
                                Rec.Description := lRecItem.Description;
                                Rec."Description 2" := lRecItem."Description 2";
                            end;
                        end
                        else begin
                            lRecSalesLine.Reset();
                            lRecSalesLine.SetFilter("Document Type", '%1', lRecSalesLine."Document Type"::Order);
                            lRecSalesLine.SetFilter("Document No.", '%1', Rec."Sale Order No.");
                            lRecSalesLine.SetFilter(Type, '%1', lRecSalesLine.Type::Item);
                            if Page.RunModal(Page::"NXT Item Sale Order Line", lRecSalesLine) = Action::LookupOK then begin
                                rec."Item No." := lRecSalesLine."No.";
                                Rec.Description := lRecSalesLine.Description;
                                Rec."Description 2" := lRecSalesLine."Description 2";
                            end;
                        end;


                    end;


                }

                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }

                field("Description 2"; Rec."Description 2")
                {
                    ApplicationArea = All;
                }

                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Location Code Output"; Rec."Location Code Output")
                {
                    ApplicationArea = All;
                }
                field("Location Code Consumption"; Rec."Location Code Consumption")
                {
                    ApplicationArea = All;
                }

                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                }

                field("Cal. Yield % & Cost"; Rec."Cal. Yield % & Cost")
                {
                    ApplicationArea = All;
                }

            }

            group(Sumary)
            {
                field("Sum Posted Output Yield %"; Rec."Sum Posted Output Yield %")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }

                field("Sum Posted Cons. Qty."; Rec."Sum Posted Cons. Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                //    field("Sum Posted Cons. Amt."; Rec."Sum Posted Cons. Amt.")
                //     {
                //         ApplicationArea = All;
                //         Importance = Promoted;
                //     } 
                field("Sum Posted Diff. Amt."; Rec."Sum Posted Diff. Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("NXT Sum Cost Amount Act"; Rec."NXT Sum Cost Amount Act")
                {
                    ApplicationArea = All;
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

            }


            part(LinesConsumption; "NXT Posted Dissect Order Con.")
            {
                Caption = 'Line Consumption';
                ApplicationArea = Suite;
                SubPageLink = "Document No." = FIELD("No.");
                UpdatePropagation = Both;
            }

            part(LinesOutput; "NXT Posted Dissect Order Out.")
            {
                Caption = 'Line Output';
                ApplicationArea = Suite;
                SubPageLink = "Document No." = FIELD("No.");
                UpdatePropagation = Both;
            }


        }
    }

    actions
    {
        area(Processing)
        {
            group("F&unctions")
            {
                Caption = 'F&unctions';
                Image = "Action";
            }
        }
        area(Reporting)
        {
            //Customize BW.WW LEK Wannarat 21-10-2024 
            action("NXT Posted Dissect Order")
            {
                Caption = 'NXT Posted Dissect Order';
                Ellipsis = true;
                Image = Report;
                Promoted = true;
                PromotedCategory = Report;
                trigger OnAction()
                var
                    DissectOrder: Record "NXT Dissect Order Header";
                begin
                    DissectOrder.Reset();
                    DissectOrder.SetFilter("No.", '%1', Rec."No.");
                    if DissectOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Posted Dissect Order", true, true, DissectOrder);
                    end;
                end;
            }
            //Customize BW.WW LEK Wannarat 21-10-2024 
        }
    }
}