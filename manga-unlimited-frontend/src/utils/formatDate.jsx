import { format, parseISO } from "date-fns";

/**
 * Format a date string
 * @param {string} dateString - The date string to format
 * @returns {string} The formatted date string
 */
export const formatDate = (dateString) => {
  const date = parseISO(dateString);
  return format(date, "MMMM do, yyyy");
};
