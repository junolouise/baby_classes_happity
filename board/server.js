import express from 'express';
import { readFile, writeFile } from 'fs/promises';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const TICKETS_PATH = join(__dirname, '../docs/plans/tickets.json');

const app = express();
app.use(express.json());
app.use(express.static(join(__dirname, 'public')));

async function loadTicketsData() {
  return JSON.parse(await readFile(TICKETS_PATH, 'utf-8'));
}

// Get all tickets (flattened) with status from tickets.json
app.get('/api/tickets', async (req, res) => {
  try {
    const ticketsData = await loadTicketsData();

    const tickets = [];
    for (const phase of ticketsData.phases) {
      for (const epic of phase.epics) {
        for (const ticket of epic.tickets) {
          tickets.push({
            ...ticket,
            phase: { id: phase.id, name: phase.name },
            epic: { id: epic.id, name: epic.name },
          });
        }
      }
    }

    res.json({ tickets, project: ticketsData.project });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update ticket status directly in tickets.json
app.put('/api/tickets/:id/status', async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validStatuses = ['backlog', 'todo', 'in_progress', 'done'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: `Invalid status: ${status}` });
    }

    const ticketsData = await loadTicketsData();

    let found = false;
    for (const phase of ticketsData.phases) {
      for (const epic of phase.epics) {
        for (const ticket of epic.tickets) {
          if (ticket.id === id) {
            ticket.status = status;
            found = true;
            break;
          }
        }
        if (found) break;
      }
      if (found) break;
    }

    if (!found) {
      return res.status(404).json({ error: `Ticket ${id} not found` });
    }

    await writeFile(TICKETS_PATH, JSON.stringify(ticketsData, null, 2) + '\n');
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Add a comment to a ticket
app.post('/api/tickets/:id/comments', async (req, res) => {
  try {
    const { id } = req.params;
    const { text } = req.body;

    if (!text?.trim()) {
      return res.status(400).json({ error: 'Comment text required' });
    }

    const ticketsData = await loadTicketsData();

    let found = false;
    for (const phase of ticketsData.phases) {
      for (const epic of phase.epics) {
        for (const ticket of epic.tickets) {
          if (ticket.id === id) {
            if (!ticket.comments) ticket.comments = [];
            ticket.comments.push({
              text: text.trim(),
              author: 'user',
              date: new Date().toISOString().split('T')[0],
            });
            found = true;
            break;
          }
        }
        if (found) break;
      }
      if (found) break;
    }

    if (!found) {
      return res.status(404).json({ error: `Ticket ${id} not found` });
    }

    await writeFile(TICKETS_PATH, JSON.stringify(ticketsData, null, 2) + '\n');
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

const PORT = process.env.PORT || 3333;
app.listen(PORT, () => {
  console.log(`Ticket board running at http://localhost:${PORT}`);
});
