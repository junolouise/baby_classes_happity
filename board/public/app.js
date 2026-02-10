let allTickets = [];

async function loadTickets() {
  const res = await fetch('/api/tickets');
  const data = await res.json();

  document.getElementById('project-title').textContent = data.project.name + ' - Board';
  allTickets = data.tickets;

  renderBoard();
}

function renderBoard() {
  document.querySelectorAll('.column .tickets').forEach(el => el.innerHTML = '');

  const byStatus = {
    backlog: [],
    todo: [],
    in_progress: [],
    done: []
  };

  allTickets.forEach(ticket => {
    const status = ticket.status || 'backlog';
    if (byStatus[status]) {
      byStatus[status].push(ticket);
    } else {
      byStatus.backlog.push(ticket);
    }
  });

  Object.entries(byStatus).forEach(([status, tickets]) => {
    const column = document.querySelector(`.column[data-status="${status}"]`);
    const ticketsContainer = column.querySelector('.tickets');
    const countEl = column.querySelector('.count');

    countEl.textContent = tickets.length;

    tickets.forEach(ticket => {
      ticketsContainer.appendChild(createTicketCard(ticket));
    });
  });
}

function createTicketCard(ticket) {
  const card = document.createElement('div');
  card.className = 'ticket';
  card.draggable = true;
  card.dataset.id = ticket.id;

  const commentCount = ticket.comments?.length || 0;
  const commentBadge = commentCount > 0
    ? `<span class="ticket-comment-count" title="${commentCount} comment${commentCount > 1 ? 's' : ''}">💬 ${commentCount}</span>`
    : '';

  card.innerHTML = `
    <div class="ticket-header">
      <span class="ticket-id">${ticket.id}</span>
      ${commentBadge}
    </div>
    <div class="ticket-title">${ticket.title}</div>
    <div class="ticket-meta">
      <span class="ticket-tag phase">${ticket.phase.name.split(' ')[0]}</span>
      ${ticket.stack?.slice(0, 2).map(s => `<span class="ticket-tag">${s}</span>`).join('') || ''}
    </div>
  `;

  card.addEventListener('dragstart', handleDragStart);
  card.addEventListener('dragend', handleDragEnd);
  card.addEventListener('click', () => openModal(ticket));

  return card;
}

let draggedTicket = null;

function handleDragStart(e) {
  draggedTicket = e.target;
  e.target.classList.add('dragging');
  e.dataTransfer.effectAllowed = 'move';
}

function handleDragEnd(e) {
  e.target.classList.remove('dragging');
  document.querySelectorAll('.column').forEach(col => col.classList.remove('drag-over'));
  draggedTicket = null;
}

document.querySelectorAll('.column').forEach(column => {
  column.addEventListener('dragover', e => {
    e.preventDefault();
    column.classList.add('drag-over');
  });

  column.addEventListener('dragleave', () => {
    column.classList.remove('drag-over');
  });

  column.addEventListener('drop', async e => {
    e.preventDefault();
    column.classList.remove('drag-over');

    if (!draggedTicket) return;

    const ticketId = draggedTicket.dataset.id;
    const newStatus = column.dataset.status;

    const ticket = allTickets.find(t => t.id === ticketId);
    if (ticket) {
      ticket.status = newStatus;
    }

    await fetch(`/api/tickets/${ticketId}/status`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ status: newStatus })
    });

    renderBoard();
  });
});

// Modal
const modal = document.getElementById('modal');
const modalBody = modal.querySelector('.modal-body');

function openModal(ticket) {
  modalBody.innerHTML = `
    <div class="ticket-id">${ticket.id} · ${ticket.phase.name} · ${ticket.epic.name}</div>
    <h2>${ticket.title}</h2>

    <section>
      <h3>Description</h3>
      <p>${ticket.description}</p>
    </section>

    ${ticket.technicalStrategy ? `
    <section>
      <h3>Technical Strategy</h3>
      <p>${ticket.technicalStrategy}</p>
    </section>
    ` : ''}

    ${ticket.stack?.length ? `
    <section>
      <h3>Stack</h3>
      <div class="stack-tags">
        ${ticket.stack.map(s => `<span class="stack-tag">${s}</span>`).join('')}
      </div>
    </section>
    ` : ''}

    ${ticket.acceptanceCriteria?.length ? `
    <section>
      <h3>Acceptance Criteria</h3>
      <ul>
        ${ticket.acceptanceCriteria.map(c => `<li>${c}</li>`).join('')}
      </ul>
    </section>
    ` : ''}

    ${ticket.dependencies?.length ? `
    <section>
      <h3>Dependencies</h3>
      <div class="deps-list">
        ${ticket.dependencies.map(d => `<span class="dep-tag">${d}</span>`).join('')}
      </div>
    </section>
    ` : ''}

    ${ticket.sql ? `
    <section>
      <h3>SQL</h3>
      <pre>${escapeHtml(ticket.sql)}</pre>
    </section>
    ` : ''}

    ${ticket.estimatedCredits ? `
    <section>
      <h3>Estimated Credits</h3>
      <p>${ticket.estimatedCredits}</p>
    </section>
    ` : ''}

    <section class="comments-section">
      <h3>Comments${ticket.comments?.length ? ` (${ticket.comments.length})` : ''}</h3>
      <div class="comments-list">
        ${(ticket.comments || []).map(c => `
          <div class="comment">
            <div class="comment-header">
              <span class="comment-author">${escapeHtml(c.author)}</span>
              <span class="comment-date">${c.date}</span>
            </div>
            <p class="comment-text">${escapeHtml(c.text)}</p>
          </div>
        `).join('') || '<p class="no-comments">No comments yet.</p>'}
      </div>
      <form class="comment-form" onsubmit="addComment(event, '${ticket.id}')">
        <textarea class="comment-input" placeholder="Add a comment..." rows="2" required></textarea>
        <button type="submit" class="comment-submit">Add Comment</button>
      </form>
    </section>
  `;

  modal.classList.remove('hidden');
}

async function addComment(e, ticketId) {
  e.preventDefault();
  const form = e.target;
  const textarea = form.querySelector('.comment-input');
  const text = textarea.value.trim();
  if (!text) return;

  const btn = form.querySelector('.comment-submit');
  btn.disabled = true;
  btn.textContent = 'Saving...';

  await fetch(`/api/tickets/${ticketId}/comments`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ text })
  });

  // Update local data and re-render modal
  const ticket = allTickets.find(t => t.id === ticketId);
  if (ticket) {
    if (!ticket.comments) ticket.comments = [];
    ticket.comments.push({ text, author: 'user', date: new Date().toISOString().split('T')[0] });
    openModal(ticket);
  }

  renderBoard();
}

function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}

modal.querySelector('.close-btn').addEventListener('click', () => {
  modal.classList.add('hidden');
});

modal.addEventListener('click', e => {
  if (e.target === modal) {
    modal.classList.add('hidden');
  }
});

document.addEventListener('keydown', e => {
  if (e.key === 'Escape') {
    modal.classList.add('hidden');
  }
});

loadTickets();
