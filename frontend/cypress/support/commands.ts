/// <reference types="cypress" />

declare namespace Cypress {
  interface Chainable {
    /**
     * Create an Item via the UI.
     * @param title - required item title
     * @param description - optional item description
     */
    createItem(title: string, description?: string): Chainable<void>;

    /**
     * Delete an Item identified by its title.
     */
    deleteItem(title: string): Chainable<void>;

    /**
     * Mark an item as completed by its title.
     */
    completeItem(title: string): Chainable<void>;
  }
}

Cypress.Commands.add("createItem", (title: string, description?: string) => {
  cy.get('[aria-label="Title"], [placeholder="Title"]').clear().type(title);
  if (description) {
    cy.get('[aria-label="Description"], [placeholder="Description"]')
      .clear()
      .type(description);
  }
  cy.contains("button", /add item/i).click();
});

Cypress.Commands.add("deleteItem", (title: string) => {
  cy.contains("[data-testid^='item-']", title)
    .find("button")
    .contains(/delete/i)
    .click();
});

Cypress.Commands.add("completeItem", (title: string) => {
  cy.contains("[data-testid^='item-']", title)
    .find("button")
    .contains(/complete/i)
    .click();
});
