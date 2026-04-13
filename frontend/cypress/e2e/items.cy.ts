/// <reference types="cypress" />

describe("Items CRUD flow", () => {
  beforeEach(() => {
    cy.visit("/");
  });

  it("displays the Items page", () => {
    cy.contains(/items/i).should("be.visible");
  });

  it("creates a new item", () => {
    cy.createItem("Cypress test item", "Created by e2e");
    cy.contains("Cypress test item").should("be.visible");
  });

  it("creates an item and marks it completed", () => {
    cy.createItem("Complete me");
    cy.contains("Complete me").should("be.visible");
    cy.completeItem("Complete me");
    cy.contains("Complete me")
      .should("have.css", "text-decoration")
      .and("contain", "line-through");
  });

  it("creates an item and deletes it", () => {
    cy.createItem("Delete me");
    cy.contains("Delete me").should("be.visible");
    cy.deleteItem("Delete me");
    cy.contains("Delete me").should("not.exist");
  });

  it("full CRUD: create, verify, complete, delete", () => {
    // Create
    cy.createItem("Full cycle item", "End-to-end description");
    cy.contains("Full cycle item").should("be.visible");
    cy.contains("End-to-end description").should("be.visible");

    // Complete
    cy.completeItem("Full cycle item");
    cy.contains("Full cycle item")
      .should("have.css", "text-decoration")
      .and("contain", "line-through");

    // Delete
    cy.deleteItem("Full cycle item");
    cy.contains("Full cycle item").should("not.exist");
  });
});
